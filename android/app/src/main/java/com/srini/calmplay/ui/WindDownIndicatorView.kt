package com.srini.calmplay.ui

import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Bedtime
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import com.srini.calmplay.core.designsystem.tokens.CalmMotion
import com.srini.calmplay.core.designsystem.tokens.CalmSessionBoundaryTokens
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens

/**
 * Subtle, static 2-minute gentle wind-down cue (PRD AC-7.3).
 * Single 500ms ease-in-out opacity fade-in to 40% `inkMuted`, then 100% static.
 */
@Composable
fun WindDownIndicatorView(
    isVisible: Boolean,
    modifier: Modifier = Modifier
) {
    val palette = CalmThemeTokens.palette
    AnimatedVisibility(
        visible = isVisible,
        enter = fadeIn(animationSpec = tween(CalmMotion.WIND_DOWN_FADE_IN_MS)),
        exit = fadeOut(animationSpec = tween(CalmMotion.TACTILE_PRESS_DURATION_MS)),
        modifier = modifier
    ) {
        Icon(
            imageVector = Icons.Rounded.Bedtime,
            contentDescription = "Quiet wind-down cue",
            tint = palette.inkMuted,
            modifier = Modifier
                .size(CalmSessionBoundaryTokens.windDownSize)
                .alpha(CalmSessionBoundaryTokens.WIND_DOWN_OPACITY)
                .semantics { contentDescription = "Quiet wind-down cue" }
        )
    }
}
