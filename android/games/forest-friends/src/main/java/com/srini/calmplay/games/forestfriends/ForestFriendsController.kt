package com.srini.calmplay.games.forestfriends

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

data class ForestFriendsUiState(
    val isPaused: Boolean = false,
    val isTwilight: Boolean = false,
    val isOwlAwake: Boolean = false,
    val isOwlSpreadingWings: Boolean = false,
    val isFoxRevealed: Boolean = false,
    val isFoxTwitching: Boolean = false,
    val isBearRevealed: Boolean = false,
    val isBearWaving: Boolean = false,
    val isDeerRevealed: Boolean = false,
    val isDeerBowing: Boolean = false,
    val isSquirrelNibbling: Boolean = false,
    val collectedAcorns: Set<Int> = emptySet(),
    val draggingAcornId: Int? = null,
    val glowingFireflies: Set<Int> = emptySet()
) {
    val allAcornsCollected: Boolean
        get() = collectedAcorns.size == ForestFriendsController.ACORN_IDS.size
}

/**
 * Pure Kotlin controller for Forest Friends 2.0 (`forest-friends`),
 * mirroring iOS `ForestFriendsController` 1:1.
 */
class ForestFriendsController(
    private val context: MiniGameContext,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
    private val ownsScope: Boolean = true
) : MiniGameLifecycle {

    private val _state = MutableStateFlow(ForestFriendsUiState())
    val state: StateFlow<ForestFriendsUiState> = _state.asStateFlow()

    private var owlResetJob: Job? = null
    private var owlWingJob: Job? = null
    private var foxTwitchJob: Job? = null
    private var bearWaveJob: Job? = null
    private var deerBowJob: Job? = null
    private var squirrelNibbleJob: Job? = null
    private val fireflyJobs = mutableMapOf<Int, Job>()

    val hasPendingTasks: Boolean
        get() = owlResetJob != null || owlWingJob != null || foxTwitchJob != null ||
            bearWaveJob != null || deerBowJob != null || squirrelNibbleJob != null ||
            fireflyJobs.isNotEmpty()

    fun toggleSkyMode() {
        val current = _state.value
        if (current.isPaused) return
        cancelTransientReactionTasks()

        val nextTwilight = !current.isTwilight
        context.storage.putString(LAST_HABITAT_STORAGE_KEY, if (nextTwilight) "twilight" else "daytime")
        context.haptics.playSoftImpact(0.56f)
        context.audio.playAcousticCue(CalmAcousticCue.DAY_TWILIGHT_SHIFT)

        if (nextTwilight) {
            _state.update {
                it.copy(
                    isTwilight = true,
                    draggingAcornId = null,
                    isOwlAwake = true
                )
            }
            context.audio.playAcousticCue(CalmAcousticCue.OWL_HOOT)
            triggerOwlWingSpread()
        } else {
            _state.update {
                it.copy(
                    isTwilight = false,
                    draggingAcornId = null,
                    isOwlAwake = false,
                    isOwlSpreadingWings = false,
                    glowingFireflies = emptySet()
                )
            }
        }
    }

    fun tapOwl() {
        val current = _state.value
        if (current.isPaused) return
        context.storage.putString(LAST_HABITAT_STORAGE_KEY, "owl")
        context.haptics.playSoftImpact(0.55f)
        context.audio.playAcousticCue(CalmAcousticCue.OWL_HOOT)

        if (current.isTwilight) {
            _state.update { it.copy(isOwlAwake = true) }
            triggerOwlWingSpread()
        } else {
            owlResetJob?.cancel()
            _state.update { it.copy(isOwlAwake = true) }
            owlResetJob = scope.launch {
                delay(OWL_REST_DELAY_MS)
                _state.update { st -> if (!st.isTwilight) st.copy(isOwlAwake = false) else st }
                owlResetJob = null
            }
        }
    }

    fun tapFoxBush() {
        val current = _state.value
        if (current.isPaused) return
        context.storage.putString(LAST_HABITAT_STORAGE_KEY, "fox")
        context.haptics.playSoftImpact(0.55f)
        context.audio.playAcousticCue(CalmAcousticCue.LEAF_RUSTLE)

        if (current.isTwilight) {
            triggerFoxTwitch()
            return
        }

        val revealed = !current.isFoxRevealed
        _state.update { it.copy(isFoxRevealed = revealed) }
        if (revealed) {
            context.audio.playAcousticCue(CalmAcousticCue.FOX_YIP)
            triggerFoxTwitch()
        } else {
            foxTwitchJob?.cancel()
            foxTwitchJob = null
            _state.update { it.copy(isFoxTwitching = false) }
        }
    }

    fun tapBearTrunk() {
        val current = _state.value
        if (current.isPaused) return
        context.storage.putString(LAST_HABITAT_STORAGE_KEY, "bear")
        context.haptics.playSoftImpact(0.58f)
        context.audio.playAcousticCue(CalmAcousticCue.BEAR_HUM)

        if (current.isTwilight) {
            triggerBearWave()
            return
        }

        val revealed = !current.isBearRevealed
        _state.update { it.copy(isBearRevealed = revealed) }
        if (revealed) {
            triggerBearWave()
        } else {
            bearWaveJob?.cancel()
            bearWaveJob = null
            _state.update { it.copy(isBearWaving = false) }
        }
    }

    fun tapDeerRock() {
        val current = _state.value
        if (current.isPaused) return
        context.storage.putString(LAST_HABITAT_STORAGE_KEY, "deer")
        context.haptics.playSoftImpact(0.55f)
        context.audio.playAcousticCue(CalmAcousticCue.DEER_CHIME)

        if (current.isTwilight) {
            triggerDeerBow()
            return
        }

        if (!current.isDeerRevealed) {
            _state.update { it.copy(isDeerRevealed = true) }
            triggerDeerBow()
        } else {
            deerBowJob?.cancel()
            deerBowJob = null
            _state.update { it.copy(isDeerRevealed = false, isDeerBowing = false) }
        }
    }

    fun beginDraggingAcorn(id: Int) {
        val current = _state.value
        if (current.isPaused || current.isTwilight) return
        if (id !in ACORN_IDS || id in current.collectedAcorns) return
        _state.update { it.copy(draggingAcornId = id) }
    }

    fun endDraggingAcorn(id: Int, withinBasketTarget: Boolean) {
        val current = _state.value
        if (current.draggingAcornId != id) return
        _state.update { it.copy(draggingAcornId = null) }
        if (current.isPaused || current.isTwilight) return

        if (withinBasketTarget) {
            feedAcorn(id)
        } else {
            context.audio.playAcousticCue(CalmAcousticCue.GENTLE_GLIDE_BACK)
        }
    }

    fun tapAcorn(id: Int) {
        val current = _state.value
        if (current.isPaused || current.isTwilight) return
        _state.update { it.copy(draggingAcornId = null) }
        feedAcorn(id)
    }

    private fun feedAcorn(id: Int) {
        if (id !in ACORN_IDS || id in _state.value.collectedAcorns) return
        _state.update { it.copy(collectedAcorns = it.collectedAcorns + id) }
        context.storage.putString(LAST_HABITAT_STORAGE_KEY, "acorn")
        context.haptics.playSoftImpact(0.56f)
        context.audio.playAcousticCue(CalmAcousticCue.MUNCH_CRUNCH)
        context.audio.playAcousticCue(CalmAcousticCue.SQUIRREL_CHIRP)
        triggerSquirrelNibble()
    }

    fun tapSquirrelOrBasket() {
        val current = _state.value
        if (current.isPaused) return
        context.haptics.playSoftImpact(0.55f)

        if (current.isTwilight) {
            context.audio.playAcousticCue(CalmAcousticCue.SQUIRREL_CHIRP)
            triggerSquirrelNibble()
            return
        }

        if (current.allAcornsCollected) {
            _state.update { it.copy(collectedAcorns = emptySet()) }
            context.audio.playAcousticCue(CalmAcousticCue.ACORN_DROP)
        } else {
            context.audio.playAcousticCue(CalmAcousticCue.SQUIRREL_CHIRP)
        }
        triggerSquirrelNibble()
    }

    fun tapFirefly(id: Int) {
        val current = _state.value
        if (current.isPaused || !current.isTwilight || id !in FIREFLY_IDS) return

        fireflyJobs.remove(id)?.cancel()
        _state.update { it.copy(glowingFireflies = it.glowingFireflies + id) }
        context.storage.putString(LAST_HABITAT_STORAGE_KEY, "firefly")
        context.haptics.playSoftImpact(0.52f)
        context.audio.playAcousticCue(CalmAcousticCue.FIREFLY_CHIME)

        fireflyJobs[id] = scope.launch {
            delay(FIREFLY_GLOW_MS)
            _state.update { it.copy(glowingFireflies = it.glowingFireflies - id) }
            fireflyJobs.remove(id)
        }
    }

    private fun triggerOwlWingSpread() {
        owlWingJob?.cancel()
        _state.update { it.copy(isOwlSpreadingWings = true) }
        owlWingJob = scope.launch {
            delay(OWL_WING_SPREAD_MS)
            _state.update { it.copy(isOwlSpreadingWings = false) }
            owlWingJob = null
        }
    }

    private fun triggerFoxTwitch() {
        foxTwitchJob?.cancel()
        _state.update { it.copy(isFoxTwitching = true) }
        foxTwitchJob = scope.launch {
            delay(GENTLE_REACTION_MS)
            _state.update { it.copy(isFoxTwitching = false) }
            foxTwitchJob = null
        }
    }

    private fun triggerBearWave() {
        bearWaveJob?.cancel()
        _state.update { it.copy(isBearWaving = true) }
        bearWaveJob = scope.launch {
            delay(GENTLE_REACTION_MS)
            _state.update { it.copy(isBearWaving = false) }
            bearWaveJob = null
        }
    }

    private fun triggerDeerBow() {
        deerBowJob?.cancel()
        _state.update { it.copy(isDeerBowing = true) }
        deerBowJob = scope.launch {
            delay(GENTLE_REACTION_MS)
            _state.update { it.copy(isDeerBowing = false) }
            deerBowJob = null
        }
    }

    private fun triggerSquirrelNibble() {
        squirrelNibbleJob?.cancel()
        _state.update { it.copy(isSquirrelNibbling = true) }
        squirrelNibbleJob = scope.launch {
            delay(GENTLE_REACTION_MS)
            _state.update { it.copy(isSquirrelNibbling = false) }
            squirrelNibbleJob = null
        }
    }

    override fun onEnter() {
        _state.update { it.copy(isPaused = false) }
    }

    override fun onPause() {
        cancelTransientReactionTasks()
        _state.update { it.copy(isPaused = true, draggingAcornId = null) }
        context.audio.stopAllForCurrentGame()
    }

    override fun onResume() {
        _state.update { it.copy(isPaused = false) }
    }

    override fun onReset() {
        cancelTransientReactionTasks()
        _state.value = ForestFriendsUiState(isPaused = _state.value.isPaused)
    }

    override fun onExit() {
        _state.update { it.copy(isPaused = true) }
        onReset()
        context.audio.stopAllForCurrentGame()
        if (ownsScope) {
            scope.cancel()
        }
    }

    private fun cancelTransientReactionTasks() {
        owlResetJob?.cancel(); owlResetJob = null
        owlWingJob?.cancel(); owlWingJob = null
        foxTwitchJob?.cancel(); foxTwitchJob = null
        bearWaveJob?.cancel(); bearWaveJob = null
        deerBowJob?.cancel(); deerBowJob = null
        squirrelNibbleJob?.cancel(); squirrelNibbleJob = null
        fireflyJobs.values.forEach { it.cancel() }
        fireflyJobs.clear()
        _state.update {
            it.copy(
                isFoxTwitching = false,
                isBearWaving = false,
                isDeerBowing = false,
                isSquirrelNibbling = false,
                isOwlSpreadingWings = false
            )
        }
    }

    companion object {
        val ACORN_IDS = listOf(0, 1, 2)
        val FIREFLY_IDS = listOf(0, 1, 2)
        private const val LAST_HABITAT_STORAGE_KEY = "lastDiscoveredHabitat"
        private const val OWL_REST_DELAY_MS = 850L
        private const val OWL_WING_SPREAD_MS = 650L
        private const val GENTLE_REACTION_MS = 750L
        private const val FIREFLY_GLOW_MS = 600L
    }
}
