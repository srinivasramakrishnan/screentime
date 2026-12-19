import CoreGraphics
import Foundation
import MiniGameKit
import XCTest
@testable import SizeLineup

@MainActor
final class SizeLineupTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: SizeLineupController!

    private let fastTiming = SizeLineupTimingConfig(
        scaleStepStandardNanoseconds: 12_000_000,
        scaleStepFiveItemsNanoseconds: 10_000_000,
        singleHopNanoseconds: 15_000_000,
        wobbleDurationNanoseconds: 15_000_000,
        rimHighlightDurationNanoseconds: 15_000_000,
        tapToTryGlideNanoseconds: 0
    )

    private func makePedestalFrames(count: Int) -> [Int: CGRect] {
        var frames: [Int: CGRect] = [:]
        for index in 0..<count {
            frames[index] = CGRect(x: CGFloat(index) * 100 + 20, y: 200, width: 64, height: 64)
        }
        return frames
    }

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.sizelineup.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "size-lineup", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        controller = SizeLineupController(context: context, timing: fastTiming)
    }

    override func tearDown() {
        controller.onExit()
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testModuleDescriptorMetadata() {
        let module = SizeLineupModule()
        XCTAssertEqual(module.descriptor.id, "size-lineup")
        XCTAssertEqual(module.descriptor.title, "Size Lineup")
        XCTAssertEqual(module.descriptor.accessibilityLabel, "Size Lineup")
        XCTAssertEqual(module.descriptor.tileTint, .ochre)
        XCTAssertEqual(
            module.descriptor.developmentalDomains,
            [.matchingAndSorting, .spatialAndFineMotor, .causeAndEffect, .earlyCounting]
        )
        XCTAssertTrue(module.descriptor.isEnabled)
    }

    func testFiveCuratedRoundsAndDeterministicScrambledTrays() {
        let rounds = SizeLineupRound.allCases
        XCTAssertEqual(rounds.count, 5)

        XCTAssertEqual(rounds[0].itemCount, 3)
        XCTAssertEqual(rounds[0].toySet, .nestingDolls)
        XCTAssertTrue(rounds[0].showsSilhouettes)
        XCTAssertEqual(rounds[0].scaleCues, [.marimbaC4, .marimbaD4, .marimbaE4])

        XCTAssertEqual(rounds[1].itemCount, 3)
        XCTAssertEqual(rounds[1].toySet, .pineTrees)
        XCTAssertTrue(rounds[1].showsSilhouettes)

        XCTAssertEqual(rounds[2].itemCount, 4)
        XCTAssertEqual(rounds[2].toySet, .woodenBowls)
        XCTAssertTrue(rounds[2].showsSilhouettes)
        XCTAssertEqual(rounds[2].scaleCues, [.marimbaC4, .marimbaD4, .marimbaE4, .marimbaG4])

        XCTAssertEqual(rounds[3].itemCount, 4)
        XCTAssertEqual(rounds[3].toySet, .nestingDolls)
        XCTAssertFalse(rounds[3].showsSilhouettes)

        XCTAssertEqual(rounds[4].itemCount, 5)
        XCTAssertEqual(rounds[4].toySet, .pineTrees)
        XCTAssertFalse(rounds[4].showsSilhouettes)
        XCTAssertEqual(rounds[4].scaleCues, [.marimbaC4, .marimbaD4, .marimbaE4, .marimbaG4, .marimbaA4])

        for round in rounds {
            let sorted = Array(0..<round.itemCount)
            XCTAssertEqual(round.scrambledTrayOrder.sorted(), sorted)
            XCTAssertNotEqual(round.scrambledTrayOrder, sorted, "Tray must not start already sorted")
        }

        XCTAssertEqual(SizeLineupRound.round5.next, .round1)
    }

    func testRightSizedSnapWithForgiving44ptMagneticRadius() {
        // Round 1 scrambledTrayOrder: [1, 2, 0]
        let frames = makePedestalFrames(count: 3)
        let pedestal0Frame = frames[0]!

        // Slot 2 holds rank 0 (matches pedestal 0). Drop 38pt outside left edge -> within 44pt snap!
        controller.beginDrag(from: .tray(slotIndex: 2))
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)

        let dropPoint = CGPoint(x: pedestal0Frame.minX - 38, y: pedestal0Frame.midY)
        controller.updateDrag(offset: CGSize(width: -40, height: -90), dropPoint: dropPoint, pedestalFrames: frames)
        XCTAssertEqual(controller.hoveredPedestalIndex, 0)

        let matched = controller.endDrag(dropPoint: dropPoint, pedestalFrames: frames)
        XCTAssertTrue(matched)
        XCTAssertNil(controller.activeDrag)
        XCTAssertNil(controller.hoveredPedestalIndex)
        XCTAssertEqual(controller.pedestalOccupants[0], 0)
        XCTAssertNil(controller.traySlots[2])
        XCTAssertTrue(controller.isPedestalLocked(0))
        XCTAssertEqual(controller.highlightedPedestalIndex, 0)
        XCTAssertTrue(audio.playedCues.contains(.matchSnap))
        XCTAssertTrue(audio.playedCues.contains(.marimbaC4))
        XCTAssertEqual(haptics.recordedIntensities.last, 0.60)
    }

    func testWrongSizedWobbleAndDirectSwapAndLockedProtection() {
        // Round 1 scrambledTrayOrder: [1, 2, 0]
        let frames = makePedestalFrames(count: 3)

        // 1. Drop rank 1 (slot 0) onto pedestal 0 (expects rank 0) -> soft wobble, zero fail state
        controller.beginDrag(from: .tray(slotIndex: 0))
        let wrongResult = controller.endDrag(
            dropPoint: CGPoint(x: frames[0]!.midX, y: frames[0]!.midY),
            pedestalFrames: frames
        )
        XCTAssertFalse(wrongResult)
        XCTAssertEqual(controller.pedestalOccupants[0], 1)
        XCTAssertNil(controller.traySlots[0])
        XCTAssertTrue(controller.isPedestalWronglyOccupied(0))
        XCTAssertEqual(controller.wobblingPedestalIndex, 0)
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)
        XCTAssertEqual(haptics.recordedIntensities.last, 0.50)

        // 2. Drag rank 0 (slot 2) onto occupied wrong pedestal 0 -> direct swap!
        controller.beginDrag(from: .tray(slotIndex: 2))
        let swapMatch = controller.endDrag(
            dropPoint: CGPoint(x: frames[0]!.midX, y: frames[0]!.midY),
            pedestalFrames: frames
        )
        XCTAssertTrue(swapMatch)
        XCTAssertEqual(controller.pedestalOccupants[0], 0)
        XCTAssertTrue(controller.isPedestalLocked(0))
        XCTAssertEqual(controller.traySlots[2], 1, "Displaced rank 1 moved cleanly to incoming tray slot 2")

        // 3. Attempt to drag rank 2 (slot 1) onto locked pedestal 0 -> gently glides back, locked intact
        let cuesBeforeLockedAttempt = audio.playedCues.count
        controller.beginDrag(from: .tray(slotIndex: 1))
        let lockedDropResult = controller.endDrag(
            dropPoint: CGPoint(x: frames[0]!.midX, y: frames[0]!.midY),
            pedestalFrames: frames
        )
        XCTAssertFalse(lockedDropResult)
        XCTAssertEqual(controller.pedestalOccupants[0], 0)
        XCTAssertEqual(controller.traySlots[1], 2)
        // Only woodblockTap from beginDrag; no error sound
        XCTAssertEqual(audio.playedCues.count, cuesBeforeLockedAttempt + 1)

        // 4. Release outside all pedestals -> neutral glide back, zero sound penalty
        let cuesBeforeOutside = audio.playedCues.count
        controller.beginDrag(from: .tray(slotIndex: 1))
        let outsideResult = controller.endDrag(dropPoint: CGPoint(x: 5, y: 5), pedestalFrames: frames)
        XCTAssertFalse(outsideResult)
        XCTAssertEqual(controller.traySlots[1], 2)
        XCTAssertEqual(audio.playedCues.count, cuesBeforeOutside + 1)
    }

    func testPedestalToPedestalSwapAndTapFallbacks() {
        let frames = makePedestalFrames(count: 3)
        // Round 1 tray: [1, 2, 0]
        // Place rank 1 on pedestal 2, rank 2 on pedestal 1 (both wrong)
        controller.beginDrag(from: .tray(slotIndex: 0))
        _ = controller.endDrag(dropPoint: CGPoint(x: frames[2]!.midX, y: frames[2]!.midY), pedestalFrames: frames)
        controller.beginDrag(from: .tray(slotIndex: 1))
        _ = controller.endDrag(dropPoint: CGPoint(x: frames[1]!.midX, y: frames[1]!.midY), pedestalFrames: frames)

        XCTAssertEqual(controller.pedestalOccupants, [nil, 2, 1])

        // Swap pedestal 1 -> pedestal 2: both land on their matching pedestals!
        controller.beginDrag(from: .pedestal(pedestalIndex: 1))
        let swapped = controller.endDrag(dropPoint: CGPoint(x: frames[2]!.midX, y: frames[2]!.midY), pedestalFrames: frames)
        XCTAssertTrue(swapped)
        XCTAssertEqual(controller.pedestalOccupants, [nil, 1, 2])
        XCTAssertTrue(controller.isPedestalLocked(1))
        XCTAssertTrue(controller.isPedestalLocked(2))

        // Tap remaining tray item (slot 2 = rank 0) -> lands on leftmost empty pedestal 0 and completes round!
        controller.tapTrayItem(at: 2)
        XCTAssertTrue(controller.isRoundComplete)
    }

    func testCompletionPayoffAscendingScaleWithin1200msAndReplay() async throws {
        // Verify hard 1.2s ceiling in production timing for 3, 4, and 5 items
        for count in 3...5 {
            let step = SizeLineupController.scaleStepNanoseconds(forItemCount: count)
            let total = UInt64(count) * step
            XCTAssertLessThanOrEqual(total, 1_200_000_000, "Scale payoff for \(count) items must settle <= 1.2s")
        }

        let frames = makePedestalFrames(count: 3)
        // Round 1 tray: [1, 2, 0] -> place 0->0, 1->1, 2->2
        controller.beginDrag(from: .tray(slotIndex: 2))
        _ = controller.endDrag(dropPoint: CGPoint(x: frames[0]!.midX, y: frames[0]!.midY), pedestalFrames: frames)
        controller.beginDrag(from: .tray(slotIndex: 0))
        _ = controller.endDrag(dropPoint: CGPoint(x: frames[1]!.midX, y: frames[1]!.midY), pedestalFrames: frames)
        controller.beginDrag(from: .tray(slotIndex: 1))
        _ = controller.endDrag(dropPoint: CGPoint(x: frames[2]!.midX, y: frames[2]!.midY), pedestalFrames: frames)

        XCTAssertTrue(controller.isRoundComplete)
        XCTAssertEqual(controller.completedRoundsCount, 1)
        XCTAssertEqual(storage.value(Int.self, forKey: "completedRoundsCount", default: 0), 1)
        XCTAssertTrue(controller.showSunbeamArch)
        XCTAssertTrue(controller.showBlossomMotes)
        XCTAssertEqual(haptics.recordedIntensities.last, 0.70)

        try await Task.sleep(nanoseconds: 80_000_000)

        let chimeIdx = try XCTUnwrap(audio.playedCues.firstIndex(of: .boardCompleteChime))
        let scaleNotes = Array(audio.playedCues[(chimeIdx + 1)...])
        XCTAssertEqual(scaleNotes, [.marimbaC4, .marimbaD4, .marimbaE4])
        XCTAssertNil(controller.hoppingPedestalIndex)

        // Tap Replay Scale
        let countBeforeReplay = audio.playedCues.count
        controller.tapReplayScale()
        try await Task.sleep(nanoseconds: 80_000_000)
        let replayNotes = Array(audio.playedCues[countBeforeReplay...])
        XCTAssertEqual(replayNotes, [.marimbaC4, .marimbaD4, .marimbaE4])

        // Advance to Round 2
        controller.tapNextLineup()
        XCTAssertEqual(controller.currentRound, .round2)
        XCTAssertFalse(controller.isRoundComplete)
        XCTAssertFalse(controller.showSunbeamArch)
    }

    func testLifecyclePauseResetAndExit() {
        let frames = makePedestalFrames(count: 3)
        controller.beginDrag(from: .tray(slotIndex: 0))
        XCTAssertNotNil(controller.activeDrag)

        controller.onPause()
        XCTAssertTrue(controller.isPaused)
        XCTAssertNil(controller.activeDrag)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertTrue(audio.didStopAll)

        controller.onResume()
        XCTAssertFalse(controller.isPaused)

        // Place item then reset
        controller.beginDrag(from: .tray(slotIndex: 2))
        _ = controller.endDrag(dropPoint: CGPoint(x: frames[0]!.midX, y: frames[0]!.midY), pedestalFrames: frames)
        XCTAssertEqual(controller.pedestalOccupants[0], 0)

        controller.onReset()
        XCTAssertEqual(controller.currentRound, .round1)
        XCTAssertEqual(controller.pedestalOccupants, [nil, nil, nil])

        controller.onExit()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.hasPendingTasks)
    }
}

@MainActor
private final class MockCalmAudioService: CalmAudioService {
    var masterMode: MasterAudioMode = .normalSoft
    var playedCues: [CalmAcousticCue] = []
    var stopAllCallCount = 0

    var didStopAll: Bool { stopAllCallCount > 0 }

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
    var recordedIntensities: [CGFloat] = []

    func playSoftImpact(intensity: CGFloat) {
        recordedIntensities.append(intensity)
    }
}
