import Foundation
import MiniGameKit
import XCTest
@testable import QuietFarm

@MainActor
final class QuietFarmTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: QuietFarmController!

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.quietfarm.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "quiet-farm", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        controller = QuietFarmController(context: context)
    }

    override func tearDown() {
        controller.onExit()
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testModuleDescriptorMetadata() {
        let module = QuietFarmModule()
        XCTAssertEqual(module.descriptor.id, "quiet-farm")
        XCTAssertEqual(module.descriptor.title, "Quiet Farm")
        XCTAssertEqual(module.descriptor.tileTint, .terracotta)
        XCTAssertTrue(module.descriptor.isEnabled)
    }

    func testBarnDoorToggleAndRevealAlternation() {
        XCTAssertFalse(controller.isBarnOpen)
        let firstReveal = controller.barnReveal

        controller.tapBarn()
        XCTAssertTrue(controller.isBarnOpen)
        XCTAssertNotEqual(controller.barnReveal, firstReveal)
        XCTAssertEqual(audio.playedCues.last, .barnDoor)
        XCTAssertEqual(haptics.impactCount, 1)

        controller.tapBarn()
        XCTAssertFalse(controller.isBarnOpen)
        XCTAssertEqual(audio.playedCues.count, 2)
    }

    func testAnimalTapAndRapidTapCoalescing() {
        for animal in FarmAnimal.allCases {
            controller.tapAnimal(animal)
            XCTAssertTrue(controller.activeAnimals.contains(animal))
            XCTAssertEqual(audio.playedCues.last, animal.acousticCue)
        }

        // Rapid repeat taps on sheep coalesce cleanly without error or stuck state
        for _ in 0..<5 {
            controller.tapAnimal(.sheep)
        }
        XCTAssertTrue(controller.activeAnimals.contains(.sheep))
        XCTAssertEqual(controller.animalTriggerCounts[.sheep], 6)
        XCTAssertTrue(controller.hasPendingTasks)
    }

    func testFeedCowFillsMilkPailAndTapPailResets() async throws {
        // Tap-to-feed mode: select hay, then tap cow
        controller.tapFood(.hay)
        XCTAssertEqual(controller.selectedFood, .hay)
        controller.tapAnimal(.cow)

        XCTAssertNil(controller.selectedFood)
        XCTAssertTrue(controller.activeAnimals.contains(.cow))
        XCTAssertTrue(controller.feedingAnimals.contains(.cow))
        XCTAssertTrue(controller.isMilkPailFilled)
        XCTAssertEqual(audio.playedCues.last, .munchCrunch)

        // Follow-up cowLow plays cleanly after munchCrunch
        try await Task.sleep(nanoseconds: 340_000_000)
        XCTAssertTrue(audio.playedCues.contains(.cowLow))

        // Tap filled milk pail for milkPour + calm reset
        controller.tapMilkPail()
        XCTAssertFalse(controller.isMilkPailFilled)
        XCTAssertTrue(controller.isMilkPailSwirling)
        XCTAssertEqual(audio.playedCues.last, .milkPour)
    }

    func testFeedHenLaysEggHatchesChickAndResetsOnNextGrain() async throws {
        XCTAssertEqual(controller.henNestState, .empty)

        // Drag-to-feed mode: drop grain onto hen
        let accepted = controller.dropFood(.grain, onto: .hen)
        XCTAssertTrue(accepted)
        XCTAssertEqual(controller.henNestState, .speckledEgg)
        XCTAssertEqual(audio.playedCues.last, .henCluck)

        // Tap speckled egg -> cracks into fuzzy Baby Chick
        controller.tapEggOrChick()
        XCTAssertEqual(controller.henNestState, .hatchedChick)
        XCTAssertTrue(controller.isChickHopping)
        XCTAssertEqual(audio.playedCues.last, .eggCrack)

        try await Task.sleep(nanoseconds: 280_000_000)
        XCTAssertTrue(audio.playedCues.contains(.chickPeep))

        // Tap hatched chick for gentle peep & hop
        let peepCountBefore = audio.playedCues.filter { $0 == .chickPeep }.count
        controller.tapEggOrChick()
        XCTAssertEqual(audio.playedCues.filter { $0 == .chickPeep }.count, peepCountBefore + 1)

        // Feeding grain again calmly resets nest to a fresh speckled egg
        XCTAssertTrue(controller.dropFood(.grain, onto: .hen))
        XCTAssertEqual(controller.henNestState, .speckledEgg)
    }

    func testFeedSheepGrowsWoolAndStacksBasketOneToThreeThenResets() {
        XCTAssertFalse(controller.hasWoolTuftReady)
        XCTAssertEqual(controller.woolBasketCount, 0)

        for expectedCount in 1...QuietFarmController.maxWoolBasketCount {
            XCTAssertTrue(controller.dropFood(.clover, onto: .sheep))
            XCTAssertTrue(controller.hasWoolTuftReady)
            XCTAssertEqual(audio.playedCues.last, .munchCrunch)

            controller.tapWoolTuft()
            XCTAssertFalse(controller.hasWoolTuftReady)
            XCTAssertEqual(controller.woolBasketCount, expectedCount)
            XCTAssertEqual(audio.playedCues.last, .woolFluff)
        }

        // Tapping full basket (3 puffs) chimes gently and resets to 0
        controller.tapWoolBasket()
        XCTAssertEqual(controller.woolBasketCount, 0)
        XCTAssertTrue(controller.isWoolBasketResetting)
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)
    }

    func testMismatchedFoodGlidesBackCalmlyWithZeroFailState() {
        let accepted = controller.dropFood(.hay, onto: .hen)
        XCTAssertFalse(accepted)
        XCTAssertEqual(controller.henNestState, .empty)
        XCTAssertFalse(controller.isMilkPailFilled)
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)

        controller.tapFood(.clover)
        controller.tapAnimal(.cow)
        XCTAssertNil(controller.selectedFood)
        XCTAssertFalse(controller.isMilkPailFilled)
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)
    }

    func testTractorBoundedLaneClampingAndBarnHayDelivery() {
        XCTAssertEqual(controller.trailerCargo, .hayBale)
        XCTAssertEqual(controller.deliveredHayCount, 0)

        controller.updateTractorDrag(toProgress: 1.75)
        XCTAssertEqual(controller.tractorProgress, 1.0, accuracy: 0.0001)
        XCTAssertTrue(controller.isTractorMoving)

        // Barn is still closed -> dragging to left edge does not deliver yet
        controller.updateTractorDrag(toProgress: -0.45)
        XCTAssertEqual(controller.tractorProgress, 0.0, accuracy: 0.0001)
        XCTAssertEqual(controller.deliveredHayCount, 0)
        XCTAssertEqual(controller.trailerCargo, .hayBale)

        // Open barn door while tractor is parked at doorway -> delivers hay bale!
        controller.tapBarn()
        XCTAssertTrue(controller.isBarnOpen)
        XCTAssertEqual(controller.deliveredHayCount, 1)
        XCTAssertEqual(controller.trailerCargo, .empty)
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)

        // Dragging empty trailer back to haystack reloads fresh hay bale
        controller.updateTractorDrag(toProgress: 0.92)
        XCTAssertEqual(controller.trailerCargo, .hayBale)

        controller.endTractorDrag()
        XCTAssertFalse(controller.isTractorMoving)

        // Tap-to-roll stays cleanly within 0...1
        for _ in 0..<8 {
            controller.tapTractor()
            XCTAssertGreaterThanOrEqual(controller.tractorProgress, 0.0)
            XCTAssertLessThanOrEqual(controller.tractorProgress, 1.0)
        }
    }

    func testOnExitCleanTeardownStopsAudioTasksAndResetsState() {
        controller.tapBarn()
        controller.dropFood(.hay, onto: .cow)
        controller.dropFood(.grain, onto: .hen)
        controller.dropFood(.clover, onto: .sheep)
        controller.tapWoolTuft()
        controller.tapTractor()
        XCTAssertTrue(controller.hasPendingTasks)

        controller.onExit()
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertFalse(controller.isBarnOpen)
        XCTAssertTrue(controller.activeAnimals.isEmpty)
        XCTAssertTrue(controller.feedingAnimals.isEmpty)
        XCTAssertFalse(controller.isMilkPailFilled)
        XCTAssertEqual(controller.henNestState, .empty)
        XCTAssertFalse(controller.hasWoolTuftReady)
        XCTAssertEqual(controller.woolBasketCount, 0)
        XCTAssertFalse(controller.isTractorMoving)
        XCTAssertEqual(controller.trailerCargo, .hayBale)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 1)
    }

    func testMuteParityAllowsAllInteractionsCleanly() {
        audio.masterMode = .muted
        controller.tapBarn()
        XCTAssertTrue(controller.dropFood(.hay, onto: .cow))
        XCTAssertTrue(controller.dropFood(.grain, onto: .hen))
        controller.tapEggOrChick()
        XCTAssertTrue(controller.dropFood(.clover, onto: .sheep))
        controller.tapWoolTuft()
        controller.tapTractor()

        XCTAssertTrue(controller.isBarnOpen)
        XCTAssertTrue(controller.isMilkPailFilled)
        XCTAssertEqual(controller.henNestState, .hatchedChick)
        XCTAssertEqual(controller.woolBasketCount, 1)
        XCTAssertTrue(controller.isTractorMoving)
        XCTAssertTrue(audio.playedCues.isEmpty)
    }

    func testMiniGameStorageNamespaceIsolation() {
        let siblingStorage = MiniGameStorage(gameID: "forest-friends", userDefaults: defaults)
        siblingStorage.set("untouched", forKey: "sentinel")

        controller.tapBarn()
        XCTAssertEqual(siblingStorage.value(String.self, forKey: "sentinel"), "untouched")
        XCTAssertNotNil(defaults.data(forKey: "game.quiet-farm.lastBarnRevealIndex"))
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
