package com.srini.calmplay.core.designsystem.tokens

import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * Spacing, radii, touch-target floors, layout, motion, and session-boundary tokens
 * aligned 1:1 with `design/tokens/tokens.json` v1.1.0.
 */
object CalmSpacing {
    val outerMarginPortrait: Dp = 20.dp
    val outerMarginPortraitLarge: Dp = 24.dp
    val outerMarginLandscape: Dp = 24.dp
    val gridGutter: Dp = 16.dp
    val inGameObjectSpacingMin: Dp = 16.dp
    val inGameObjectSpacingPreferred: Dp = 20.dp
    val tileArtworkSafeInset: Dp = 20.dp
    val tileArtworkTitleClearance: Dp = 12.dp
    val safeCornerInset: Dp = 16.dp
    val shellHeaderHeightPortrait: Dp = 48.dp
    val shellHeaderHeightLandscape: Dp = 44.dp

    // Tablet tray-table ergonomics (matches iPad tokens)
    val tabletOuterMarginPortrait: Dp = 32.dp
    val tabletOuterMarginLandscape: Dp = 40.dp
    val tabletGridGutterPortrait: Dp = 20.dp
    val tabletGridGutterLandscape: Dp = 24.dp
    val tabletMaxContentWidth: Dp = 960.dp
    val tabletSafeCornerInset: Dp = 24.dp
    val tabletShellHeaderHeight: Dp = 56.dp
}

object CalmRadii {
    val tileCornerRadius: Dp = 24.dp
    val tabletTileCornerRadius: Dp = 28.dp
    val sheetCornerRadius: Dp = 28.dp
    val homeButtonCornerRadius: Dp = 28.dp
    val illustrationMinCornerRadius: Dp = 6.dp
}

object CalmElevation {
    val tileBorderWidth: Dp = 1.dp
    const val LIGHT_SHADOW_OPACITY: Float = 0.06f
    val lightShadowElevation: Dp = 3.dp
}

object CalmTouchTargets {
    // Phone floors
    val phoneTileMin: Dp = 140.dp
    val phoneControlMin: Dp = 64.dp
    val phoneHomeVisual: Dp = 56.dp
    val phoneHomeHit: Dp = 64.dp

    // Tablet floors
    val tabletTileMin: Dp = 180.dp
    val tabletControlMin: Dp = 72.dp
    val tabletControlRecommended: Dp = 88.dp
    val tabletHomeVisual: Dp = 64.dp
    val tabletHomeHit: Dp = 72.dp

    // Shared
    val parentGateIcon: Dp = 20.dp
    val parentGateHit: Dp = 48.dp
    val dragSnapRadiusMin: Dp = 36.dp
}

object CalmLayout {
    const val PHONE_PORTRAIT_COLUMNS = 2
    const val PHONE_LANDSCAPE_COLUMNS = 3
    const val TABLET_PORTRAIT_COLUMNS = 3
    const val TABLET_LANDSCAPE_COLUMNS = 4
    const val TABLET_CENTERED_SHELF_COLUMNS = 3
    const val TABLET_CENTERED_SHELF_MAX_TILES = 6

    const val TILE_ASPECT_RATIO_PORTRAIT = 1.0f / 1.08f
    const val TILE_ASPECT_RATIO_LANDSCAPE = 1.0f
    const val TABLET_TILE_ASPECT_RATIO_PORTRAIT = 1.0f / 1.05f
    const val TABLET_TILE_ASPECT_RATIO_LANDSCAPE = 1.0f

    fun resolvedColumnCount(
        isExpandedWidth: Boolean,
        isLandscape: Boolean,
        tileCount: Int
    ): Int {
        return if (isExpandedWidth) {
            if (isLandscape) {
                if (tileCount <= TABLET_CENTERED_SHELF_MAX_TILES) {
                    TABLET_CENTERED_SHELF_COLUMNS
                } else {
                    TABLET_LANDSCAPE_COLUMNS
                }
            } else {
                TABLET_PORTRAIT_COLUMNS
            }
        } else {
            if (isLandscape) PHONE_LANDSCAPE_COLUMNS else PHONE_PORTRAIT_COLUMNS
        }
    }
}

object CalmMotion {
    const val IDLE_MOTION_ALLOWED = false

    const val TACTILE_PRESS_DURATION_MS = 150
    const val TACTILE_PRESS_SCALE = 0.97f

    const val LAUNCH_CROSS_DISSOLVE_MS = 250
    const val OBJECT_TRANSITION_MS = 350
    const val WIND_DOWN_FADE_IN_MS = 500
    const val BLOCKER_CROSS_DISSOLVE_MS = 600
    const val REDUCE_MOTION_DURATION_MS = 250

    const val ACCIDENTAL_EXIT_HOME_HOLD_MS = 600L
    const val PARENT_GATE_HOLD_MS = 2000L
}

object CalmSessionBoundaryTokens {
    const val WIND_DOWN_TRIGGER_SECONDS = 120L
    val windDownSize: Dp = 24.dp
    const val WIND_DOWN_OPACITY = 0.40f

    const val BLOCKER_PRIMARY_COPY = "All done for now"
    const val BLOCKER_SECONDARY_COPY = "The animals are resting"
    val blockerIllustrationMinWidth: Dp = 180.dp
    val blockerIllustrationMaxWidth: Dp = 220.dp
}
