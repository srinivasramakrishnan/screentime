package com.srini.calmplay.games.caterpillarpattern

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

class CaterpillarPatternTrainController(
    private val context: MiniGameContext,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
    private val ownsScope: Boolean = true
) : MiniGameLifecycle {

    private val _state = MutableStateFlow(
        PatternTrainUiState(completedRoundsCount = context.storage.getInt(COMPLETED_ROUNDS_KEY, 0))
    )
    val state: StateFlow<PatternTrainUiState> = _state.asStateFlow()

    private var echoJob: Job? = null
    private var payoffJob: Job? = null

    fun tapTrayBead(index: Int): Boolean {
        val current = _state.value
        if (current.isPaused || current.isRoundComplete) return false
        val chosen = current.currentRound.trayChoices.getOrNull(index) ?: return false
        val expected = current.expectedNextBead ?: return false

        if (chosen == expected) {
            val nextTail = current.filledTailBeads + chosen
            val complete = nextTail.size >= current.currentRound.expectedTailSlots.size
            _state.update { it.copy(filledTailBeads = nextTail) }
            if (complete) {
                commitRoundCompletion()
            } else {
                context.haptics.playSoftImpact(0.60f)
                context.audio.playAcousticCue(CalmAcousticCue.MATCH_SNAP)
                context.audio.playAcousticCue(chosen.marimbaCue)
            }
            return true
        } else {
            // Zero fail states: gentle glide-back + Musical Pattern Echo
            context.audio.playAcousticCue(CalmAcousticCue.GENTLE_GLIDE_BACK)
            startPatternEcho()
            return false
        }
    }

    fun tapCaterpillarHead() {
        if (_state.value.isPaused) return
        context.haptics.playSoftImpact(0.50f)
        startPatternEcho()
    }

    fun tapFilledSegment(index: Int) {
        val bead = _state.value.allFilledSegments.getOrNull(index) ?: return
        if (_state.value.isPaused) return
        context.haptics.playSoftImpact(0.50f)
        context.audio.playAcousticCue(bead.marimbaCue)
    }

    fun tapNextTrain() {
        val current = _state.value
        if (current.isPaused || !current.isRoundComplete) return
        cancelJobs()
        _state.update {
            PatternTrainUiState(
                currentRound = it.currentRound.next(),
                completedRoundsCount = it.completedRoundsCount
            )
        }
        context.haptics.playSoftImpact(0.55f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
    }

    private fun startPatternEcho() {
        echoJob?.cancel()
        val segments = _state.value.allFilledSegments
        echoJob = scope.launch {
            segments.forEachIndexed { idx, bead ->
                _state.update { it.copy(echoHighlightedIndex = idx) }
                context.audio.playAcousticCue(bead.marimbaCue)
                delay(180L)
            }
            _state.update { it.copy(echoHighlightedIndex = null) }
            echoJob = null
        }
    }

    private fun commitRoundCompletion() {
        val nextRounds = _state.value.completedRoundsCount + 1
        val payoff = _state.value.currentRound.payoff
        _state.update { it.copy(completedRoundsCount = nextRounds) }
        context.storage.putInt(COMPLETED_ROUNDS_KEY, nextRounds)
        context.haptics.playSoftImpact(0.70f)
        context.audio.playAcousticCue(CalmAcousticCue.BOARD_COMPLETE_CHIME)

        payoffJob?.cancel()
        when (payoff) {
            PatternCompletionPayoff.GARDEN_TRAIN_CHUG -> {
                _state.update { it.copy(completionPhase = CompletionAnimationPhase.CHUG_MOVING) }
                context.audio.playAcousticCue(CalmAcousticCue.TRACTOR_ROLL)
                payoffJob = scope.launch {
                    delay(700L)
                    _state.update { it.copy(completionPhase = CompletionAnimationPhase.CHUG_DOCKED) }
                    payoffJob = null
                }
            }

            PatternCompletionPayoff.BUTTERFLY_UNFOLD -> {
                payoffJob = scope.launch {
                    delay(250L)
                    context.audio.playAcousticCue(CalmAcousticCue.LEAF_RUSTLE)
                    _state.update { it.copy(completionPhase = CompletionAnimationPhase.BUTTERFLY_UNFOLDED) }
                    payoffJob = null
                }
            }
        }
    }

    private fun cancelJobs() {
        echoJob?.cancel(); echoJob = null
        payoffJob?.cancel(); payoffJob = null
    }

    override fun onEnter() { _state.update { it.copy(isPaused = false) } }
    override fun onPause() {
        cancelJobs()
        _state.update { it.copy(isPaused = true, echoHighlightedIndex = null) }
        context.audio.stopAllForCurrentGame()
    }
    override fun onResume() { _state.update { it.copy(isPaused = false) } }
    override fun onReset() {
        cancelJobs()
        _state.update { PatternTrainUiState(isPaused = it.isPaused, completedRoundsCount = it.completedRoundsCount) }
    }
    override fun onExit() {
        cancelJobs()
        _state.update { it.copy(isPaused = true, echoHighlightedIndex = null) }
        context.audio.stopAllForCurrentGame()
        if (ownsScope) scope.cancel()
    }

    companion object {
        private const val COMPLETED_ROUNDS_KEY = "completedRoundsCount"
    }
}
