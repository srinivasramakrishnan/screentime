package com.srini.calmplay.games.balancescalebridge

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
import kotlin.math.max

class BalanceScaleBridgeController(
    private val context: MiniGameContext,
    private val levelLockDelayMs: Long = DEFAULT_LEVEL_LOCK_DELAY_MS,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
    private val ownsScope: Boolean = true
) : MiniGameLifecycle {

    private val _state = MutableStateFlow(
        BalanceScaleBridgeUiState(
            completedRoundsCount = context.storage.getInt(COMPLETED_ROUNDS_KEY, 0)
        )
    )
    val state: StateFlow<BalanceScaleBridgeUiState> = _state.asStateFlow()

    private var levelLockJob: Job? = null
    private var dotHintJob: Job? = null
    private var crossingJob: Job? = null
    private var friendNodJob: Job? = null

    val hasPendingTasks: Boolean
        get() = levelLockJob != null || dotHintJob != null || crossingJob != null || friendNodJob != null

    fun tapSupplyBlock(blockId: Int) {
        val current = _state.value
        if (current.isPaused || current.isRoundComplete || blockId !in current.availableSupplyBlockIds) return
        placeBlockInBowl(blockId)
    }

    fun removeTopBlock(): Boolean {
        val current = _state.value
        if (current.isPaused || current.isRoundComplete || current.placedBlockIds.isEmpty()) return false
        dotHintJob?.cancel(); dotHintJob = null
        levelLockJob?.cancel(); levelLockJob = null

        val nextPlaced = current.placedBlockIds.dropLast(1)
        _state.update { it.copy(placedBlockIds = nextPlaced, dotHintCount = null) }
        context.haptics.playSoftImpact(0.50f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)

        if (nextPlaced.size == current.targetCount) {
            scheduleLevelLockAndCrossing()
        }
        return true
    }

    fun tapTargetWeightBlock() {
        val current = _state.value
        if (current.isPaused) return
        context.haptics.playSoftImpact(0.50f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)

        dotHintJob?.cancel()
        val total = current.targetCount
        dotHintJob = scope.launch {
            for (step in 1..total) {
                _state.update { it.copy(dotHintCount = step) }
                delay(DOT_HINT_STEP_MS)
            }
            delay(DOT_HINT_HOLD_MS)
            _state.update { it.copy(dotHintCount = null) }
            dotHintJob = null
        }
    }

    fun tapWoodlandFriend() {
        val current = _state.value
        if (current.isPaused) return
        context.haptics.playSoftImpact(0.50f)
        context.audio.playAcousticCue(current.currentRound.friendCue)
        _state.update { it.copy(isFriendNodding = true) }

        friendNodJob?.cancel()
        friendNodJob = scope.launch {
            delay(FRIEND_NOD_DURATION_MS)
            _state.update { it.copy(isFriendNodding = false) }
            friendNodJob = null
        }
    }

    fun tapNextBridge() {
        val current = _state.value
        if (current.isPaused || !current.isRoundComplete) return
        cancelPendingTasks()
        _state.update {
            BalanceScaleBridgeUiState(
                currentRound = it.currentRound.next(),
                completedRoundsCount = it.completedRoundsCount
            )
        }
        context.haptics.playSoftImpact(0.55f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
    }

    private fun placeBlockInBowl(blockId: Int) {
        val current = _state.value
        if (blockId in current.placedBlockIds) return
        dotHintJob?.cancel(); dotHintJob = null
        levelLockJob?.cancel(); levelLockJob = null

        val nextPlaced = current.placedBlockIds + blockId
        _state.update { it.copy(placedBlockIds = nextPlaced, dotHintCount = null) }
        context.audio.playAcousticCue(acousticCueForBlockCount(nextPlaced.size, current.targetCount))
        context.haptics.playSoftImpact(0.60f)

        if (nextPlaced.size == current.targetCount) {
            scheduleLevelLockAndCrossing()
        }
    }

    private fun scheduleLevelLockAndCrossing() {
        levelLockJob?.cancel()
        levelLockJob = scope.launch {
            if (levelLockDelayMs > 0) delay(levelLockDelayMs)
            levelLockJob = null
            val st = _state.value
            if (!st.isPaused && !st.isRoundComplete && st.rightCount == st.targetCount) {
                commitLevelLockAndCrossing()
            }
        }
    }

    private fun commitLevelLockAndCrossing() {
        val nextRounds = _state.value.completedRoundsCount + 1
        val friendCue = _state.value.currentRound.friendCue
        dotHintJob?.cancel(); dotHintJob = null

        _state.update {
            it.copy(
                isRoundComplete = true,
                showFulcrumHalo = true,
                completedRoundsCount = nextRounds,
                dotHintCount = null,
                friendPhase = FriendCrossingPhase.CROSSING_BRIDGE
            )
        }
        context.storage.putInt(COMPLETED_ROUNDS_KEY, nextRounds)
        context.haptics.playSoftImpact(0.70f)
        context.audio.playAcousticCue(CalmAcousticCue.BOARD_COMPLETE_CHIME)

        crossingJob?.cancel()
        crossingJob = scope.launch {
            delay(HALO_SETTLE_DELAY_MS)
            _state.update { it.copy(showFulcrumHalo = false) }
            delay(CROSSING_ARRIVAL_DELAY_MS)
            _state.update { it.copy(friendPhase = FriendCrossingPhase.RESTING_ON_RIGHT) }
            context.audio.playAcousticCue(friendCue)
            crossingJob = null
        }
    }

    private fun cancelPendingTasks() {
        levelLockJob?.cancel(); levelLockJob = null
        dotHintJob?.cancel(); dotHintJob = null
        crossingJob?.cancel(); crossingJob = null
        friendNodJob?.cancel(); friendNodJob = null
    }

    override fun onEnter() {
        _state.update { it.copy(isPaused = false) }
    }

    override fun onPause() {
        cancelPendingTasks()
        _state.update { st ->
            st.copy(
                isPaused = true,
                dotHintCount = null,
                isFriendNodding = false,
                showFulcrumHalo = false,
                friendPhase = if (st.isRoundComplete && st.friendPhase == FriendCrossingPhase.CROSSING_BRIDGE) {
                    FriendCrossingPhase.RESTING_ON_RIGHT
                } else st.friendPhase
            )
        }
        context.audio.stopAllForCurrentGame()
    }

    override fun onResume() {
        _state.update { it.copy(isPaused = false) }
        val st = _state.value
        if (!st.isRoundComplete && st.rightCount == st.targetCount) {
            scheduleLevelLockAndCrossing()
        }
    }

    override fun onReset() {
        cancelPendingTasks()
        _state.update { BalanceScaleBridgeUiState(isPaused = it.isPaused, completedRoundsCount = it.completedRoundsCount) }
    }

    override fun onExit() {
        cancelPendingTasks()
        _state.update {
            it.copy(isPaused = true, showFulcrumHalo = false, isFriendNodding = false, dotHintCount = null)
        }
        context.audio.stopAllForCurrentGame()
        if (ownsScope) scope.cancel()
    }

    companion object {
        const val MIN_BEAM_ANGLE_DEGREES = -16f
        const val MAX_BEAM_ANGLE_DEGREES = 14f
        const val DEFAULT_LEVEL_LOCK_DELAY_MS = 450L
        private const val COMPLETED_ROUNDS_KEY = "completedRoundsCount"
        private const val DOT_HINT_STEP_MS = 160L
        private const val DOT_HINT_HOLD_MS = 200L
        private const val HALO_SETTLE_DELAY_MS = 350L
        private const val CROSSING_ARRIVAL_DELAY_MS = 400L
        private const val FRIEND_NOD_DURATION_MS = 340L

        fun beamAngleDegrees(rightCount: Int, targetCount: Int): Float {
            val safeTarget = max(targetCount, 1)
            val safeRight = max(rightCount, 0)
            if (safeRight == safeTarget) return 0f
            return if (safeRight < safeTarget) {
                val proportion = (safeRight - safeTarget).toFloat() / max(safeTarget, 2).toFloat()
                (proportion * 16f).coerceIn(MIN_BEAM_ANGLE_DEGREES, 0f)
            } else {
                val excess = safeRight - safeTarget
                (8f + (excess - 1) * 3f).coerceIn(8f, MAX_BEAM_ANGLE_DEGREES)
            }
        }

        fun acousticCueForBlockCount(count: Int, targetCount: Int): CalmAcousticCue {
            if (count > targetCount) return CalmAcousticCue.ACORN_DROP
            return when (count) {
                1 -> CalmAcousticCue.MARIMBA_C4
                2 -> CalmAcousticCue.MARIMBA_D4
                3 -> CalmAcousticCue.MARIMBA_E4
                4 -> CalmAcousticCue.MARIMBA_G4
                5 -> CalmAcousticCue.MARIMBA_A4
                else -> CalmAcousticCue.ACORN_DROP
            }
        }
    }
}
