import CoreDesignSystem
import Foundation
import MiniGameKit
@testable import ReusableStickerSandbox
import XCTest

final class ReusableStickerSandboxTests: XCTestCase {
    private var testSuiteName: String!
    private var userDefaults: UserDefaults!
    private var storage: MiniGameStorage!

    override func setUp() {
        super.setUp()
        testSuiteName = "com.calmplay.tests.reusable-sticker-sandbox.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: testSuiteName)
        userDefaults.removePersistentDomain(forName: testSuiteName)
        storage = MiniGameStorage(gameID: "reusable-sticker-sandbox", userDefaults: userDefaults)
    }

    override func tearDown() {
        if let suite = testSuiteName {
            userDefaults?.removePersistentDomain(forName: suite)
        }
        storage = nil
        userDefaults = nil
        testSuiteName = nil
        super.tearDown()
    }

    // MARK: - Module Metadata

    func testModuleDescriptorMetadata() {
        let module = ReusableStickerSandboxModule()
        let desc = module.descriptor
        XCTAssertEqual(desc.id, "reusable-sticker-sandbox")
        XCTAssertEqual(desc.title, "Sticker Box")
        XCTAssertEqual(desc.tileTint, .ochre)
        XCTAssertTrue(desc.isEnabled)
        XCTAssertEqual(desc.developmentalDomains, [.calmImagination, .spatialAndFineMotor, .causeAndEffect])
    }

    // MARK: - 20 Stickers Cast Contract (Cues, Animations, Categories, Scales)

    func testTwentyStickersCountAndCategories() {
        XCTAssertEqual(StickerKind.allCases.count, 20)
        XCTAssertEqual(StickerCategory.animals.stickers.count, 8)
        XCTAssertEqual(StickerCategory.food.stickers.count, 4)
        XCTAssertEqual(StickerCategory.vehicles.stickers.count, 4)
        XCTAssertEqual(StickerCategory.shapes.stickers.count, 4)
        XCTAssertEqual(StickerBackdrop.allCases, [.farm, .forest, .beach, .kitchen])
    }

    func testAllTwentyStickerAcousticCues() {
        let expected: [StickerKind: CalmAcousticCue] = [
            .cow: .cowLow,
            .sheep: .sheepSoft,
            .hen: .henCluck,
            .chick: .chickPeep,
            .fox: .foxYip,
            .owl: .owlHoot,
            .bear: .bearHum,
            .frog: .rabbitHop,
            .strawberry: .munchCrunch,
            .blueberry: .marimbaG4,
            .acorn: .acornDrop,
            .milkPail: .milkPour,
            .tractor: .tractorRoll,
            .sailboat: .waterSplash,
            .caterpillar: .marimbaE4,
            .ferry: .marimbaD4,
            .butterfly: .marimbaA4,
            .pumpkin: .marimbaC4,
            .starBlock: .marimbaC5,
            .blossom: .deerChime
        ]
        XCTAssertEqual(expected.count, 20)
        for (kind, cue) in expected {
            XCTAssertEqual(kind.acousticCue, cue, "Unexpected cue for \(kind.rawValue)")
        }
    }

    func testAllTwentyStickerTapAnimationsAndScales() {
        XCTAssertEqual(StickerKind.frog.tapAnimation, .hop)
        XCTAssertEqual(StickerKind.chick.tapAnimation, .hop)
        XCTAssertEqual(StickerKind.cow.tapAnimation, .hop)
        XCTAssertEqual(StickerKind.fox.tapAnimation, .hop)
        XCTAssertEqual(StickerKind.butterfly.tapAnimation, .hop)

        XCTAssertEqual(StickerKind.sheep.tapAnimation, .wiggle)
        XCTAssertEqual(StickerKind.bear.tapAnimation, .wiggle)
        XCTAssertEqual(StickerKind.hen.tapAnimation, .wiggle)
        XCTAssertEqual(StickerKind.tractor.tapAnimation, .wiggle)
        XCTAssertEqual(StickerKind.pumpkin.tapAnimation, .wiggle)
        XCTAssertEqual(StickerKind.strawberry.tapAnimation, .wiggle)

        XCTAssertEqual(StickerKind.starBlock.tapAnimation, .spin)
        XCTAssertEqual(StickerKind.acorn.tapAnimation, .spin)
        XCTAssertEqual(StickerKind.blueberry.tapAnimation, .spin)

        XCTAssertEqual(StickerKind.owl.tapAnimation, .bob)
        XCTAssertEqual(StickerKind.sailboat.tapAnimation, .bob)
        XCTAssertEqual(StickerKind.caterpillar.tapAnimation, .bob)
        XCTAssertEqual(StickerKind.milkPail.tapAnimation, .bob)
        XCTAssertEqual(StickerKind.blossom.tapAnimation, .bob)
        XCTAssertEqual(StickerKind.ferry.tapAnimation, .bob)

        // Every tap animation settles within <= 550ms (<= 600ms guardrail)
        for anim in [StickerTapAnimation.hop, .wiggle, .spin, .bob] {
            XCTAssertLessThanOrEqual(anim.durationSeconds, 0.55)
        }

        // Natural relative scales
        XCTAssertEqual(StickerKind.cow.relativeScale, 1.15)
        XCTAssertEqual(StickerKind.tractor.relativeScale, 1.15)
        XCTAssertEqual(StickerKind.bear.relativeScale, 1.15)
        XCTAssertEqual(StickerKind.sheep.relativeScale, 1.0)
        XCTAssertEqual(StickerKind.owl.relativeScale, 1.0)
        XCTAssertEqual(StickerKind.sailboat.relativeScale, 1.0)
        XCTAssertEqual(StickerKind.chick.relativeScale, 0.78)
        XCTAssertEqual(StickerKind.strawberry.relativeScale, 0.78)
        XCTAssertEqual(StickerKind.blueberry.relativeScale, 0.78)
        XCTAssertEqual(StickerKind.acorn.relativeScale, 0.78)
    }

    // MARK: - Placement, Tap-to-Stamp, Cap, Z-Order, Dismiss

    func testPlaceAndClampNormalizedCoordinates() {
        var state = ReusableStickerSandboxState()
        let result = state.placeSticker(.cow, normalizedX: -0.5, normalizedY: 1.8)
        XCTAssertNil(result.evicted)
        XCTAssertEqual(result.placed.normalizedX, 0.0)
        XCTAssertEqual(result.placed.normalizedY, 1.0)
        XCTAssertEqual(state.placedStickers.count, 1)
    }

    func testTapToStampFallbackSpreadsPositions() {
        var state = ReusableStickerSandboxState()
        let first = state.stampSticker(nearCenter: .sheep).placed
        let second = state.stampSticker(nearCenter: .chick).placed
        XCTAssertEqual(state.placedStickers.count, 2)
        XCTAssertNotEqual(first.normalizedX, second.normalizedX)
    }

    func testTwentyFourStickerCapEvictsOldestFIFO() {
        var state = ReusableStickerSandboxState()
        var firstID: UUID?
        for i in 0..<24 {
            let res = state.placeSticker(.strawberry, normalizedX: Double(i) / 24.0, normalizedY: 0.5)
            if i == 0 { firstID = res.placed.id }
            XCTAssertNil(res.evicted)
        }
        XCTAssertEqual(state.placedStickers.count, 24)

        let overflow = state.placeSticker(.cow, normalizedX: 0.5, normalizedY: 0.5)
        XCTAssertEqual(state.placedStickers.count, 24)
        XCTAssertEqual(overflow.evicted?.id, firstID)
        XCTAssertEqual(state.placedStickers.last?.kind, .cow)
    }

    func testSwitchBackdropPreservesPlacedStickers() {
        var state = ReusableStickerSandboxState()
        let cow = state.placeSticker(.cow, normalizedX: 0.3, normalizedY: 0.6).placed
        let tractor = state.placeSticker(.tractor, normalizedX: 0.7, normalizedY: 0.5).placed

        state.switchBackdrop(to: .kitchen)
        XCTAssertEqual(state.backdrop, .kitchen)
        XCTAssertEqual(state.placedStickers, [cow, tractor])

        state.switchBackdrop(to: .beach)
        XCTAssertEqual(state.backdrop, .beach)
        XCTAssertEqual(state.placedStickers, [cow, tractor])
    }

    func testMoveStickerAndBringToFrontZOrder() {
        var state = ReusableStickerSandboxState()
        let a = state.placeSticker(.fox, normalizedX: 0.2, normalizedY: 0.3).placed
        let b = state.placeSticker(.owl, normalizedX: 0.5, normalizedY: 0.5).placed

        state.moveSticker(id: a.id, toNormalizedX: 0.8, y: 0.7, bringToFront: true)
        XCTAssertEqual(state.placedStickers.map(\.id), [b.id, a.id])
        XCTAssertEqual(state.placedStickers.last?.normalizedX, 0.8)
        XCTAssertEqual(state.placedStickers.last?.normalizedY, 0.7)

        state.bringToFront(id: b.id)
        XCTAssertEqual(state.placedStickers.map(\.id), [a.id, b.id])
    }

    func testDeepenedDismissZoneThreshold() {
        let trayTopY: CGFloat = 600
        XCTAssertFalse(ReusableStickerSandboxState.isInDismissZone(stickerCenterY: 599, trayTopY: trayTopY))
        XCTAssertFalse(ReusableStickerSandboxState.isInDismissZone(stickerCenterY: 600, trayTopY: trayTopY))
        XCTAssertFalse(ReusableStickerSandboxState.isInDismissZone(stickerCenterY: 619, trayTopY: trayTopY))
        XCTAssertTrue(ReusableStickerSandboxState.isInDismissZone(stickerCenterY: 620, trayTopY: trayTopY))
        XCTAssertTrue(ReusableStickerSandboxState.isInDismissZone(stickerCenterY: 680, trayTopY: trayTopY))
    }

    // MARK: - Shutter Cooldown & Gallery Persistence

    func testShutterCooldownDebouncesRapidTaps() {
        var state = ReusableStickerSandboxState()
        let t0 = Date(timeIntervalSince1970: 1_000)
        XCTAssertNotNil(state.captureSnapshot(at: t0))
        XCTAssertNil(state.captureSnapshot(at: t0.addingTimeInterval(0.15)))
        XCTAssertNil(state.captureSnapshot(at: t0.addingTimeInterval(0.39)))
        XCTAssertNotNil(state.captureSnapshot(at: t0.addingTimeInterval(0.40)))
        XCTAssertEqual(state.gallery.count, 2)
    }

    func testGalleryTwelveSnapshotCapTrimsOldest() {
        var state = ReusableStickerSandboxState()
        var firstID: UUID?
        let start = Date(timeIntervalSince1970: 2_000)
        for i in 0..<14 {
            let id = UUID()
            if i == 0 { firstID = id }
            state.placeSticker(.starBlock, normalizedX: 0.5, normalizedY: 0.5)
            let snap = state.captureSnapshot(at: start.addingTimeInterval(Double(i)), id: id)
            XCTAssertNotNil(snap)
        }
        XCTAssertEqual(state.gallery.count, 12)
        XCTAssertFalse(state.gallery.contains { $0.id == firstID })
    }

    func testGalleryPersistenceRoundTripAndLoadDelete() {
        var state = ReusableStickerSandboxState()
        state.switchBackdrop(to: .forest)
        state.placeSticker(.fox, normalizedX: 0.25, normalizedY: 0.75)
        let saved = state.captureSnapshot(at: Date(timeIntervalSince1970: 3_000))!
        state.saveGallery(to: storage)

        let loaded = ReusableStickerSandboxState.loadGallery(from: storage)
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.id, saved.id)
        XCTAssertEqual(loaded.first?.backdropID, "forest")
        XCTAssertEqual(loaded.first?.stickers.first?.stickerID, "fox")

        state.resetCanvas()
        XCTAssertEqual(state.backdrop, .farm)
        XCTAssertTrue(state.placedStickers.isEmpty)

        XCTAssertTrue(state.loadSnapshot(loaded[0]))
        XCTAssertEqual(state.backdrop, .forest)
        XCTAssertEqual(state.placedStickers.count, 1)
        XCTAssertEqual(state.placedStickers.first?.kind, .fox)

        state.deleteSnapshot(id: saved.id)
        state.saveGallery(to: storage)
        XCTAssertTrue(ReusableStickerSandboxState.loadGallery(from: storage).isEmpty)
    }

    func testGalleryLossyDecodingSkipsUnknownStickerAndBackdropIDs() {
        let validSnap = StickerSnapshot(
            schemaVersion: 1,
            backdropID: "beach",
            stickers: [
                SavedStickerRecord(stickerID: "sailboat", x: 0.4, y: 0.5),
                SavedStickerRecord(stickerID: "retired-unicorn", x: 0.7, y: 0.2)
            ],
            createdAt: Date(timeIntervalSince1970: 4_000)
        )
        let unknownBackdropSnap = StickerSnapshot(
            schemaVersion: 1,
            backdropID: "mars",
            stickers: [SavedStickerRecord(stickerID: "cow", x: 0.5, y: 0.5)],
            createdAt: Date(timeIntervalSince1970: 4_010)
        )
        let envelope = StickerGalleryStoreEnvelope(schemaVersion: 1, snapshots: [validSnap, unknownBackdropSnap])
        storage.set(envelope, forKey: ReusableStickerSandboxState.storageKey)

        let loaded = ReusableStickerSandboxState.loadGallery(from: storage)
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded[0].backdropID, "beach")
        XCTAssertEqual(loaded[0].stickers.map(\.stickerID), ["sailboat"])
    }

    func testGalleryCorruptPayloadAndWrongSchemaSafelyReturnEmpty() {
        userDefaults.set(Data("{not valid json".utf8), forKey: storage.namespacedKey(ReusableStickerSandboxState.storageKey))
        XCTAssertTrue(ReusableStickerSandboxState.loadGallery(from: storage).isEmpty)

        let wrongSchema = StickerGalleryStoreEnvelope(schemaVersion: 99, snapshots: [])
        storage.set(wrongSchema, forKey: ReusableStickerSandboxState.storageKey)
        XCTAssertTrue(ReusableStickerSandboxState.loadGallery(from: storage).isEmpty)
    }

    // MARK: - Controller & Lifecycle

    @MainActor
    func testControllerLifecycleAndAudioCues() {
        let audio = SpyAudioService()
        let haptics = SpyHapticService()
        let context = MiniGameContext(audio: audio, haptics: haptics, storage: storage, requestExit: {})
        let controller = ReusableStickerSandboxController(context: context)

        controller.onEnter()
        controller.switchBackdrop(to: .beach)
        XCTAssertEqual(audio.playedCues.last, .leafRustle)

        controller.stampSticker(.frog, reduceMotion: false)
        XCTAssertEqual(audio.playedCues.last, .rabbitHop)
        XCTAssertEqual(controller.state.placedStickers.count, 1)

        controller.captureSnapshot(reduceMotion: true, now: Date(timeIntervalSince1970: 5_000))
        XCTAssertEqual(audio.playedCues.last, .woodblockTap)
        XCTAssertEqual(controller.state.gallery.count, 1)

        controller.onPause()
        XCTAssertGreaterThanOrEqual(audio.stopCount, 1)

        controller.onResume()
        XCTAssertEqual(controller.state.placedStickers.count, 1)

        let placedID = controller.state.placedStickers[0].id
        controller.dismissSticker(id: placedID)
        XCTAssertTrue(controller.state.placedStickers.isEmpty)
        XCTAssertEqual(audio.playedCues.last, .leafRustle)

        controller.onReset()
        XCTAssertEqual(controller.state.backdrop, .farm)
        XCTAssertTrue(controller.state.placedStickers.isEmpty)
        // Saved gallery stays preserved across canvas reset
        XCTAssertEqual(controller.state.gallery.count, 1)

        controller.onExit()
        XCTAssertGreaterThanOrEqual(audio.stopCount, 3)
    }
}

// MARK: - Test Doubles

@MainActor
private final class SpyAudioService: CalmAudioService {
    var masterMode: MasterAudioMode = .normalSoft
    var playedCues: [CalmAcousticCue] = []
    var stopCount: Int = 0

    func playLocalSound(named resourceName: String, extension ext: String, in bundle: Bundle, volume: Float) {}

    func playAcousticCue(_ cue: CalmAcousticCue) {
        playedCues.append(cue)
    }

    func fadeOutAndStop(duration: TimeInterval) {
        stopCount += 1
    }

    func stopAllForCurrentGame() {
        stopCount += 1
    }
}

@MainActor
private final class SpyHapticService: CalmHapticService {
    var intensities: [CGFloat] = []

    func playSoftImpact(intensity: CGFloat) {
        intensities.append(intensity)
    }
}
