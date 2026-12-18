import CoreGraphics
import Foundation
import MiniGameKit
import XCTest
@testable import BalanceScaleBridge

@MainActor
final class BalanceScaleBridgeTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: BalanceScaleBridgeController!

    private let rightBowlFrame = CGRect(x: 240, y: 220, width: 100, height: 80)

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.balancebridge.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "balance-scale-bridge", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        // Use a short 20ms settle window in tests so both synchronous over-tip and async level-lock are fast and deterministic.
        controller = BalanceScaleBridgeController(
            context: context,
            levelLockDelayNanoseconds: 20_000_000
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
        let module = BalanceScaleBridgeModule()
        XCTAssertEqual(module.descriptor.id, "balance-scale-bridge")
        XCTAssertEqual(module.descriptor.title, "Balance Bridge")
        XCTAssertEqual(module.descriptor.accessibilityLabel, "Balance Scale Bridge")
        XCTAssertEqual(module.descriptor.tileTint, .dustySky)
        XCTAssertEqual(
            module.descriptor.developmentalDomains,
            [.earlyCounting, .causeAndEffect, .spatialAndFineMotor, .calmImagination]
        )
        XCTAssertTrue(module.descriptor.isEnabled)
        XCTAssertFalse(module.descriptor.parentDescription.isEmpty)
    }

    func testBeamTiltAngleAndClampBoundsAcrossZeroToSixBlocks() {
        for target in 1...5 {
            var previousAngle = -Double.infinity
            for right in 0...6 {
                let angle = BalanceScaleBridgeController.beamAngleDegrees(
                    rightCount: right,
                    targetCount: target
                )
                XCTAssertGreaterThanOrEqual(
                    angle,
                    BalanceScaleBridgeController.minBeamAngleDegrees,
                    "Angle must never drop below -16° (target=\(target), right=\(right))"
                )
                XCTAssertLessThanOrEqual(
                    angle,
                    BalanceScaleBridgeController.maxBeamAngleDegrees,
                    "Angle must never exceed +14° (target=\(target), right=\(right))"
                )
                if right < target {
                    XCTAssertLessThan(angle, 0.0)
                } else if right == target {
                    XCTAssertEqual(angle, 0.0, accuracy: 0.0001)
                } else {
                    XCTAssertGreaterThanOrEqual(angle, 8.0)
                    XCTAssertLessThanOrEqual(angle, 14.0)
                }
                XCTAssertGreaterThanOrEqual(
                    angle,
                    previousAngle,
                    "Beam angle should increase monotonically as blocks are added"
                )
                previousAngle = angle
            }
        }
    }

    func testForgivingDragDropWithin56ptMarginAndNeutralGlideBack() {
        // Right bowl is x: 240...340, y: 220...300. Drop 48pt outside right edge (x: 388, y: 260) -> MUST snap!
        controller.beginDrag(blockID: 0)
        XCTAssertEqual(controller.draggingBlockID, 0)
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)

        let snapped = controller.endDrag(
            blockID: 0,
            dropPoint: CGPoint(x: 388, y: 260),
            rightBowlFrame: rightBowlFrame,
            snapMargin: 56
        )
        XCTAssertTrue(snapped)
        XCTAssertEqual(controller.rightCount, 1)
        XCTAssertEqual(controller.filledSubitizingDotCount, 1)
        XCTAssertNil(controller.draggingBlockID)
        XCTAssertEqual(audio.playedCues.last, .marimbaC4)

        // Drop far outside (x: 20, y: 20) -> neutral glide back, zero fail state
        controller.beginDrag(blockID: 1)
        let missed = controller.endDrag(
            blockID: 1,
            dropPoint: CGPoint(x: 20, y: 20),
            rightBowlFrame: rightBowlFrame,
            snapMargin: 56
        )
        XCTAssertFalse(missed)
        XCTAssertEqual(controller.rightCount, 1)
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)
    }

    func testOverTipDiscoveryAndBlockRemovalBackToLevel() async throws {
        // Round 1 target is 2, supply is 4. Drop 3 blocks synchronously to over-tip!
        controller.tapSupplyBlock(blockID: 0)
        controller.tapSupplyBlock(blockID: 1)
        controller.tapSupplyBlock(blockID: 2)

        XCTAssertEqual(controller.rightCount, 3)
        XCTAssertTrue(controller.isOverTipped)
        XCTAssertFalse(controller.isRoundComplete)
        XCTAssertEqual(controller.topmostExcessBlockID, 2)
        XCTAssertEqual(controller.beamAngleDegrees, 8.0, accuracy: 0.001)
        XCTAssertEqual(audio.playedCues, [.marimbaC4, .marimbaD4, .acornDrop])

        // Remove excess block via unified right-bowl drag-off -> returns to level (2 == 2)
        controller.beginBowlDrag()
        controller.updateBowlDrag(offset: CGSize(width: 30, height: 35))
        let removed = controller.endBowlDrag(translation: CGSize(width: 30, height: 35))
        XCTAssertTrue(removed)
        XCTAssertEqual(controller.rightCount, 2)
        XCTAssertFalse(controller.isOverTipped)
        XCTAssertNil(controller.topmostExcessBlockID)
        XCTAssertEqual(controller.beamAngleDegrees, 0.0, accuracy: 0.001)

        // Wait for 20ms level-lock settle -> commits level lock & crossing
        try await Task.sleep(nanoseconds: 60_000_000)
        XCTAssertTrue(controller.isRoundComplete)
        XCTAssertEqual(controller.friendPhase, .crossingBridge)
        XCTAssertTrue(audio.playedCues.contains(.boardCompleteChime))

        // Scale is locked after completion: cannot remove blocks and strand the crossing friend
        XCTAssertFalse(controller.removeTopBlock())
        XCTAssertEqual(controller.rightCount, 2)
    }

    func testFiveRoundDeterministicCyclingSequence231452() async throws {
        let expectedTargets = [2, 3, 1, 4, 5, 2]
        let expectedSupplies = [4, 5, 4, 6, 6, 4]
        let expectedFriends: [BridgeWoodlandFriend] = [.rabbit, .duckling, .foxCub, .squirrel, .lamb, .rabbit]
        let expectedProps: [BridgeDestinationProp] = [.carrotPatch, .lilyPadNook, .mossyLog, .oakStump, .cloverMeadow, .carrotPatch]

        for index in 0..<expectedTargets.count {
            XCTAssertEqual(controller.targetCount, expectedTargets[index])
            XCTAssertEqual(controller.currentRound.supplyCount, expectedSupplies[index])
            XCTAssertEqual(controller.currentRound.friend, expectedFriends[index])
            XCTAssertEqual(controller.currentRound.destinationProp, expectedProps[index])
            XCTAssertEqual(controller.rightCount, 0)
            XCTAssertFalse(controller.isRoundComplete)

            if index < expectedTargets.count - 1 {
                for blockID in 0..<expectedTargets[index] {
                    controller.tapSupplyBlock(blockID: blockID)
                }
                try await Task.sleep(nanoseconds: 60_000_000)
                XCTAssertTrue(controller.isRoundComplete, "Round \(index + 1) should lock level")
                controller.tapNextBridge()
            }
        }

        XCTAssertEqual(controller.completedRoundsCount, 5)
    }

    func testAscendingPentatonicMarimbaCuesForRoundFive() {
        // Verify pure mapping for 1...5 and over-tip 6
        XCTAssertEqual(BalanceScaleBridgeController.acousticCueForBlockCount(1, targetCount: 5), .marimbaC4)
        XCTAssertEqual(BalanceScaleBridgeController.acousticCueForBlockCount(2, targetCount: 5), .marimbaD4)
        XCTAssertEqual(BalanceScaleBridgeController.acousticCueForBlockCount(3, targetCount: 5), .marimbaE4)
        XCTAssertEqual(BalanceScaleBridgeController.acousticCueForBlockCount(4, targetCount: 5), .marimbaG4)
        XCTAssertEqual(BalanceScaleBridgeController.acousticCueForBlockCount(5, targetCount: 5), .marimbaA4)
        XCTAssertEqual(BalanceScaleBridgeController.acousticCueForBlockCount(6, targetCount: 5), .acornDrop)
    }

    func testLayeredDiscoveriesDotHintAndFriendGreeting() {
        // Tap waiting rabbit friend -> calm nod + rabbitHop cue
        controller.tapWoodlandFriend()
        XCTAssertTrue(controller.isFriendNodding)
        XCTAssertEqual(audio.playedCues.last, .rabbitHop)
        XCTAssertTrue(controller.hasPendingTasks)

        // Tap left target weight block -> woodblockTap + pending cumulative dot-hint task
        controller.tapTargetWeightBlock()
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)
        XCTAssertTrue(controller.hasPendingTasks)
    }

    func testMidDragOnPauseAndOnExitResetAndTaskCancellation() {
        controller.beginDrag(blockID: 0)
        controller.updateDrag(offset: CGSize(width: 44, height: -80))
        controller.tapTargetWeightBlock()
        XCTAssertEqual(controller.draggingBlockID, 0)
        XCTAssertEqual(controller.dragOffset, CGSize(width: 44, height: -80))
        XCTAssertTrue(controller.hasPendingTasks)

        controller.onPause()
        XCTAssertTrue(controller.isPaused)
        XCTAssertNil(controller.draggingBlockID)
        XCTAssertEqual(controller.dragOffset, .zero)
        XCTAssertFalse(controller.isDraggingFromBowl)
        XCTAssertEqual(controller.bowlDragOffset, .zero)
        XCTAssertNil(controller.dotHintCount)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 1)

        controller.onResume()
        XCTAssertFalse(controller.isPaused)
        controller.tapSupplyBlock(blockID: 0)
        controller.beginBowlDrag()
        controller.updateBowlDrag(offset: CGSize(width: -18, height: 22))
        controller.onExit()

        XCTAssertFalse(controller.isDraggingFromBowl)
        XCTAssertEqual(controller.bowlDragOffset, .zero)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 2)
    }

    func testMasterAudioMutedParityAndStorageIsolation() async throws {
        audio.masterMode = .muted
        let siblingStorage = MiniGameStorage(gameID: "meadow-animal-sorter", userDefaults: defaults)
        siblingStorage.set("intact", forKey: "sentinel")

        controller.tapSupplyBlock(blockID: 0)
        controller.tapSupplyBlock(blockID: 1)
        try await Task.sleep(nanoseconds: 60_000_000)

        XCTAssertTrue(controller.isRoundComplete)
        XCTAssertEqual(controller.beamAngleDegrees, 0.0, accuracy: 0.001)
        XCTAssertEqual(controller.filledSubitizingDotCount, 2)
        XCTAssertTrue(audio.playedCues.isEmpty, "Muted mode must suppress all audio playback")
        XCTAssertEqual(siblingStorage.value(String.self, forKey: "sentinel"), "intact")
        XCTAssertNotNil(defaults.data(forKey: "game.balance-scale-bridge.completedRoundsCount"))
    }

    func testShortBowlDragFollowedByRemoveTopBlockClearsDragState() {
        controller.tapSupplyBlock(blockID: 0)
        controller.beginBowlDrag()
        controller.updateBowlDrag(offset: CGSize(width: 8, height: 9)) // ~12pt short drag
        XCTAssertTrue(controller.isDraggingFromBowl)
        XCTAssertEqual(controller.bowlDragOffset, CGSize(width: 8, height: 9))

        let removed = controller.removeTopBlock()
        XCTAssertTrue(removed)
        XCTAssertEqual(controller.rightCount, 0)
        XCTAssertFalse(controller.isDraggingFromBowl)
        XCTAssertEqual(controller.bowlDragOffset, .zero)
    }

    func testPauseDuringLevelLockSettleWindowRecoversOnResume() async throws {
        // Place 2 blocks (matches Round 1 target == 2), entering the pending levelLockTask window
        controller.tapSupplyBlock(blockID: 0)
        controller.tapSupplyBlock(blockID: 1)
        XCTAssertEqual(controller.rightCount, 2)
        XCTAssertFalse(controller.isRoundComplete)
        XCTAssertTrue(controller.hasPendingTasks)

        // Pause interrupts levelLockTask before it fires
        controller.onPause()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.isRoundComplete)
        XCTAssertFalse(controller.hasPendingTasks)

        // Resuming must re-schedule and complete level lock + bridge crossing cleanly
        controller.onResume()
        try await Task.sleep(nanoseconds: 60_000_000)
        XCTAssertTrue(controller.isRoundComplete)
        XCTAssertEqual(controller.friendPhase, .crossingBridge)
        XCTAssertTrue(audio.playedCues.contains(.boardCompleteChime))
    }

    func testPauseDuringBridgeCrossingSettlesFriendCleanlyOnRightBank() async throws {
        controller.tapSupplyBlock(blockID: 0)
        controller.tapSupplyBlock(blockID: 1)
        try await Task.sleep(nanoseconds: 60_000_000)

        XCTAssertTrue(controller.isRoundComplete)
        XCTAssertEqual(controller.friendPhase, .crossingBridge)
        XCTAssertTrue(controller.showFulcrumHalo)

        // Interrupting mid-crossing must settle friend to restingOnRight and clear halo
        controller.onPause()
        XCTAssertEqual(controller.friendPhase, .restingOnRight)
        XCTAssertFalse(controller.showFulcrumHalo)
        XCTAssertFalse(controller.hasPendingTasks)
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
