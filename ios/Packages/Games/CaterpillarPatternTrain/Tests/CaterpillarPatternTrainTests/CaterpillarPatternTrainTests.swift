import CoreGraphics
import Foundation
import MiniGameKit
import XCTest
@testable import CaterpillarPatternTrain

@MainActor
final class CaterpillarPatternTrainTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: CaterpillarPatternTrainController!

    private let activeSlotFrame = CGRect(x: 240, y: 200, width: 64, height: 64)

    /// Fast deterministic timing config for unit tests (mirrors production relationships).
    private let fastTiming = PatternTrainTimingConfig(
        echoStepStandardNanoseconds: 15_000_000,
        echoStepTightNanoseconds: 12_000_000,
        echoSlotBeatNanoseconds: 12_000_000,
        waveRippleStepNanoseconds: 10_000_000,
        xylophoneHopNanoseconds: 15_000_000,
        tapToTryGlideNanoseconds: 0,
        chugTravelNanoseconds: 20_000_000,
        butterflyWheelTuckNanoseconds: 15_000_000,
        postCompletionGreetingNanoseconds: 15_000_000
    )

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.caterpillartrain.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "caterpillar-pattern-train", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        controller = CaterpillarPatternTrainController(context: context, timing: fastTiming)
    }

    override func tearDown() {
        controller.onExit()
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testModuleDescriptorMetadata() {
        let module = CaterpillarPatternTrainModule()
        XCTAssertEqual(module.descriptor.id, "caterpillar-pattern-train")
        XCTAssertEqual(module.descriptor.title, "Pattern Train")
        XCTAssertEqual(module.descriptor.accessibilityLabel, "Caterpillar Pattern Train")
        XCTAssertEqual(module.descriptor.tileTint, .sage)
        XCTAssertEqual(
            module.descriptor.developmentalDomains,
            [.matchingAndSorting, .causeAndEffect, .spatialAndFineMotor, .calmImagination]
        )
        XCTAssertTrue(module.descriptor.isEnabled)
        XCTAssertEqual(
            module.descriptor.parentDescription,
            "A smiling painted-wood caterpillar train where toddlers complete calm color-and-shape patterns to help it chug to its garden station or unfold into a patterned butterfly."
        )
    }

    func testPatternMatchAndSlotProgressionWithForgiving56ptDrag() async throws {
        // Round 1: prompt [Terracotta, DustySky, Terracotta], expected tail [DustySky, Terracotta]
        // Tray choices: [0: Terracotta, 1: DustySky]
        XCTAssertEqual(controller.activeSlotIndex, 0)
        XCTAssertEqual(controller.expectedNextBeadKind, .dustySkyDiamond)

        // Drop 48pt outside right edge of activeSlotFrame (x: 304 + 48 = 352) -> within 56pt snap zone!
        controller.beginDrag(trayIndex: 1)
        XCTAssertEqual(controller.draggingTrayIndex, 1)
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)

        controller.updateDrag(
            offset: CGSize(width: 40, height: -80),
            dropPoint: CGPoint(x: 352, y: 232),
            activeSlotFrame: activeSlotFrame
        )
        XCTAssertTrue(controller.isHoveringActiveSlot)

        let matchedFirst = controller.endDrag(
            trayIndex: 1,
            dropPoint: CGPoint(x: 352, y: 232),
            activeSlotFrame: activeSlotFrame
        )
        XCTAssertTrue(matchedFirst)
        XCTAssertNil(controller.draggingTrayIndex)
        XCTAssertFalse(controller.isHoveringActiveSlot)
        XCTAssertEqual(controller.filledTailBeads, [.dustySkyDiamond])
        XCTAssertEqual(controller.activeSlotIndex, 1)
        XCTAssertEqual(controller.expectedNextBeadKind, .terracottaRing)
        XCTAssertFalse(controller.isRoundComplete)
        XCTAssertTrue(audio.playedCues.contains(.matchSnap))
        XCTAssertTrue(audio.playedCues.contains(.marimbaE4))
        XCTAssertTrue(controller.isHeadNodding)

        // Drop far outside slot -> neutral glide back with zero fail state and zero sound penalty
        let cueCountBeforeOutsideDrop = audio.playedCues.count
        controller.beginDrag(trayIndex: 0)
        let outsideResult = controller.endDrag(
            trayIndex: 0,
            dropPoint: CGPoint(x: 10, y: 10),
            activeSlotFrame: activeSlotFrame
        )
        XCTAssertFalse(outsideResult)
        XCTAssertEqual(controller.filledTailBeads.count, 1)
        // Only the pickup woodblockTap should have fired, no gentleGlideBack or Pattern Echo
        XCTAssertEqual(audio.playedCues.count, cueCountBeforeOutsideDrop + 1)

        // Place second matching bead (Terracotta) -> completes Round 1 with Garden Train Chug
        controller.beginDrag(trayIndex: 0)
        let matchedSecond = controller.endDrag(
            trayIndex: 0,
            dropPoint: CGPoint(x: activeSlotFrame.midX, y: activeSlotFrame.midY),
            activeSlotFrame: activeSlotFrame
        )
        XCTAssertTrue(matchedSecond)
        XCTAssertTrue(controller.isRoundComplete)
        XCTAssertNil(controller.activeSlotIndex)
        XCTAssertEqual(controller.completionPhase, .chugMoving)
        XCTAssertTrue(controller.showCloudPuffs)
        XCTAssertTrue(audio.playedCues.contains(.boardCompleteChime))
        XCTAssertTrue(audio.playedCues.contains(.tractorRoll))

        try await Task.sleep(nanoseconds: 50_000_000)
        XCTAssertEqual(controller.completionPhase, .chugDocked)
        XCTAssertFalse(controller.showCloudPuffs)
    }

    func testMismatchGentleReturnAndMusicalPatternEchoSequence() async throws {
        // Round 1 expects DustySky (index 1); tapping Terracotta (index 0) mismatches
        controller.tapTrayBead(at: 0)

        XCTAssertTrue(controller.filledTailBeads.isEmpty)
        XCTAssertFalse(controller.isRoundComplete)
        XCTAssertTrue(audio.playedCues.contains(.gentleGlideBack))
        XCTAssertTrue(controller.isPatternEchoRunning)

        // Let the 3-segment Pattern Echo finish (Terracotta C4 -> DustySky E4 -> Terracotta C4)
        try await Task.sleep(nanoseconds: 120_000_000)

        XCTAssertFalse(controller.isPatternEchoRunning)
        XCTAssertNil(controller.echoHighlightedSegmentIndex)
        XCTAssertFalse(controller.echoHighlightActiveSlot)

        // Verify the exact marimba echo melody played after gentleGlideBack
        let glideIdx = try XCTUnwrap(audio.playedCues.firstIndex(of: .gentleGlideBack))
        let echoNotes = Array(audio.playedCues[(glideIdx + 1)...])
        XCTAssertEqual(echoNotes, [.marimbaC4, .marimbaE4, .marimbaC4])
    }

    func testPatternEchoTimingTightensForFiveToSixBeadsWithin1200msCeiling() {
        let step3 = CaterpillarPatternTrainController.echoStepNanoseconds(forFilledCount: 3)
        let step4 = CaterpillarPatternTrainController.echoStepNanoseconds(forFilledCount: 4)
        let step5 = CaterpillarPatternTrainController.echoStepNanoseconds(forFilledCount: 5)
        let step6 = CaterpillarPatternTrainController.echoStepNanoseconds(forFilledCount: 6)

        XCTAssertEqual(step3, 200_000_000)
        XCTAssertEqual(step4, 200_000_000)
        XCTAssertEqual(step5, 155_000_000)
        XCTAssertEqual(step6, 155_000_000)

        // Hard ceiling check: total echo + slot beat <= 1.2s for 3, 4, 5, and 6 filled beads
        let slotBeat = PatternTrainTimingConfig.production.echoSlotBeatNanoseconds
        for count in 3...6 {
            let step = CaterpillarPatternTrainController.echoStepNanoseconds(forFilledCount: count)
            let total = UInt64(count) * step + min(step, slotBeat)
            XCTAssertLessThanOrEqual(total, 1_200_000_000, "Echo total for \(count) beads must stay <= 1.2s")
        }
    }

    func testPatternEchoCancelsImmediatelyOnNextTouch() async throws {
        // Use slower echo timing so echo is guaranteed in-flight when next touch arrives
        let slowEchoTiming = PatternTrainTimingConfig(
            echoStepStandardNanoseconds: 300_000_000,
            echoStepTightNanoseconds: 250_000_000,
            echoSlotBeatNanoseconds: 200_000_000,
            waveRippleStepNanoseconds: 90_000_000,
            xylophoneHopNanoseconds: 100_000_000,
            tapToTryGlideNanoseconds: 0,
            chugTravelNanoseconds: 50_000_000,
            butterflyWheelTuckNanoseconds: 50_000_000,
            postCompletionGreetingNanoseconds: 50_000_000
        )
        let context = MiniGameContext(audio: audio, haptics: haptics, storage: storage, requestExit: {})
        let slowController = CaterpillarPatternTrainController(context: context, timing: slowEchoTiming)
        defer { slowController.onExit() }

        // Trigger Pattern Echo via mismatch
        slowController.tapTrayBead(at: 0)
        XCTAssertTrue(slowController.isPatternEchoRunning)

        // Immediately start a drag on the matching bead -> must cancel Pattern Echo immediately!
        slowController.beginDrag(trayIndex: 1)
        XCTAssertFalse(slowController.isPatternEchoRunning)
        XCTAssertNil(slowController.echoHighlightedSegmentIndex)
        XCTAssertFalse(slowController.echoHighlightActiveSlot)
        XCTAssertEqual(slowController.draggingTrayIndex, 1)
    }

    func testAllFiveCuratedRoundsPayoffsAndWrapAround5To1() async throws {
        let expectedSlotCounts = [2, 2, 3, 2, 3]
        let expectedTrayCounts = [2, 3, 3, 3, 3]
        let expectedPayoffs: [PatternCompletionPayoff] = [
            .gardenTrainChug(.berryStation),
            .butterflyUnfold,
            .gardenTrainChug(.acornStation),
            .butterflyUnfold,
            .gardenTrainChug(.lavenderStation)
        ]

        for roundIndex in 0..<5 {
            XCTAssertEqual(controller.currentRound.rawValue, roundIndex)
            XCTAssertEqual(controller.currentRound.expectedTailSlots.count, expectedSlotCounts[roundIndex])
            XCTAssertEqual(controller.currentRound.trayChoices.count, expectedTrayCounts[roundIndex])
            XCTAssertEqual(controller.currentRound.payoff, expectedPayoffs[roundIndex])
            XCTAssertFalse(controller.isRoundComplete)

            // Complete every missing slot in the round using tap-to-try
            for expectedKind in controller.currentRound.expectedTailSlots {
                let trayIdx = try XCTUnwrap(controller.currentRound.trayChoices.firstIndex(of: expectedKind))
                controller.tapTrayBead(at: trayIdx)
            }

            XCTAssertTrue(controller.isRoundComplete, "Round \(roundIndex + 1) should be complete")
            try await Task.sleep(nanoseconds: 50_000_000)

            switch expectedPayoffs[roundIndex] {
            case .gardenTrainChug:
                XCTAssertEqual(controller.completionPhase, .chugDocked)
                XCTAssertFalse(controller.areWheelsHidden)
                XCTAssertTrue(controller.isTrainChugged)
            case .butterflyUnfold:
                XCTAssertEqual(controller.completionPhase, .butterflyUnfolded)
                XCTAssertTrue(controller.areWheelsHidden)
                XCTAssertTrue(controller.isButterflyUnfolded)
                XCTAssertTrue(audio.playedCues.contains(.leafRustle))
            }

            controller.tapNextTrain()
        }

        // Verify wrap-around from Round 5 -> Round 1
        XCTAssertEqual(controller.currentRound, .round1)
        XCTAssertFalse(controller.isRoundComplete)
        XCTAssertTrue(controller.filledTailBeads.isEmpty)
        XCTAssertEqual(controller.completionPhase, .idle)
        XCTAssertEqual(controller.completedRoundsCount, 5)
    }

    func testXylophoneDiscoveryAndPostCompletionGreeting() async throws {
        // Tap filled segment 1 (DustySky -> marimbaE4)
        controller.tapFilledSegment(at: 1)
        XCTAssertEqual(controller.xylophoneHopSegmentIndex, 1)
        XCTAssertEqual(audio.playedCues.last, .marimbaE4)

        try await Task.sleep(nanoseconds: 30_000_000)
        XCTAssertNil(controller.xylophoneHopSegmentIndex)

        // Tap caterpillar head mid-round -> plays Pattern Echo
        audio.playedCues.removeAll()
        controller.tapCaterpillarHead()
        XCTAssertTrue(controller.isPatternEchoRunning)
        try await Task.sleep(nanoseconds: 120_000_000)
        XCTAssertEqual(audio.playedCues, [.marimbaC4, .marimbaE4, .marimbaC4])

        // Complete Round 1 (Train Chug) -> tap completed toy plays woodblockTap greeting
        controller.tapTrayBead(at: 1)
        controller.tapTrayBead(at: 0)
        try await Task.sleep(nanoseconds: 50_000_000)
        audio.playedCues.removeAll()
        controller.tapCompletedToy()
        XCTAssertTrue(controller.isPostCompletionGreeting)
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)

        // Advance to Round 2 (Butterfly Unfold) -> complete and tap completed butterfly plays leafRustle
        controller.tapNextTrain()
        for expectedKind in controller.currentRound.expectedTailSlots {
            let trayIdx = try XCTUnwrap(controller.currentRound.trayChoices.firstIndex(of: expectedKind))
            controller.tapTrayBead(at: trayIdx)
        }
        try await Task.sleep(nanoseconds: 50_000_000)
        audio.playedCues.removeAll()
        controller.tapCompletedToy()
        XCTAssertTrue(controller.isPostCompletionGreeting)
        XCTAssertEqual(audio.playedCues.last, .leafRustle)
    }

    func testOnPauseMidDragResetAndOnExitAudioAndTaskCleanup() {
        controller.beginDrag(trayIndex: 0)
        controller.updateDrag(
            offset: CGSize(width: 24, height: -90),
            dropPoint: CGPoint(x: activeSlotFrame.midX, y: activeSlotFrame.midY),
            activeSlotFrame: activeSlotFrame
        )
        XCTAssertEqual(controller.draggingTrayIndex, 0)
        XCTAssertTrue(controller.isHoveringActiveSlot)

        controller.onPause()
        XCTAssertTrue(controller.isPaused)
        XCTAssertNil(controller.draggingTrayIndex)
        XCTAssertEqual(controller.dragOffset, .zero)
        XCTAssertFalse(controller.isHoveringActiveSlot)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 1)

        // Resume, start a Pattern Echo, then exit -> must cancel tasks and stop audio
        controller.onResume()
        XCTAssertFalse(controller.isPaused)
        controller.tapCaterpillarHead()
        XCTAssertTrue(controller.hasPendingTasks)

        controller.onExit()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertFalse(controller.isPatternEchoRunning)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 2)
    }

    func testOnPauseDuringMidPayoffSettlesCleanlyToStaticRest() {
        // Complete Round 1 -> enters .chugMoving with showCloudPuffs = true
        controller.tapTrayBead(at: 1)
        controller.tapTrayBead(at: 0)
        XCTAssertEqual(controller.completionPhase, .chugMoving)
        XCTAssertTrue(controller.showCloudPuffs)

        // Interrupting mid-chug must settle cleanly to .chugDocked with zero puffs and zero pending tasks
        controller.onPause()
        XCTAssertEqual(controller.completionPhase, .chugDocked)
        XCTAssertFalse(controller.showCloudPuffs)
        XCTAssertFalse(controller.hasPendingTasks)
    }

    func testMutedAudioParityAndStorageIsolation() async throws {
        audio.masterMode = .muted
        let siblingStorage = MiniGameStorage(gameID: "balance-scale-bridge", userDefaults: defaults)
        siblingStorage.set("untouched", forKey: "sentinel")

        controller.tapTrayBead(at: 1)
        controller.tapTrayBead(at: 0)
        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertTrue(controller.isRoundComplete)
        XCTAssertEqual(controller.completionPhase, .chugDocked)
        XCTAssertTrue(audio.playedCues.isEmpty, "Muted mode must suppress all audio playback")
        XCTAssertEqual(siblingStorage.value(String.self, forKey: "sentinel"), "untouched")
        XCTAssertNotNil(defaults.data(forKey: "game.caterpillar-pattern-train.completedRoundsCount"))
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
