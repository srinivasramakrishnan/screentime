package com.srini.calmplay.core.designsystem.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.onClick
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.srini.calmplay.core.designsystem.tokens.CalmAccentToken
import com.srini.calmplay.core.designsystem.tokens.CalmElevation
import com.srini.calmplay.core.designsystem.tokens.CalmMotion
import com.srini.calmplay.core.designsystem.tokens.CalmRadii
import com.srini.calmplay.core.designsystem.tokens.CalmSpacing
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTouchTargets
import com.srini.calmplay.core.designsystem.tokens.CalmTypography
import kotlinx.coroutines.launch

/**
 * Full-bleed matte canvas background synchronized 1:1 with the splash surface (`canvasPrimary`).
 */
@Composable
fun CalmCanvasBackground(modifier: Modifier = Modifier) {
    val palette = CalmThemeTokens.palette
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(palette.canvasPrimary)
    )
}

/**
 * Tactile wooden-block tile card for the Home Grid.
 */
@Composable
fun CalmTileCard(
    title: String,
    accentToken: CalmAccentToken,
    isExpandedWidth: Boolean,
    aspectRatio: Float,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    accessibilityLabel: String = title,
    artwork: @Composable () -> Unit
) {
    val palette = CalmThemeTokens.palette
    val cornerRadius = if (isExpandedWidth) CalmRadii.tabletTileCornerRadius else CalmRadii.tileCornerRadius
    val minDimension = if (isExpandedWidth) CalmTouchTargets.tabletTileMin else CalmTouchTargets.phoneTileMin
    val interactionSource = remember { MutableInteractionSource() }
    val isPressed by interactionSource.collectIsPressedAsState()
    val scale = remember { Animatable(1f) }

    LaunchedEffect(isPressed) {
        scale.animateTo(
            targetValue = if (isPressed) CalmMotion.TACTILE_PRESS_SCALE else 1f,
            animationSpec = tween(durationMillis = CalmMotion.TACTILE_PRESS_DURATION_MS)
        )
    }

    val shape = RoundedCornerShape(cornerRadius)
    Surface(
        onClick = onClick,
        interactionSource = interactionSource,
        shape = shape,
        color = if (isPressed) palette.surfaceSubtle else palette.surfaceTile,
        border = BorderStroke(CalmElevation.tileBorderWidth, palette.borderHairline),
        shadowElevation = if (palette.isDark) 0.dp else CalmElevation.lightShadowElevation,
        modifier = modifier
            .sizeIn(minWidth = minDimension, minHeight = minDimension)
            .aspectRatio(aspectRatio)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .semantics {
                contentDescription = accessibilityLabel
                role = Role.Button
            }
    ) {
        Column(
            modifier = Modifier.fillMaxSize(),
            verticalArrangement = Arrangement.spacedBy(CalmSpacing.tileArtworkTitleClearance),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Box(
                modifier = Modifier
                    .weight(1f)
                    .fillMaxWidth()
                    .padding(
                        start = CalmSpacing.tileArtworkSafeInset * 0.6f,
                        end = CalmSpacing.tileArtworkSafeInset * 0.6f,
                        top = CalmSpacing.tileArtworkSafeInset * 0.6f
                    )
                    .clip(RoundedCornerShape(cornerRadius - 6.dp))
                    .background(palette.tint(accentToken))
                    .padding(CalmSpacing.tileArtworkSafeInset * 0.6f),
                contentAlignment = Alignment.Center
            ) {
                artwork()
            }

            Text(
                text = title,
                style = CalmTypography.tileTitle,
                color = palette.inkPrimary,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                modifier = Modifier.padding(
                    start = CalmSpacing.tileArtworkTitleClearance,
                    end = CalmSpacing.tileArtworkTitleClearance,
                    bottom = CalmSpacing.tileArtworkTitleClearance
                )
            )
        }
    }
}

/**
 * Reusable continuous press-and-hold control with a calm filling progress ring.
 * Used for both the 600ms Back-to-Tiles control and the 2.0s Parent Gate trigger.
 */
@Composable
fun CalmHoldRing(
    holdDurationMs: Long,
    hitTargetSize: Dp,
    ringDiameter: Dp,
    ringColor: Color,
    accessibilityLabel: String,
    onComplete: () -> Unit,
    modifier: Modifier = Modifier,
    content: @Composable () -> Unit
) {
    val scope = rememberCoroutineScope()
    val progress = remember { Animatable(0f) }
    var isHolding by remember { mutableStateOf(false) }

    Box(
        modifier = modifier
            .size(hitTargetSize)
            .semantics(mergeDescendants = true) {
                contentDescription = accessibilityLabel
                role = Role.Button
                onClick(label = accessibilityLabel) {
                    onComplete()
                    true
                }
            }
            .pointerInput(holdDurationMs, onComplete) {
                detectTapGestures(
                    onPress = {
                        isHolding = true
                        val animationJob = scope.launch {
                            progress.snapTo(0f)
                            progress.animateTo(
                                targetValue = 1f,
                                animationSpec = tween(
                                    durationMillis = holdDurationMs.toInt(),
                                    easing = LinearEasing
                                )
                            )
                            if (isHolding) {
                                isHolding = false
                                progress.snapTo(0f)
                                onComplete()
                            }
                        }

                        val released = tryAwaitRelease()
                        if (!released || isHolding) {
                            isHolding = false
                            animationJob.cancel()
                            scope.launch {
                                progress.animateTo(
                                    targetValue = 0f,
                                    animationSpec = tween(CalmMotion.TACTILE_PRESS_DURATION_MS)
                                )
                            }
                        }
                    }
                )
            },
        contentAlignment = Alignment.Center
    ) {
        content()

        if (isHolding || progress.value > 0f) {
            Canvas(modifier = Modifier.size(ringDiameter)) {
                drawArc(
                    color = ringColor,
                    startAngle = -90f,
                    sweepAngle = 360f * progress.value,
                    useCenter = false,
                    style = Stroke(width = 3.dp.toPx(), cap = StrokeCap.Round)
                )
            }
        }
    }
}
