import CoreGraphics
import Foundation
import MiniGameKit
import XCTest
@testable import MeadowAnimalSorter

@MainActor
final class MeadowAnimalSorterTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: MeadowAnimalSorterController!

    private let board1Frames: [String: CGRect] = [
        "barn": CGRect(x: 20, y: 100, width: 140, height: 130),
        "treeHollow": CGRect(x: 180, y: 100, width: 140, height: 130),
        "pond": CGRect(x: 20, y: 250, width: 140, height: 130),
        "burrow": CGRect(x: 180, y: 250, width: 140, height: 130)
    ]

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.sorter.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "meadow-animal-sorter", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        // Deterministic reverse shuffler for repeatable tests
        controller = MeadowAnimalSorterController(context: context, shuffler: { Array($0.reversed()) })
    }

    override func tearDown() {
        controller.onExit()
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testModuleDescriptorMetadata() {
        let module = MeadowAnimalSorterModule()
        XCTAssertEqual(module.descriptor.id, "meadow-animal-sorter")
        XCTAssertEqual(module.descriptor.title, "Animal Sorter")
        XCTAssertEqual(module.descriptor.accessibilityLabel, "Meadow Animal Sorter")
        XCTAssertEqual(module.descriptor.tileTint, .ochre)
        XCTAssertTrue(module.descriptor.isEnabled)
    }

    func testThreeRotatingBoardsAndAccuratePairings() {
        // Board 1 — Animal Homes (zero Fox/Pine Tree error!)
        let b1 = SorterBoard.animalHomes.slots
        XCTAssertEqual(b1.map(\.id), ["barn", "treeHollow", "pond", "burrow"])
        XCTAssertEqual(b1.map(\.piece), [.cow, .owl, .duck, .rabbit])
        XCTAssertEqual(b1[0].matchSoundCues, [.cowLow])
        XCTAssertEqual(b1[1].matchSoundCues, [.owlHoot])
        XCTAssertEqual(b1[2].matchSoundCues, [.duckQuack, .waterSplash])
        XCTAssertEqual(b1[3].matchSoundCues, [.rabbitHop])

        // Board 2 — Favorite Foods
        let b2 = SorterBoard.favoriteFoods.slots
        XCTAssertEqual(b2.map(\.id), ["carrot", "berries", "hay", "acorn"])
        XCTAssertEqual(b2.map(\.piece), [.rabbit, .bear, .cow, .squirrel])
        XCTAssertEqual(b2[0].matchSoundCues, [.munchCrunch])
        XCTAssertEqual(b2[1].matchSoundCues, [.bearHum])
        XCTAssertEqual(b2[2].matchSoundCues, [.cowLow])
        XCTAssertEqual(b2[3].matchSoundCues, [.squirrelChirp])

        // Board 3 — Baby to Parent
        let b3 = SorterBoard.babyToParent.slots
        XCTAssertEqual(b3.map(\.id), ["hen", "cow", "duck", "sheep"])
        XCTAssertEqual(b3.map(\.piece), [.chick, .calf, .duckling, .lamb])
        XCTAssertEqual(b3[0].matchSoundCues, [.chickPeep])
        XCTAssertEqual(b3[1].matchSoundCues, [.cowLow])
        XCTAssertEqual(b3[2].matchSoundCues, [.duckQuack])
        XCTAssertEqual(b3[3].matchSoundCues, [.sheepSoft])
    }

    func testTrayShufflingDefaultAndInjectable() {
        // Injectable deterministic shuffler reverses Board 1 order
        XCTAssertEqual(controller.trayOrder.map(\.id), ["burrow", "pond", "treeHollow", "barn"])
        XCTAssertNotEqual(controller.trayOrder, controller.currentSlots)

        // Default shuffler guarantees non-identical order from target order while preserving all 4 slots
        for board in SorterBoard.allCases {
            let shuffled = MeadowAnimalSorterController.defaultShuffler(board.slots)
            XCTAssertEqual(Set(shuffled.map(\.id)), Set(board.slots.map(\.id)))
            XCTAssertNotEqual(shuffled, board.slots)
        }
    }

    func testDragSnapForgivenessWithin36ptBeyondTargetBounds() {
        // Barn frame is x: 20...160, y: 100...230. Drop 30pt outside right edge (x: 190, y: 165) -> MUST snap!
        let barnSlot = controller.currentSlots[0]
        controller.beginDrag(piece: barnSlot)
        let snapped = controller.endDrag(
            piece: barnSlot,
            dropPoint: CGPoint(x: 190, y: 165),
            targetFrames: board1Frames,
            snapMargin: 36
        )
        XCTAssertTrue(snapped)
        XCTAssertTrue(controller.placedSlotIDs.contains("barn"))
        XCTAssertEqual(controller.celebratingSlotID, "barn")
        XCTAssertNil(controller.draggingSlotID)
        XCTAssertTrue(audio.playedCues.contains(.matchSnap))
        XCTAssertEqual(audio.playedCues.last, .cowLow)
    }

    func testTapToMatchFlowAndAnimalSpecificSounds() {
        // Duck -> Pond plays matchSnap + duckQuack + waterSplash
        let pondSlot = controller.currentSlots[2]
        controller.tapPiece(pondSlot)
        XCTAssertEqual(controller.selectedSlotID, "pond")
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)

        controller.tapTarget(pondSlot)
        XCTAssertTrue(controller.placedSlotIDs.contains("pond"))
        XCTAssertEqual(controller.celebratingSlotID, "pond")
        XCTAssertNil(controller.selectedSlotID)
        XCTAssertEqual(Array(audio.playedCues.suffix(3)), [.matchSnap, .duckQuack, .waterSplash])

        // Owl -> Tree Hollow plays matchSnap + owlHoot
        let owlSlot = controller.currentSlots[1]
        controller.tapPiece(owlSlot)
        controller.tapTarget(owlSlot)
        XCTAssertEqual(Array(audio.playedCues.suffix(2)), [.matchSnap, .owlHoot])
    }

    func testMismatchGlideBackZeroFailState() {
        let barnSlot = controller.currentSlots[0]
        let pondSlot = controller.currentSlots[2]
        let owlSlot = controller.currentSlots[1]
        let burrowSlot = controller.currentSlots[3]

        // Drag mismatch: drop cow (barn) onto pond frame
        controller.beginDrag(piece: barnSlot)
        let snapped = controller.endDrag(
            piece: barnSlot,
            dropPoint: CGPoint(x: 90, y: 315),
            targetFrames: board1Frames
        )
        XCTAssertFalse(snapped)
        XCTAssertFalse(controller.placedSlotIDs.contains("barn"))
        XCTAssertNil(controller.draggingSlotID)
        XCTAssertEqual(controller.dragOffset, .zero)
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)

        // Tap mismatch: select owl (treeHollow) and tap burrow
        controller.tapPiece(owlSlot)
        controller.tapTarget(burrowSlot)
        XCTAssertFalse(controller.placedSlotIDs.contains("treeHollow"))
        XCTAssertNil(controller.selectedSlotID)
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)

        // Ensure pond was never affected
        XCTAssertFalse(controller.placedSlotIDs.contains(pondSlot.id))
    }

    func testBoardCompletionAndCyclingNextBoard1To2To3To1() {
        // Complete Board 1 (Animal Homes)
        XCTAssertEqual(controller.currentBoard, .animalHomes)
        for slot in controller.currentSlots {
            controller.tapPiece(slot)
            controller.tapTarget(slot)
        }
        XCTAssertTrue(controller.isBoardComplete)
        XCTAssertTrue(controller.showCompletionGlow)
        XCTAssertEqual(controller.placedSlotIDs.count, 4)
        XCTAssertEqual(audio.playedCues.last, .boardCompleteChime)
        XCTAssertEqual(controller.completedRoundsCount, 1)

        // Advance manually to Board 2 (Favorite Foods)
        controller.tapNextBoard()
        XCTAssertEqual(controller.currentBoard, .favoriteFoods)
        XCTAssertFalse(controller.isBoardComplete)
        XCTAssertTrue(controller.placedSlotIDs.isEmpty)
        XCTAssertEqual(controller.trayOrder.map(\.id), ["acorn", "hay", "berries", "carrot"])

        // Complete Board 2 and verify food-board sounds
        for slot in controller.currentSlots {
            controller.tapPiece(slot)
            controller.tapTarget(slot)
        }
        XCTAssertTrue(audio.playedCues.contains(.munchCrunch))
        XCTAssertTrue(audio.playedCues.contains(.bearHum))
        XCTAssertTrue(audio.playedCues.contains(.squirrelChirp))
        XCTAssertEqual(controller.completedRoundsCount, 2)

        // Advance manually to Board 3 (Baby to Parent)
        controller.tapNextBoard()
        XCTAssertEqual(controller.currentBoard, .babyToParent)
        XCTAssertEqual(controller.trayOrder.map(\.id), ["sheep", "duck", "cow", "hen"])

        // Complete Board 3 and verify baby-to-parent sounds
        for slot in controller.currentSlots {
            controller.tapPiece(slot)
            controller.tapTarget(slot)
        }
        XCTAssertTrue(audio.playedCues.contains(.chickPeep))
        XCTAssertTrue(audio.playedCues.contains(.sheepSoft))
        XCTAssertEqual(controller.completedRoundsCount, 3)

        // Advance manually back to Board 1 (wrap-around 3 -> 1)
        controller.tapNextBoard()
        XCTAssertEqual(controller.currentBoard, .animalHomes)
        XCTAssertFalse(controller.isBoardComplete)
        XCTAssertTrue(controller.placedSlotIDs.isEmpty)
    }

    func testMidDragOnPauseAndOnExitSafeReset() {
        let burrowSlot = controller.currentSlots[3]
        controller.beginDrag(piece: burrowSlot)
        controller.updateDrag(offset: CGSize(width: 45, height: -90))
        XCTAssertEqual(controller.draggingSlotID, "burrow")
        XCTAssertEqual(controller.dragOffset, CGSize(width: 45, height: -90))

        controller.onPause()
        XCTAssertNil(controller.draggingSlotID)
        XCTAssertEqual(controller.dragOffset, .zero)
        XCTAssertNil(controller.selectedSlotID)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 1)

        controller.onResume()
        let owlSlot = controller.currentSlots[1]
        controller.beginDrag(piece: owlSlot)
        controller.updateDrag(offset: CGSize(width: -20, height: -40))
        controller.onExit()
        XCTAssertNil(controller.draggingSlotID)
        XCTAssertEqual(controller.dragOffset, .zero)
        XCTAssertFalse(controller.hasPendingTasks)
    }

    func testMuteParityAndStoragePersistenceAndIsolation() {
        audio.masterMode = .muted
        let siblingStorage = MiniGameStorage(gameID: "quiet-farm", userDefaults: defaults)
        siblingStorage.set("intact", forKey: "sentinel")

        for slot in controller.currentSlots {
            controller.tapPiece(slot)
            controller.tapTarget(slot)
        }
        XCTAssertTrue(controller.isBoardComplete)
        XCTAssertTrue(audio.playedCues.isEmpty)
        XCTAssertEqual(siblingStorage.value(String.self, forKey: "sentinel"), "intact")
        XCTAssertNotNil(defaults.data(forKey: "game.meadow-animal-sorter.completedRoundsCount"))

        // Re-initializing a fresh controller reads persisted completedRoundsCount
        let reloadedContext = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        let reloaded = MeadowAnimalSorterController(context: reloadedContext)
        XCTAssertEqual(reloaded.completedRoundsCount, 1)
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
