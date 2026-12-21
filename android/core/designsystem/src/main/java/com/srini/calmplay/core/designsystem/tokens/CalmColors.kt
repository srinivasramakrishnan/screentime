package com.srini.calmplay.core.designsystem.tokens

import androidx.compose.ui.graphics.Color
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow

/**
 * Semantic color category for automated saturation guardrail enforcement.
 */
enum class CalmColorCategory {
    NEUTRAL,
    ACCENT
}

/**
 * Dual-mode semantic color token aligned 1:1 with `design/tokens/tokens.json` v1.1.0.
 */
data class CalmColorToken(
    val name: String,
    val lightHex: String,
    val darkHex: String,
    val category: CalmColorCategory,
    val role: String
) {
    val lightColor: Color get() = parseColor(lightHex)
    val darkColor: Color get() = parseColor(darkHex)

    fun color(isDark: Boolean): Color = if (isDark) darkColor else lightColor

    companion object {
        fun parseColor(hex: String): Color {
            val cleaned = hex.trim().removePrefix("#")
            val argb = cleaned.toLong(16)
            val r = ((argb shr 16) and 0xFF).toInt()
            val g = ((argb shr 8) and 0xFF).toInt()
            val b = (argb and 0xFF).toInt()
            return Color(red = r, green = g, blue = b, alpha = 255)
        }
    }
}

/**
 * Pure RGB / HSB / HSL / WCAG 2.x contrast math utilities for token verification and guardrails.
 */
object CalmColorMath {
    data class RGB(val r: Double, val g: Double, val b: Double)

    fun parseRgb(hex: String): RGB {
        val cleaned = hex.trim().removePrefix("#")
        val value = cleaned.toLong(16)
        val r = ((value shr 16) and 0xFF) / 255.0
        val g = ((value shr 8) and 0xFF) / 255.0
        val b = (value and 0xFF) / 255.0
        return RGB(r, g, b)
    }

    /** Returns HSB saturation in percent (0..100). */
    fun hsbSaturationPercent(hex: String): Double {
        val rgb = parseRgb(hex)
        val maxC = max(rgb.r, max(rgb.g, rgb.b))
        val minC = min(rgb.r, min(rgb.g, rgb.b))
        if (maxC <= 0.0) return 0.0
        return ((maxC - minC) / maxC) * 100.0
    }

    /** Returns HSL saturation in percent (0..100). */
    fun hslSaturationPercent(hex: String): Double {
        val rgb = parseRgb(hex)
        val maxC = max(rgb.r, max(rgb.g, rgb.b))
        val minC = min(rgb.r, min(rgb.g, rgb.b))
        val delta = maxC - minC
        if (delta <= 0.0) return 0.0
        val lightness = (maxC + minC) / 2.0
        val denom = 1.0 - abs(2.0 * lightness - 1.0)
        if (denom <= 0.0) return 0.0
        return (delta / denom) * 100.0
    }

    /** WCAG 2.x relative luminance (0..1). */
    fun relativeLuminance(hex: String): Double {
        val rgb = parseRgb(hex)
        fun linearize(c: Double): Double =
            if (c <= 0.03928) c / 12.92 else ((c + 0.055) / 1.055).pow(2.4)
        return 0.2126 * linearize(rgb.r) + 0.7152 * linearize(rgb.g) + 0.0722 * linearize(rgb.b)
    }

    /** WCAG 2.x contrast ratio between two hex colors (1..21). */
    fun contrastRatio(hex1: String, hex2: String): Double {
        val l1 = relativeLuminance(hex1)
        val l2 = relativeLuminance(hex2)
        val lighter = max(l1, l2)
        val darker = min(l1, l2)
        return (lighter + 0.05) / (darker + 0.05)
    }
}

/**
 * Curated accent pairs available for plug-and-play mini-game tiles.
 */
enum class CalmAccentToken {
    SAGE,
    DUSTY_SKY,
    TERRACOTTA,
    OCHRE,
    SOFT_PLUM;

    val accent: CalmColorToken
        get() = when (this) {
            SAGE -> CalmColors.accentSage
            DUSTY_SKY -> CalmColors.accentDustySky
            TERRACOTTA -> CalmColors.accentTerracotta
            OCHRE -> CalmColors.accentOchre
            SOFT_PLUM -> CalmColors.accentSoftPlum
        }

    val tint: CalmColorToken
        get() = when (this) {
            SAGE -> CalmColors.accentSageTint
            DUSTY_SKY -> CalmColors.accentDustySkyTint
            TERRACOTTA -> CalmColors.accentTerracottaTint
            OCHRE -> CalmColors.accentOchreTint
            SOFT_PLUM -> CalmColors.accentSoftPlumTint
        }
}

/**
 * Canonical 19 dual-mode color tokens from `design/tokens/tokens.json` v1.1.0.
 */
object CalmColors {
    val canvasPrimary = CalmColorToken(
        name = "canvasPrimary",
        lightHex = "#EFE9DD",
        darkHex = "#24211E",
        category = CalmColorCategory.NEUTRAL,
        role = "App background, launch screen canvas"
    )

    val surfaceTile = CalmColorToken(
        name = "surfaceTile",
        lightHex = "#F7F3EB",
        darkHex = "#302C28",
        category = CalmColorCategory.NEUTRAL,
        role = "Game tile cards, sheets, modal containers"
    )

    val surfaceSubtle = CalmColorToken(
        name = "surfaceSubtle",
        lightHex = "#E4DCCE",
        darkHex = "#3B3631",
        category = CalmColorCategory.NEUTRAL,
        role = "Pressed tile state, recessed wells, secondary controls"
    )

    val borderHairline = CalmColorToken(
        name = "borderHairline",
        lightHex = "#D8CFC0",
        darkHex = "#47413B",
        category = CalmColorCategory.NEUTRAL,
        role = "1dp subtle tactile tile border / divider"
    )

    val inkPrimary = CalmColorToken(
        name = "inkPrimary",
        lightHex = "#38332E",
        darkHex = "#E6DFD3",
        category = CalmColorCategory.NEUTRAL,
        role = "Tile titles, primary icons, in-game headings"
    )

    val inkSecondary = CalmColorToken(
        name = "inkSecondary",
        lightHex = "#635B52",
        darkHex = "#B0A79B",
        category = CalmColorCategory.NEUTRAL,
        role = "Parent gate copy, quiet labels, secondary icons"
    )

    val inkMuted = CalmColorToken(
        name = "inkMuted",
        lightHex = "#8C8377",
        darkHex = "#7D756B",
        category = CalmColorCategory.NEUTRAL,
        role = "Ultra-subtle launch mark, inactive chrome"
    )

    val accentSage = CalmColorToken(
        name = "accentSage",
        lightHex = "#76947D",
        darkHex = "#82A189",
        category = CalmColorCategory.ACCENT,
        role = "Nature, calm confirmation, botanical elements"
    )

    val accentSageTint = CalmColorToken(
        name = "accentSageTint",
        lightHex = "#DDE6DF",
        darkHex = "#2C362E",
        category = CalmColorCategory.ACCENT,
        role = "Tile wash / soft backdrop for Sage-themed games"
    )

    val accentDustySky = CalmColorToken(
        name = "accentDustySky",
        lightHex = "#7393A8",
        darkHex = "#81A0B5",
        category = CalmColorCategory.ACCENT,
        role = "Water, sky, quiet focus elements"
    )

    val accentDustySkyTint = CalmColorToken(
        name = "accentDustySkyTint",
        lightHex = "#DCE5EB",
        darkHex = "#2A343B",
        category = CalmColorCategory.ACCENT,
        role = "Tile wash / soft backdrop for Sky-themed games"
    )

    val accentTerracotta = CalmColorToken(
        name = "accentTerracotta",
        lightHex = "#B8806E",
        darkHex = "#C28B79",
        category = CalmColorCategory.ACCENT,
        role = "Clay, warmth, gentle focal highlights"
    )

    val accentTerracottaTint = CalmColorToken(
        name = "accentTerracottaTint",
        lightHex = "#EEDCD5",
        darkHex = "#3D2E29",
        category = CalmColorCategory.ACCENT,
        role = "Tile wash / soft backdrop for Terracotta-themed games"
    )

    val accentOchre = CalmColorToken(
        name = "accentOchre",
        lightHex = "#B89D68",
        darkHex = "#C2A874",
        category = CalmColorCategory.ACCENT,
        role = "Sun, wooden blocks, gentle tactile accents"
    )

    val accentOchreTint = CalmColorToken(
        name = "accentOchreTint",
        lightHex = "#EFE7D4",
        darkHex = "#3B3427",
        category = CalmColorCategory.ACCENT,
        role = "Tile wash / soft backdrop for Ochre-themed games"
    )

    val accentSoftPlum = CalmColorToken(
        name = "accentSoftPlum",
        lightHex = "#8F7894",
        darkHex = "#9E87A3",
        category = CalmColorCategory.ACCENT,
        role = "Storytelling, twilight, gentle contrast"
    )

    val accentSoftPlumTint = CalmColorToken(
        name = "accentSoftPlumTint",
        lightHex = "#E5DEE7",
        darkHex = "#352E37",
        category = CalmColorCategory.ACCENT,
        role = "Tile wash / soft backdrop for Plum-themed games"
    )

    val feedbackGentle = CalmColorToken(
        name = "feedbackGentle",
        lightHex = "#76947D",
        darkHex = "#82A189",
        category = CalmColorCategory.ACCENT,
        role = "Soft positive acknowledgement (never neon green)"
    )

    val feedbackCaution = CalmColorToken(
        name = "feedbackCaution",
        lightHex = "#B07C6A",
        darkHex = "#BF8C7A",
        category = CalmColorCategory.ACCENT,
        role = "Parent-gate destructive/warning actions only"
    )

    // Fixed Dim Cabin palette used by the Calm Blocker Screen regardless of system appearance.
    const val BLOCKER_BACKGROUND_HEX = "#24211E"
    const val BLOCKER_WARM_DUSK_HEX = "#292522"
    val blockerBackground: Color = CalmColorToken.parseColor(BLOCKER_BACKGROUND_HEX)
    val blockerWarmDusk: Color = CalmColorToken.parseColor(BLOCKER_WARM_DUSK_HEX)
    val blockerPrimaryInk: Color = inkPrimary.darkColor
    val blockerSecondaryInk: Color = inkSecondary.darkColor
    val blockerMutedInk: Color = inkMuted.darkColor

    val allTokens: List<CalmColorToken> = listOf(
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
    )

    val bannedHexColors: Set<String> = setOf(
        "#FFFFFF",
        "#000000",
        "#FF00FF",
        "#00FF00",
        "#00FFFF",
        "#FFFF00",
        "#FF0000",
        "#0000FF",
        "#FFD600"
    )
}
