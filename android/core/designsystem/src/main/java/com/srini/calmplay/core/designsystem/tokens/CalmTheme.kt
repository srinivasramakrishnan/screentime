package com.srini.calmplay.core.designsystem.tokens

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color

@Immutable
data class CalmPalette(
    val isDark: Boolean,
    val canvasPrimary: Color,
    val surfaceTile: Color,
    val surfaceSubtle: Color,
    val borderHairline: Color,
    val inkPrimary: Color,
    val inkSecondary: Color,
    val inkMuted: Color,
    val accentSage: Color,
    val accentSageTint: Color,
    val accentDustySky: Color,
    val accentDustySkyTint: Color,
    val accentTerracotta: Color,
    val accentTerracottaTint: Color,
    val accentOchre: Color,
    val accentOchreTint: Color,
    val accentSoftPlum: Color,
    val accentSoftPlumTint: Color,
    val feedbackGentle: Color,
    val feedbackCaution: Color,
    val illustrationCream: Color
) {
    fun accent(token: CalmAccentToken): Color = token.accent.color(isDark)
    fun tint(token: CalmAccentToken): Color = token.tint.color(isDark)
}

private val LightCalmPalette = CalmPalette(
    isDark = false,
    canvasPrimary = CalmColors.canvasPrimary.lightColor,
    surfaceTile = CalmColors.surfaceTile.lightColor,
    surfaceSubtle = CalmColors.surfaceSubtle.lightColor,
    borderHairline = CalmColors.borderHairline.lightColor,
    inkPrimary = CalmColors.inkPrimary.lightColor,
    inkSecondary = CalmColors.inkSecondary.lightColor,
    inkMuted = CalmColors.inkMuted.lightColor,
    accentSage = CalmColors.accentSage.lightColor,
    accentSageTint = CalmColors.accentSageTint.lightColor,
    accentDustySky = CalmColors.accentDustySky.lightColor,
    accentDustySkyTint = CalmColors.accentDustySkyTint.lightColor,
    accentTerracotta = CalmColors.accentTerracotta.lightColor,
    accentTerracottaTint = CalmColors.accentTerracottaTint.lightColor,
    accentOchre = CalmColors.accentOchre.lightColor,
    accentOchreTint = CalmColors.accentOchreTint.lightColor,
    accentSoftPlum = CalmColors.accentSoftPlum.lightColor,
    accentSoftPlumTint = CalmColors.accentSoftPlumTint.lightColor,
    feedbackGentle = CalmColors.feedbackGentle.lightColor,
    feedbackCaution = CalmColors.feedbackCaution.lightColor,
    illustrationCream = CalmColors.surfaceTile.lightColor
)

private val DarkCalmPalette = CalmPalette(
    isDark = true,
    canvasPrimary = CalmColors.canvasPrimary.darkColor,
    surfaceTile = CalmColors.surfaceTile.darkColor,
    surfaceSubtle = CalmColors.surfaceSubtle.darkColor,
    borderHairline = CalmColors.borderHairline.darkColor,
    inkPrimary = CalmColors.inkPrimary.darkColor,
    inkSecondary = CalmColors.inkSecondary.darkColor,
    inkMuted = CalmColors.inkMuted.darkColor,
    accentSage = CalmColors.accentSage.darkColor,
    accentSageTint = CalmColors.accentSageTint.darkColor,
    accentDustySky = CalmColors.accentDustySky.darkColor,
    accentDustySkyTint = CalmColors.accentDustySkyTint.darkColor,
    accentTerracotta = CalmColors.accentTerracotta.darkColor,
    accentTerracottaTint = CalmColors.accentTerracottaTint.darkColor,
    accentOchre = CalmColors.accentOchre.darkColor,
    accentOchreTint = CalmColors.accentOchreTint.darkColor,
    accentSoftPlum = CalmColors.accentSoftPlum.darkColor,
    accentSoftPlumTint = CalmColors.accentSoftPlumTint.darkColor,
    feedbackGentle = CalmColors.feedbackGentle.darkColor,
    feedbackCaution = CalmColors.feedbackCaution.darkColor,
    illustrationCream = CalmColors.inkPrimary.darkColor
)

private val LightCalmColorScheme: ColorScheme = lightColorScheme(
    primary = CalmColors.accentSage.lightColor,
    onPrimary = CalmColors.surfaceTile.lightColor,
    primaryContainer = CalmColors.accentSageTint.lightColor,
    onPrimaryContainer = CalmColors.inkPrimary.lightColor,
    secondary = CalmColors.accentDustySky.lightColor,
    onSecondary = CalmColors.surfaceTile.lightColor,
    secondaryContainer = CalmColors.accentDustySkyTint.lightColor,
    onSecondaryContainer = CalmColors.inkPrimary.lightColor,
    tertiary = CalmColors.accentTerracotta.lightColor,
    onTertiary = CalmColors.surfaceTile.lightColor,
    background = CalmColors.canvasPrimary.lightColor,
    onBackground = CalmColors.inkPrimary.lightColor,
    surface = CalmColors.surfaceTile.lightColor,
    onSurface = CalmColors.inkPrimary.lightColor,
    surfaceVariant = CalmColors.surfaceSubtle.lightColor,
    onSurfaceVariant = CalmColors.inkSecondary.lightColor,
    outline = CalmColors.borderHairline.lightColor,
    error = CalmColors.feedbackCaution.lightColor,
    onError = CalmColors.surfaceTile.lightColor
)

private val DarkCalmColorScheme: ColorScheme = darkColorScheme(
    primary = CalmColors.accentSage.darkColor,
    onPrimary = CalmColors.canvasPrimary.darkColor,
    primaryContainer = CalmColors.accentSageTint.darkColor,
    onPrimaryContainer = CalmColors.inkPrimary.darkColor,
    secondary = CalmColors.accentDustySky.darkColor,
    onSecondary = CalmColors.canvasPrimary.darkColor,
    secondaryContainer = CalmColors.accentDustySkyTint.darkColor,
    onSecondaryContainer = CalmColors.inkPrimary.darkColor,
    tertiary = CalmColors.accentTerracotta.darkColor,
    onTertiary = CalmColors.canvasPrimary.darkColor,
    background = CalmColors.canvasPrimary.darkColor,
    onBackground = CalmColors.inkPrimary.darkColor,
    surface = CalmColors.surfaceTile.darkColor,
    onSurface = CalmColors.inkPrimary.darkColor,
    surfaceVariant = CalmColors.surfaceSubtle.darkColor,
    onSurfaceVariant = CalmColors.inkSecondary.darkColor,
    outline = CalmColors.borderHairline.darkColor,
    error = CalmColors.feedbackCaution.darkColor,
    onError = CalmColors.canvasPrimary.darkColor
)

val LocalCalmPalette = staticCompositionLocalOf { LightCalmPalette }

/**
 * CalmPlay Material Design 3 theme.
 * Strictly disables wallpaper dynamic colors (`dynamicColor = false`) per AGENTS.md so the
 * low-stimulation Daylight Calm and Dim Airplane Cabin palettes stay 100% faithful.
 */
@Composable
fun CalmTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    @Suppress("UNUSED_PARAMETER") dynamicColor: Boolean = false,
    content: @Composable () -> Unit
) {
    val palette = if (darkTheme) DarkCalmPalette else LightCalmPalette
    val colorScheme = if (darkTheme) DarkCalmColorScheme else LightCalmColorScheme

    CompositionLocalProvider(LocalCalmPalette provides palette) {
        MaterialTheme(
            colorScheme = colorScheme,
            typography = CalmTypography.materialTypography,
            content = content
        )
    }
}

object CalmThemeTokens {
    val palette: CalmPalette
        @Composable
        get() = LocalCalmPalette.current
}
