import AVFoundation
import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI
import XCTest
@testable import CalmPlay

@MainActor
final class AppShellUnitTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.appshell.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    // MARK: - GameRegistry

    func testGameRegistryListsAllEnabledGames() {
        let modules = GameRegistry.enabledModules
        XCTAssertEqual(modules.count, 7)
        let ids = modules.map(\.descriptor.id)
        XCTAssertEqual(ids, ["quiet-farm", "forest-friends", "meadow-animal-sorter", "balance-scale-bridge", "berry-basket-ten-frame", "caterpillar-pattern-train", "size-lineup"])
        XCTAssertEqual(Set(ids).count, 7)
        for module in modules {
            XCTAssertFalse(module.descriptor.parentDescription.isEmpty)
            XCTAssertFalse(module.descriptor.developmentalDomains.isEmpty)
        }
    }

    // MARK: - AppSettingsStore

    func testSettingsEnforcesAtLeastOneVisibleTileInvariant() {
        let store = AppSettingsStore(userDefaults: defaults)
        let modules = GameRegistry.enabledModules

        // Can hide first six of seven games
        XCTAssertTrue(store.setGameVisibility("quiet-farm", isVisible: false, among: modules))
        XCTAssertTrue(store.setGameVisibility("forest-friends", isVisible: false, among: modules))
        XCTAssertTrue(store.setGameVisibility("meadow-animal-sorter", isVisible: false, among: modules))
        XCTAssertTrue(store.setGameVisibility("balance-scale-bridge", isVisible: false, among: modules))
        XCTAssertTrue(store.setGameVisibility("berry-basket-ten-frame", isVisible: false, among: modules))
        XCTAssertTrue(store.setGameVisibility("caterpillar-pattern-train", isVisible: false, among: modules))
        XCTAssertEqual(store.visibleModules(from: modules).map(\.descriptor.id), ["size-lineup"])

        // MUST refuse hiding the final visible tile (PRD AC-4.4)
        XCTAssertFalse(store.canHideGame("size-lineup", among: modules))
        XCTAssertFalse(store.setGameVisibility("size-lineup", isVisible: false, among: modules))
        XCTAssertEqual(store.visibleModules(from: modules).map(\.descriptor.id), ["size-lineup"])
    }

    func testSettingsReorderingAndNewGameAppendedAtEnd() {
        let store = AppSettingsStore(userDefaults: defaults)
        let initial = GameRegistry.enabledModules

        // Move second game to first
        store.moveGame(id: "forest-friends", direction: -1, among: initial)
        XCTAssertEqual(
            store.orderedModules(from: initial).map(\.descriptor.id),
            ["forest-friends", "quiet-farm", "meadow-animal-sorter", "balance-scale-bridge", "berry-basket-ten-frame", "caterpillar-pattern-train", "size-lineup"]
        )

        // Persist across re-instantiation
        let reloaded = AppSettingsStore(userDefaults: defaults)
        let expanded: [any MiniGameModule] = initial + [MockThirdModule()]
        XCTAssertEqual(
            reloaded.orderedModules(from: expanded).map(\.descriptor.id),
            ["forest-friends", "quiet-farm", "meadow-animal-sorter", "balance-scale-bridge", "berry-basket-ten-frame", "caterpillar-pattern-train", "size-lineup", "mock-third-game"],
            "Newly added games must appear at the end without disrupting custom order"
        )
    }

    func testSettingsPersistsMasterAudioMode() {
        let store = AppSettingsStore(userDefaults: defaults)
        XCTAssertEqual(store.masterAudioMode, .normalSoft)

        store.setMasterAudioMode(.quiet)
        XCTAssertEqual(AppSettingsStore(userDefaults: defaults).masterAudioMode, .quiet)

        store.setMasterAudioMode(.muted)
        XCTAssertEqual(AppSettingsStore(userDefaults: defaults).masterAudioMode, .muted)
    }

    // MARK: - SessionTimerCoordinator (ADR-003)

    func testSessionTimerLifecycleAndZeroPerSecondMutations() {
        let clockBox = MockClockBox(date: Date(timeIntervalSince1970: 1_700_000_000))
        let coordinator = SessionTimerCoordinator(userDefaults: defaults, clock: { clockBox.now })

        XCTAssertEqual(coordinator.state, .off)
        XCTAssertNil(coordinator.remainingTime())

        coordinator.start(minutes: 10)
        XCTAssertEqual(coordinator.state, .active)
        let transitionsAfterStart = coordinator.stateTransitionCount

        // Advance 3 minutes (still > 2m remaining): re-evaluation must NOT mutate state
        clockBox.advance(by: 180)
        coordinator.evaluateNow()
        XCTAssertEqual(coordinator.state, .active)
        XCTAssertEqual(coordinator.stateTransitionCount, transitionsAfterStart, "No spurious @Observable mutations during active play")
        XCTAssertEqual(coordinator.remainingTime() ?? -1, 420, accuracy: 0.5)

        // Advance to T - 90s (<= 120s): transitions to .windingDown
        clockBox.advance(by: 330)
        coordinator.evaluateNow()
        XCTAssertEqual(coordinator.state, .windingDown)

        // Advance past T = 0: transitions to .sessionEnded and latches isLockedByTimer
        var endedCallbackFired = false
        coordinator.onSessionEnded = { endedCallbackFired = true }
        clockBox.advance(by: 91)
        coordinator.evaluateNow()
        XCTAssertEqual(coordinator.state, .sessionEnded)
        XCTAssertTrue(coordinator.isLockedByTimer)
        XCTAssertTrue(endedCallbackFired)

        // Cold relaunch cannot bypass lockout latch
        let relaunched = SessionTimerCoordinator(userDefaults: defaults, clock: { clockBox.now })
        XCTAssertEqual(relaunched.state, .sessionEnded)
        XCTAssertTrue(relaunched.isLockedByTimer)

        // Parent extend unlocks and resumes active play
        relaunched.extend(minutes: 5)
        XCTAssertEqual(relaunched.state, .active)
        XCTAssertFalse(relaunched.isLockedByTimer)
        XCTAssertEqual(relaunched.remainingTime() ?? -1, 300, accuracy: 0.5)
    }

    func testSessionTimerIsTimezoneShiftInvariant() {
        // UTC epoch seconds are invariant across time zone changes (e.g., SFO -> JFK -> LHR flights)
        let utcStart = Date(timeIntervalSince1970: 1_750_000_000)
        let clockBox = MockClockBox(date: utcStart)
        let coordinator = SessionTimerCoordinator(userDefaults: defaults, clock: { clockBox.now })

        coordinator.start(minutes: 15)
        let expectedEndEpoch = utcStart.timeIntervalSince1970 + 900
        XCTAssertEqual(coordinator.endEpochSeconds ?? 0, expectedEndEpoch, accuracy: 0.001)

        // Same UTC instant formatted in any timezone yields identical remaining duration
        clockBox.advance(by: 300)
        XCTAssertEqual(coordinator.remainingTime() ?? -1, 600, accuracy: 0.001)
    }

    // MARK: - AudioSessionCoordinator

    func testAudioCoordinatorHeadphoneUnplugStopsPlaybackAndEnforcesGain() {
        let audio = AudioSessionCoordinator(masterMode: .normalSoft)
        XCTAssertEqual(audio.effectiveGain(for: 1.0), MasterAudioMode.normalSoft.gainMultiplier, accuracy: 0.001)

        audio.updateMasterMode(.quiet)
        XCTAssertEqual(audio.effectiveGain(for: 1.0), MasterAudioMode.quiet.gainMultiplier, accuracy: 0.001)

        audio.updateMasterMode(.muted)
        XCTAssertEqual(audio.effectiveGain(for: 1.0), 0.0, accuracy: 0.001)

        // Headphone disconnect must stop immediately
        audio.handleRouteChange(reason: .oldDeviceUnavailable)
        XCTAssertEqual(audio.lastStopReason, "headphoneUnplugged")

        // Interruption began must fire callback
        var interruptionBegan = false
        audio.onInterruptionBegan = { interruptionBegan = true }
        audio.handleInterruption(type: .began)
        XCTAssertTrue(interruptionBegan)
    }

    func testCalmAcousticSynthesizerGeneratesValidWAVForAllCues() {
        let synth = CalmAcousticSynthesizer()
        XCTAssertEqual(CalmAcousticCue.allCases.count, 36)

        let minFrames = Int(CalmAcousticSynthesizer.minDurationSeconds * Double(CalmAcousticSynthesizer.sampleRate))
        let maxFrames = Int(CalmAcousticSynthesizer.maxDurationSeconds * Double(CalmAcousticSynthesizer.sampleRate))
        let maxAllowedPCM = Int(ceil(CalmAcousticSynthesizer.calmPeakAmplitude * 32767.0)) + 1

        for cue in CalmAcousticCue.allCases {
            let wav = synth.wavData(for: cue)
            XCTAssertGreaterThan(wav.count, 44, "WAV data for \(cue.rawValue) must include PCM samples beyond 44-byte header")
            XCTAssertEqual(String(data: wav.subdata(in: 0..<4), encoding: .ascii), "RIFF")
            XCTAssertEqual(String(data: wav.subdata(in: 8..<12), encoding: .ascii), "WAVE")

            let frameCount = (wav.count - 44) / 2
            XCTAssertGreaterThanOrEqual(frameCount, minFrames, "Cue \(cue.rawValue) shorter than 0.16s")
            XCTAssertLessThanOrEqual(frameCount, maxFrames, "Cue \(cue.rawValue) longer than 0.75s")

            var peakPCM = 0
            wav.withUnsafeBytes { rawBuffer in
                let bytes = rawBuffer.bindMemory(to: UInt8.self)
                var offset = 44
                while offset + 1 < wav.count {
                    let sample = Int16(littleEndian: Int16(bytes[offset]) | (Int16(bytes[offset + 1]) << 8))
                    peakPCM = max(peakPCM, abs(Int(sample)))
                    offset += 2
                }
            }
            XCTAssertGreaterThan(peakPCM, 0, "Cue \(cue.rawValue) must produce audible PCM energy")
            XCTAssertLessThanOrEqual(peakPCM, maxAllowedPCM, "Cue \(cue.rawValue) exceeded calm peak ceiling")

            // Cached buffer should return identically on repeat access
            XCTAssertEqual(synth.wavData(for: cue).count, wav.count)
        }
    }

    // MARK: - Info.plist Offline & Fullscreen Invariants

    func testInfoPlistEnforcesOfflineLaunchAndFullscreenInvariants() throws {
        let info = try XCTUnwrap(Bundle.main.infoDictionary)

        XCTAssertEqual(info["UIRequiresFullScreen"] as? Bool, true, "iPad Split View / Slide Over must be disabled")

        let launchScreen = try XCTUnwrap(info["UILaunchScreen"] as? [String: Any])
        XCTAssertEqual(launchScreen["UIColorName"] as? String, "LaunchBackground")

        // Zero runtime permission usage keys
        let forbiddenPermissionKeys = [
            "NSCameraUsageDescription",
            "NSMicrophoneUsageDescription",
            "NSLocationWhenInUseUsageDescription",
            "NSLocationAlwaysUsageDescription",
            "NSLocalNetworkUsageDescription",
            "NSUserTrackingUsageDescription",
            "NSPhotoLibraryUsageDescription",
            "NSContactsUsageDescription",
            "NSAppTransportSecurity"
        ]
        for key in forbiddenPermissionKeys {
            XCTAssertNil(info[key], "Forbidden permission/network key \(key) must not exist in Info.plist")
        }
    }
}

private final class MockClockBox: @unchecked Sendable {
    var now: Date
    init(date: Date) { self.now = date }
    func advance(by seconds: TimeInterval) { now = now.addingTimeInterval(seconds) }
}

private struct MockThirdModule: MiniGameModule {
    let descriptor = MiniGameDescriptor(
        id: "mock-third-game",
        title: "Mock Third",
        parentDescription: "Test module verifying new-game append behavior.",
        developmentalDomains: [.earlyCounting],
        tileTint: .ochre
    )

    @MainActor
    func tileArtwork() -> AnyView { AnyView(EmptyView()) }

    @MainActor
    func makeSession(context: MiniGameContext) -> MiniGameSession {
        MiniGameSession(rootView: AnyView(EmptyView()), lifecycle: nil)
    }
}
