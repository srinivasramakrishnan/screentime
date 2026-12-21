package com.srini.calmplay.games.balancescalebridge

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.srini.calmplay.core.designsystem.tokens.CalmElevation
import com.srini.calmplay.core.designsystem.tokens.CalmMotion
import com.srini.calmplay.core.designsystem.tokens.CalmRadii
import com.srini.calmplay.core.designsystem.tokens.CalmSpacing
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTouchTargets
import com.srini.calmplay.core.designsystem.tokens.CalmTypography

@Composable
fun BalanceScaleBridgeTileArtwork(modifier: Modifier = Modifier) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Calm creek band
        drawRoundRect(palette.accentDustySkyTint, Offset(w * 0.08f, h * 0.68f), Size(w * 0.84f, h * 0.18f), CornerRadius(w * 0.08f, w * 0.08f))
        // Fulcrum triangle
        val fulcrum = Path().apply { moveTo(w * 0.50f, h * 0.48f); lineTo(w * 0.62f, h * 0.72f); lineTo(w * 0.38f, h * 0.72f); close() }
        drawPath(fulcrum, color = palette.inkSecondary)
        // Level beam plank
        drawRoundRect(palette.accentOchre, Offset(w * 0.12f, h * 0.44f), Size(w * 0.76f, h * 0.09f), CornerRadius(w * 0.04f, w * 0.04f))
        // Unit blocks
        drawRoundRect(palette.accentTerracotta, Offset(w * 0.18f, h * 0.28f), Size(w * 0.16f, h * 0.16f), CornerRadius(w * 0.03f, w * 0.03f))
        drawRoundRect(palette.accentSage, Offset(w * 0.66f, h * 0.28f), Size(w * 0.16f, h * 0.16f), CornerRadius(w * 0.03f, w * 0.03f))
    }
}

@Composable
fun BalanceScaleBridgeView(
    controller: BalanceScaleBridgeController,
    modifier: Modifier = Modifier
) {
    val state by controller.state.collectAsStateWithLifecycle()
    val palette = CalmThemeTokens.palette
    val animatedAngle by animateFloatAsState(
        targetValue = state.beamAngleDegrees,
        animationSpec = tween(CalmMotion.OBJECT_TRANSITION_MS),
        label = "beamAngle"
    )

    BoxWithConstraints(modifier = modifier.fillMaxSize()) {
        val isExpanded = maxWidth >= 600.dp
        val minControl = if (isExpanded) CalmTouchTargets.tabletControlMin else CalmTouchTargets.phoneControlMin

        Column(modifier = Modifier.fillMaxSize()) {
            Box(modifier = Modifier.fillMaxWidth().weight(0.65f).background(palette.accentDustySkyTint.copy(alpha = 0.55f)))
            Box(modifier = Modifier.fillMaxWidth().weight(0.35f).background(palette.accentSageTint))
        }

        Column(
            modifier = Modifier
                .fillMaxSize()
                .widthIn(max = CalmSpacing.tabletMaxContentWidth)
                .align(Alignment.Center)
                .padding(horizontal = if (isExpanded) 36.dp else 18.dp, vertical = 72.dp),
            verticalArrangement = Arrangement.SpaceBetween,
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // Round dots
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                BridgeRound.entries.forEach { round ->
                    val active = round == state.currentRound
                    Box(
                        modifier = Modifier
                            .height(8.dp)
                            .width(if (active) 24.dp else 8.dp)
                            .background(if (active) palette.accentDustySky else palette.borderHairline, CircleShape)
                    )
                }
            }

            // Interactive Balance Scale Bridge Canvas
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(if (isExpanded) 240.dp else 190.dp),
                contentAlignment = Alignment.Center
            ) {
                Canvas(modifier = Modifier.fillMaxSize()) {
                    val w = size.width
                    val h = size.height
                    // Creek water
                    drawRoundRect(palette.accentDustySky.copy(alpha = 0.4f), Offset(w * 0.22f, h * 0.72f), Size(w * 0.56f, h * 0.24f), CornerRadius(24f, 24f))
                    // Fulcrum halo on level lock
                    if (state.showFulcrumHalo) {
                        drawCircle(palette.feedbackGentle.copy(alpha = 0.28f), radius = h * 0.22f, center = Offset(w * 0.50f, h * 0.56f))
                    }
                    // Fulcrum pivot
                    val fulcrum = Path().apply {
                        moveTo(w * 0.50f, h * 0.54f)
                        lineTo(w * 0.58f, h * 0.80f)
                        lineTo(w * 0.42f, h * 0.80f)
                        close()
                    }
                    drawPath(fulcrum, color = palette.inkSecondary)

                    // Tilting wooden beam
                    rotate(degrees = animatedAngle, pivot = Offset(w * 0.50f, h * 0.54f)) {
                        drawRoundRect(palette.accentOchre, Offset(w * 0.14f, h * 0.50f), Size(w * 0.72f, h * 0.08f), CornerRadius(14f, 14f))

                        // Left target weight block with subitizing dots
                        val lx = w * 0.18f
                        val ly = h * 0.28f
                        drawRoundRect(palette.accentTerracotta, Offset(lx, ly), Size(w * 0.16f, h * 0.22f), CornerRadius(12f, 12f))
                        val dots = state.targetCount
                        for (i in 0 until dots) {
                            val col = i % 3
                            val row = i / 3
                            val cx = lx + w * (0.045f + col * 0.036f)
                            val cy = ly + h * (0.07f + row * 0.07f)
                            drawCircle(
                                color = if (i < state.filledSubitizingDotCount) palette.illustrationCream else palette.inkPrimary.copy(alpha = 0.25f),
                                radius = w * 0.013f,
                                center = Offset(cx, cy)
                            )
                        }

                        // Right placed unit blocks stack
                        val rx = w * 0.68f
                        state.placedBlockIds.forEachIndexed { idx, _ ->
                            val bh = h * 0.075f
                            val by = h * 0.50f - (idx + 1) * (bh + 4f)
                            drawRoundRect(
                                color = if (idx >= state.targetCount) palette.feedbackCaution else palette.accentSage,
                                topLeft = Offset(rx, by),
                                size = Size(w * 0.12f, bh),
                                cornerRadius = CornerRadius(8f, 8f)
                            )
                        }
                    }

                    // Woodland friend crossing cue
                    val fx = when (state.friendPhase) {
                        FriendCrossingPhase.WAITING_ON_LEFT -> w * 0.09f
                        FriendCrossingPhase.CROSSING_BRIDGE -> w * 0.50f
                        FriendCrossingPhase.RESTING_ON_RIGHT -> w * 0.91f
                    }
                    val fy = h * (if (state.isFriendNodding) 0.34f else 0.40f)
                    drawCircle(palette.accentTerracotta, radius = h * 0.09f, center = Offset(fx, fy))
                    drawCircle(palette.inkPrimary, radius = h * 0.015f, center = Offset(fx + h * 0.03f, fy - h * 0.02f))
                }

                // Invisible tap target for target weight block (dot hint)
                Box(
                    modifier = Modifier
                        .align(Alignment.CenterStart)
                        .size(minControl * 1.4f)
                        .semantics {
                            contentDescription = "Target weight block with ${state.targetCount} dots"
                            role = Role.Button
                        }
                        .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                            controller.tapTargetWeightBlock()
                        }
                )

                // Tap right cradle to remove top block
                if (state.placedBlockIds.isNotEmpty() && !state.isRoundComplete) {
                    Box(
                        modifier = Modifier
                            .align(Alignment.CenterEnd)
                            .size(minControl * 1.4f)
                            .semantics {
                                contentDescription = "Remove top block from balance scale"
                                role = Role.Button
                            }
                            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                                controller.removeTopBlock()
                            }
                    )
                }
            }

            // Supply Tray OR Next Bridge Button
            if (state.isRoundComplete) {
                Surface(
                    onClick = { controller.tapNextBridge() },
                    shape = CircleShape,
                    color = palette.accentDustySky,
                    border = BorderStroke(2.dp, palette.borderHairline),
                    modifier = Modifier.height(72.dp).width(160.dp)
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Text("Next Bridge", style = CalmTypography.tileTitle, color = palette.illustrationCream)
                    }
                }
            } else {
                Surface(
                    shape = RoundedCornerShape(CalmRadii.tileCornerRadius),
                    color = palette.surfaceTile,
                    border = BorderStroke(CalmElevation.tileBorderWidth, palette.borderHairline)
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp),
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        state.allSupplyBlockIds.forEach { blockId ->
                            val available = blockId in state.availableSupplyBlockIds
                            Box(
                                modifier = Modifier
                                    .sizeIn(minWidth = minControl, minHeight = minControl)
                                    .size(if (isExpanded) 72.dp else 64.dp)
                                    .background(
                                        color = if (available) palette.accentSage else palette.surfaceSubtle,
                                        shape = RoundedCornerShape(14.dp)
                                    )
                                    .semantics {
                                        contentDescription = if (available) "Wooden unit block" else "Placed block slot"
                                        role = Role.Button
                                    }
                                    .clickable(enabled = available) { controller.tapSupplyBlock(blockId) }
                            )
                        }
                    }
                }
            }
        }
    }
}
