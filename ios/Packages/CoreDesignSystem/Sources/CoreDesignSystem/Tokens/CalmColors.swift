import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Semantic color category for automated saturation guardrail enforcement.
public enum CalmColorCategory: String, Sendable {
    case neutral
    case accent
}

/// Dual-mode semantic color token aligned 1:1 with `design/tokens/tokens.json` v1.1.0.
public struct CalmColorToken: Hashable, Sendable {
    public let name: String
    public let lightHex: String
    public let darkHex: String
    public let category: CalmColorCategory
    public let role: String

    public init(
        name: String,
        lightHex: String,
        darkHex: String,
        category: CalmColorCategory,
        role: String
    ) {
        self.name = name
        self.lightHex = lightHex
        self.darkHex = darkHex
        self.category = category
        self.role = role
    }

    /// Adaptive SwiftUI `Color` bound to the system Light (Daylight Calm) & Dark (Dim Airplane Cabin) appearance.
    public var color: Color {
        Self.adaptiveColor(lightHex: lightHex, darkHex: darkHex)
    }

    /// Static Light Mode (Daylight Calm) SwiftUI `Color`.
    public var lightColor: Color {
        Self.staticColor(hex: lightHex)
    }

    /// Static Dark Mode (Dim Airplane Cabin) SwiftUI `Color`.
    public var darkColor: Color {
        Self.staticColor(hex: darkHex)
    }

    public static func staticColor(hex: String) -> Color {
        let rgb = CalmColorMath.parseRGB(hex: hex)
        return Color(.sRGB, red: rgb.r, green: rgb.g, blue: rgb.b, opacity: 1.0)
    }

    public static func adaptiveColor(lightHex: String, darkHex: String) -> Color {
        let light = CalmColorMath.parseRGB(hex: lightHex)
        let dark = CalmColorMath.parseRGB(hex: darkHex)
        #if canImport(UIKit)
        return Color(
            UIColor { traits in
                if traits.userInterfaceStyle == .dark {
                    return UIColor(red: dark.r, green: dark.g, blue: dark.b, alpha: 1.0)
                } else {
                    return UIColor(red: light.r, green: light.g, blue: light.b, alpha: 1.0)
                }
            }
        )
        #elseif canImport(AppKit)
        return Color(
            NSColor(name: nil) { appearance in
                let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                if isDark {
                    return NSColor(srgbRed: dark.r, green: dark.g, blue: dark.b, alpha: 1.0)
                } else {
                    return NSColor(srgbRed: light.r, green: light.g, blue: light.b, alpha: 1.0)
                }
            }
        )
        #else
        return Color(.sRGB, red: light.r, green: light.g, blue: light.b, opacity: 1.0)
        #endif
    }
}

/// Pure RGB / HSB / HSL / WCAG contrast math utilities for token verification and guardrails.
public enum CalmColorMath {
    public struct RGB: Equatable, Sendable {
        public let r: Double
        public let g: Double
        public let b: Double
    }

    public static func parseRGB(hex: String) -> RGB {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        return RGB(r: r, g: g, b: b)
    }

    /// Returns HSB saturation in percent (0...100).
    public static func hsbSaturationPercent(hex: String) -> Double {
        let rgb = parseRGB(hex: hex)
        let maxC = max(rgb.r, max(rgb.g, rgb.b))
        let minC = min(rgb.r, min(rgb.g, rgb.b))
        guard maxC > 0 else { return 0 }
        return ((maxC - minC) / maxC) * 100.0
    }

    /// Returns HSL saturation in percent (0...100).
    public static func hslSaturationPercent(hex: String) -> Double {
        let rgb = parseRGB(hex: hex)
        let maxC = max(rgb.r, max(rgb.g, rgb.b))
        let minC = min(rgb.r, min(rgb.g, rgb.b))
        let delta = maxC - minC
        guard delta > 0 else { return 0 }
        let lightness = (maxC + minC) / 2.0
        let denom = 1.0 - abs(2.0 * lightness - 1.0)
        guard denom > 0 else { return 0 }
        return (delta / denom) * 100.0
    }

    /// WCAG 2.x relative luminance (0...1).
    public static func relativeLuminance(hex: String) -> Double {
        let rgb = parseRGB(hex: hex)
        func linearize(_ c: Double) -> Double {
            c <= 0.03928 ? (c / 12.92) : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linearize(rgb.r) + 0.7152 * linearize(rgb.g) + 0.0722 * linearize(rgb.b)
    }

    /// WCAG 2.x contrast ratio between two hex colors (1...21).
    public static func contrastRatio(hex1: String, hex2: String) -> Double {
        let l1 = relativeLuminance(hex: hex1)
        let l2 = relativeLuminance(hex: hex2)
        let lighter = max(l1, l2)
        let darker = min(l1, l2)
        return (lighter + 0.05) / (darker + 0.05)
    }
}

/// Curated accent pairs available for plug-and-play mini-game tiles.
public enum CalmAccentToken: String, CaseIterable, Hashable, Sendable {
    case sage
    case dustySky
    case terracotta
    case ochre
    case softPlum

    public var accent: CalmColorToken {
        switch self {
        case .sage: return CalmColors.accentSage
        case .dustySky: return CalmColors.accentDustySky
        case .terracotta: return CalmColors.accentTerracotta
        case .ochre: return CalmColors.accentOchre
        case .softPlum: return CalmColors.accentSoftPlum
        }
    }

    public var tint: CalmColorToken {
        switch self {
        case .sage: return CalmColors.accentSageTint
        case .dustySky: return CalmColors.accentDustySkyTint
        case .terracotta: return CalmColors.accentTerracottaTint
        case .ochre: return CalmColors.accentOchreTint
        case .softPlum: return CalmColors.accentSoftPlumTint
        }
    }
}

/// Canonical 19 dual-mode color tokens from `design/tokens/tokens.json` v1.1.0.
public enum CalmColors {
    public static let canvasPrimary = CalmColorToken(
        name: "canvasPrimary",
        lightHex: "#EFE9DD",
        darkHex: "#24211E",
        category: .neutral,
        role: "App background, launch screen canvas"
    )

    public static let surfaceTile = CalmColorToken(
        name: "surfaceTile",
        lightHex: "#F7F3EB",
        darkHex: "#302C28",
        category: .neutral,
        role: "Game tile cards, sheets, modal containers"
    )

    public static let surfaceSubtle = CalmColorToken(
        name: "surfaceSubtle",
        lightHex: "#E4DCCE",
        darkHex: "#3B3631",
        category: .neutral,
        role: "Pressed tile state, recessed wells, secondary controls"
    )

    public static let borderHairline = CalmColorToken(
        name: "borderHairline",
        lightHex: "#D8CFC0",
        darkHex: "#47413B",
        category: .neutral,
        role: "1pt subtle tactile tile border / divider"
    )

    public static let inkPrimary = CalmColorToken(
        name: "inkPrimary",
        lightHex: "#38332E",
        darkHex: "#E6DFD3",
        category: .neutral,
        role: "Tile titles, primary icons, in-game headings"
    )

    public static let inkSecondary = CalmColorToken(
        name: "inkSecondary",
        lightHex: "#635B52",
        darkHex: "#B0A79B",
        category: .neutral,
        role: "Parent gate copy, quiet labels, secondary icons"
    )

    public static let inkMuted = CalmColorToken(
        name: "inkMuted",
        lightHex: "#8C8377",
        darkHex: "#7D756B",
        category: .neutral,
        role: "Ultra-subtle launch mark, inactive chrome"
    )

    public static let accentSage = CalmColorToken(
        name: "accentSage",
        lightHex: "#76947D",
        darkHex: "#82A189",
        category: .accent,
        role: "Nature, calm confirmation, botanical elements"
    )

    public static let accentSageTint = CalmColorToken(
        name: "accentSageTint",
        lightHex: "#DDE6DF",
        darkHex: "#2C362E",
        category: .accent,
        role: "Tile wash / soft backdrop for Sage-themed games"
    )

    public static let accentDustySky = CalmColorToken(
        name: "accentDustySky",
        lightHex: "#7393A8",
        darkHex: "#81A0B5",
        category: .accent,
        role: "Water, sky, quiet focus elements"
    )

    public static let accentDustySkyTint = CalmColorToken(
        name: "accentDustySkyTint",
        lightHex: "#DCE5EB",
        darkHex: "#2A343B",
        category: .accent,
        role: "Tile wash / soft backdrop for Sky-themed games"
    )

    public static let accentTerracotta = CalmColorToken(
        name: "accentTerracotta",
        lightHex: "#B8806E",
        darkHex: "#C28B79",
        category: .accent,
        role: "Clay, warmth, gentle focal highlights"
    )

    public static let accentTerracottaTint = CalmColorToken(
        name: "accentTerracottaTint",
        lightHex: "#EEDCD5",
        darkHex: "#3D2E29",
        category: .accent,
        role: "Tile wash / soft backdrop for Terracotta-themed games"
    )

    public static let accentOchre = CalmColorToken(
        name: "accentOchre",
        lightHex: "#B89D68",
        darkHex: "#C2A874",
        category: .accent,
        role: "Sun, wooden blocks, gentle tactile accents"
    )

    public static let accentOchreTint = CalmColorToken(
        name: "accentOchreTint",
        lightHex: "#EFE7D4",
        darkHex: "#3B3427",
        category: .accent,
        role: "Tile wash / soft backdrop for Ochre-themed games"
    )

    public static let accentSoftPlum = CalmColorToken(
        name: "accentSoftPlum",
        lightHex: "#8F7894",
        darkHex: "#9E87A3",
        category: .accent,
        role: "Storytelling, twilight, gentle contrast"
    )

    public static let accentSoftPlumTint = CalmColorToken(
        name: "accentSoftPlumTint",
        lightHex: "#E5DEE7",
        darkHex: "#352E37",
        category: .accent,
        role: "Tile wash / soft backdrop for Plum-themed games"
    )

    public static let feedbackGentle = CalmColorToken(
        name: "feedbackGentle",
        lightHex: "#76947D",
        darkHex: "#82A189",
        category: .accent,
        role: "Soft positive acknowledgement (never neon green)"
    )

    public static let feedbackCaution = CalmColorToken(
        name: "feedbackCaution",
        lightHex: "#B07C6A",
        darkHex: "#BF8C7A",
        category: .accent,
        role: "Parent-gate destructive/warning actions only"
    )

    /// Adaptive warm parchment/wool highlight for matte wooden-toy illustrations (`#F7F3EB` Light / `#E6DFD3` Dark),
    /// preserving high graphical contrast on Dark Mode tinted backdrops without adding raw hex values.
    public static let illustrationCream: Color = CalmColorToken.adaptiveColor(
        lightHex: surfaceTile.lightHex,
        darkHex: inkPrimary.darkHex
    )

    /// Fixed Dim Cabin palette used by the Calm Blocker Screen regardless of system appearance.
    public static let blockerBackgroundHex = "#24211E"
    public static let blockerWarmDuskHex = "#292522"
    public static let blockerBackground = CalmColorToken.staticColor(hex: blockerBackgroundHex)
    public static let blockerWarmDusk = CalmColorToken.staticColor(hex: blockerWarmDuskHex)
    public static let blockerPrimaryInk = inkPrimary.darkColor
    public static let blockerSecondaryInk = inkSecondary.darkColor
    public static let blockerMutedInk = inkMuted.darkColor

    /// All 19 canonical semantic color tokens.
    public static let allTokens: [CalmColorToken] = [
        canvasPrimary,
        surfaceTile,
        surfaceSubtle,
        borderHairline,
        inkPrimary,
        inkSecondary,
        inkMuted,
        accentSage,
        accentSageTint,
        accentDustySky,
        accentDustySkyTint,
        accentTerracotta,
        accentTerracottaTint,
        accentOchre,
        accentOchreTint,
        accentSoftPlum,
        accentSoftPlumTint,
        feedbackGentle,
        feedbackCaution
    ]

    /// Strictly prohibited hex values from `tokens.json`.
    public static let bannedHexColors: Set<String> = [
        "#FFFFFF",
        "#000000",
        "#FF00FF",
        "#00FF00",
        "#00FFFF",
        "#FFFF00",
        "#FF0000",
        "#0000FF",
        "#FFD600"
    ]
}
