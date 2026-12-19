import CoreDesignSystem
import CoreGraphics
import Foundation
import MiniGameKit
import XCTest
@testable import ColorMixingCauldron

@MainActor
final class ColorMixingCauldronTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: ColorMixingCauldronController!

    private let well1Frame = CGRect(x: 110, y: 240, width: 64, height: 64)
    private let well2Frame = CGRect(x: 194, y: 240, width: 64, height: 64)
    private let cauldronFrame = CGRect(x: 100, y: 316, width: 160, height: 112)

    private static let fastTimings = ColorCauldronTimings(
        swirlDurationNs: 8_000_000,
        discoverySettleNs: 8_000_000,
        paintArcDurationNs: 8_000_000,
        blossomRestDelayNs: 8_000_000,
        rinseDurationNs: 8_000_000,
        stirDurationNs: 8_000_000,
        nodDurationNs: 8_000_000
    )

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.colormixingcauldron.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "color-mixing-cauldron", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        controller = ColorMixingCauldronController(
            context: context,
            resourceBundle: nil,
            timings: Self.fastTimings
        )
    }

    override func tearDown() {
        controller.onExit()
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testModuleDescriptorMetadata() {
        let module = ColorMixingCauldronModule()
        XCTAssertEqual(module.descriptor.id, "color-mixing-cauldron")
        XCTAssertEqual(module.descriptor.title, "Color Cauldron")
        XCTAssertEqual(module.descriptor.accessibilityLabel, "Color Mixing Cauldron")
        XCTAssertEqual(module.descriptor.tileTint, .softPlum)
        XCTAssertEqual(
            module.descriptor.developmentalDomains,
            [.causeAndEffect, .spatialAndFineMotor, .calmImagination]
        )
        XCTAssertTrue(module.descriptor.isEnabled)
        XCTAssertFalse(module.descriptor.parentDescription.isEmpty)
    }

    func testAllNineOrderedPrimaryPairsMapDeterministically() {
        XCTAssertEqual(CauldronMixResult.mix(.yellow, .blue), .secondary(.green))
        XCTAssertEqual(CauldronMixResult.mix(.blue, .yellow), .secondary(.green))

        XCTAssertEqual(CauldronMixResult.mix(.red, .yellow), .secondary(.orange))
        XCTAssertEqual(CauldronMixResult.mix(.yellow, .red), .secondary(.orange))

        XCTAssertEqual(CauldronMixResult.mix(.red, .blue), .secondary(.purple))
        XCTAssertEqual(CauldronMixResult.mix(.blue, .red), .secondary(.purple))

        XCTAssertEqual(CauldronMixResult.mix(.red, .red), .deeperPrimary(.red))
        XCTAssertEqual(CauldronMixResult.mix(.yellow, .yellow), .deeperPrimary(.yellow))
        XCTAssertEqual(CauldronMixResult.mix(.blue, .blue), .deeperPrimary(.blue))
    }

    func testTargetMatchingAcrossAllSixRoundsAndWrapAround() async throws {
        let expectedRounds: [(ColorCauldronRound, WaitingFriendKind, PrimaryPaintColor, PrimaryPaintColor, SecondaryPaintColor)] = [
            (.round1, .pondFrog, .yellow, .blue, .green),
            (.round2, .storybookPumpkin, .red, .yellow, .orange),
            (.round3, .gardenButterfly, .red, .blue, .purple),
            (.round4, .gardenTurtle, .blue, .yellow, .green),
            (.round5, .cozyFoxCub, .yellow, .red, .orange),
            (.round6, .sleepyBarnOwl, .blue, .red, .purple)
        ]

        for (round, friend, first, second, target) in expectedRounds {
            XCTAssertEqual(controller.currentRound, round)
            XCTAssertEqual(controller.currentRound.friend, friend)
            XCTAssertEqual(controller.currentRound.targetColor, target)
            XCTAssertFalse(controller.isObjectPainted)

            XCTAssertTrue(controller.tapBlob(first))
            XCTAssertTrue(controller.tapBlob(second))
            XCTAssertEqual(controller.mixResult, .secondary(target))
            XCTAssertEqual(controller.celebrationPhase, .paintingArc)

            try await Task.sleep(nanoseconds: 60_000_000)

            XCTAssertEqual(controller.celebrationPhase, .celebrated)
            XCTAssertTrue(controller.isObjectPainted)
            XCTAssertTrue(controller.isReadyForNextToy)
            XCTAssertTrue(audio.playedCues.contains(.boardCompleteChime))

            controller.tapNextToy()
        }

        // Round 6 -> Round 1 wrap-around
        XCTAssertEqual(controller.currentRound, .round1)
        XCTAssertFalse(controller.isObjectPainted)
        XCTAssertEqual(controller.completedRoundsCount, 6)
    }

    func testDiscoveryMixRinseAndThirdBlobAutoRinse() async throws {
        // Round 1 wants Green (Y + B). Mix Red + Blue -> Purple (discovery mix, non-target).
        XCTAssertTrue(controller.tapBlob(.red))
        XCTAssertTrue(controller.tapBlob(.blue))
        XCTAssertEqual(controller.mixResult, .secondary(.purple))
        XCTAssertEqual(controller.celebrationPhase, .playing)
        XCTAssertTrue(controller.isRinseHighlighted)

        try await Task.sleep(nanoseconds: 40_000_000)
        XCTAssertTrue(audio.playedCues.contains(.deerChime))
        XCTAssertFalse(controller.isObjectPainted)

        // Tapping a 3rd blob while 2 are in the cauldron auto-rinses and starts fresh
        XCTAssertTrue(controller.tapBlob(.yellow))
        XCTAssertEqual(controller.wellBlobs, [.yellow])
        XCTAssertNil(controller.mixResult)
        XCTAssertTrue(audio.playedCues.contains(.milkPour))

        // Tapping single filled well pops it back out
        XCTAssertTrue(controller.tapWell(index: 0))
        XCTAssertTrue(controller.wellBlobs.isEmpty)
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)

        // Same + Same mix -> deeper primary, then explicit Rinse
        XCTAssertTrue(controller.tapBlob(.red))
        XCTAssertTrue(controller.tapBlob(.red))
        XCTAssertEqual(controller.mixResult, .deeperPrimary(.red))
        XCTAssertTrue(controller.rinse())
        XCTAssertTrue(controller.wellBlobs.isEmpty)
        XCTAssertNil(controller.mixResult)
    }

    func testForgivingDragSnapAndMissedDropGlideBack() {
        let targets = [well1Frame, well2Frame, cauldronFrame]

        controller.beginBlobDrag(.yellow)
        XCTAssertEqual(controller.draggingBlob, .yellow)

        // Drop 40pt outside cauldron right edge (x: 300, y: 360) -> MUST snap (>= 48pt margin)
        let snapped = controller.endBlobDrag(
            .yellow,
            dropPoint: CGPoint(x: 300, y: 360),
            dropTargetFrames: targets,
            snapMargin: 48
        )
        XCTAssertTrue(snapped)
        XCTAssertEqual(controller.wellBlobs, [.yellow])
        XCTAssertNil(controller.draggingBlob)

        // Drop far outside -> gentle glide back
        controller.beginBlobDrag(.blue)
        let missed = controller.endBlobDrag(
            .blue,
            dropPoint: CGPoint(x: 30, y: 650),
            dropTargetFrames: targets,
            snapMargin: 48
        )
        XCTAssertFalse(missed)
        XCTAssertEqual(controller.wellBlobs, [.yellow])
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)
    }

    func testLifecyclePauseResumeResetExitCleanup() {
        controller.onEnter()
        XCTAssertFalse(controller.isPaused)

        controller.tapBlob(.red)
        controller.tapCauldron()
        controller.tapWaitingObject()
        XCTAssertTrue(controller.hasPendingTasks)

        controller.onPause()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 1)

        controller.onResume()
        XCTAssertFalse(controller.isPaused)

        controller.onReset()
        XCTAssertEqual(controller.currentRound, .round1)
        XCTAssertTrue(controller.wellBlobs.isEmpty)

        controller.onExit()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 2)
    }

    func testMutedParityAndStorageIsolation() async {
        audio.masterMode = .muted
        let siblingStorage = MiniGameStorage(gameID: "berry-basket-ten-frame", userDefaults: defaults)
        siblingStorage.set("intact", forKey: "sentinel")

        controller.tapBlob(.yellow)
        controller.tapBlob(.blue)
        try? await Task.sleep(nanoseconds: 60_000_000)

        XCTAssertEqual(controller.celebrationPhase, .celebrated)
        XCTAssertTrue(controller.isObjectPainted)
        XCTAssertTrue(audio.playedCues.isEmpty)
        XCTAssertEqual(siblingStorage.value(String.self, forKey: "sentinel"), "intact")
    }

    func testCalmColorMathSaturationAndBannedHexCompliance() {
        let tokens: [CalmColorToken] =
            PrimaryPaintColor.allCases.map(\.token)
            + SecondaryPaintColor.allCases.map(\.token)

        for token in tokens {
            for hex in [token.lightHex, token.darkHex] {
                XCTAssertFalse(
                    CalmColors.bannedHexColors.contains(hex.uppercased()),
                    "Token \(token.name) uses banned hex \(hex)"
                )
                XCTAssertLessThanOrEqual(
                    CalmColorMath.hsbSaturationPercent(hex: hex),
                    45.0,
                    "Token \(token.name) (\(hex)) exceeds 45% HSB saturation"
                )
                XCTAssertLessThanOrEqual(
                    CalmColorMath.hslSaturationPercent(hex: hex),
                    40.0,
                    "Token \(token.name) (\(hex)) exceeds 40% HSL saturation"
                )
            }
        }
    }
}

@MainActor
private final class MockCalmAudioService: CalmAudioService {
    var masterMode: MasterAudioMode = .normalSoft
    var playedCues: [CalmAcousticCue] = []
    var stopAllCallCount = 0

    func playLocalSound(named resourceName: String, extension ext: String, in bundle: Bundle, volume: Float) {}

    func playAcousticCue(_ cue: CalmAcousticCue) {
        guard masterMode != .muted else { return }
        playedCues.append(cue)
    }

    func fadeOutAndStop(duration: TimeInterval) {
        stopAllCallCount += 1
    }

    func stopAllForCurrentGame() {
        stopAllCallCount += 1
    }
}

@MainActor
private final class MockCalmHapticService: CalmHapticService {
    var impactCount = 0
    func playSoftImpact(intensity: CGFloat) {
        impactCount += 1
    }
}
