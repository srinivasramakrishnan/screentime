package com.srini.calmplay.games.forestfriends

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.tween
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
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.layout.widthIn
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.srini.calmplay.core.designsystem.tokens.CalmColors
import com.srini.calmplay.core.designsystem.tokens.CalmSpacing
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTouchTargets
import kotlin.math.roundToInt

@Composable
fun ForestFriendsView(
    controller: ForestFriendsController,
    modifier: Modifier = Modifier
) {
    val state by controller.state.collectAsStateWithLifecycle()
    val palette = CalmThemeTokens.palette
    var basketBounds by remember { mutableStateOf(Rect.Zero) }
    val acornOrigins = remember { mutableStateMapOf<Int, Offset>() }
    val dragOffsets = remember { mutableStateMapOf<Int, Offset>() }
    var isHoveringBasket by remember { mutableStateOf(false) }

    val skyColor by animateColorAsState(
        targetValue = if (state.isTwilight) CalmColors.accentDustySkyTint.darkColor else palette.accentSageTint,
        animationSpec = tween(500),
        label = "forestSky"
    )
    val groundColor by animateColorAsState(
        targetValue = if (state.isTwilight) CalmColors.canvasPrimary.darkColor else palette.canvasPrimary,
        animationSpec = tween(500),
        label = "forestGround"
    )

    BoxWithConstraints(modifier = modifier.fillMaxSize()) {
        val isExpanded = maxWidth >= 600.dp
        val isLandscape = maxWidth > maxHeight
        val minControl = if (isExpanded) CalmTouchTargets.tabletControlMin else CalmTouchTargets.phoneControlMin
        val habitatSize = if (isExpanded) 132.dp else if (isLandscape) 92.dp else 108.dp
        val acornHitTarget = if (isExpanded) 72.dp else 64.dp
        val skyToggleSize = if (isExpanded) 84.dp else 68.dp

        Column(modifier = Modifier.fillMaxSize()) {
            Box(modifier = Modifier.fillMaxWidth().weight(0.40f).background(skyColor))
            Box(modifier = Modifier.fillMaxWidth().weight(0.60f).background(groundColor))
        }

        // Upper-right Sun <-> Moon Sky Toggle
        Box(
            modifier = Modifier
                .align(Alignment.TopEnd)
                .padding(top = 12.dp, end = if (isExpanded) 36.dp else 18.dp)
                .size(skyToggleSize)
                .semantics {
                    contentDescription = if (state.isTwilight) "Moon toggle. Tap for daylight." else "Sun toggle. Tap for twilight."
                    role = Role.Button
                }
                .clickable(
                    interactionSource = remember { MutableInteractionSource() },
                    indication = null,
                    onClick = { controller.toggleSkyMode() }
                )
        ) {
            SunMoonSkyToggleIllustration(isTwilight = state.isTwilight)
        }

        // Twilight calm fireflies (static until tapped)
        if (state.isTwilight) {
            Row(
                modifier = Modifier
                    .align(Alignment.TopCenter)
                    .padding(top = if (isExpanded) 90.dp else 72.dp)
                    .fillMaxWidth(0.7f),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                ForestFriendsController.FIREFLY_IDS.forEach { fireflyId ->
                    val glowing = fireflyId in state.glowingFireflies
                    Box(
                        modifier = Modifier
                            .size(minControl)
                            .semantics {
                                contentDescription = if (glowing) "Glowing firefly" else "Resting firefly"
                                role = Role.Button
                            }
                            .clickable(
                                interactionSource = remember { MutableInteractionSource() },
                                indication = null,
                                onClick = { controller.tapFirefly(fireflyId) }
                            )
                    ) {
                        CalmFireflyIllustration(isGlowing = glowing)
                    }
                }
            }
        }

        Column(
            modifier = Modifier
                .fillMaxSize()
                .widthIn(max = CalmSpacing.tabletMaxContentWidth)
                .align(Alignment.Center)
                .padding(
                    start = if (isExpanded) 40.dp else 18.dp,
                    end = if (isExpanded) 40.dp else 18.dp,
                    top = if (isExpanded) 96.dp else 80.dp,
                    bottom = 24.dp
                ),
            verticalArrangement = Arrangement.spacedBy(if (isExpanded) 24.dp else 14.dp, Alignment.CenterVertically),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            if (isLandscape || isExpanded) {
                Row(horizontalArrangement = Arrangement.spacedBy(if (isExpanded) 36.dp else 20.dp), verticalAlignment = Alignment.Bottom) {
                    HabitatButton(habitatSize, minControl, "Bear in oak tree hollow", { controller.tapBearTrunk() }) {
                        BearOakHollowIllustration(state.isBearRevealed, state.isBearWaving, state.isTwilight)
                    }
                    HabitatButton(habitatSize * 1.1f, minControl, "Owl in pine tree", { controller.tapOwl() }) {
                        OwlPineTreeIllustration(state.isOwlAwake, state.isOwlSpreadingWings)
                    }
                    HabitatButton(habitatSize, minControl, "Deer beside mossy boulder", { controller.tapDeerRock() }) {
                        DeerMossyBoulderIllustration(state.isDeerRevealed, state.isTwilight)
                    }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(if (isExpanded) 32.dp else 18.dp), verticalAlignment = Alignment.Bottom) {
                    HabitatButton(habitatSize, minControl, "Fox behind ferns", { controller.tapFoxBush() }) {
                        FoxFernBushIllustration(state.isFoxRevealed, state.isTwilight)
                    }
                    SquirrelAcornStation(
                        state = state,
                        habitatSize = habitatSize,
                        acornHitTarget = acornHitTarget,
                        isHoveringBasket = isHoveringBasket,
                        onBasketPositioned = { basketBounds = it },
                        onTapBasket = controller::tapSquirrelOrBasket,
                        onTapAcorn = controller::tapAcorn,
                        onAcornPositioned = { id, origin -> acornOrigins[id] = origin },
                        onDragStart = { id -> controller.beginDraggingAcorn(id) },
                        onDragDelta = { id, delta ->
                            val next = (dragOffsets[id] ?: Offset.Zero) + delta
                            dragOffsets[id] = next
                            val pos = (acornOrigins[id] ?: Offset.Zero) + next
                            isHoveringBasket = isInsideExpanded(pos, basketBounds)
                        },
                        onDragEnd = { id ->
                            val pos = (acornOrigins[id] ?: Offset.Zero) + (dragOffsets[id] ?: Offset.Zero)
                            val hit = isInsideExpanded(pos, basketBounds)
                            dragOffsets.remove(id)
                            isHoveringBasket = false
                            controller.endDraggingAcorn(id, hit)
                        },
                        dragOffsets = dragOffsets
                    )
                }
            } else {
                Row(horizontalArrangement = Arrangement.spacedBy(20.dp), verticalAlignment = Alignment.Bottom) {
                    HabitatButton(habitatSize, minControl, "Bear in oak tree hollow", { controller.tapBearTrunk() }) {
                        BearOakHollowIllustration(state.isBearRevealed, state.isBearWaving, state.isTwilight)
                    }
                    HabitatButton(habitatSize * 1.08f, minControl, "Owl in pine tree", { controller.tapOwl() }) {
                        OwlPineTreeIllustration(state.isOwlAwake, state.isOwlSpreadingWings)
                    }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(20.dp), verticalAlignment = Alignment.Bottom) {
                    HabitatButton(habitatSize, minControl, "Fox behind ferns", { controller.tapFoxBush() }) {
                        FoxFernBushIllustration(state.isFoxRevealed, state.isTwilight)
                    }
                    HabitatButton(habitatSize, minControl, "Deer beside mossy boulder", { controller.tapDeerRock() }) {
                        DeerMossyBoulderIllustration(state.isDeerRevealed, state.isTwilight)
                    }
                }
                SquirrelAcornStation(
                    state = state,
                    habitatSize = habitatSize,
                    acornHitTarget = acornHitTarget,
                    isHoveringBasket = isHoveringBasket,
                    onBasketPositioned = { basketBounds = it },
                    onTapBasket = controller::tapSquirrelOrBasket,
                    onTapAcorn = controller::tapAcorn,
                    onAcornPositioned = { id, origin -> acornOrigins[id] = origin },
                    onDragStart = { id -> controller.beginDraggingAcorn(id) },
                    onDragDelta = { id, delta ->
                        val next = (dragOffsets[id] ?: Offset.Zero) + delta
                        dragOffsets[id] = next
                        val pos = (acornOrigins[id] ?: Offset.Zero) + next
                        isHoveringBasket = isInsideExpanded(pos, basketBounds)
                    },
                    onDragEnd = { id ->
                        val pos = (acornOrigins[id] ?: Offset.Zero) + (dragOffsets[id] ?: Offset.Zero)
                        val hit = isInsideExpanded(pos, basketBounds)
                        dragOffsets.remove(id)
                        isHoveringBasket = false
                        controller.endDraggingAcorn(id, hit)
                    },
                    dragOffsets = dragOffsets
                )
            }
        }
    }
}

@Composable
private fun HabitatButton(
    size: Dp,
    minControl: Dp,
    label: String,
    onClick: () -> Unit,
    content: @Composable () -> Unit
) {
    Box(
        modifier = Modifier
            .sizeIn(minWidth = minControl, minHeight = minControl)
            .size(size)
            .semantics {
                contentDescription = label
                role = Role.Button
            }
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null,
                onClick = onClick
            )
    ) {
        content()
    }
}

@Composable
private fun SquirrelAcornStation(
    state: ForestFriendsUiState,
    habitatSize: Dp,
    acornHitTarget: Dp,
    isHoveringBasket: Boolean,
    onBasketPositioned: (Rect) -> Unit,
    onTapBasket: () -> Unit,
    onTapAcorn: (Int) -> Unit,
    onAcornPositioned: (Int, Offset) -> Unit,
    onDragStart: (Int) -> Unit,
    onDragDelta: (Int, Offset) -> Unit,
    onDragEnd: (Int) -> Unit,
    dragOffsets: Map<Int, Offset>
) {
    Row(verticalAlignment = Alignment.Bottom, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        Box(
            modifier = Modifier
                .size(width = habitatSize * 1.06f, height = habitatSize * 0.88f)
                .onGloballyPositioned { coords -> onBasketPositioned(coords.boundsInRoot()) }
                .semantics {
                    contentDescription = "Squirrel with acorn basket, ${state.collectedAcorns.size} of 3"
                    role = Role.Button
                }
                .clickable(
                    interactionSource = remember { MutableInteractionSource() },
                    indication = null,
                    onClick = onTapBasket
                )
        ) {
            SquirrelBasketIllustration(
                collectedCount = state.collectedAcorns.size,
                isNibbling = state.isSquirrelNibbling,
                isDropTargetHighlighted = isHoveringBasket
            )
        }

        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            ForestFriendsController.ACORN_IDS.forEach { acornId ->
                val collected = acornId in state.collectedAcorns
                val offset = dragOffsets[acornId] ?: Offset.Zero
                Box(
                    modifier = Modifier
                        .size(acornHitTarget)
                        .alpha(if (collected) 0f else if (state.isTwilight) 0.55f else 1f)
                        .offset { IntOffset(offset.x.roundToInt(), offset.y.roundToInt()) }
                        .onGloballyPositioned { coords -> onAcornPositioned(acornId, coords.boundsInRoot().center) }
                        .semantics {
                            contentDescription = "Acorn ${acornId + 1}"
                            role = Role.Button
                        }
                        .clickable(enabled = !collected && !state.isTwilight) { onTapAcorn(acornId) }
                        .pointerInput(acornId, collected, state.isTwilight) {
                            if (collected || state.isTwilight) return@pointerInput
                            detectDragGestures(
                                onDragStart = { onDragStart(acornId) },
                                onDrag = { change, dragAmount ->
                                    change.consume()
                                    onDragDelta(acornId, dragAmount)
                                },
                                onDragEnd = { onDragEnd(acornId) },
                                onDragCancel = { onDragEnd(acornId) }
                            )
                        }
                        .padding(6.dp)
                ) {
                    ChunkyAcornIllustration()
                }
            }
        }
    }
}

private fun isInsideExpanded(point: Offset, rect: Rect): Boolean {
    if (rect == Rect.Zero) return false
    val pad = 72f
    return point.x in (rect.left - pad)..(rect.right + pad) &&
        point.y in (rect.top - pad)..(rect.bottom + pad)
}
