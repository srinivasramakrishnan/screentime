package com.srini.calmplay.games.meadowanimalsorter

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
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
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.srini.calmplay.core.designsystem.tokens.CalmElevation
import com.srini.calmplay.core.designsystem.tokens.CalmRadii
import com.srini.calmplay.core.designsystem.tokens.CalmSpacing
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTypography
import kotlin.math.roundToInt

@Composable
fun MeadowAnimalSorterView(
    controller: MeadowAnimalSorterController,
    modifier: Modifier = Modifier
) {
    val state by controller.state.collectAsStateWithLifecycle()
    val palette = CalmThemeTokens.palette
    val targetFrames = remember(state.currentBoard) { mutableStateMapOf<String, Rect>() }
    val pieceOrigins = remember(state.currentBoard) { mutableStateMapOf<String, Offset>() }

    BoxWithConstraints(modifier = modifier.fillMaxSize()) {
        val isExpanded = maxWidth >= 600.dp
        val isLandscape = maxWidth > maxHeight
        val targetWidth = if (isExpanded) 176.dp else if (isLandscape) 124.dp else 148.dp
        val targetHeight = if (isExpanded) 156.dp else if (isLandscape) 110.dp else 132.dp
        val pieceSize = if (isExpanded) 98.dp else 74.dp

        Column(modifier = Modifier.fillMaxSize()) {
            Box(modifier = Modifier.fillMaxWidth().weight(0.44f).background(palette.accentOchreTint.copy(alpha = 0.65f)))
            Box(modifier = Modifier.fillMaxWidth().weight(0.56f).background(palette.canvasPrimary))
        }

        if (state.showCompletionGlow) {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(palette.feedbackGentle.copy(alpha = 0.14f))
            )
        }

        Column(
            modifier = Modifier
                .fillMaxSize()
                .widthIn(max = CalmSpacing.tabletMaxContentWidth)
                .align(Alignment.Center)
                .padding(
                    horizontal = if (isExpanded) 40.dp else 20.dp,
                    vertical = if (isExpanded) 84.dp else 72.dp
                ),
            verticalArrangement = Arrangement.spacedBy(if (isExpanded) 24.dp else 16.dp, Alignment.CenterVertically),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // Quiet 3-dot board indicator
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                SorterBoard.entries.forEach { board ->
                    val active = board == state.currentBoard
                    Box(
                        modifier = Modifier
                            .height(if (isExpanded) 10.dp else 8.dp)
                            .width(if (active) 24.dp else 8.dp)
                            .clip(CircleShape)
                            .background(if (active) palette.accentOchre else palette.borderHairline)
                    )
                }
            }

            // Target plaques (2x2 on narrow portrait, 1x4 on wide/landscape)
            if (isLandscape || isExpanded) {
                Row(horizontalArrangement = Arrangement.spacedBy(if (isExpanded) 24.dp else 14.dp)) {
                    state.currentSlots.forEach { slot ->
                        TargetPlaque(slot, slot.id in state.placedSlotIds, targetWidth, targetHeight, { targetFrames[slot.id] = it }) {
                            controller.tapTarget(slot)
                        }
                    }
                }
            } else {
                Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
                    state.currentSlots.chunked(2).forEach { pair ->
                        Row(horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                            pair.forEach { slot ->
                                TargetPlaque(slot, slot.id in state.placedSlotIds, targetWidth, targetHeight, { targetFrames[slot.id] = it }) {
                                    controller.tapTarget(slot)
                                }
                            }
                        }
                    }
                }
            }

            if (state.isBoardComplete) {
                Surface(
                    onClick = { controller.tapNextBoard() },
                    shape = CircleShape,
                    color = palette.accentOchre,
                    border = BorderStroke(2.dp, palette.borderHairline),
                    modifier = Modifier.height(if (isExpanded) 88.dp else 72.dp).width(if (isExpanded) 160.dp else 136.dp)
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Text("Next Board", style = CalmTypography.tileTitle, color = palette.illustrationCream)
                    }
                }
            } else {
                Surface(
                    shape = RoundedCornerShape(CalmRadii.tileCornerRadius),
                    color = palette.surfaceTile,
                    border = BorderStroke(CalmElevation.tileBorderWidth, palette.borderHairline)
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 16.dp, vertical = 14.dp),
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        state.trayOrder.forEach { slot ->
                            val isPlaced = slot.id in state.placedSlotIds
                            val isSelected = state.selectedSlotId == slot.id
                            val isDragging = state.draggingSlotId == slot.id
                            var currentDrag by remember(slot.id, state.currentBoard) { mutableStateOf(Offset.Zero) }

                            Box(
                                modifier = Modifier
                                    .size(pieceSize)
                                    .clip(RoundedCornerShape(16.dp))
                                    .background(palette.surfaceSubtle)
                                    .onGloballyPositioned { coords -> pieceOrigins[slot.id] = coords.boundsInRoot().center },
                                contentAlignment = Alignment.Center
                            ) {
                                if (!isPlaced) {
                                    Box(
                                        modifier = Modifier
                                            .fillMaxSize()
                                            .offset {
                                                if (isDragging) {
                                                    IntOffset(currentDrag.x.roundToInt(), currentDrag.y.roundToInt())
                                                } else if (isSelected) {
                                                    IntOffset(0, -8)
                                                } else {
                                                    IntOffset.Zero
                                                }
                                            }
                                            .semantics {
                                                contentDescription = slot.pieceAccessibilityLabel
                                                role = Role.Button
                                            }
                                            .clickable(
                                                interactionSource = remember { MutableInteractionSource() },
                                                indication = null,
                                                onClick = { controller.tapPiece(slot) }
                                            )
                                            .pointerInput(slot.id, state.currentBoard) {
                                                detectDragGestures(
                                                    onDragStart = {
                                                        currentDrag = Offset.Zero
                                                        controller.beginDrag(slot)
                                                    },
                                                    onDrag = { change, dragAmount ->
                                                        change.consume()
                                                        currentDrag += dragAmount
                                                        controller.updateDrag(currentDrag)
                                                    },
                                                    onDragEnd = {
                                                        val origin = pieceOrigins[slot.id] ?: Offset.Zero
                                                        controller.endDrag(slot, origin + currentDrag, targetFrames)
                                                        currentDrag = Offset.Zero
                                                    },
                                                    onDragCancel = {
                                                        controller.endDrag(slot, Offset(-1000f, -1000f), targetFrames)
                                                        currentDrag = Offset.Zero
                                                    }
                                                )
                                            }
                                            .padding(6.dp)
                                    ) {
                                        SorterAnimalPieceView(kind = slot.piece)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun TargetPlaque(
    slot: SorterSlot,
    isPlaced: Boolean,
    width: androidx.compose.ui.unit.Dp,
    height: androidx.compose.ui.unit.Dp,
    onPositioned: (Rect) -> Unit,
    onClick: () -> Unit
) {
    val palette = CalmThemeTokens.palette
    Surface(
        onClick = onClick,
        shape = RoundedCornerShape(20.dp),
        color = palette.surfaceTile,
        border = BorderStroke(
            width = if (isPlaced) 2.dp else 1.dp,
            color = if (isPlaced) palette.feedbackGentle else palette.borderHairline
        ),
        modifier = Modifier
            .size(width = width, height = height)
            .onGloballyPositioned { coords -> onPositioned(coords.boundsInRoot()) }
            .semantics {
                contentDescription = slot.targetAccessibilityLabel
                role = Role.Button
            }
    ) {
        Box(modifier = Modifier.fillMaxSize().padding(4.dp).clip(RoundedCornerShape(18.dp))) {
            SorterTargetSceneView(slot = slot, isPlaced = isPlaced)
        }
    }
}
