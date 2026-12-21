package com.srini.calmplay.ui

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.width
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.srini.calmplay.core.designsystem.tokens.CalmColors
import com.srini.calmplay.core.designsystem.tokens.CalmSessionBoundaryTokens
import com.srini.calmplay.core.designsystem.tokens.CalmSpacing
import com.srini.calmplay.core.designsystem.tokens.CalmTypography

/**
 * Full-screen Dim Cabin Calm Blocker Screen ("Animals Are Resting", PRD AC-7.4).
 * Always rendered in `#24211E` with zero interactive toys; unlockable ONLY via the 2.0s Parent Gate hold.
 */
@Composable
fun SessionBlockerOverlay(
    isExpandedWidth: Boolean,
    onOpenParentPanel: () -> Unit,
    modifier: Modifier = Modifier
) {
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(CalmColors.blockerBackground)
            .safeDrawingPadding()
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(
                    horizontal = if (isExpandedWidth) CalmSpacing.tabletSafeCornerInset else CalmSpacing.safeCornerInset,
                    vertical = 8.dp
                ),
            horizontalArrangement = Arrangement.End
        ) {
            ParentGateView(
                iconColor = CalmColors.blockerMutedInk,
                ringColor = CalmColors.blockerSecondaryInk,
                onUnlock = onOpenParentPanel
            )
        }

        Column(
            modifier = Modifier
                .align(Alignment.Center)
                .padding(horizontal = 32.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            RestingWoodenFoxIllustration(
                modifier = Modifier
                    .width(CalmSessionBoundaryTokens.blockerIllustrationMaxWidth)
                    .height(150.dp)
            )
            Spacer(modifier = Modifier.height(24.dp))
            Text(
                text = CalmSessionBoundaryTokens.BLOCKER_PRIMARY_COPY,
                style = CalmTypography.inGamePrompt,
                color = CalmColors.blockerPrimaryInk,
                textAlign = TextAlign.Center
            )
            Spacer(modifier = Modifier.height(8.dp))
            Text(
                text = CalmSessionBoundaryTokens.BLOCKER_SECONDARY_COPY,
                style = CalmTypography.blockerSecondary,
                color = CalmColors.blockerSecondaryInk,
                textAlign = TextAlign.Center
            )
        }
    }
}

@Composable
private fun RestingWoodenFoxIllustration(modifier: Modifier = Modifier) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val foxColor = CalmColors.accentTerracotta.darkColor

        // Soft resting rug oval
        drawOval(
            color = CalmColors.blockerWarmDusk,
            topLeft = Offset(w * 0.04f, h * 0.63f),
            size = Size(w * 0.92f, h * 0.34f)
        )

        // Curled body
        drawRoundRect(
            color = foxColor,
            topLeft = Offset(w * 0.16f, h * 0.37f),
            size = Size(w * 0.68f, h * 0.50f),
            cornerRadius = CornerRadius(h * 0.36f, h * 0.36f)
        )

        // Curled tail wrapping forward
        drawRoundRect(
            color = foxColor.copy(alpha = 0.9f),
            topLeft = Offset(w * 0.38f, h * 0.61f),
            size = Size(w * 0.48f, h * 0.26f),
            cornerRadius = CornerRadius(h * 0.24f, h * 0.24f)
        )

        // Tail tip
        drawCircle(
            color = CalmColors.blockerPrimaryInk.copy(alpha = 0.75f),
            radius = w * 0.07f,
            center = Offset(w * 0.42f, h * 0.75f)
        )

        // Ears
        drawRoundRect(
            color = foxColor,
            topLeft = Offset(w * 0.15f, h * 0.30f),
            size = Size(w * 0.11f, h * 0.22f),
            cornerRadius = CornerRadius(6.dp.toPx(), 6.dp.toPx())
        )
        drawRoundRect(
            color = foxColor,
            topLeft = Offset(w * 0.34f, h * 0.30f),
            size = Size(w * 0.11f, h * 0.22f),
            cornerRadius = CornerRadius(6.dp.toPx(), 6.dp.toPx())
        )

        // Resting head
        drawRoundRect(
            color = foxColor,
            topLeft = Offset(w * 0.12f, h * 0.39f),
            size = Size(w * 0.36f, h * 0.34f),
            cornerRadius = CornerRadius(h * 0.22f, h * 0.22f)
        )

        // Quiet closed sleeping eyes
        val eyeStroke = Stroke(width = 2.5.dp.toPx(), cap = StrokeCap.Round)
        listOf(w * 0.21f, w * 0.33f).forEach { startX ->
            val eyePath = Path().apply {
                moveTo(startX, h * 0.56f)
                quadraticTo(
                    startX + 6.dp.toPx(),
                    h * 0.61f,
                    startX + 12.dp.toPx(),
                    h * 0.56f
                )
            }
            drawPath(eyePath, color = CalmColors.blockerBackground, style = eyeStroke)
        }
    }
}
