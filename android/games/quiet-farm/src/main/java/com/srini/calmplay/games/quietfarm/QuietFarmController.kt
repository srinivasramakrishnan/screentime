package com.srini.calmplay.games.quietfarm

import com.srini.calmplay.core.minigamekit.CalmAcousticCue
import com.srini.calmplay.core.minigamekit.MiniGameContext
import com.srini.calmplay.core.minigamekit.MiniGameLifecycle
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min

/**
 * Pure Kotlin controller for Quiet Farm 2.0 (`quiet-farm`), exposing immutable [QuietFarmUiState].
 * Mirrors iOS `QuietFarmController` 1:1 with zero fail states and 100% mute parity.
 */
class QuietFarmController(
    private val context: MiniGameContext,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
    private val ownsScope: Boolean = true
) : MiniGameLifecycle {

    private val animalResetJobs = mutableMapOf<FarmAnimal, Job>()
    private var tractorRestJob: Job? = null
    private val secondaryJobs = mutableMapOf<String, Job>()
    private var hasPlayedDragRollCue = false
    private var tractorDirection = -1.0f

    private val _state = MutableStateFlow(
        QuietFarmUiState(
            barnReveal = BarnRevealKind.fromRawValue(
                context.storage.getInt(BARN_REVEAL_STORAGE_KEY, 0)
            )
        )
    )
    val state: StateFlow<QuietFarmUiState> = _state.asStateFlow()

    val hasPendingTasks: Boolean
        get() = animalResetJobs.isNotEmpty() || tractorRestJob != null || secondaryJobs.isNotEmpty()

    // region Barn Door

    fun tapBarn() {
        val current = _state.value
        if (current.isPaused) return

        val nextReveal = if (!current.isBarnOpen) {
            val toggled = current.barnReveal.next()
            context.storage.putInt(BARN_REVEAL_STORAGE_KEY, toggled.rawValue)
            toggled
        } else {
            current.barnReveal
        }
        val nextOpen = !current.isBarnOpen
        _state.update { it.copy(isBarnOpen = nextOpen, barnReveal = nextReveal) }

        context.haptics.playSoftImpact(0.55f)
        context.audio.playAcousticCue(CalmAcousticCue.BARN_DOOR)

        if (nextOpen) {
            deliverHayIfAtOpenBarn()
        }
    }

    // endregion

    // region Feed Tray & Dual-Mode Feeding (Tap OR Drag)

    fun tapFood(food: FarmFood) {
        if (_state.value.isPaused) return
        _state.update { current ->
            current.copy(selectedFood = if (current.selectedFood == food) null else food)
        }
        context.haptics.playSoftImpact(0.52f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
    }

    fun dropFood(food: FarmFood, onto: FarmAnimal?): Boolean {
        if (_state.value.isPaused) return false
        _state.update { it.copy(selectedFood = null) }

        if (onto == null || food.targetAnimal != onto) {
            // Zero fail sound or shake — gentle calm glide-back cue only.
            context.audio.playAcousticCue(CalmAcousticCue.GENTLE_GLIDE_BACK)
            return false
        }

        feed(onto, food)
        return true
    }

    fun tapAnimal(animal: FarmAnimal) {
        val current = _state.value
        if (current.isPaused) return

        val selected = current.selectedFood
        if (selected != null) {
            _state.update { it.copy(selectedFood = null) }
            if (selected.targetAnimal == animal) {
                feed(animal, selected)
            } else {
                context.audio.playAcousticCue(CalmAcousticCue.GENTLE_GLIDE_BACK)
            }
            return
        }

        animalResetJobs.remove(animal)?.cancel()
        _state.update { st ->
            st.copy(
                activeAnimals = st.activeAnimals + animal,
                feedingAnimals = st.feedingAnimals - animal,
                animalTriggerCounts = st.animalTriggerCounts + (animal to ((st.animalTriggerCounts[animal] ?: 0) + 1))
            )
        }
        context.haptics.playSoftImpact(0.58f)
        context.audio.playAcousticCue(animal.acousticCue)

        animalResetJobs[animal] = scope.launch {
            delay(ANIMAL_REST_DELAY_MS)
            _state.update { st -> st.copy(activeAnimals = st.activeAnimals - animal) }
            animalResetJobs.remove(animal)
        }
    }

    fun feed(animal: FarmAnimal, food: FarmFood) {
        if (_state.value.isPaused || food.targetAnimal != animal) return

        animalResetJobs.remove(animal)?.cancel()
        var followUpCue: CalmAcousticCue? = null

        _state.update { st ->
            val updatedCounts = st.animalTriggerCounts + (animal to ((st.animalTriggerCounts[animal] ?: 0) + 1))
            when (animal) {
                FarmAnimal.COW -> {
                    followUpCue = CalmAcousticCue.COW_LOW
                    st.copy(
                        activeAnimals = st.activeAnimals + animal,
                        feedingAnimals = st.feedingAnimals + animal,
                        animalTriggerCounts = updatedCounts,
                        isMilkPailFilled = true
                    )
                }

                FarmAnimal.HEN -> {
                    st.copy(
                        activeAnimals = st.activeAnimals + animal,
                        feedingAnimals = st.feedingAnimals + animal,
                        animalTriggerCounts = updatedCounts,
                        henNestState = HenNestState.SPECKLED_EGG,
                        isChickHopping = false
                    )
                }

                FarmAnimal.SHEEP -> {
                    followUpCue = CalmAcousticCue.SHEEP_SOFT
                    st.copy(
                        activeAnimals = st.activeAnimals + animal,
                        feedingAnimals = st.feedingAnimals + animal,
                        animalTriggerCounts = updatedCounts,
                        hasWoolTuftReady = true
                    )
                }
            }
        }

        context.haptics.playSoftImpact(0.60f)
        when (animal) {
            FarmAnimal.COW, FarmAnimal.SHEEP -> context.audio.playAcousticCue(CalmAcousticCue.MUNCH_CRUNCH)
            FarmAnimal.HEN -> context.audio.playAcousticCue(CalmAcousticCue.HEN_CLUCK)
        }

        animalResetJobs[animal] = scope.launch {
            if (followUpCue != null) {
                delay(FOLLOW_UP_CUE_DELAY_MS)
                if (!_state.value.isPaused) {
                    context.audio.playAcousticCue(followUpCue!!)
                }
                delay(ANIMAL_REST_DELAY_MS - FOLLOW_UP_CUE_DELAY_MS)
            } else {
                delay(ANIMAL_REST_DELAY_MS)
            }
            _state.update { st ->
                st.copy(
                    activeAnimals = st.activeAnimals - animal,
                    feedingAnimals = st.feedingAnimals - animal
                )
            }
            animalResetJobs.remove(animal)
        }
    }

    // endregion

    // region Secondary Harvest & Discovery Loops

    fun tapMilkPail() {
        val current = _state.value
        if (current.isPaused || !current.isMilkPailFilled) return
        _state.update { it.copy(isMilkPailFilled = false, isMilkPailSwirling = true) }
        context.haptics.playSoftImpact(0.56f)
        context.audio.playAcousticCue(CalmAcousticCue.MILK_POUR)

        scheduleSecondaryReset("milkPail") { st ->
            st.copy(isMilkPailSwirling = false)
        }
    }

    fun tapEggOrChick() {
        val current = _state.value
        if (current.isPaused) return

        when (current.henNestState) {
            HenNestState.EMPTY -> return
            HenNestState.SPECKLED_EGG -> {
                _state.update { it.copy(henNestState = HenNestState.HATCHED_CHICK, isChickHopping = true) }
                context.haptics.playSoftImpact(0.60f)
                context.audio.playAcousticCue(CalmAcousticCue.EGG_CRACK)

                secondaryJobs.remove("eggHatch")?.cancel()
                secondaryJobs["eggHatch"] = scope.launch {
                    delay(220L)
                    if (!_state.value.isPaused) {
                        context.audio.playAcousticCue(CalmAcousticCue.CHICK_PEEP)
                    }
                    delay(380L)
                    _state.update { it.copy(isChickHopping = false) }
                    secondaryJobs.remove("eggHatch")
                }
            }

            HenNestState.HATCHED_CHICK -> {
                _state.update { it.copy(isChickHopping = true) }
                context.haptics.playSoftImpact(0.55f)
                context.audio.playAcousticCue(CalmAcousticCue.CHICK_PEEP)

                scheduleSecondaryReset("chickHop") { st ->
                    st.copy(isChickHopping = false)
                }
            }
        }
    }

    fun tapWoolTuft() {
        val current = _state.value
        if (current.isPaused || !current.hasWoolTuftReady) return
        _state.update { st ->
            st.copy(
                hasWoolTuftReady = false,
                woolBasketCount = min(st.woolBasketCount + 1, MAX_WOOL_BASKET_COUNT)
            )
        }
        context.haptics.playSoftImpact(0.56f)
        context.audio.playAcousticCue(CalmAcousticCue.WOOL_FLUFF)
    }

    fun tapWoolBasket() {
        val current = _state.value
        if (current.isPaused || current.woolBasketCount <= 0) return
        if (current.woolBasketCount >= MAX_WOOL_BASKET_COUNT) {
            _state.update { it.copy(woolBasketCount = 0, isWoolBasketResetting = true) }
            context.haptics.playSoftImpact(0.56f)
            context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)

            scheduleSecondaryReset("woolBasket") { st ->
                st.copy(isWoolBasketResetting = false)
            }
        } else {
            context.haptics.playSoftImpact(0.52f)
            context.audio.playAcousticCue(CalmAcousticCue.WOOL_FLUFF)
        }
    }

    // endregion

    // region Tractor + Hitched Trailer & Barn Delivery

    fun updateTractorDrag(rawProgress: Float) {
        val current = _state.value
        if (current.isPaused) return
        val clamped = rawProgress.coerceIn(0f, 1f)
        val delta = clamped - current.tractorProgress
        _state.update { st ->
            st.copy(
                tractorProgress = clamped,
                tractorWheelDegrees = st.tractorWheelDegrees + (delta * 360f),
                isTractorMoving = true
            )
        }
        if (!hasPlayedDragRollCue && abs(delta) > 0.015f) {
            hasPlayedDragRollCue = true
            context.haptics.playSoftImpact(0.52f)
            context.audio.playAcousticCue(CalmAcousticCue.TRACTOR_ROLL)
        }
        deliverHayIfAtOpenBarn()
        reloadHayIfAtHaystack()
    }

    fun endTractorDrag() {
        hasPlayedDragRollCue = false
        _state.update { it.copy(isTractorMoving = false) }
        deliverHayIfAtOpenBarn()
        reloadHayIfAtHaystack()
    }

    fun tapTractor() {
        val current = _state.value
        if (current.isPaused) return
        tractorRestJob?.cancel()

        if (current.trailerCargo == TrailerCargo.HAY_BALE &&
            current.isBarnOpen &&
            current.tractorProgress > BARN_DELIVERY_ZONE_THRESHOLD
        ) {
            tractorDirection = -1.0f
        }

        val step = 0.24f
        var target = current.tractorProgress + (step * tractorDirection)
        if (target > 1f) {
            tractorDirection = -1.0f
            target = max(0f, current.tractorProgress - step)
        } else if (target < 0f) {
            tractorDirection = 1.0f
            target = min(1f, current.tractorProgress + step)
        }

        val clampedTarget = target.coerceIn(0f, 1f)
        val delta = clampedTarget - current.tractorProgress
        _state.update { st ->
            st.copy(
                tractorProgress = clampedTarget,
                tractorWheelDegrees = st.tractorWheelDegrees + (delta * 360f),
                isTractorMoving = true
            )
        }
        context.haptics.playSoftImpact(0.55f)
        context.audio.playAcousticCue(CalmAcousticCue.TRACTOR_ROLL)

        deliverHayIfAtOpenBarn()
        reloadHayIfAtHaystack()

        tractorRestJob = scope.launch {
            delay(TRACTOR_REST_DELAY_MS)
            _state.update { it.copy(isTractorMoving = false) }
            tractorRestJob = null
        }
    }

    fun tapHaystack() {
        if (_state.value.isPaused) return
        _state.update { it.copy(trailerCargo = TrailerCargo.HAY_BALE) }
        context.haptics.playSoftImpact(0.54f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
    }

    fun toggleTrailerPassenger() {
        val current = _state.value
        if (current.isPaused) return
        when (current.trailerCargo) {
            TrailerCargo.EMPTY -> when {
                current.henNestState == HenNestState.HATCHED_CHICK -> {
                    _state.update { it.copy(trailerCargo = TrailerCargo.CHICK_PASSENGER) }
                    context.haptics.playSoftImpact(0.55f)
                    context.audio.playAcousticCue(CalmAcousticCue.CHICK_PEEP)
                }

                current.isBarnOpen && current.barnReveal == BarnRevealKind.RESTING_LAMB -> {
                    _state.update { it.copy(trailerCargo = TrailerCargo.LAMB_PASSENGER) }
                    context.haptics.playSoftImpact(0.55f)
                    context.audio.playAcousticCue(CalmAcousticCue.SHEEP_SOFT)
                }

                else -> {
                    _state.update { it.copy(trailerCargo = TrailerCargo.HAY_BALE) }
                    context.haptics.playSoftImpact(0.54f)
                    context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
                }
            }

            TrailerCargo.CHICK_PASSENGER, TrailerCargo.LAMB_PASSENGER -> {
                _state.update { it.copy(trailerCargo = TrailerCargo.EMPTY) }
                context.haptics.playSoftImpact(0.52f)
                context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
            }

            TrailerCargo.HAY_BALE -> tapTractor()
        }
    }

    private fun deliverHayIfAtOpenBarn() {
        val current = _state.value
        if (!current.isBarnOpen ||
            current.trailerCargo != TrailerCargo.HAY_BALE ||
            current.tractorProgress > BARN_DELIVERY_ZONE_THRESHOLD
        ) return

        tractorDirection = 1.0f
        _state.update { st ->
            st.copy(
                trailerCargo = TrailerCargo.EMPTY,
                deliveredHayCount = st.deliveredHayCount + 1,
                isBarnDeliveryHighlighted = true
            )
        }
        context.haptics.playSoftImpact(0.62f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)

        scheduleSecondaryReset("barnDelivery", durationMs = 680L) { st ->
            st.copy(isBarnDeliveryHighlighted = false)
        }
    }

    private fun reloadHayIfAtHaystack() {
        val current = _state.value
        if (current.trailerCargo != TrailerCargo.EMPTY ||
            current.tractorProgress < HAYSTACK_RELOAD_ZONE_THRESHOLD
        ) return

        tractorDirection = -1.0f
        if (current.henNestState == HenNestState.HATCHED_CHICK) {
            _state.update { it.copy(trailerCargo = TrailerCargo.CHICK_PASSENGER) }
            context.audio.playAcousticCue(CalmAcousticCue.CHICK_PEEP)
        } else {
            _state.update { it.copy(trailerCargo = TrailerCargo.HAY_BALE) }
            context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
        }
        context.haptics.playSoftImpact(0.54f)
    }

    private fun scheduleSecondaryReset(
        key: String,
        durationMs: Long = SECONDARY_REST_DELAY_MS,
        transform: (QuietFarmUiState) -> QuietFarmUiState
    ) {
        secondaryJobs.remove(key)?.cancel()
        secondaryJobs[key] = scope.launch {
            delay(durationMs)
            _state.update(transform)
            secondaryJobs.remove(key)
        }
    }

    // endregion

    // region MiniGameLifecycle

    override fun onEnter() {
        _state.update { it.copy(isPaused = false) }
    }

    override fun onPause() {
        cancelPendingTasks()
        hasPlayedDragRollCue = false
        _state.update { it.copy(isPaused = true, isTractorMoving = false, selectedFood = null) }
        context.audio.stopAllForCurrentGame()
    }

    override fun onResume() {
        _state.update { it.copy(isPaused = false) }
    }

    override fun onReset() {
        cancelPendingTasks()
        hasPlayedDragRollCue = false
        tractorDirection = -1.0f
        _state.update { current ->
            QuietFarmUiState(
                isPaused = current.isPaused,
                barnReveal = current.barnReveal
            )
        }
    }

    override fun onExit() {
        _state.update { it.copy(isPaused = true) }
        onReset()
        context.audio.stopAllForCurrentGame()
        if (ownsScope) {
            scope.cancel()
        }
    }

    private fun cancelPendingTasks() {
        animalResetJobs.values.forEach { it.cancel() }
        animalResetJobs.clear()
        tractorRestJob?.cancel()
        tractorRestJob = null
        secondaryJobs.values.forEach { it.cancel() }
        secondaryJobs.clear()
    }

    // endregion

    companion object {
        private const val BARN_REVEAL_STORAGE_KEY = "lastBarnRevealIndex"
        private const val ANIMAL_REST_DELAY_MS = 900L
        private const val FOLLOW_UP_CUE_DELAY_MS = 280L
        private const val TRACTOR_REST_DELAY_MS = 520L
        private const val SECONDARY_REST_DELAY_MS = 520L

        const val MAX_WOOL_BASKET_COUNT = 3
        const val BARN_DELIVERY_ZONE_THRESHOLD = 0.20f
        const val HAYSTACK_RELOAD_ZONE_THRESHOLD = 0.84f
        const val INITIAL_TRACTOR_PROGRESS = 0.78f
    }
}
