import Foundation

#if canImport(UIKit)
import UIKit
#endif

/// Master audio modes persisted by `AppSettingsStore` and enforced by `AudioSessionCoordinator`.
public enum MasterAudioMode: String, CaseIterable, Hashable, Sendable {
    /// Default soft gain ceiling (calibrated to <= -12 LUFS).
    case normalSoft
    /// Additional cabin attenuation (~ -7 dB below normalSoft) for dim airplane cabins.
    case quiet
    /// All in-app audio silenced; every game guarantees 100% mute parity.
    case muted

    public var displayTitle: String {
        switch self {
        case .normalSoft: return "Normal Soft"
        case .quiet: return "Quiet"
        case .muted: return "Muted"
        }
    }

    public var subtitle: String {
        switch self {
        case .normalSoft: return "Gentle volume capped at calm levels"
        case .quiet: return "Extra-soft attenuation for dim cabins"
        case .muted: return "Silent play with 100% visual parity"
        }
    }

    public var gainMultiplier: Float {
        switch self {
        case .normalSoft: return 0.75
        case .quiet: return 0.35
        case .muted: return 0.0
        }
    }
}

/// Typed offline calm acoustic cues synthesized in pure Swift (ADR-005).
/// Peak-normalized well under -12 LUFS with multi-formant vocal-tract, filtered-noise,
/// and warm wooden/pentatonic harmonics.
public enum CalmAcousticCue: String, Sendable, CaseIterable {
    case woodblockTap
    case barnDoor
    case sheepSoft
    case cowLow
    case henCluck
    case tractorRoll
    case leafRustle
    case owlHoot
    case squirrelChirp
    case bearHum
    case deerChime
    case acornDrop
    case matchSnap
    case gentleGlideBack
    case boardCompleteChime

    // Stage 3.1 expanded acoustic palette
    case chickPeep
    case duckQuack
    case foxYip
    case rabbitHop
    case munchCrunch
    case eggCrack
    case waterSplash
    case milkPour
    case woolFluff
    case fireflyChime
    case dayTwilightShift

    // Stage 4+ pitched pentatonic marimba counting tones (C4–A4)
    case marimbaC4
    case marimbaD4
    case marimbaE4
    case marimbaG4
    case marimbaA4

    // Stage 4+ upper-octave pitched pentatonic marimba counting tones (C5–A5)
    case marimbaC5
    case marimbaD5
    case marimbaE5
    case marimbaG5
    case marimbaA5

    // Stage 4+ warm toybox vehicle cues (Vehicle Jobs)
    case fireTruckWeeWoo
    case tractorChug
    case ferryHorn
}

/// Shared calm audio playback contract injected into mini-games via `MiniGameContext`.
@MainActor
public protocol CalmAudioService: AnyObject {
    var masterMode: MasterAudioMode { get }

    /// Plays a locally bundled audio file (`.caf` / `.m4a`) respecting `masterMode` and headphone safety.
    func playLocalSound(named resourceName: String, extension ext: String, in bundle: Bundle, volume: Float)

    /// Plays a synthesized, warm offline acoustic cue respecting `masterMode` and headphone safety.
    func playAcousticCue(_ cue: CalmAcousticCue)

    /// Gently fades out all active audio over `duration` seconds, then stops playback.
    func fadeOutAndStop(duration: TimeInterval)

    /// Immediately stops all sounds started by the current mini-game.
    func stopAllForCurrentGame()
}

public extension CalmAudioService {
    func playLocalSound(named resourceName: String, extension ext: String = "caf", in bundle: Bundle) {
        playLocalSound(named: resourceName, extension: ext, in: bundle, volume: 1.0)
    }

    func playAcousticCue(_ cue: CalmAcousticCue) {}
}

/// Soft, optional tactile feedback helper (strictly `.soft` style, intensity clamped to 0.5...0.7).
@MainActor
public protocol CalmHapticService: AnyObject {
    func playSoftImpact(intensity: CGFloat)
}

@MainActor
public final class SystemCalmHapticService: CalmHapticService {
    public init() {}

    public func playSoftImpact(intensity: CGFloat = 0.6) {
        let clamped = min(max(intensity, 0.5), 0.7)
        #if canImport(UIKit) && !os(watchOS)
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.prepare()
        generator.impactOccurred(intensity: clamped)
        #else
        _ = clamped
        #endif
    }
}
