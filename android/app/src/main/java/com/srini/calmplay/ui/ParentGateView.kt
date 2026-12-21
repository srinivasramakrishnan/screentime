package com.srini.calmplay.ui

import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Lock
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import com.srini.calmplay.core.designsystem.components.CalmHoldRing
import com.srini.calmplay.core.designsystem.tokens.CalmMotion
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTouchTargets

/**
 * Quiet top-trailing Parent Gate requiring a continuous 2.0s press-and-hold.
 */
@Composable
fun ParentGateView(
    onUnlock: () -> Unit,
    modifier: Modifier = Modifier,
    iconColor: Color = CalmThemeTokens.palette.inkMuted,
    ringColor: Color = CalmThemeTokens.palette.inkSecondary
) {
    CalmHoldRing(
        holdDurationMs = CalmMotion.PARENT_GATE_HOLD_MS,
        hitTargetSize = CalmTouchTargets.parentGateHit,
        ringDiameter = CalmTouchTargets.parentGateHit - CalmTouchTargets.parentGateIcon * 0.25f,
        ringColor = ringColor,
        accessibilityLabel = "Parent settings. Hold for two seconds to open.",
        onComplete = onUnlock,
        modifier = modifier
    ) {
        Icon(
            imageVector = Icons.Rounded.Lock,
            contentDescription = null,
            tint = iconColor,
            modifier = Modifier.size(CalmTouchTargets.parentGateIcon)
        )
    }
}
