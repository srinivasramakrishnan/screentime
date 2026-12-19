import CoreDesignSystem
import CoreGraphics
import Foundation
import MiniGameKit
import XCTest
@testable import WeatherDressUpCloset

@MainActor
final class WeatherDressUpClosetTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var audio: MockCalmAudioService!
    private var haptics: MockCalmHapticService!
    private var storage: MiniGameStorage!
    private var controller: WeatherDressUpClosetController!

    private let buddyFrame = CGRect(x: 16, y: 260, width: 171, height: 320)

    private static let fastTimings = WeatherClosetTimings(
        windowPeekNs: 5_000_000,
        reactionDurationNs: 8_000_000,
        umbrellaFlipNs: 3_000_000,
        buddyWaveNs: 5_000_000,
        doorTransitionNs: 5_000_000,
        outdoorArrivalNs: 5_000_000,
        outdoorHotspotNs: 5_000_000
    )

    override func setUp() {
        super.setUp()
        suiteName = "com.srini.calmplay.weathercloset.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        audio = MockCalmAudioService()
        haptics = MockCalmHapticService()
        storage = MiniGameStorage(gameID: "weather-dress-up-closet", userDefaults: defaults)
        let context = MiniGameContext(
            audio: audio,
            haptics: haptics,
            storage: storage,
            requestExit: {}
        )
        controller = WeatherDressUpClosetController(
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
        let module = WeatherDressUpClosetModule()
        XCTAssertEqual(module.descriptor.id, "weather-dress-up-closet")
        XCTAssertEqual(module.descriptor.title, "Weather Closet")
        XCTAssertEqual(module.descriptor.tileTint, .dustySky)
        XCTAssertEqual(
            module.descriptor.developmentalDomains,
            [.causeAndEffect, .spatialAndFineMotor, .calmImagination]
        )
        XCTAssertTrue(module.descriptor.isEnabled)
        XCTAssertFalse(module.descriptor.parentDescription.isEmpty)
    }

    func testAllFourRoundsHaveSixDistinctSlotAlignedItems() {
        XCTAssertEqual(WeatherRound.allCases.count, 4)
        XCTAssertEqual(ClothingItem.allCases.count, 12)

        for round in WeatherRound.allCases {
            let rows = round.closetRows(cycle: 1)
            XCTAssertEqual(rows.count, 3)

            let items = round.closetItems(cycle: 1)
            XCTAssertEqual(items.count, 6)
            XCTAssertEqual(Set(items).count, 6, "Expected 6 distinct items for \(round)")

            for (slot, rowItems) in rows {
                XCTAssertEqual(rowItems.count, 2)
                XCTAssertTrue(rowItems.allSatisfy { $0.slot == slot })
                let matchCount = rowItems.filter { $0.evaluation(for: round).isMatch }.count
                let mismatchCount = rowItems.filter { !$0.evaluation(for: round).isMatch }.count
                XCTAssertEqual(matchCount, 1)
                XCTAssertEqual(mismatchCount, 1)
            }
        }
    }

    func testAllTwelveItemsEvaluateDeterministicallyAcrossFourWeathers() {
        // Rain curated matches & defaults
        XCTAssertEqual(ClothingItem.umbrella.evaluation(for: .rain), .match)
        XCTAssertEqual(ClothingItem.raincoat.evaluation(for: .rain), .match)
        XCTAssertEqual(ClothingItem.rainBoots.evaluation(for: .rain), .match)
        XCTAssertEqual(ClothingItem.sunHat.evaluation(for: .rain), .sillyWeather)
        XCTAssertEqual(ClothingItem.swimsuit.evaluation(for: .rain), .tooCold)
        XCTAssertEqual(ClothingItem.sandals.evaluation(for: .rain), .tooCold)

        // Snow curated matches & defaults
        XCTAssertEqual(ClothingItem.knitBeanie.evaluation(for: .snow), .match)
        XCTAssertEqual(ClothingItem.winterCoat.evaluation(for: .snow), .match)
        XCTAssertEqual(ClothingItem.snowBoots.evaluation(for: .snow), .match)
        XCTAssertEqual(ClothingItem.umbrella.evaluation(for: .snow), .sillyWeather)
        XCTAssertEqual(ClothingItem.swimsuit.evaluation(for: .snow), .tooCold)
        XCTAssertEqual(ClothingItem.sandals.evaluation(for: .snow), .tooCold)

        // Beach curated matches & defaults
        XCTAssertEqual(ClothingItem.sunHat.evaluation(for: .beach), .match)
        XCTAssertEqual(ClothingItem.swimsuit.evaluation(for: .beach), .match)
        XCTAssertEqual(ClothingItem.sandals.evaluation(for: .beach), .match)
        XCTAssertEqual(ClothingItem.umbrella.evaluation(for: .beach), .sillyWeather)
        XCTAssertEqual(ClothingItem.winterCoat.evaluation(for: .beach), .tooHot)
        XCTAssertEqual(ClothingItem.snowBoots.evaluation(for: .beach), .tooHot)

        // Wind curated matches & defaults
        XCTAssertEqual(ClothingItem.pinwheel.evaluation(for: .wind), .match)
        XCTAssertEqual(ClothingItem.windbreaker.evaluation(for: .wind), .match)
        XCTAssertEqual(ClothingItem.trailSneakers.evaluation(for: .wind), .match)
        XCTAssertEqual(ClothingItem.umbrella.evaluation(for: .wind), .sillyWeather)
        XCTAssertEqual(ClothingItem.swimsuit.evaluation(for: .wind), .tooCold)
        XCTAssertEqual(ClothingItem.snowBoots.evaluation(for: .wind), .tooHot)

        // Every single (weather, item) pair produces a valid match strictly for its own weather's slot match
        for round in WeatherRound.allCases {
            for item in ClothingItem.allCases {
                let eval = item.evaluation(for: round)
                if eval == .match {
                    XCTAssertEqual(round.matchingItem(for: item.slot), item)
                } else {
                    XCTAssertNotEqual(round.matchingItem(for: item.slot), item)
                }
            }
        }
    }

    func testMismatchStaysWornWithDistinctReactionAndAudio() {
        // Rain round default mismatches: sunHat (sillyWeather), swimsuit (tooCold)
        XCTAssertTrue(controller.tapClosetItem(.swimsuit))
        XCTAssertEqual(controller.wornItems[.body], .swimsuit)
        XCTAssertEqual(controller.activeReaction, .tooCold)
        XCTAssertEqual(controller.matchingCount, 0)
        XCTAssertFalse(controller.isDoorUnlocked)

        // Move to wind round and test umbrella flip in wind
        controller.tapNextWeather() // snow
        controller.tapNextWeather() // beach
        controller.tapNextWeather() // wind
        XCTAssertEqual(controller.currentRound, .wind)

        XCTAssertTrue(controller.tapClosetItem(.umbrella))
        XCTAssertEqual(controller.wornItems[.topOrHeld], .umbrella)
        XCTAssertEqual(controller.activeReaction, .sillyWeather)
        XCTAssertTrue(controller.isUmbrellaFlippedInWind)
    }

    func testDoorUnlocksAtTwoMatchesAndNeverAutoTransitionsAtThree() async throws {
        XCTAssertFalse(controller.isDoorUnlocked)
        XCTAssertFalse(controller.isDoorAjar)
        XCTAssertFalse(controller.tapDoor())

        // 1 match
        XCTAssertTrue(controller.tapClosetItem(.umbrella))
        XCTAssertEqual(controller.matchingCount, 1)
        XCTAssertFalse(controller.isDoorUnlocked)

        // 2 matches -> unlocked!
        XCTAssertTrue(controller.tapClosetItem(.raincoat))
        XCTAssertEqual(controller.matchingCount, 2)
        XCTAssertTrue(controller.isDoorUnlocked)
        XCTAssertFalse(controller.isDoorAjar)
        XCTAssertEqual(controller.sceneMode, .indoor)

        // 3 matches -> door ajar, still indoors (NEVER auto-transitions!)
        XCTAssertTrue(controller.tapClosetItem(.rainBoots))
        XCTAssertEqual(controller.matchingCount, 3)
        XCTAssertTrue(controller.isDoorUnlocked)
        XCTAssertTrue(controller.isDoorAjar)
        XCTAssertEqual(controller.sceneMode, .indoor)

        // Wait past staggered chime + transition timing to prove chime plays and no auto-jump occurs
        try await Task.sleep(nanoseconds: 160_000_000)
        XCTAssertTrue(audio.playedCues.contains(.boardCompleteChime))
        XCTAssertEqual(controller.sceneMode, .indoor)

        // Child taps Door -> transitions cleanly outdoors
        XCTAssertTrue(controller.tapDoor())
        try await Task.sleep(nanoseconds: 30_000_000)
        XCTAssertEqual(controller.sceneMode, .outdoor)
        XCTAssertEqual(controller.wornItems[.topOrHeld], .umbrella)
        XCTAssertEqual(controller.wornItems[.body], .raincoat)
        XCTAssertEqual(controller.wornItems[.feet], .rainBoots)
    }

    func testForgivingDragSnapAndTapWornToReturn() {
        // Missed drop far from Buddy returns gently
        controller.beginItemDrag(.raincoat)
        controller.updateItemDrag(offset: CGSize(width: -40, height: 10))
        let missed = controller.endItemDrag(
            .raincoat,
            dropPoint: CGPoint(x: 340, y: 500),
            buddyDropFrame: buddyFrame,
            snapMargin: 48
        )
        XCTAssertFalse(missed)
        XCTAssertNil(controller.wornItems[.body])
        XCTAssertNil(controller.draggingItem)
        XCTAssertTrue(audio.playedCues.contains(.gentleGlideBack))

        // Drop 40pt outside Buddy frame snaps magnetically!
        controller.beginItemDrag(.raincoat)
        let snapped = controller.endItemDrag(
            .raincoat,
            dropPoint: CGPoint(x: buddyFrame.maxX + 40, y: buddyFrame.midY),
            buddyDropFrame: buddyFrame,
            snapMargin: 48
        )
        XCTAssertTrue(snapped)
        XCTAssertEqual(controller.wornItems[.body], .raincoat)

        // Tapping worn item directly pops it back to closet
        XCTAssertTrue(controller.tapWornSlot(.body))
        XCTAssertNil(controller.wornItems[.body])
    }

    func testWearAwareOutdoorBuddyTapAndTwoStepDiscoveries() async throws {
        // Enter rain outdoors at 2/3 matching + 1 silly mismatch (sunHat)
        XCTAssertTrue(controller.tapClosetItem(.raincoat))
        XCTAssertTrue(controller.tapClosetItem(.rainBoots))
        XCTAssertTrue(controller.tapClosetItem(.sunHat))
        XCTAssertTrue(controller.isDoorUnlocked)
        XCTAssertTrue(controller.tapDoor())
        try await Task.sleep(nanoseconds: 25_000_000)

        XCTAssertEqual(controller.sceneMode, .outdoor)
        // Buddy tap plays mismatch payoff because sunHat is worn in rain
        controller.tapOutdoorBuddy()
        XCTAssertEqual(controller.outdoorBuddyAnimation, .mismatch(.sillyWeather))

        // Back to closet, swap sunHat -> umbrella
        controller.tapBackToCloset()
        XCTAssertEqual(controller.sceneMode, .indoor)
        XCTAssertTrue(controller.tapClosetItem(.umbrella))
        XCTAssertTrue(controller.tapDoor())
        try await Task.sleep(nanoseconds: 25_000_000)

        controller.tapOutdoorBuddy()
        XCTAssertEqual(controller.outdoorBuddyAnimation, .umbrellaTwirl)

        // 2-step Rain puddle discovery: 0 -> 1 (ripple) -> 2 (duck!) -> 0
        XCTAssertEqual(controller.outdoorDiscoveryStep, 0)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 1)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 2)
        XCTAssertTrue(audio.playedCues.contains(.duckQuack))
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 0)

        // Empty top slot -> cozy wave
        controller.tapBackToCloset()
        XCTAssertTrue(controller.tapWornSlot(.topOrHeld))
        XCTAssertTrue(controller.tapDoor())
        try await Task.sleep(nanoseconds: 25_000_000)
        controller.tapOutdoorBuddy()
        XCTAssertEqual(controller.outdoorBuddyAnimation, .cozyWave)
    }

    func testCycleTwoRotatesMismatches() {
        XCTAssertEqual(controller.cycleIndex, 1)
        let cycle1Rain = controller.closetItems

        // Advance Rain -> Snow -> Beach -> Wind -> Rain (Cycle 2)
        controller.tapNextWeather()
        XCTAssertEqual(controller.currentRound, .snow)
        controller.tapNextWeather()
        XCTAssertEqual(controller.currentRound, .beach)
        controller.tapNextWeather()
        XCTAssertEqual(controller.currentRound, .wind)
        controller.tapNextWeather()
        XCTAssertEqual(controller.currentRound, .rain)
        XCTAssertEqual(controller.cycleIndex, 2)

        let cycle2Rain = controller.closetItems
        XCTAssertEqual(cycle2Rain.count, 6)
        XCTAssertNotEqual(Set(cycle1Rain), Set(cycle2Rain), "Cycle 2 should rotate mismatch items")
    }

    func testLifecyclePauseSettlesMidTransitionAndExitCleansUp() {
        XCTAssertTrue(controller.tapClosetItem(.umbrella))
        XCTAssertTrue(controller.tapClosetItem(.raincoat))
        XCTAssertTrue(controller.tapDoor())
        XCTAssertTrue(controller.isDoorTransitioning)
        XCTAssertTrue(controller.hasPendingTasks)

        controller.onPause()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.isDoorTransitioning)
        XCTAssertEqual(controller.sceneMode, .outdoor)
        XCTAssertFalse(controller.hasPendingTasks)
        XCTAssertGreaterThanOrEqual(audio.stopAllCallCount, 1)

        controller.onResume()
        XCTAssertFalse(controller.isPaused)

        controller.onReset()
        XCTAssertEqual(controller.currentRound, .rain)
        XCTAssertEqual(controller.cycleIndex, 1)
        XCTAssertEqual(controller.sceneMode, .indoor)
        XCTAssertTrue(controller.wornItems.isEmpty)

        controller.onExit()
        XCTAssertTrue(controller.isPaused)
        XCTAssertFalse(controller.hasPendingTasks)
    }

    func testAllClothingTokensMeetCalmSaturationGuardrails() {
        for item in ClothingItem.allCases {
            for token in [item.fillToken, item.trimToken] {
                for hex in [token.lightHex, token.darkHex] {
                    XCTAssertFalse(CalmColors.bannedHexColors.contains(hex.uppercased()))
                    if token.category == .neutral {
                        XCTAssertLessThanOrEqual(
                            CalmColorMath.hsbSaturationPercent(hex: hex),
                            18.0,
                            "Neutral token \(token.name) (\(hex)) exceeds 18% HSB saturation"
                        )
                    } else {
                        XCTAssertLessThanOrEqual(
                            CalmColorMath.hsbSaturationPercent(hex: hex),
                            45.0,
                            "Accent token \(token.name) (\(hex)) exceeds 45% HSB saturation"
                        )
                        XCTAssertLessThanOrEqual(
                            CalmColorMath.hslSaturationPercent(hex: hex),
                            40.0,
                            "Accent token \(token.name) (\(hex)) exceeds 40% HSL saturation"
                        )
                    }
                }
            }
        }
    }

    func testMutedAudioParityEmitsZeroCues() async throws {
        audio.masterMode = .muted
        XCTAssertTrue(controller.tapClosetItem(.umbrella))
        XCTAssertTrue(controller.tapClosetItem(.raincoat))
        XCTAssertTrue(controller.tapClosetItem(.rainBoots))
        XCTAssertTrue(controller.tapDoor())
        try await Task.sleep(nanoseconds: 25_000_000)
        controller.tapOutdoorBuddy()
        controller.tapOutdoorDiscovery()
        controller.tapOutdoorWeatherFeature()
        XCTAssertTrue(audio.playedCues.isEmpty)
        XCTAssertEqual(controller.sceneMode, .outdoor)
        XCTAssertEqual(controller.outdoorDiscoveryStep, 1)
    }

    func testTooHotMismatchAudioAndStaggeredBeachAmbient() async throws {
        controller.tapNextWeather() // snow
        controller.tapNextWeather() // beach
        XCTAssertEqual(controller.currentRound, .beach)

        // Beach ambient cue differentiates from Rain with shimmer marimba tones
        audio.playedCues.removeAll()
        controller.tapWindow()
        try await Task.sleep(nanoseconds: 250_000_000)
        XCTAssertTrue(audio.playedCues.contains(.waterSplash))
        XCTAssertTrue(audio.playedCues.contains(.marimbaC4))
        XCTAssertTrue(audio.playedCues.contains(.marimbaG4))

        // TooHot mismatch emits .woolFluff + .marimbaC4 and stays worn
        audio.playedCues.removeAll()
        XCTAssertTrue(controller.tapClosetItem(.winterCoat))
        XCTAssertEqual(controller.wornItems[.body], .winterCoat)
        XCTAssertEqual(controller.activeReaction, .tooHot)
        XCTAssertTrue(audio.playedCues.contains(.woolFluff))
        XCTAssertTrue(audio.playedCues.contains(.marimbaC4))
    }

    func testSunHatTipPinwheelSpinAndAllRemainingOutdoorDiscoveries() async throws {
        // SNOW 2-step discovery (snow bank -> mini-snowman -> tuck)
        controller.tapNextWeather() // snow
        XCTAssertTrue(controller.tapClosetItem(.knitBeanie))
        XCTAssertTrue(controller.tapClosetItem(.winterCoat))
        XCTAssertTrue(controller.tapDoor())
        try await Task.sleep(nanoseconds: 25_000_000)
        XCTAssertEqual(controller.outdoorDiscoveryStep, 0)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 1)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 2)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 0)

        // BEACH sunHatTip + 2-step shell starfish discovery
        controller.tapNextWeather() // beach
        XCTAssertTrue(controller.tapClosetItem(.sunHat))
        XCTAssertTrue(controller.tapClosetItem(.swimsuit))
        XCTAssertTrue(controller.tapDoor())
        try await Task.sleep(nanoseconds: 25_000_000)
        controller.tapOutdoorBuddy()
        XCTAssertEqual(controller.outdoorBuddyAnimation, .sunHatTip)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 1)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 2)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 0)

        // WIND pinwheelSpin + 2-step birch leaf pile discovery
        controller.tapNextWeather() // wind
        XCTAssertTrue(controller.tapClosetItem(.pinwheel))
        XCTAssertTrue(controller.tapClosetItem(.windbreaker))
        XCTAssertTrue(controller.tapDoor())
        try await Task.sleep(nanoseconds: 25_000_000)
        controller.tapOutdoorBuddy()
        XCTAssertEqual(controller.outdoorBuddyAnimation, .pinwheelSpin)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 1)
        controller.tapOutdoorDiscovery()
        XCTAssertEqual(controller.outdoorDiscoveryStep, 0)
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
