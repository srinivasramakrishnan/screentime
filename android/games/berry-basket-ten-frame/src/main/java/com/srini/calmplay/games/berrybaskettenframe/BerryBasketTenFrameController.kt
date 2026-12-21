package com.srini.calmplay.games.berrybaskettenframe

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

class BerryBasketTenFrameController(
    private val context: MiniGameContext,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
    private val ownsScope: Boolean = true
) : MiniGameLifecycle {

    private val _state = MutableStateFlow(
        BerryBasketUiState(completedRoundsCount = context.storage.getInt(COMPLETED_ROUNDS_KEY, 0))
    )
    val state: StateFlow<BerryBasketUiState> = _state.asStateFlow()

    private var celebrationJob: Job? = null
    private var nodJob: Job? = null

    fun tapBushBerry(): Boolean {
        val current = _state.value
        if (current.isPaused || current.celebrationPhase != BerryCelebrationPhase.PLAYING) return false
        if (current.placedCount >= current.targetCount) return false

        val nextCount = current.placedCount + 1
        _state.update { it.copy(placedCount = nextCount) }
        context.audio.playAcousticCue(CalmAcousticCue.MATCH_SNAP)
        context.audio.playAcousticCue(marimbaCue(nextCount))
        context.haptics.playSoftImpact(0.60f)

        if (nextCount == current.targetCount) {
            beginCelebration()
        }
        return true
    }

    fun removeLastBerry(): Boolean {
        val current = _state.value
        if (current.isPaused || current.celebrationPhase != BerryCelebrationPhase.PLAYING) return false
        if (current.placedCount <= 0) return false
        _state.update { it.copy(placedCount = it.placedCount - 1) }
        context.haptics.playSoftImpact(0.50f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
        return true
    }

    fun tapAnimal() {
        val current = _state.value
        if (current.isPaused) return
        context.haptics.playSoftImpact(0.50f)
        context.audio.playAcousticCue(current.currentRound.friendCue)
        _state.update { it.copy(isAnimalNodding = true) }

        nodJob?.cancel()
        nodJob = scope.launch {
            delay(300L)
            _state.update { it.copy(isAnimalNodding = false) }
            nodJob = null
        }
    }

    fun tapNextBasket() {
        val current = _state.value
        if (current.isPaused || current.celebrationPhase != BerryCelebrationPhase.CELEBRATED) return
        cancelJobs()
        _state.update {
            BerryBasketUiState(
                currentRound = it.currentRound.next(),
                completedRoundsCount = it.completedRoundsCount
            )
        }
        context.haptics.playSoftImpact(0.55f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
    }

    private fun beginCelebration() {
        val nextRounds = _state.value.completedRoundsCount + 1
        val friendCue = _state.value.currentRound.friendCue
        _state.update {
            it.copy(
                celebrationPhase = BerryCelebrationPhase.MUNCHING,
                completedRoundsCount = nextRounds
            )
        }
        context.storage.putInt(COMPLETED_ROUNDS_KEY, nextRounds)
        context.haptics.playSoftImpact(0.70f)
        context.audio.playAcousticCue(CalmAcousticCue.BOARD_COMPLETE_CHIME)

        celebrationJob?.cancel()
        celebrationJob = scope.launch {
            delay(300L)
            context.audio.playAcousticCue(CalmAcousticCue.MUNCH_CRUNCH)
            delay(350L)
            context.audio.playAcousticCue(CalmAcousticCue.MUNCH_CRUNCH)
            delay(250L)
            context.audio.playAcousticCue(friendCue)
            _state.update { it.copy(celebrationPhase = BerryCelebrationPhase.CELEBRATED) }
            celebrationJob = null
        }
    }

    private fun cancelJobs() {
        celebrationJob?.cancel(); celebrationJob = null
        nodJob?.cancel(); nodJob = null
    }

    override fun onEnter() { _state.update { it.copy(isPaused = false) } }
    override fun onPause() {
        cancelJobs()
        _state.update { it.copy(isPaused = true, isAnimalNodding = false) }
        context.audio.stopAllForCurrentGame()
    }
    override fun onResume() { _state.update { it.copy(isPaused = false) } }
    override fun onReset() {
        cancelJobs()
        _state.update { BerryBasketUiState(isPaused = it.isPaused, completedRoundsCount = it.completedRoundsCount) }
    }
    override fun onExit() {
        cancelJobs()
        _state.update { it.copy(isPaused = true, isAnimalNodding = false) }
        context.audio.stopAllForCurrentGame()
        if (ownsScope) scope.cancel()
    }

    companion object {
        private const val COMPLETED_ROUNDS_KEY = "completedRoundsCount"

        fun marimbaCue(count: Int): CalmAcousticCue = when (count) {
            1 -> CalmAcousticCue.MARIMBA_C4
            2 -> CalmAcousticCue.MARIMBA_D4
            3 -> CalmAcousticCue.MARIMBA_E4
            4 -> CalmAcousticCue.MARIMBA_G4
            5 -> CalmAcousticCue.MARIMBA_A4
            6 -> CalmAcousticCue.MARIMBA_C5
            7 -> CalmAcousticCue.MARIMBA_D5
            8 -> CalmAcousticCue.MARIMBA_E5
            9 -> CalmAcousticCue.MARIMBA_G5
            else -> CalmAcousticCue.MARIMBA_A5
        }
    }
}
