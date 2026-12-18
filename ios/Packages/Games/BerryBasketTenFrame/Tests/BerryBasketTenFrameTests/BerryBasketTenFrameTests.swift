import CoreGraphics
import Foundation
import MiniGameKit
import XCTest
@testable import BerryBasketTenFrame

@MainActor
final class BerryBasketTenFrameTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: BerryBasketTenFrameController!

    private let trayFrame = CGRect(x: 80, y: 240, width: 240, height: 80)
    private let animalFrame = CGRect(x: 20, y: 110, width: 100, height: 104)

    private static let fastTimings = BerryBasketTimings(
        firstMunchDelayNs: 10_000_000,
        secondMunchDelayNs: 10_000_000,
        happySettleDelayNs: 10_000_000,
        blossomRestDelayNs: 10_000_000,
        replaySmallStepNs: 8_000_000,
        replayTopRowHoldNs: 10_000_000,
        replayPauseNs: 8_000_000,
        replayRemainderStepNs: 8_000_000,
        replayEndHoldNs: 8_000_000,
        nodDurationNs: 15_000_000,
        bushRustleDurationNs: 15_000_000,
        recountPulseDurationNs: 15_000_000,
        earPerkDurationNs: 15_000_000
    )

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.berrybasket.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "berry-basket-ten-frame", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        controller = BerryBasketTenFrameController(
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
        let module = BerryBasketTenFrameModule()
        XCTAssertEqual(module.descriptor.id, "berry-basket-ten-frame")
        XCTAssertEqual(module.descriptor.title, "Berry Basket")
        XCTAssertEqual(module.descriptor.accessibilityLabel, "Berry Basket Ten-Frame")
        XCTAssertEqual(module.descriptor.tileTint, .terracotta)
        XCTAssertEqual(
            module.descriptor.developmentalDomains,
            [.earlyCounting, .spatialAndFineMotor, .causeAndEffect, .calmImagination]
        )
        XCTAssertTrue(module.descriptor.isEnabled)
        XCTAssertFalse(module.descriptor.parentDescription.isEmpty)
    }

    func testAscendingTwoOctavePentatonicMarimbaMappingOneThroughTen() {
        let expected: [CalmAcousticCue] = [
            .marimbaC4, .marimbaD4, .marimbaE4, .marimbaG4, .marimbaA4,
            .marimbaC5, .marimbaD5, .marimbaE5, .marimbaG5, .marimbaA5
        ]
        for count in 1...10 {
            XCTAssertEqual(
                BerryBasketTenFrameController.marimbaCue(forCount: count),
                expected[count - 1],
                "Count \(count) should map to \(expected[count - 1].rawValue)"
            )
        }
    }

    func testForgivingDragSnapWithin48ptAndMissedDropGlideBack() throws {
        let firstBerry = try XCTUnwrap(controller.availableBushBerryIDs.first)
        controller.beginBushDrag(berryID: firstBerry)
        XCTAssertEqual(controller.draggingBerryID, firstBerry)
        XCTAssertEqual(audio.playedCues.last, .leafRustle)

        // Tray is x: 80...320, y: 240...320. Drop 44pt outside right edge (x: 364, y: 280) -> MUST snap!
        let snapped = controller.endBushDrag(
            berryID: firstBerry,
            dropPoint: CGPoint(x: 364, y: 280),
            trayFrame: trayFrame,
            animalFrame: animalFrame,
            snapMargin: 48
        )
        XCTAssertTrue(snapped)
        XCTAssertEqual(controller.filledCount, 1)
        XCTAssertEqual(controller.illuminatedPipCount, 1)
        XCTAssertNil(controller.draggingBerryID)
        XCTAssertTrue(audio.playedCues.contains(.matchSnap))
        XCTAssertEqual(audio.playedCues.last, .marimbaC4)

        // Drop far outside both tray and animal -> calm glide back, zero error
        let secondBerry = try XCTUnwrap(controller.availableBushBerryIDs.first)
        controller.beginBushDrag(berryID: secondBerry)
        let missed = controller.endBushDrag(
            berryID: secondBerry,
            dropPoint: CGPoint(x: 360, y: 600),
            trayFrame: trayFrame,
            animalFrame: animalFrame,
            snapMargin: 48
        )
        XCTAssertFalse(missed)
        XCTAssertEqual(controller.filledCount, 1)
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)
    }

    func testHungryAnimalDropAssistNodsHumsAndGlidesBerryIntoTray() throws {
        let berry = try XCTUnwrap(controller.availableBushBerryIDs.first)
        controller.beginBushDrag(berryID: berry)

        // Drop directly on the hungry Bear (animalFrame is x: 20...120, y: 110...214)
        let assisted = controller.endBushDrag(
            berryID: berry,
            dropPoint: CGPoint(x: 70, y: 160),
            trayFrame: trayFrame,
            animalFrame: animalFrame,
            snapMargin: 48
        )
        XCTAssertTrue(assisted)
        XCTAssertEqual(controller.filledCount, 1)
        XCTAssertTrue(controller.isAnimalNodding)
        XCTAssertTrue(audio.playedCues.contains(.bearHum))
        XCTAssertTrue(audio.playedCues.contains(.matchSnap))
        XCTAssertTrue(audio.playedCues.contains(.marimbaC4))
    }

    func testJoyfulRecountTapNeverUndoesAndLIFODragOutReturnsBerryToBush() throws {
        let berry = try XCTUnwrap(controller.availableBushBerryIDs.first)
        XCTAssertTrue(controller.tapBushBerry(berryID: berry))
        XCTAssertEqual(controller.filledCount, 1)
        audio.playedCues.removeAll()

        // Tapping filled tray plays recount tone & pulse without removing the berry!
        XCTAssertTrue(controller.tapFilledTray())
        XCTAssertEqual(controller.filledCount, 1, "Recount tap must NEVER accidentally undo a placed berry")
        XCTAssertEqual(controller.recountPulseIndex, 0)
        XCTAssertEqual(audio.playedCues.last, .marimbaC4)

        // Short tray drag (< 24pt) does NOT remove the berry
        controller.beginTrayDrag()
        controller.updateTrayDrag(offset: CGSize(width: 8, height: 10))
        XCTAssertFalse(controller.endTrayDrag(translation: CGSize(width: 8, height: 10)))
        XCTAssertEqual(controller.filledCount, 1)

        // Intentional LIFO drag-out (>= 24pt) cleanly returns the berry to an open bush perch
        controller.beginTrayDrag()
        controller.updateTrayDrag(offset: CGSize(width: 28, height: 22))
        XCTAssertTrue(controller.endTrayDrag(translation: CGSize(width: 28, height: 22)))
        XCTAssertEqual(controller.filledCount, 0)
        XCTAssertTrue(controller.availableBushBerryIDs.contains(berry))
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)
    }

    func testSixCuratedRoundsFiveFrameToTenFrameAndCycling() async throws {
        let expectedTargets = [2, 3, 5, 6, 8, 10, 2]
        let expectedCapacities = [5, 5, 5, 10, 10, 10, 5]
        let expectedFriends: [BerryWoodlandFriend] = [.bear, .bunny, .squirrel, .deer, .foxCub, .bear, .bear]

        for index in 0..<expectedTargets.count {
            XCTAssertEqual(controller.targetCount, expectedTargets[index])
            XCTAssertEqual(controller.frameCapacity, expectedCapacities[index])
            XCTAssertEqual(controller.isTenFrame, expectedTargets[index] > 5)
            XCTAssertEqual(controller.currentRound.friend, expectedFriends[index])
            XCTAssertEqual(controller.filledCount, 0)
            XCTAssertEqual(controller.celebrationPhase, .playing)

            if index < expectedTargets.count - 1 {
                for step in 1...expectedTargets[index] {
                    // Verify bush always stays <= 6 berries and replenishes smoothly for 6, 8, 10 rounds
                    XCTAssertLessThanOrEqual(controller.availableBushBerryIDs.count, 6)
                    let nextBerry = try XCTUnwrap(
                        controller.availableBushBerryIDs.first,
                        "Round \(index + 1) step \(step) must always have an available berry on the bush"
                    )
                    XCTAssertTrue(controller.tapBushBerry(berryID: nextBerry))
                }

                // Target reached: locked for munching celebration
                XCTAssertEqual(controller.celebrationPhase, .munching)
                XCTAssertTrue(controller.isTargetBubbleCompleteGlow)

                // Wait for fast munch & blossom sequence to settle to .celebrated
                try await Task.sleep(nanoseconds: 90_000_000)
                XCTAssertEqual(controller.celebrationPhase, .celebrated)
                XCTAssertEqual(controller.animalExpression, .happy)
                XCTAssertTrue(controller.berriesEaten)
                XCTAssertFalse(controller.showBlossomPetals)
                XCTAssertTrue(controller.isReadyForNextBasket)

                // Child-paced Next Basket advances round
                controller.tapNextBasket()
            }
        }

        XCTAssertEqual(controller.completedRoundsCount, 6)
    }

    func testCompactLandscapeBushCapsAtFourBerriesAndReplenishes() throws {
        // Advance to Round 4 (target = 6, 10-frame) by setting compact mode on Round 1 and checking cap
        controller.setCompactBushMode(true)
        XCTAssertEqual(controller.visibleBushCapacity, 4)
        XCTAssertLessThanOrEqual(controller.availableBushBerryIDs.count, 4)

        // Fill Round 1, 2, 3 quickly using non-async state checks isn't needed; test directly on Round 1 + 4
        for _ in 0..<2 {
            let b = try XCTUnwrap(controller.availableBushBerryIDs.first)
            controller.tapBushBerry(berryID: b)
        }
        // Pause settles munching -> celebrated immediately, then advance
        controller.onPause()
        controller.onResume()
        controller.tapNextBasket() // Round 2 (target 3)
        for _ in 0..<3 {
            let b = try XCTUnwrap(controller.availableBushBerryIDs.first)
            controller.tapBushBerry(berryID: b)
        }
        controller.onPause()
        controller.onResume()
        controller.tapNextBasket() // Round 3 (target 5)
        for step in 1...5 {
            XCTAssertLessThanOrEqual(controller.availableBushBerryIDs.count, 4, "Compact bush must never exceed 4 berries (step \(step))")
            let b = try XCTUnwrap(controller.availableBushBerryIDs.first)
            controller.tapBushBerry(berryID: b)
        }
        XCTAssertEqual(controller.filledCount, 5)
    }

    func testGroupedTargetReplayForFiveFrameAndTenFrame() async throws {
        // 5-frame Round 1 (target = 2): tapping animal plays bearHum + sequential C4, D4
        controller.tapAnimal()
        XCTAssertTrue(controller.isAnimalNodding)
        XCTAssertTrue(controller.hasPendingTasks)
        try await Task.sleep(nanoseconds: 60_000_000)
        XCTAssertNil(controller.replayHighlightCount)
        XCTAssertTrue(audio.playedCues.contains(.bearHum))
        XCTAssertTrue(audio.playedCues.contains(.marimbaC4))
        XCTAssertTrue(audio.playedCues.contains(.marimbaD4))

        // Advance to Round 4 (10-frame, target = 6, Deer)
        for roundTarget in [2, 3, 5] {
            for _ in 0..<roundTarget {
                let b = try XCTUnwrap(controller.availableBushBerryIDs.first)
                controller.tapBushBerry(berryID: b)
            }
            controller.onPause()
            controller.onResume()
            controller.tapNextBasket()
        }
        XCTAssertEqual(controller.targetCount, 6)
        audio.playedCues.removeAll()

        // Tap target bubble on 10-frame (target = 6): top row of 5 plays C4 + G4 fifth, then step 6 plays C5
        controller.tapTargetBubble()
        try await Task.sleep(nanoseconds: 80_000_000)
        XCTAssertNil(controller.replayHighlightCount)
        XCTAssertFalse(controller.isReplayingTopRowGroup)
        XCTAssertTrue(audio.playedCues.contains(.marimbaC4))
        XCTAssertTrue(audio.playedCues.contains(.marimbaG4))
        XCTAssertTrue(audio.playedCues.contains(.marimbaC5))
    }

    func testBushFoliageTapAndHappyAnimalTummyPat() async throws {
        controller.tapBushFoliage()
        XCTAssertTrue(controller.isBushRustling)
        XCTAssertEqual(audio.playedCues.last, .leafRustle)
        try await Task.sleep(nanoseconds: 40_000_000)
        XCTAssertFalse(controller.isBushRustling)

        // Complete Round 1 and tap happy Bear
        for _ in 0..<2 {
            let b = try XCTUnwrap(controller.availableBushBerryIDs.first)
            controller.tapBushBerry(berryID: b)
        }
        try await Task.sleep(nanoseconds: 90_000_000)
        XCTAssertEqual(controller.celebrationPhase, .celebrated)
        audio.playedCues.removeAll()

        controller.tapAnimal()
        XCTAssertTrue(controller.isAnimalNodding)
        XCTAssertEqual(audio.playedCues.last, .bearHum)
    }

    func testMidDragOnPauseAndOnExitResetAndTaskCancellation() throws {
        let berry = try XCTUnwrap(controller.availableBushBerryIDs.first)
        controller.beginBushDrag(berryID: berry)
        controller.updateBushDrag(offset: CGSize(width: 40, height: -60))
        controller.tapTargetBubble()
        XCTAssertEqual(controller.draggingBerryID, berry)
        XCTAssertTrue(controller.hasPendingTasks)

        controller.onPause()
        XCTAssertTrue(controller.isPaused)
        XCTAssertNil(controller.draggingBerryID)
        XCTAssertEqual(controller.dragOffset, .zero)
        XCTAssertNil(controller.replayHighlightCount)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 1)

        controller.onResume()
        XCTAssertFalse(controller.isPaused)
        controller.tapBushBerry(berryID: berry)
        controller.beginTrayDrag()
        controller.updateTrayDrag(offset: CGSize(width: -16, height: 18))
        controller.onExit()

        XCTAssertFalse(controller.isDraggingFromTray)
        XCTAssertEqual(controller.trayDragOffset, .zero)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 2)
    }

    func testMutedParityAndStorageIsolation() async throws {
        audio.masterMode = .muted
        let siblingStorage = MiniGameStorage(gameID: "balance-scale-bridge", userDefaults: defaults)
        siblingStorage.set("intact", forKey: "sentinel")

        for _ in 0..<2 {
            let b = try XCTUnwrap(controller.availableBushBerryIDs.first)
            controller.tapBushBerry(berryID: b)
        }
        try await Task.sleep(nanoseconds: 90_000_000)

        XCTAssertEqual(controller.celebrationPhase, .celebrated)
        XCTAssertEqual(controller.animalExpression, .happy)
        XCTAssertTrue(audio.playedCues.isEmpty, "Muted mode must suppress all audio playback")
        XCTAssertEqual(siblingStorage.value(String.self, forKey: "sentinel"), "intact")
        XCTAssertNotNil(defaults.data(forKey: "game.berry-basket-ten-frame.completedRoundsCount"))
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
