package com.srini.calmplay.games.berrybaskettenframe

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
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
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
fun BerryBasketTileArtwork(modifier: Modifier = Modifier) {
    val palette = CalmThemeTokens.palette
    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        // Wooden 5-frame bar
        drawRoundRect(palette.accentOchre, Offset(w * 0.12f, h * 0.44f), Size(w * 0.76f, h * 0.28f), CornerRadius(w * 0.06f, w * 0.06f))
        // Berries inside
        listOf(0.26f, 0.46f, 0.66f).forEach { x ->
            drawCircle(palette.accentTerracotta, radius = w * 0.085f, center = Offset(w * x, h * 0.58f))
            drawCircle(palette.accentSage, radius = w * 0.03f, center = Offset(w * x, h * 0.48f))
        }
    }
}

@Composable
fun BerryBasketTenFrameView(
    controller: BerryBasketTenFrameController,
    modifier: Modifier = Modifier
) {
    val state by controller.state.collectAsStateWithLifecycle()
    val palette = CalmThemeTokens.palette

    BoxWithConstraints(modifier = modifier.fillMaxSize()) {
        val isExpanded = maxWidth >= 600.dp
        val cellSize = if (isExpanded) 58.dp else 44.dp

        Column(modifier = Modifier.fillMaxSize()) {
            Box(modifier = Modifier.fillMaxWidth().weight(0.55f).background(palette.accentTerracottaTint.copy(alpha = 0.55f)))
            Box(modifier = Modifier.fillMaxWidth().weight(0.45f).background(palette.accentSageTint))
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
            // Round dots
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                BerryBasketRound.entries.forEach { round ->
                    val active = round == state.currentRound
                    Box(
                        modifier = Modifier
                            .height(8.dp)
                            .width(if (active) 24.dp else 8.dp)
                            .background(if (active) palette.accentTerracotta else palette.borderHairline, CircleShape)
                    )
                }
            }

            // Hungry woodland friend + target pips
            Row(
                horizontalArrangement = Arrangement.spacedBy(20.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Box(
                    modifier = Modifier
                        .size(if (isExpanded) 96.dp else 76.dp)
                        .clip(CircleShape)
                        .background(palette.accentTerracotta)
                        .semantics {
                            contentDescription = state.currentRound.friend.accessibilityName
                            role = Role.Button
                        }
                        .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                            controller.tapAnimal()
                        },
                    contentAlignment = Alignment.Center
                ) {
                    Canvas(modifier = Modifier.fillMaxSize()) {
                        val y = size.height * (if (state.isAnimalNodding) 0.48f else 0.42f)
                        drawCircle(palette.inkPrimary, radius = size.width * 0.07f, center = Offset(size.width * 0.36f, y))
                        drawCircle(palette.inkPrimary, radius = size.width * 0.07f, center = Offset(size.width * 0.64f, y))
                    }
                }

                // Target count pill
                Surface(
                    shape = RoundedCornerShape(20.dp),
                    color = palette.surfaceTile,
                    border = BorderStroke(CalmElevation.tileBorderWidth, palette.borderHairline)
                ) {
                    Text(
                        text = "${state.placedCount} / ${state.targetCount}",
                        style = CalmTypography.inGamePrompt,
                        color = palette.inkPrimary,
                        modifier = Modifier.padding(horizontal = 20.dp, vertical = 10.dp)
                    )
                }
            }

            // Wooden 5-frame or 2x5 10-frame tray
            Surface(
                shape = RoundedCornerShape(CalmRadii.tileCornerRadius),
                color = palette.surfaceTile,
                border = BorderStroke(CalmElevation.tileBorderWidth, palette.borderHairline),
                modifier = Modifier.clickable(enabled = state.placedCount > 0 && !state.isRoundComplete) {
                    controller.removeLastBerry()
                }
            ) {
                val rows = if (state.isTenFrame) 2 else 1
                Column(
                    modifier = Modifier.padding(16.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    repeat(rows) { r ->
                        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            repeat(5) { c ->
                                val idx = r * 5 + c
                                val isTargetSlot = idx < state.targetCount
                                val isFilled = idx < state.placedCount
                                Box(
                                    modifier = Modifier
                                        .size(cellSize)
                                        .clip(RoundedCornerShape(12.dp))
                                        .background(if (isTargetSlot) palette.surfaceSubtle else palette.canvasPrimary.copy(alpha = 0.3f)),
                                    contentAlignment = Alignment.Center
                                ) {
                                    if (isFilled) {
                                        Canvas(modifier = Modifier.fillMaxSize().padding(6.dp)) {
                                            drawCircle(color = palette.accentTerracotta, radius = size.minDimension * 0.44f, center = Offset(size.width / 2f, size.height * 0.56f))
                                            drawCircle(color = palette.accentSage, radius = size.minDimension * 0.16f, center = Offset(size.width / 2f, size.height * 0.18f))
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Berry Bush pluck button OR Next Basket button
            if (state.isReadyForNextBasket) {
                Surface(
                    onClick = { controller.tapNextBasket() },
                    shape = CircleShape,
                    color = palette.accentTerracotta,
                    border = BorderStroke(2.dp, palette.borderHairline),
                    modifier = Modifier.height(72.dp).width(168.dp)
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Text("Next Basket", style = CalmTypography.tileTitle, color = palette.illustrationCream)
                    }
                }
            } else {
                Surface(
                    onClick = { controller.tapBushBerry() },
                    enabled = !state.isRoundComplete,
                    shape = RoundedCornerShape(CalmRadii.tileCornerRadius),
                    color = palette.accentSage,
                    border = BorderStroke(2.dp, palette.borderHairline),
                    modifier = Modifier
                        .height(if (isExpanded) 84.dp else 72.dp)
                        .width(if (isExpanded) 220.dp else 188.dp)
                        .semantics { contentDescription = "Pick strawberry from leafy bush" }
                ) {
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(10.dp, Alignment.CenterHorizontally),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Canvas(modifier = Modifier.size(30.dp)) {
                            drawCircle(palette.accentTerracotta, radius = size.minDimension * 0.42f, center = Offset(size.width / 2f, size.height * 0.58f))
                            drawCircle(palette.accentSageTint, radius = size.minDimension * 0.16f, center = Offset(size.width / 2f, size.height * 0.22f))
                        }
                        Text("Pick Berry", style = CalmTypography.tileTitle, color = palette.illustrationCream)
                    }
                }
            }
        }
    }
}
