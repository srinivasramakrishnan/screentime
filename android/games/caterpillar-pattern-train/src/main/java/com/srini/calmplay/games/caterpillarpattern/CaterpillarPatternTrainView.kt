package com.srini.calmplay.games.caterpillarpattern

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
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.srini.calmplay.core.designsystem.tokens.CalmElevation
import com.srini.calmplay.core.designsystem.tokens.CalmRadii
import com.srini.calmplay.core.designsystem.tokens.CalmSpacing
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTypography

@Composable
fun CaterpillarPatternTrainTileArtwork(modifier: Modifier = Modifier) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val y = h * 0.54f
        drawCircle(palette.accentSage, radius = w * 0.14f, center = Offset(w * 0.24f, y))
        drawCircle(palette.accentTerracotta, radius = w * 0.13f, center = Offset(w * 0.44f, y))
        drawCircle(palette.accentDustySky, radius = w * 0.13f, center = Offset(w * 0.64f, y))
        drawCircle(palette.accentOchre, radius = w * 0.12f, center = Offset(w * 0.80f, y))
        drawCircle(palette.inkPrimary, radius = w * 0.025f, center = Offset(w * 0.20f, y - w * 0.03f))
    }
}

@Composable
fun CaterpillarPatternTrainView(
    controller: CaterpillarPatternTrainController,
    modifier: Modifier = Modifier
) {
    val state by controller.state.collectAsStateWithLifecycle()
    val palette = CalmThemeTokens.palette

    BoxWithConstraints(modifier = modifier.fillMaxSize()) {
        val isExpanded = maxWidth >= 600.dp
        val beadSize = if (isExpanded) 68.dp else 52.dp

        Column(modifier = Modifier.fillMaxSize()) {
            Box(modifier = Modifier.fillMaxWidth().weight(0.55f).background(palette.accentSageTint.copy(alpha = 0.7f)))
            Box(modifier = Modifier.fillMaxWidth().weight(0.45f).background(palette.canvasPrimary))
        }

        Column(
            modifier = Modifier
                .fillMaxSize()
                .widthIn(max = CalmSpacing.tabletMaxContentWidth)
                .align(Alignment.Center)
                .padding(horizontal = 20.dp, vertical = 72.dp),
            verticalArrangement = Arrangement.SpaceBetween,
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // Round indicator dots
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                PatternTrainRound.entries.forEach { round ->
                    val active = round == state.currentRound
                    Box(
                        modifier = Modifier
                            .height(8.dp)
                            .width(if (active) 24.dp else 8.dp)
                            .background(if (active) palette.accentSage else palette.borderHairline, CircleShape)
                    )
                }
            }

            // Caterpillar train row
            Row(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                // Smiling head (tap to hear pattern echo)
                Box(
                    modifier = Modifier
                        .size(beadSize * 1.15f)
                        .clip(CircleShape)
                        .background(palette.accentSage)
                        .semantics {
                            contentDescription = "Caterpillar head. Tap to hear pattern."
                            role = Role.Button
                        }
                        .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                            controller.tapCaterpillarHead()
                        },
                    contentAlignment = Alignment.Center
                ) {
                    Canvas(modifier = Modifier.fillMaxSize()) {
                        drawCircle(palette.inkPrimary, radius = size.width * 0.08f, center = Offset(size.width * 0.36f, size.height * 0.42f))
                        drawCircle(palette.inkPrimary, radius = size.width * 0.08f, center = Offset(size.width * 0.64f, size.height * 0.42f))
                    }
                }

                // Filled segments
                state.allFilledSegments.forEachIndexed { idx, bead ->
                    val highlighted = state.echoHighlightedIndex == idx
                    Box(
                        modifier = Modifier
                            .size(beadSize)
                            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                                controller.tapFilledSegment(idx)
                            },
                        contentAlignment = Alignment.Center
                    ) {
                        Canvas(modifier = Modifier.fillMaxSize()) {
                            drawCircle(color = bead.colorToken.color(palette.isDark))
                            if (highlighted) {
                                drawCircle(
                                    color = palette.illustrationCream,
                                    style = Stroke(width = 6f)
                                )
                            }
                        }
                    }
                }

                // Missing tail slots
                val remainingCount = (state.currentRound.expectedTailSlots.size - state.filledTailBeads.size).coerceAtLeast(0)
                repeat(remainingCount) { idx ->
                    Box(
                        modifier = Modifier
                            .size(beadSize)
                            .clip(CircleShape)
                            .background(if (idx == 0) palette.surfaceTile else palette.surfaceSubtle)
                    )
                }
            }

            // Wooden bead tray OR Next Train button
            if (state.isRoundComplete) {
                Surface(
                    onClick = { controller.tapNextTrain() },
                    shape = CircleShape,
                    color = palette.accentSage,
                    border = BorderStroke(2.dp, palette.borderHairline),
                    modifier = Modifier.height(72.dp).width(160.dp)
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Text(
                            text = if (state.completionPhase == CompletionAnimationPhase.BUTTERFLY_UNFOLDED) "Next Butterfly" else "Next Train",
                            style = CalmTypography.tileTitle,
                            color = palette.illustrationCream
                        )
                    }
                }
            } else {
                Surface(
                    shape = RoundedCornerShape(CalmRadii.tileCornerRadius),
                    color = palette.surfaceTile,
                    border = BorderStroke(CalmElevation.tileBorderWidth, palette.borderHairline)
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 20.dp, vertical = 14.dp),
                        horizontalArrangement = Arrangement.spacedBy(18.dp)
                    ) {
                        state.currentRound.trayChoices.forEachIndexed { idx, bead ->
                            Box(
                                modifier = Modifier
                                    .size(if (isExpanded) 78.dp else 66.dp)
                                    .clip(CircleShape)
                                    .background(bead.colorToken.color(palette.isDark))
                                    .semantics {
                                        contentDescription = bead.accessibilityName
                                        role = Role.Button
                                    }
                                    .clickable { controller.tapTrayBead(idx) }
                            )
                        }
                    }
                }
            }
        }
    }
}
