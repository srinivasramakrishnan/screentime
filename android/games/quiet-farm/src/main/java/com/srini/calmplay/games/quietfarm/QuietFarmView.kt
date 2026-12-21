package com.srini.calmplay.games.quietfarm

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
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.srini.calmplay.core.designsystem.tokens.CalmRadii
import com.srini.calmplay.core.designsystem.tokens.CalmSpacing
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTouchTargets
import kotlin.math.hypot
import kotlin.math.roundToInt

/**
 * Tactile wooden-toy Quiet Farm 2.0 scene supporting phone/tablet portrait & landscape.
 * Dual-mode feeding (tap food then animal, OR single-finger drag), barn door reveal,
 * cow milk pail, sheep wool basket, hen egg -> baby chick, and draggable tractor + trailer.
 */
@Composable
fun QuietFarmView(
    controller: QuietFarmController,
    modifier: Modifier = Modifier
) {
    val state by controller.state.collectAsStateWithLifecycle()
    val palette = CalmThemeTokens.palette
    val animalBounds = remember { mutableStateMapOf<FarmAnimal, Rect>() }
    var draggingFood by remember { mutableStateOf<FarmFood?>(null) }
    var dragRootPosition by remember { mutableStateOf(Offset.Zero) }
    var stageOriginInRoot by remember { mutableStateOf(Offset.Zero) }

    BoxWithConstraints(
        modifier = modifier
            .fillMaxSize()
            .onGloballyPositioned { coords -> stageOriginInRoot = coords.boundsInRoot().topLeft }
    ) {
        val isExpanded = maxWidth >= 600.dp
        val isLandscape = maxWidth > maxHeight
        val minControl = if (isExpanded) CalmTouchTargets.tabletControlMin else CalmTouchTargets.phoneControlMin
        val barnWidth = if (isExpanded) 196.dp else if (isLandscape) 128.dp else 148.dp
        val barnHeight = if (isExpanded) 166.dp else if (isLandscape) 110.dp else 126.dp
        val animalWidth = if (isExpanded) 114.dp else if (isLandscape) 82.dp else 94.dp
        val animalHeight = if (isExpanded) 96.dp else if (isLandscape) 68.dp else 78.dp
        val propSize = if (isExpanded) 72.dp else 64.dp
        val foodSlotSize = if (isExpanded) 76.dp else 64.dp
        val tractorWidth = if (isExpanded) 196.dp else if (isLandscape) 142.dp else 154.dp

        // Background: 3 calm matte layers (sky wash + distant pasture + ground)
        Column(modifier = Modifier.fillMaxSize()) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(0.40f)
                    .background(palette.accentDustySkyTint)
            )
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(0.60f)
                    .background(palette.accentSageTint)
            )
        }

        Column(
            modifier = Modifier
                .fillMaxSize()
                .widthIn(max = CalmSpacing.tabletMaxContentWidth)
                .align(Alignment.Center)
                .padding(
                    start = if (isExpanded) 36.dp else if (isLandscape) 20.dp else 16.dp,
                    end = if (isExpanded) 36.dp else if (isLandscape) 20.dp else 16.dp,
                    top = if (isExpanded) 84.dp else if (isLandscape) 58.dp else 74.dp,
                    bottom = if (isExpanded) 28.dp else 16.dp
                ),
            verticalArrangement = Arrangement.spacedBy(if (isExpanded) 18.dp else if (isLandscape) 8.dp else 14.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // Barn row
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = if (isExpanded) Arrangement.SpaceBetween else Arrangement.Start,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Box(
                    modifier = Modifier
                        .sizeIn(minWidth = minControl, minHeight = minControl)
                        .size(width = barnWidth, height = barnHeight)
                        .semantics {
                            contentDescription = if (state.isBarnOpen) "Wooden barn, doors open" else "Wooden barn, doors closed"
                            role = Role.Button
                        }
                        .clickable(
                            interactionSource = remember { MutableInteractionSource() },
                            indication = null,
                            onClick = { controller.tapBarn() }
                        )
                ) {
                    WoodenBarnView(
                        isOpen = state.isBarnOpen,
                        reveal = state.barnReveal,
                        deliveredHayCount = state.deliveredHayCount,
                        deliveryHighlight = state.isBarnDeliveryHighlighted
                    )
                }

                if (isExpanded) {
                    FeedTrayRow(
                        selectedFood = state.selectedFood,
                        draggingFood = draggingFood,
                        slotSize = foodSlotSize,
                        minControl = minControl,
                        onTapFood = controller::tapFood,
                        onDragStart = { food, rootPos ->
                            draggingFood = food
                            dragRootPosition = rootPos
                        },
                        onDragMove = { rootPos -> dragRootPosition = rootPos },
                        onDragEnd = { food ->
                            val target = hitTestAnimal(dragRootPosition, animalBounds)
                            draggingFood = null
                            controller.dropFood(food, target)
                        }
                    )
                }
            }

            // Three Animal Care Stations
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceEvenly,
                verticalAlignment = Alignment.Bottom
            ) {
                // Cow + Milk Pail
                AnimalStation(
                    compact = !isExpanded,
                    animal = {
                        AnimalHitBox(
                            animal = FarmAnimal.COW,
                            width = animalWidth,
                            height = animalHeight,
                            minControl = minControl,
                            onPositioned = { rect -> animalBounds[FarmAnimal.COW] = rect },
                            onClick = { controller.tapAnimal(FarmAnimal.COW) }
                        ) {
                            WoodenCowIllustration(
                                isHappy = FarmAnimal.COW in state.activeAnimals,
                                isEating = FarmAnimal.COW in state.feedingAnimals
                            )
                        }
                    },
                    secondary = {
                        Box(
                            modifier = Modifier
                                .sizeIn(minWidth = minControl, minHeight = minControl)
                                .size(propSize)
                                .semantics {
                                    contentDescription = if (state.isMilkPailFilled) "Milk pail, full" else "Milk pail, empty"
                                    role = Role.Button
                                }
                                .clickable(
                                    interactionSource = remember { MutableInteractionSource() },
                                    indication = null,
                                    onClick = { controller.tapMilkPail() }
                                )
                        ) {
                            WoodenMilkPailView(
                                isFilled = state.isMilkPailFilled,
                                isSwirling = state.isMilkPailSwirling
                            )
                        }
                    }
                )

                // Sheep + Wool Basket
                AnimalStation(
                    compact = !isExpanded,
                    animal = {
                        AnimalHitBox(
                            animal = FarmAnimal.SHEEP,
                            width = animalWidth,
                            height = animalHeight,
                            minControl = minControl,
                            onPositioned = { rect -> animalBounds[FarmAnimal.SHEEP] = rect },
                            onClick = {
                                if (state.hasWoolTuftReady && state.selectedFood == null) {
                                    controller.tapWoolTuft()
                                } else {
                                    controller.tapAnimal(FarmAnimal.SHEEP)
                                }
                            }
                        ) {
                            WoodenSheepIllustration(
                                isHappy = FarmAnimal.SHEEP in state.activeAnimals,
                                isEating = FarmAnimal.SHEEP in state.feedingAnimals,
                                hasWoolTuft = state.hasWoolTuftReady
                            )
                        }
                    },
                    secondary = {
                        Box(
                            modifier = Modifier
                                .sizeIn(minWidth = minControl, minHeight = minControl)
                                .size(propSize)
                                .semantics {
                                    contentDescription = "Wool basket with ${state.woolBasketCount} wool puffs"
                                    role = Role.Button
                                }
                                .clickable(
                                    interactionSource = remember { MutableInteractionSource() },
                                    indication = null,
                                    onClick = { controller.tapWoolBasket() }
                                )
                        ) {
                            WovenWoolBasketView(count = state.woolBasketCount)
                        }
                    }
                )

                // Hen + Egg/Chick Nest
                AnimalStation(
                    compact = !isExpanded,
                    animal = {
                        AnimalHitBox(
                            animal = FarmAnimal.HEN,
                            width = animalWidth * 0.90f,
                            height = animalHeight * 0.92f,
                            minControl = minControl,
                            onPositioned = { rect -> animalBounds[FarmAnimal.HEN] = rect },
                            onClick = { controller.tapAnimal(FarmAnimal.HEN) }
                        ) {
                            WoodenHenIllustration(
                                isPecking = FarmAnimal.HEN in state.feedingAnimals,
                                isHappy = FarmAnimal.HEN in state.activeAnimals
                            )
                        }
                    },
                    secondary = {
                        Box(
                            modifier = Modifier
                                .sizeIn(minWidth = minControl, minHeight = minControl)
                                .size(propSize)
                                .semantics {
                                    contentDescription = when (state.henNestState) {
                                        HenNestState.EMPTY -> "Straw nest, empty"
                                        HenNestState.SPECKLED_EGG -> "Speckled egg, tap to hatch"
                                        HenNestState.HATCHED_CHICK -> "Baby chick in nest"
                                    }
                                    role = Role.Button
                                }
                                .clickable(
                                    interactionSource = remember { MutableInteractionSource() },
                                    indication = null,
                                    onClick = { controller.tapEggOrChick() }
                                )
                        ) {
                            WarmStrawNestView(
                                state = state.henNestState,
                                isChickHopping = state.isChickHopping
                            )
                        }
                    }
                )
            }

            if (!isExpanded) {
                FeedTrayRow(
                    selectedFood = state.selectedFood,
                    draggingFood = draggingFood,
                    slotSize = foodSlotSize,
                    minControl = minControl,
                    onTapFood = controller::tapFood,
                    onDragStart = { food, rootPos ->
                        draggingFood = food
                        dragRootPosition = rootPos
                    },
                    onDragMove = { rootPos -> dragRootPosition = rootPos },
                    onDragEnd = { food ->
                        val target = hitTestAnimal(dragRootPosition, animalBounds)
                        draggingFood = null
                        controller.dropFood(food, target)
                    }
                )
            }

            // Tractor Lane + Haystack
            TractorLane(
                tractorProgress = state.tractorProgress,
                wheelDegrees = state.tractorWheelDegrees,
                cargo = state.trailerCargo,
                tractorWidth = tractorWidth,
                isExpanded = isExpanded,
                onDragProgress = controller::updateTractorDrag,
                onDragEnd = controller::endTractorDrag,
                onTapTractor = controller::tapTractor,
                onTapHaystack = controller::tapHaystack
            )
        }

        // Floating dragged food prop
        val activeDrag = draggingFood
        if (activeDrag != null) {
            val density = LocalDensity.current
            val sizePx = with(density) { (foodSlotSize * 0.9f).toPx() }
            Box(
                modifier = Modifier
                    .size(foodSlotSize * 0.9f)
                    .offset {
                        IntOffset(
                            (dragRootPosition.x - stageOriginInRoot.x - sizePx / 2f).roundToInt(),
                            (dragRootPosition.y - stageOriginInRoot.y - sizePx / 2f).roundToInt()
                        )
                    }
            ) {
                FarmFoodIllustration(food = activeDrag)
            }
        }
    }
}

@Composable
private fun AnimalStation(
    compact: Boolean,
    animal: @Composable () -> Unit,
    secondary: @Composable () -> Unit
) {
    if (compact) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            animal()
            secondary()
        }
    } else {
        Row(
            verticalAlignment = Alignment.Bottom,
            horizontalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            animal()
            secondary()
        }
    }
}

@Composable
private fun AnimalHitBox(
    animal: FarmAnimal,
    width: androidx.compose.ui.unit.Dp,
    height: androidx.compose.ui.unit.Dp,
    minControl: androidx.compose.ui.unit.Dp,
    onPositioned: (Rect) -> Unit,
    onClick: () -> Unit,
    content: @Composable () -> Unit
) {
    Box(
        modifier = Modifier
            .sizeIn(minWidth = minControl, minHeight = minControl)
            .size(width = width, height = height)
            .onGloballyPositioned { coords -> onPositioned(coords.boundsInRoot()) }
            .semantics {
                contentDescription = animal.accessibilityLabel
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
private fun FeedTrayRow(
    selectedFood: FarmFood?,
    draggingFood: FarmFood?,
    slotSize: androidx.compose.ui.unit.Dp,
    minControl: androidx.compose.ui.unit.Dp,
    onTapFood: (FarmFood) -> Unit,
    onDragStart: (FarmFood, Offset) -> Unit,
    onDragMove: (Offset) -> Unit,
    onDragEnd: (FarmFood) -> Unit
) {
    val palette = CalmThemeTokens.palette
    Surface(
        shape = RoundedCornerShape(CalmRadii.tileCornerRadius * 0.85f),
        color = palette.surfaceTile,
        border = BorderStroke(1.5.dp, palette.borderHairline)
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 14.dp, vertical = 8.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            FarmFood.entries.forEach { food ->
                val isSelected = selectedFood == food
                val isDragging = draggingFood == food
                var slotOrigin by remember { mutableStateOf(Offset.Zero) }
                var currentPointer by remember { mutableStateOf(Offset.Zero) }

                Box(
                    modifier = Modifier
                        .sizeIn(minWidth = minControl, minHeight = minControl)
                        .size(slotSize)
                        .clip(RoundedCornerShape(16.dp))
                        .background(if (isSelected) palette.accentOchreTint else palette.surfaceSubtle.copy(alpha = 0.65f))
                        .onGloballyPositioned { coords -> slotOrigin = coords.boundsInRoot().topLeft }
                        .semantics {
                            contentDescription = food.accessibilityLabel
                            role = Role.Button
                        }
                        .clickable { onTapFood(food) }
                        .pointerInput(food) {
                            detectDragGestures(
                                onDragStart = { startOffset ->
                                    currentPointer = slotOrigin + startOffset
                                    onDragStart(food, currentPointer)
                                },
                                onDrag = { change, dragAmount ->
                                    change.consume()
                                    currentPointer += dragAmount
                                    onDragMove(currentPointer)
                                },
                                onDragEnd = { onDragEnd(food) },
                                onDragCancel = { onDragEnd(food) }
                            )
                        }
                        .padding(8.dp),
                    contentAlignment = Alignment.Center
                ) {
                    FarmFoodIllustration(
                        food = food,
                        modifier = Modifier.alpha(if (isDragging) 0.30f else 1f)
                    )
                }
            }
        }
    }
}

@Composable
private fun TractorLane(
    tractorProgress: Float,
    wheelDegrees: Float,
    cargo: TrailerCargo,
    tractorWidth: androidx.compose.ui.unit.Dp,
    isExpanded: Boolean,
    onDragProgress: (Float) -> Unit,
    onDragEnd: () -> Unit,
    onTapTractor: () -> Unit,
    onTapHaystack: () -> Unit
) {
    val palette = CalmThemeTokens.palette
    val laneHeight = if (isExpanded) 96.dp else 78.dp
    val density = LocalDensity.current

    BoxWithConstraints(
        modifier = Modifier
            .fillMaxWidth()
            .height(laneHeight),
        contentAlignment = Alignment.CenterStart
    ) {
        val usableTrackPx = with(density) { (maxWidth - tractorWidth).coerceAtLeast(1.dp).toPx() }
        val xOffsetPx = usableTrackPx * tractorProgress

        // Soft dirt meadow lane
        Surface(
            shape = RoundedCornerShape(laneHeight * 0.35f),
            color = palette.surfaceSubtle,
            border = BorderStroke(1.dp, palette.borderHairline),
            modifier = Modifier
                .fillMaxWidth()
                .height(if (isExpanded) 44.dp else 34.dp)
                .align(Alignment.BottomCenter)
        ) {}

        // Haystack on far right edge
        Box(
            modifier = Modifier
                .sizeIn(minWidth = CalmTouchTargets.phoneControlMin, minHeight = CalmTouchTargets.phoneControlMin)
                .width(if (isExpanded) 56.dp else 44.dp)
                .fillMaxHeight(0.55f)
                .align(Alignment.BottomEnd)
                .semantics {
                    contentDescription = "Meadow haystack. Tap to reload hay."
                    role = Role.Button
                }
                .clickable(
                    interactionSource = remember { MutableInteractionSource() },
                    indication = null,
                    onClick = onTapHaystack
                )
        ) {
            MeadowHaystackView()
        }

        // Draggable & tappable wooden tractor + hitched trailer
        Box(
            modifier = Modifier
                .offset { IntOffset(xOffsetPx.roundToInt(), 0) }
                .size(width = tractorWidth, height = laneHeight * 0.86f)
                .semantics {
                    contentDescription = "Wooden tractor with trailer"
                    role = Role.Button
                }
                .clickable(
                    interactionSource = remember { MutableInteractionSource() },
                    indication = null,
                    onClick = onTapTractor
                )
                .pointerInput(usableTrackPx) {
                    detectDragGestures(
                        onDrag = { change, dragAmount ->
                            change.consume()
                            val deltaProgress = dragAmount.x / usableTrackPx
                            onDragProgress(tractorProgress + deltaProgress)
                        },
                        onDragEnd = onDragEnd,
                        onDragCancel = onDragEnd
                    )
                }
        ) {
            WoodenTractorWithTrailerView(
                wheelDegrees = wheelDegrees,
                cargo = cargo
            )
        }
    }
}

private fun hitTestAnimal(point: Offset, bounds: Map<FarmAnimal, Rect>): FarmAnimal? {
    val paddingPx = 64f
    var bestAnimal: FarmAnimal? = null
    var bestDist = Float.MAX_VALUE
    bounds.forEach { (animal, rect) ->
        val expanded = Rect(
            left = rect.left - paddingPx,
            top = rect.top - paddingPx,
            right = rect.right + paddingPx,
            bottom = rect.bottom + paddingPx
        )
        if (expanded.contains(point)) {
            val d = hypot(point.x - rect.center.x, point.y - rect.center.y)
            if (d < bestDist) {
                bestDist = d
                bestAnimal = animal
            }
        }
    }
    return bestAnimal
}
