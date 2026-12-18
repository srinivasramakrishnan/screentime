import CoreDesignSystem
import SwiftUI
import XCTest
@testable import MiniGameKit

final class MiniGameKitTests: XCTestCase {

    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testMiniGameStorageNamespaceIsolation() {
        let farmStorage = MiniGameStorage(gameID: "quiet-farm", userDefaults: defaults)
        let forestStorage = MiniGameStorage(gameID: "forest-friends", userDefaults: defaults)

        XCTAssertEqual(farmStorage.namespacedKey("tapCount"), "game.quiet-farm.tapCount")
        XCTAssertEqual(forestStorage.namespacedKey("tapCount"), "game.forest-friends.tapCount")

        farmStorage.set(7, forKey: "tapCount")
        forestStorage.set(3, forKey: "tapCount")

        XCTAssertEqual(farmStorage.value(Int.self, forKey: "tapCount"), 7)
        XCTAssertEqual(forestStorage.value(Int.self, forKey: "tapCount"), 3)

        farmStorage.removeAll()
        XCTAssertNil(farmStorage.value(Int.self, forKey: "tapCount"))
        XCTAssertEqual(forestStorage.value(Int.self, forKey: "tapCount"), 3)
    }

    func testMiniGameStorageCorruptDataResilience() {
        let storage = MiniGameStorage(gameID: "quiet-farm", userDefaults: defaults)
        let rawKey = storage.namespacedKey("favoriteAnimal")
        defaults.set(Data([0xFF, 0x00, 0xDE, 0xAD, 0xBE, 0xEF]), forKey: rawKey)

        // Decoding corrupt bytes must safely return nil or fallback default, never throw/crash.
        XCTAssertNil(storage.value(String.self, forKey: "favoriteAnimal"))
        XCTAssertEqual(storage.value(String.self, forKey: "favoriteAnimal", default: "sheep"), "sheep")

        // Type mismatch must also safely return fallback default.
        storage.set(42, forKey: "favoriteAnimal")
        XCTAssertEqual(storage.value(String.self, forKey: "favoriteAnimal", default: "sheep"), "sheep")
    }

    @MainActor
    func testLazyMakeSessionInstantiation() {
        let module = SpyMiniGameModule()
        // Reading descriptor metadata must never instantiate the game session.
        XCTAssertEqual(module.descriptor.id, "spy-game")
        XCTAssertEqual(module.makeSessionCallCount, 0)

        let context = MiniGameContext(
            audio: SpyAudioService(),
            haptics: SpyHapticService(),
            storage: MiniGameStorage(gameID: module.descriptor.id, userDefaults: defaults),
            requestExit: {}
        )

        let session = module.makeSession(context: context)
        XCTAssertEqual(module.makeSessionCallCount, 1)
        XCTAssertNotNil(session.lifecycle)
    }

    @MainActor
    func testLifecycleOrderingAndTeardown() {
        let module = SpyMiniGameModule()
        let audio = SpyAudioService()
        let context = MiniGameContext(
            audio: audio,
            haptics: SpyHapticService(),
            storage: MiniGameStorage(gameID: module.descriptor.id, userDefaults: defaults),
            requestExit: {}
        )

        let session = module.makeSession(context: context)
        guard let lifecycle = session.lifecycle as? SpyLifecycle else {
            return XCTFail("Expected SpyLifecycle")
        }

        lifecycle.onEnter()
        lifecycle.onPause()
        lifecycle.onResume()
        lifecycle.onExit()
        audio.stopAllForCurrentGame()

        XCTAssertEqual(lifecycle.events, ["enter", "pause", "resume", "exit"])
        XCTAssertTrue(lifecycle.isTornDown)
        XCTAssertEqual(audio.stopAllCount, 1)
    }
}

// MARK: - Test Doubles

@MainActor
private final class SpyLifecycle: MiniGameLifecycle {
    var events: [String] = []
    var isTornDown = false

    func onEnter() { events.append("enter") }
    func onPause() { events.append("pause") }
    func onResume() { events.append("resume") }
    func onExit() {
        events.append("exit")
        isTornDown = true
    }
}

private final class SpyMiniGameModule: MiniGameModule, @unchecked Sendable {
    var makeSessionCallCount = 0

    let descriptor = MiniGameDescriptor(
        id: "spy-game",
        title: "Spy Game",
        parentDescription: "Verification stub for unit tests.",
        developmentalDomains: [.causeAndEffect],
        tileTint: .sage
    )

    @MainActor
    func tileArtwork() -> AnyView {
        AnyView(EmptyView())
    }

    @MainActor
    func makeSession(context: MiniGameContext) -> MiniGameSession {
        makeSessionCallCount += 1
        return MiniGameSession(rootView: AnyView(EmptyView()), lifecycle: SpyLifecycle())
    }
}

@MainActor
private final class SpyAudioService: CalmAudioService {
    var masterMode: MasterAudioMode = .normalSoft
    var stopAllCount = 0

    func playLocalSound(named resourceName: String, extension ext: String, in bundle: Bundle, volume: Float) {}
    func fadeOutAndStop(duration: TimeInterval) { stopAllCount += 1 }
    func stopAllForCurrentGame() { stopAllCount += 1 }
}

@MainActor
private final class SpyHapticService: CalmHapticService {
    func playSoftImpact(intensity: CGFloat) {}
}
