import Foundation
import MiniGameKit
import XCTest
@testable import ForestFriends

@MainActor
final class ForestFriendsTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: ForestFriendsController!

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.forestfriends.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "forest-friends", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        controller = ForestFriendsController(context: context)
    }

    override func tearDown() {
        controller.onExit()
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testModuleDescriptorMetadata() {
        let module = ForestFriendsModule()
        XCTAssertEqual(module.descriptor.id, "forest-friends")
        XCTAssertEqual(module.descriptor.title, "Forest Friends")
        XCTAssertEqual(module.descriptor.tileTint, .sage)
        XCTAssertTrue(module.descriptor.isEnabled)
        XCTAssertTrue(module.descriptor.developmentalDomains.contains(.causeAndEffect))
        XCTAssertTrue(module.descriptor.developmentalDomains.contains(.earlyCounting))
        XCTAssertTrue(module.descriptor.developmentalDomains.contains(.spatialAndFineMotor))
    }

    func testPeekABooHabitatDiscoveryToggles() {
        // Fox behind curved ferns: rustle + foxYip + twitch on reveal
        XCTAssertFalse(controller.isFoxRevealed)
        controller.tapFoxBush()
        XCTAssertTrue(controller.isFoxRevealed)
        XCTAssertTrue(controller.isFoxTwitching)
        XCTAssertTrue(audio.playedCues.contains(.leafRustle))
        XCTAssertEqual(audio.playedCues.last, .foxYip)
        controller.tapFoxBush()
        XCTAssertFalse(controller.isFoxRevealed)
        XCTAssertFalse(controller.isFoxTwitching)
        XCTAssertEqual(audio.playedCues.last, .leafRustle)

        // Bear in oak tree hollow: bearHum + wave on reveal
        XCTAssertFalse(controller.isBearRevealed)
        controller.tapBearTrunk()
        XCTAssertTrue(controller.isBearRevealed)
        XCTAssertTrue(controller.isBearWaving)
        XCTAssertEqual(audio.playedCues.last, .bearHum)
        controller.tapBearTrunk()
        XCTAssertFalse(controller.isBearRevealed)
        XCTAssertFalse(controller.isBearWaving)

        // Deer beside mossy boulder: deerChime + bow on reveal
        XCTAssertFalse(controller.isDeerRevealed)
        controller.tapDeerRock()
        XCTAssertTrue(controller.isDeerRevealed)
        XCTAssertTrue(controller.isDeerBowing)
        XCTAssertEqual(audio.playedCues.last, .deerChime)
        controller.tapDeerRock()
        XCTAssertFalse(controller.isDeerRevealed)
        XCTAssertFalse(controller.isDeerBowing)
    }

    func testOwlDaytimeBlinkAndRapidTapCoalescing() {
        XCTAssertFalse(controller.isOwlAwake)
        controller.tapOwl()
        XCTAssertTrue(controller.isOwlAwake)
        XCTAssertEqual(audio.playedCues.last, .owlHoot)
        XCTAssertTrue(controller.hasPendingTasks)

        // Rapid taps coalesce cleanly without crash or runaway tasks
        controller.tapOwl()
        controller.tapOwl()
        XCTAssertTrue(controller.isOwlAwake)
    }

    func testChunkyAcornTapAndDragForagingWithManualResetOnly() {
        XCTAssertTrue(controller.collectedAcorns.isEmpty)
        XCTAssertFalse(controller.allAcornsCollected)
        XCTAssertGreaterThanOrEqual(ForestFriendsController.acornSnapTolerance, 36)

        // Acorn 0: Drag and drop outside target glides back calmly (zero fail state)
        controller.beginDraggingAcorn(id: 0)
        XCTAssertEqual(controller.draggingAcornID, 0)
        controller.endDraggingAcorn(id: 0, withinBasketTarget: false)
        XCTAssertNil(controller.draggingAcornID)
        XCTAssertFalse(controller.collectedAcorns.contains(0))
        XCTAssertEqual(audio.playedCues.last, .gentleGlideBack)

        // Acorn 0: Drag and drop onto squirrel/basket feeds squirrel
        controller.beginDraggingAcorn(id: 0)
        controller.endDraggingAcorn(id: 0, withinBasketTarget: true)
        XCTAssertNil(controller.draggingAcornID)
        XCTAssertTrue(controller.collectedAcorns.contains(0))
        XCTAssertTrue(controller.isSquirrelNibbling)
        XCTAssertTrue(audio.playedCues.contains(.munchCrunch))
        XCTAssertEqual(audio.playedCues.last, .squirrelChirp)

        // Acorns 1 & 2: Tap-to-feed also works cleanly
        controller.tapAcorn(id: 1)
        controller.tapAcorn(id: 2)
        XCTAssertTrue(controller.allAcornsCollected)
        XCTAssertEqual(controller.collectedAcorns.count, 3)

        // Must NOT auto-reset when full
        XCTAssertEqual(controller.collectedAcorns.count, 3)

        // Manual tap on full basket/squirrel calmly drops 3 fresh acorns
        controller.tapSquirrelOrBasket()
        XCTAssertTrue(controller.collectedAcorns.isEmpty)
        XCTAssertFalse(controller.allAcornsCollected)
        XCTAssertEqual(audio.playedCues.last, .acornDrop)
    }

    func testSunMoonTwilightToggleAndTapOnlyFireflies() {
        // Fireflies are inactive during daytime
        XCTAssertFalse(controller.isTwilight)
        controller.tapFirefly(id: 0)
        XCTAssertTrue(controller.glowingFireflies.isEmpty)

        // Tap Sun -> Cozy Twilight
        controller.toggleSkyMode()
        XCTAssertTrue(controller.isTwilight)
        XCTAssertTrue(controller.isOwlAwake)
        XCTAssertTrue(controller.isOwlSpreadingWings)
        XCTAssertTrue(audio.playedCues.contains(.dayTwilightShift))
        XCTAssertEqual(audio.playedCues.last, .owlHoot)

        // Tapping Owl in Twilight spreads wings and hoots
        controller.tapOwl()
        XCTAssertTrue(controller.isOwlAwake)
        XCTAssertTrue(controller.isOwlSpreadingWings)

        // Tapping sleeping daytime friends produces cozy snuggle without toggling daytime reveal
        XCTAssertFalse(controller.isFoxRevealed)
        controller.tapFoxBush()
        XCTAssertFalse(controller.isFoxRevealed)
        XCTAssertTrue(controller.isFoxTwitching)

        // Fireflies are 100% static until tapped in Twilight
        XCTAssertTrue(controller.glowingFireflies.isEmpty)
        controller.tapFirefly(id: 0)
        XCTAssertTrue(controller.glowingFireflies.contains(0))
        XCTAssertEqual(audio.playedCues.last, .fireflyChime)

        // Tap Moon -> Morning Daylight restores Owl to rest and clears fireflies
        controller.toggleSkyMode()
        XCTAssertFalse(controller.isTwilight)
        XCTAssertFalse(controller.isOwlAwake)
        XCTAssertFalse(controller.isOwlSpreadingWings)
        XCTAssertTrue(controller.glowingFireflies.isEmpty)
        XCTAssertEqual(audio.playedCues.last, .dayTwilightShift)
    }

    func testOnPauseAndOnExitCleanTeardown() {
        controller.tapOwl()
        controller.tapFoxBush()
        controller.beginDraggingAcorn(id: 0)
        XCTAssertEqual(controller.draggingAcornID, 0)
        XCTAssertTrue(controller.hasPendingTasks)

        // onPause cancels active drag, stops audio, cancels tasks, and blocks interactions
        controller.onPause()
        XCTAssertTrue(controller.isPaused)
        XCTAssertNil(controller.draggingAcornID)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 1)

        controller.tapBearTrunk()
        XCTAssertFalse(controller.isBearRevealed)

        // onResume re-enables interactions
        controller.onResume()
        XCTAssertFalse(controller.isPaused)
        controller.toggleSkyMode()
        controller.tapFirefly(id: 1)
        XCTAssertTrue(controller.isTwilight)
        XCTAssertTrue(controller.glowingFireflies.contains(1))

        // onExit resets all state and silences audio
        controller.onExit()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertFalse(controller.isTwilight)
        XCTAssertFalse(controller.isOwlAwake)
        XCTAssertFalse(controller.isFoxRevealed)
        XCTAssertTrue(controller.collectedAcorns.isEmpty)
        XCTAssertTrue(controller.glowingFireflies.isEmpty)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 2)
    }

    func testMuteParityAndStorageIsolation() {
        audio.masterMode = .muted
        let siblingStorage = MiniGameStorage(gameID: "quiet-farm", userDefaults: defaults)
        siblingStorage.set("safe", forKey: "sentinel")

        controller.tapBearTrunk()
        controller.tapAcorn(id: 1)
        controller.toggleSkyMode()
        controller.tapFirefly(id: 0)

        XCTAssertTrue(controller.isBearRevealed)
        XCTAssertTrue(controller.collectedAcorns.contains(1))
        XCTAssertTrue(controller.isTwilight)
        XCTAssertTrue(controller.glowingFireflies.contains(0))
        XCTAssertTrue(audio.playedCues.isEmpty)
        XCTAssertEqual(siblingStorage.value(String.self, forKey: "sentinel"), "safe")
        XCTAssertNotNil(defaults.data(forKey: "game.forest-friends.lastDiscoveredHabitat"))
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
