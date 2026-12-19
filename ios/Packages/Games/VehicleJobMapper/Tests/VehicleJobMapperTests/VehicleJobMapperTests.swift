import CoreDesignSystem
import CoreGraphics
import Foundation
import MiniGameKit
import XCTest
@testable import VehicleJobMapper

@MainActor
final class VehicleJobMapperTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: VehicleJobMapperController!

    private let sceneFrames: [VehicleJobKind: CGRect] = [
        .fireTruck: CGRect(x: 20, y: 100, width: 320, height: 100),
        .tractor: CGRect(x: 20, y: 220, width: 320, height: 100),
        .ferry: CGRect(x: 20, y: 340, width: 320, height: 100)
    ]

    private static let fastTimings = VehicleJobMapperTimings(
        soundPuffNs: 8_000_000,
        curiosityNs: 8_000_000,
        fireTruckWaterNs: 8_000_000,
        fireTruckSteamNs: 8_000_000,
        tractorHarvestNs: 8_000_000,
        ferrySailNs: 8_000_000,
        completionBlossomNs: 8_000_000,
        celebrationAudioStepNs: 5_000_000,
        reTriggerNs: 8_000_000
    )

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.vehiclejobmapper.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "vehicle-job-mapper", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        controller = VehicleJobMapperController(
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
        let module = VehicleJobMapperModule()
        XCTAssertEqual(module.descriptor.id, "vehicle-job-mapper")
        XCTAssertEqual(module.descriptor.title, "Vehicle Jobs")
        XCTAssertEqual(module.descriptor.accessibilityLabel, "Vehicle-to-Job Mapper")
        XCTAssertEqual(module.descriptor.tileTint, .terracotta)
        XCTAssertEqual(
            module.descriptor.developmentalDomains,
            [.matchingAndSorting, .causeAndEffect, .spatialAndFineMotor, .auditoryRecognition, .calmImagination]
        )
        XCTAssertTrue(module.descriptor.isEnabled)
        XCTAssertFalse(module.descriptor.parentDescription.isEmpty)
    }

    func testShuffledOrderNeverAlignsAllVehiclesUnderDestinations() {
        let destinationOrder = VehicleJobBoard.starterBoard.pairs.map(\.kind)
        XCTAssertNotEqual(controller.parkingOrder, destinationOrder)
        XCTAssertEqual(Set(controller.parkingOrder), Set(destinationOrder))

        for _ in 0..<50 {
            let shuffled = VehicleJobMapperController.shuffledOrder(differentFrom: destinationOrder)
            XCTAssertNotEqual(shuffled, destinationOrder)
            XCTAssertEqual(Set(shuffled), Set(destinationOrder))
        }
    }

    func testTapToHearRoutesDistinctWarmCuesAndClearsSoundPuff() async {
        for kind in VehicleJobKind.allCases {
            audio.playedCues.removeAll()
            haptics.intensities.removeAll()

            controller.tapParkedVehicle(kind)
            XCTAssertEqual(controller.selectedVehicle, kind)
            XCTAssertEqual(controller.soundPuffVehicle, kind)
            XCTAssertTrue(audio.playedCues.contains(kind.vehicleCue))
            XCTAssertEqual(haptics.intensities.count, 1)

            try? await Task.sleep(nanoseconds: 25_000_000)
            XCTAssertNil(controller.soundPuffVehicle)
        }
    }

    func testCuriosityPropsActivateAndSettleQuietly() async {
        for kind in VehicleJobKind.allCases {
            audio.playedCues.removeAll()
            controller.tapCuriosityProp(for: kind)
            XCTAssertEqual(controller.curiosityScene, kind)
            XCTAssertTrue(audio.playedCues.contains(kind.curiosityCue))

            try? await Task.sleep(nanoseconds: 25_000_000)
            XCTAssertNil(controller.curiosityScene)
        }
    }

    func testForgivingDragMatchAndMismatchZeroFailReset() {
        // Drop within 44pt snap margin above fire truck scene
        let snapPoint = CGPoint(x: 100, y: 62) // 38pt outside top edge (<= 44pt)
        controller.beginDrag(.fireTruck)
        controller.updateDrag(offset: CGSize(width: 0, height: -200))
        let matched = controller.endDrag(.fireTruck, dropPoint: snapPoint, sceneFrames: sceneFrames)
        XCTAssertTrue(matched)
        XCTAssertTrue(controller.isMatched(.fireTruck))
        XCTAssertNil(controller.draggingVehicle)
        XCTAssertEqual(controller.dragOffset, .zero)
        XCTAssertTrue(audio.playedCues.contains(.matchSnap))
        XCTAssertTrue(audio.playedCues.contains(.fireTruckWeeWoo))

        // Drop tractor onto ferry scene (mismatch) -> zero fail, gentle glide back
        audio.playedCues.removeAll()
        controller.beginDrag(.tractor)
        let mismatched = controller.endDrag(
            .tractor,
            dropPoint: CGPoint(x: 160, y: 390),
            sceneFrames: sceneFrames
        )
        XCTAssertFalse(mismatched)
        XCTAssertFalse(controller.isMatched(.tractor))
        XCTAssertTrue(audio.playedCues.contains(.gentleGlideBack))
        XCTAssertNil(controller.draggingVehicle)
    }

    func testTapVehicleThenTapSceneMatchAndMismatch() {
        controller.tapParkedVehicle(.tractor)
        audio.playedCues.removeAll()

        // Mismatch tap clears selection calmly with gentleGlideBack
        let mismatch = controller.tapDestinationScene(.ferry)
        XCTAssertFalse(mismatch)
        XCTAssertNil(controller.selectedVehicle)
        XCTAssertTrue(audio.playedCues.contains(.gentleGlideBack))

        // Matching tap drives tractor to farm field
        controller.tapParkedVehicle(.tractor)
        audio.playedCues.removeAll()
        let match = controller.tapDestinationScene(.tractor)
        XCTAssertTrue(match)
        XCTAssertTrue(controller.isMatched(.tractor))
        XCTAssertEqual(controller.tractorActionProgress, 1.0)
        XCTAssertTrue(audio.playedCues.contains(.tractorChug))
    }

    func testFerryAtFarBankTogglesOnReTriggerWithoutTeleporting() async {
        controller.tapParkedVehicle(.ferry)
        XCTAssertTrue(controller.tapDestinationScene(.ferry))
        XCTAssertTrue(controller.ferryAtFarBank)

        try? await Task.sleep(nanoseconds: 25_000_000)
        XCTAssertFalse(controller.ferrySailing)

        // Re-trigger sails back to near bank
        controller.reTriggerMatchedVehicle(.ferry)
        XCTAssertFalse(controller.ferryAtFarBank)
        XCTAssertTrue(controller.ferrySailing)

        try? await Task.sleep(nanoseconds: 25_000_000)
        XCTAssertFalse(controller.ferrySailing)

        // Re-trigger again sails back to far bank
        controller.reTriggerMatchedVehicle(.ferry)
        XCTAssertTrue(controller.ferryAtFarBank)
    }

    func testCompletingAllThreeTriggersCalmChordBlossomsAndPlayAgainReshuffle() async {
        for kind in VehicleJobKind.allCases {
            controller.tapParkedVehicle(kind)
            XCTAssertTrue(controller.tapDestinationScene(kind))
        }

        try? await Task.sleep(nanoseconds: 50_000_000)
        XCTAssertTrue(controller.isBoardComplete)
        XCTAssertTrue(controller.showPlayAgainButton)
        XCTAssertEqual(controller.roundsCompleted, 1)
        XCTAssertTrue(controller.campfireExtinguished)
        XCTAssertTrue(controller.tractorHarvested)
        XCTAssertTrue(audio.playedCues.contains(.fireTruckWeeWoo))
        XCTAssertTrue(audio.playedCues.contains(.tractorChug))
        XCTAssertTrue(audio.playedCues.contains(.ferryHorn))
        XCTAssertTrue(audio.playedCues.contains(.boardCompleteChime))

        // Blossoms settle calmly
        try? await Task.sleep(nanoseconds: 25_000_000)
        XCTAssertFalse(controller.showCompletionBlossoms)

        // Play again resets cleanly and keeps parking order shuffled
        controller.tapPlayAgain()
        XCTAssertFalse(controller.isBoardComplete)
        XCTAssertFalse(controller.showPlayAgainButton)
        XCTAssertFalse(controller.campfireExtinguished)
        XCTAssertFalse(controller.tractorHarvested)
        XCTAssertFalse(controller.ferryAtFarBank)
        XCTAssertNotEqual(controller.parkingOrder, VehicleJobBoard.starterBoard.pairs.map(\.kind))
    }

    func testOnPauseSettlesInFlightMatchAndStopsAudio() {
        controller.beginDrag(.fireTruck)
        controller.updateDrag(offset: CGSize(width: 12, height: -40))
        _ = controller.endDrag(.fireTruck, dropPoint: CGPoint(x: 120, y: 140), sceneFrames: sceneFrames)
        XCTAssertNotNil(controller.inFlightMatchVehicle)

        controller.beginDrag(.tractor)
        controller.updateDrag(offset: CGSize(width: 24, height: -20))
        controller.onPause()

        XCTAssertTrue(controller.isPaused)
        XCTAssertNil(controller.draggingVehicle)
        XCTAssertEqual(controller.dragOffset, .zero)
        XCTAssertNil(controller.selectedVehicle)
        XCTAssertNil(controller.inFlightMatchVehicle)
        XCTAssertTrue(controller.campfireExtinguished)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCalls, 1)

        controller.onExit()
        XCTAssertGreaterThanOrEqual(audio.stopAllCalls, 2)
    }

    func testOnResetReshufflesAndClearsState() {
        controller.tapParkedVehicle(.fireTruck)
        _ = controller.tapDestinationScene(.fireTruck)
        XCTAssertTrue(controller.isMatched(.fireTruck))

        controller.onReset()
        XCTAssertTrue(controller.matchedVehicles.isEmpty)
        XCTAssertNil(controller.selectedVehicle)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertNotEqual(controller.parkingOrder, VehicleJobBoard.starterBoard.pairs.map(\.kind))
    }
}

@MainActor
private final class MockCalmAudioService: CalmAudioService {
    var masterMode: MasterAudioMode = .normalSoft
    var playedCues: [CalmAcousticCue] = []
    var stopAllCalls = 0

    func playLocalSound(named resourceName: String, extension ext: String, in bundle: Bundle, volume: Float) {}

    func playAcousticCue(_ cue: CalmAcousticCue) {
        playedCues.append(cue)
    }

    func fadeOutAndStop(duration: TimeInterval) {
        stopAllCalls += 1
    }

    func stopAllForCurrentGame() {
        stopAllCalls += 1
    }
}

@MainActor
private final class MockCalmHapticService: CalmHapticService {
    var intensities: [CGFloat] = []

    func playSoftImpact(intensity: CGFloat) {
        intensities.append(intensity)
    }
}
