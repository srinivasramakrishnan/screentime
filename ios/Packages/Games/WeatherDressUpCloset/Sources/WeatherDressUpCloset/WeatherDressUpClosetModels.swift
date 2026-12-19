import CoreDesignSystem
import Foundation
import MiniGameKit

// MARK: - Clothing Slots & Evaluations

public enum ClothingSlot: String, CaseIterable, Hashable, Sendable {
    case topOrHeld
    case body
    case feet

    public var accessibilityName: String {
        switch self {
        case .topOrHeld: return "Hat or held item"
        case .body: return "Coat or outfit"
        case .feet: return "Shoes"
        }
    }
}

public enum ClothingEvaluation: Equatable, Hashable, Sendable {
    case match
    case tooHot
    case tooCold
    case sillyWeather

    public var isMatch: Bool {
        self == .match
    }

    public var accessibilityName: String {
        switch self {
        case .match: return "Great match"
        case .tooHot: return "Too hot"
        case .tooCold: return "Too cold"
        case .sillyWeather: return "Silly weather mix"
        }
    }
}

// MARK: - 12 Clothing Items

public enum ClothingItem: String, CaseIterable, Hashable, Sendable {
    // Row 1: Top / Held
    case umbrella
    case knitBeanie
    case sunHat
    case pinwheel

    // Row 2: Body
    case raincoat
    case winterCoat
    case windbreaker
    case swimsuit

    // Row 3: Feet
    case rainBoots
    case snowBoots
    case sandals
    case trailSneakers

    public var slot: ClothingSlot {
        switch self {
        case .umbrella, .knitBeanie, .sunHat, .pinwheel:
            return .topOrHeld
        case .raincoat, .winterCoat, .windbreaker, .swimsuit:
            return .body
        case .rainBoots, .snowBoots, .sandals, .trailSneakers:
            return .feet
        }
    }

    public var accessibilityName: String {
        switch self {
        case .umbrella: return "Umbrella"
        case .knitBeanie: return "Knit Beanie"
        case .sunHat: return "Sun Hat"
        case .pinwheel: return "Pinwheel"
        case .raincoat: return "Raincoat"
        case .winterCoat: return "Winter Coat"
        case .windbreaker: return "Windbreaker"
        case .swimsuit: return "Swimsuit"
        case .rainBoots: return "Rain Boots"
        case .snowBoots: return "Snow Boots"
        case .sandals: return "Sandals"
        case .trailSneakers: return "Trail Sneakers"
        }
    }

    public var fillToken: CalmColorToken {
        switch self {
        case .umbrella: return CalmColors.accentSoftPlum
        case .knitBeanie: return CalmColors.accentTerracotta
        case .sunHat: return CalmColors.accentOchre
        case .pinwheel: return CalmColors.accentSoftPlum
        case .raincoat: return CalmColors.accentOchre
        case .winterCoat: return CalmColors.accentDustySky
        case .windbreaker: return CalmColors.accentSage
        case .swimsuit: return CalmColors.accentSage
        case .rainBoots: return CalmColors.accentTerracotta
        case .snowBoots: return CalmColors.accentSoftPlum
        case .sandals: return CalmColors.accentTerracotta
        case .trailSneakers: return CalmColors.accentOchre
        }
    }

    public var trimToken: CalmColorToken {
        switch self {
        case .umbrella: return CalmColors.accentOchre
        case .knitBeanie: return CalmColors.surfaceTile
        case .sunHat: return CalmColors.accentTerracotta
        case .pinwheel: return CalmColors.accentOchre
        case .raincoat: return CalmColors.accentTerracotta
        case .winterCoat: return CalmColors.surfaceTile
        case .windbreaker: return CalmColors.accentOchre
        case .swimsuit: return CalmColors.surfaceTile
        case .rainBoots: return CalmColors.surfaceSubtle
        case .snowBoots: return CalmColors.surfaceTile
        case .sandals: return CalmColors.accentOchre
        case .trailSneakers: return CalmColors.surfaceTile
        }
    }

    public static func items(in slot: ClothingSlot) -> [ClothingItem] {
        allCases.filter { $0.slot == slot }
    }

    /// Deterministic evaluation of every item against every weather round.
    public func evaluation(for weather: WeatherRound) -> ClothingEvaluation {
        if weather.matchingItem(for: slot) == self {
            return .match
        }

        switch (weather, self) {
        // Pouring Rain
        case (.rain, .sunHat), (.rain, .pinwheel), (.rain, .knitBeanie),
             (.rain, .windbreaker), (.rain, .trailSneakers):
            return .sillyWeather
        case (.rain, .swimsuit), (.rain, .sandals):
            return .tooCold
        case (.rain, .winterCoat), (.rain, .snowBoots):
            return .tooHot

        // Falling Snow
        case (.snow, .umbrella), (.snow, .sunHat), (.snow, .pinwheel):
            return .sillyWeather
        case (.snow, .swimsuit), (.snow, .sandals), (.snow, .raincoat),
             (.snow, .windbreaker), (.snow, .rainBoots), (.snow, .trailSneakers):
            return .tooCold

        // Sunny Beach
        case (.beach, .umbrella), (.beach, .pinwheel):
            return .sillyWeather
        case (.beach, .winterCoat), (.beach, .snowBoots), (.beach, .knitBeanie),
             (.beach, .raincoat), (.beach, .windbreaker), (.beach, .rainBoots),
             (.beach, .trailSneakers):
            return .tooHot

        // Gusty Wind
        case (.wind, .umbrella), (.wind, .sunHat), (.wind, .knitBeanie),
             (.wind, .rainBoots):
            return .sillyWeather
        case (.wind, .swimsuit), (.wind, .sandals):
            return .tooCold
        case (.wind, .snowBoots), (.wind, .winterCoat), (.wind, .raincoat):
            return .tooHot

        default:
            return .sillyWeather
        }
    }
}

// MARK: - 4 Weather Rounds

public enum WeatherRound: Int, CaseIterable, Hashable, Sendable {
    case rain = 0
    case snow = 1
    case beach = 2
    case wind = 3

    public var next: WeatherRound {
        switch self {
        case .rain: return .snow
        case .snow: return .beach
        case .beach: return .wind
        case .wind: return .rain
        }
    }

    public var displayName: String {
        switch self {
        case .rain: return "Pouring Rain"
        case .snow: return "Falling Snow"
        case .beach: return "Sunny Beach"
        case .wind: return "Gusty Wind"
        }
    }

    public var ambientCue: CalmAcousticCue {
        switch self {
        case .rain: return .waterSplash
        case .snow: return .fireflyChime
        case .beach: return .waterSplash
        case .wind: return .leafRustle
        }
    }

    public func matchingItem(for slot: ClothingSlot) -> ClothingItem {
        switch (self, slot) {
        case (.rain, .topOrHeld): return .umbrella
        case (.rain, .body): return .raincoat
        case (.rain, .feet): return .rainBoots

        case (.snow, .topOrHeld): return .knitBeanie
        case (.snow, .body): return .winterCoat
        case (.snow, .feet): return .snowBoots

        case (.beach, .topOrHeld): return .sunHat
        case (.beach, .body): return .swimsuit
        case (.beach, .feet): return .sandals

        case (.wind, .topOrHeld): return .pinwheel
        case (.wind, .body): return .windbreaker
        case (.wind, .feet): return .trailSneakers
        }
    }

    public var matchingItems: [ClothingItem] {
        ClothingSlot.allCases.map { matchingItem(for: $0) }
    }

    /// Ordered mismatch candidates per slot. Index 0 is the curated Cycle 1 default from the spec.
    public func mismatchRotation(for slot: ClothingSlot) -> [ClothingItem] {
        switch (self, slot) {
        case (.rain, .topOrHeld): return [.sunHat, .knitBeanie, .pinwheel]
        case (.rain, .body): return [.swimsuit, .winterCoat, .windbreaker]
        case (.rain, .feet): return [.sandals, .snowBoots, .trailSneakers]

        case (.snow, .topOrHeld): return [.umbrella, .sunHat, .pinwheel]
        case (.snow, .body): return [.swimsuit, .raincoat, .windbreaker]
        case (.snow, .feet): return [.sandals, .rainBoots, .trailSneakers]

        case (.beach, .topOrHeld): return [.umbrella, .knitBeanie, .pinwheel]
        case (.beach, .body): return [.winterCoat, .raincoat, .windbreaker]
        case (.beach, .feet): return [.snowBoots, .rainBoots, .trailSneakers]

        case (.wind, .topOrHeld): return [.umbrella, .sunHat, .knitBeanie]
        case (.wind, .body): return [.swimsuit, .winterCoat, .raincoat]
        case (.wind, .feet): return [.snowBoots, .sandals, .rainBoots]
        }
    }

    /// Returns the silly mismatch for the given slot and 1-based cycle index.
    public func mismatchItem(for slot: ClothingSlot, cycle: Int) -> ClothingItem {
        let candidates = mismatchRotation(for: slot)
        let safeIndex = max(0, cycle - 1) % candidates.count
        return candidates[safeIndex]
    }

    /// Returns 3 slot-aligned rows, each containing 1 matching item and 1 silly mismatch (6 distinct items total).
    public func closetRows(cycle: Int) -> [(slot: ClothingSlot, items: [ClothingItem])] {
        ClothingSlot.allCases.map { slot in
            let match = matchingItem(for: slot)
            let mismatch = mismatchItem(for: slot, cycle: cycle)
            // Deterministic alternating placement so the match isn't always in the same column
            let rowPair: [ClothingItem] = (slot == .body) ? [mismatch, match] : [match, mismatch]
            return (slot: slot, items: rowPair)
        }
    }

    public func closetItems(cycle: Int) -> [ClothingItem] {
        closetRows(cycle: cycle).flatMap { $0.items }
    }
}

// MARK: - Scene Modes & Outdoor Play

public enum WeatherSceneMode: Equatable, Hashable, Sendable {
    case indoor
    case outdoor
}

public enum OutdoorHotspot: Equatable, Hashable, Sendable {
    case buddy
    case weatherFeature
    case discovery
}

public enum OutdoorBuddyAnimation: Equatable, Hashable, Sendable {
    case umbrellaTwirl
    case pinwheelSpin
    case sunHatTip
    case cozyWave
    case mismatch(ClothingEvaluation)
}

public struct WeatherClosetTimings: Sendable {
    public let windowPeekNs: UInt64
    public let reactionDurationNs: UInt64
    public let umbrellaFlipNs: UInt64
    public let buddyWaveNs: UInt64
    public let doorTransitionNs: UInt64
    public let outdoorArrivalNs: UInt64
    public let outdoorHotspotNs: UInt64

    public static let standard = WeatherClosetTimings(
        windowPeekNs: 680_000_000,
        reactionDurationNs: 600_000_000,
        umbrellaFlipNs: 180_000_000,
        buddyWaveNs: 450_000_000,
        doorTransitionNs: 420_000_000,
        outdoorArrivalNs: 650_000_000,
        outdoorHotspotNs: 550_000_000
    )

    public init(
        windowPeekNs: UInt64,
        reactionDurationNs: UInt64,
        umbrellaFlipNs: UInt64,
        buddyWaveNs: UInt64,
        doorTransitionNs: UInt64,
        outdoorArrivalNs: UInt64,
        outdoorHotspotNs: UInt64
    ) {
        self.windowPeekNs = windowPeekNs
        self.reactionDurationNs = reactionDurationNs
        self.umbrellaFlipNs = umbrellaFlipNs
        self.buddyWaveNs = buddyWaveNs
        self.doorTransitionNs = doorTransitionNs
        self.outdoorArrivalNs = outdoorArrivalNs
        self.outdoorHotspotNs = outdoorHotspotNs
    }
}
