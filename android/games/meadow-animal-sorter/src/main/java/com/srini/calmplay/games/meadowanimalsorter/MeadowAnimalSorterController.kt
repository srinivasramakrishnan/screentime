package com.srini.calmplay.games.meadowanimalsorter

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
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
import kotlin.math.hypot

data class MeadowAnimalSorterUiState(
    val isPaused: Boolean = false,
    val currentBoard: SorterBoard = SorterBoard.ANIMAL_HOMES,
    val trayOrder: List<SorterSlot> = emptyList(),
    val placedSlotIds: Set<String> = emptySet(),
    val selectedSlotId: String? = null,
    val draggingSlotId: String? = null,
    val dragOffset: Offset = Offset.Zero,
    val celebratingSlotId: String? = null,
    val recentlySnappedSlotId: String? = null,
    val isBoardComplete: Boolean = false,
    val showCompletionGlow: Boolean = false,
    val completedRoundsCount: Int = 0
) {
    val currentSlots: List<SorterSlot> get() = currentBoard.slots
}

/**
 * Pure Kotlin controller for Meadow Animal Sorter 2.0 (`meadow-animal-sorter`).
 * Mirrors iOS `MeadowAnimalSorterController` 1:1 with zero fail states.
 */
class MeadowAnimalSorterController(
    private val context: MiniGameContext,
    private val shuffler: (List<SorterSlot>) -> List<SorterSlot> = ::defaultShuffler,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
    private val ownsScope: Boolean = true
) : MiniGameLifecycle {

    private val _state = MutableStateFlow(
        MeadowAnimalSorterUiState(
            trayOrder = shuffler(SorterBoard.ANIMAL_HOMES.slots),
            completedRoundsCount = context.storage.getInt(COMPLETED_ROUNDS_KEY, 0)
        )
    )
    val state: StateFlow<MeadowAnimalSorterUiState> = _state.asStateFlow()

    private var celebrateSettleJob: Job? = null
    private var glowSettleJob: Job? = null

    val hasPendingTasks: Boolean
        get() = celebrateSettleJob != null || glowSettleJob != null

    fun tapPiece(slot: SorterSlot) {
        val current = _state.value
        if (current.isPaused || current.isBoardComplete || slot.id in current.placedSlotIds) return
        if (slot !in current.currentSlots) return

        if (current.selectedSlotId == slot.id) {
            _state.update { it.copy(selectedSlotId = null) }
        } else {
            _state.update { it.copy(selectedSlotId = slot.id) }
            context.haptics.playSoftImpact(0.52f)
            context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
        }
    }

    fun tapTarget(targetSlot: SorterSlot) {
        val current = _state.value
        if (current.isPaused || current.isBoardComplete || targetSlot.id in current.placedSlotIds) return
        val candidateId = current.selectedSlotId ?: return

        if (candidateId == targetSlot.id) {
            placeMatchedSlot(targetSlot)
        } else {
            _state.update { it.copy(selectedSlotId = null) }
            context.audio.playAcousticCue(CalmAcousticCue.GENTLE_GLIDE_BACK)
        }
    }

    fun beginDrag(slot: SorterSlot) {
        val current = _state.value
        if (current.isPaused || current.isBoardComplete || slot.id in current.placedSlotIds) return
        if (slot !in current.currentSlots) return

        if (current.draggingSlotId != slot.id) {
            _state.update {
                it.copy(
                    draggingSlotId = slot.id,
                    selectedSlotId = slot.id,
                    dragOffset = Offset.Zero
                )
            }
            context.haptics.playSoftImpact(0.52f)
            context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
        }
    }

    fun updateDrag(offset: Offset) {
        if (_state.value.isPaused || _state.value.draggingSlotId == null) return
        _state.update { it.copy(dragOffset = offset) }
    }

    fun endDrag(
        slot: SorterSlot,
        dropPoint: Offset,
        targetFrames: Map<String, Rect>,
        snapMarginPx: Float = MINIMUM_SNAP_RADIUS_PX
    ): Boolean {
        val effectiveMargin = snapMarginPx.coerceAtLeast(MINIMUM_SNAP_RADIUS_PX)
        val current = _state.value
        _state.update { it.copy(draggingSlotId = null, dragOffset = Offset.Zero) }

        if (current.isPaused || current.isBoardComplete || slot.id in current.placedSlotIds) {
            _state.update { it.copy(selectedSlotId = null) }
            return false
        }

        val frame = targetFrames[slot.id]
        if (frame != null) {
            val expanded = Rect(
                frame.left - effectiveMargin,
                frame.top - effectiveMargin,
                frame.right + effectiveMargin,
                frame.bottom + effectiveMargin
            )
            val dist = hypot(dropPoint.x - frame.center.x, dropPoint.y - frame.center.y)
            if (expanded.contains(dropPoint) || dist <= effectiveMargin) {
                placeMatchedSlot(slot)
                return true
            }
        }

        _state.update { it.copy(selectedSlotId = null) }
        context.audio.playAcousticCue(CalmAcousticCue.GENTLE_GLIDE_BACK)
        return false
    }

    fun tapNextBoard() {
        val current = _state.value
        if (current.isPaused || !current.isBoardComplete) return
        cancelPendingTasks()
        val nextBoard = current.currentBoard.next()
        _state.update {
            MeadowAnimalSorterUiState(
                currentBoard = nextBoard,
                trayOrder = shuffler(nextBoard.slots),
                completedRoundsCount = it.completedRoundsCount
            )
        }
        context.haptics.playSoftImpact(0.55f)
        context.audio.playAcousticCue(CalmAcousticCue.WOODBLOCK_TAP)
    }

    private fun placeMatchedSlot(slot: SorterSlot) {
        val updatedPlaced = _state.value.placedSlotIds + slot.id
        val boardComplete = updatedPlaced.size == _state.value.currentSlots.size
        val nextRounds = if (boardComplete) _state.value.completedRoundsCount + 1 else _state.value.completedRoundsCount

        _state.update {
            it.copy(
                placedSlotIds = updatedPlaced,
                selectedSlotId = null,
                draggingSlotId = null,
                dragOffset = Offset.Zero,
                recentlySnappedSlotId = slot.id,
                celebratingSlotId = slot.id,
                isBoardComplete = boardComplete,
                showCompletionGlow = boardComplete,
                completedRoundsCount = nextRounds
            )
        }

        context.haptics.playSoftImpact(0.60f)
        context.audio.playAcousticCue(CalmAcousticCue.MATCH_SNAP)
        slot.matchSoundCues.forEach { context.audio.playAcousticCue(it) }

        celebrateSettleJob?.cancel()
        celebrateSettleJob = scope.launch {
            delay(SETTLE_DELAY_MS)
            _state.update { it.copy(celebratingSlotId = null, recentlySnappedSlotId = null) }
            celebrateSettleJob = null
        }

        if (boardComplete) {
            context.storage.putInt(COMPLETED_ROUNDS_KEY, nextRounds)
            context.audio.playAcousticCue(CalmAcousticCue.BOARD_COMPLETE_CHIME)
            glowSettleJob?.cancel()
            glowSettleJob = scope.launch {
                delay(SETTLE_DELAY_MS)
                _state.update { it.copy(showCompletionGlow = false) }
                glowSettleJob = null
            }
        }
    }

    private fun cancelPendingTasks() {
        celebrateSettleJob?.cancel(); celebrateSettleJob = null
        glowSettleJob?.cancel(); glowSettleJob = null
    }

    override fun onEnter() {
        _state.update { it.copy(isPaused = false) }
    }

    override fun onPause() {
        cancelPendingTasks()
        _state.update {
            it.copy(
                isPaused = true,
                draggingSlotId = null,
                dragOffset = Offset.Zero,
                selectedSlotId = null
            )
        }
        context.audio.stopAllForCurrentGame()
    }

    override fun onResume() {
        _state.update { it.copy(isPaused = false) }
    }

    override fun onReset() {
        cancelPendingTasks()
        _state.update { current ->
            MeadowAnimalSorterUiState(
                isPaused = current.isPaused,
                currentBoard = SorterBoard.ANIMAL_HOMES,
                trayOrder = shuffler(SorterBoard.ANIMAL_HOMES.slots),
                completedRoundsCount = current.completedRoundsCount
            )
        }
    }

    override fun onExit() {
        cancelPendingTasks()
        _state.update {
            it.copy(
                isPaused = true,
                draggingSlotId = null,
                dragOffset = Offset.Zero,
                selectedSlotId = null,
                celebratingSlotId = null,
                recentlySnappedSlotId = null,
                showCompletionGlow = false
            )
        }
        context.audio.stopAllForCurrentGame()
        if (ownsScope) {
            scope.cancel()
        }
    }

    companion object {
        const val MINIMUM_SNAP_RADIUS_PX = 72f
        private const val COMPLETED_ROUNDS_KEY = "completedRoundsCount"
        private const val SETTLE_DELAY_MS = 1000L

        fun defaultShuffler(slots: List<SorterSlot>): List<SorterSlot> {
            if (slots.size <= 1) return slots
            var candidate = slots.shuffled()
            var attempts = 0
            while (candidate == slots && attempts < 6) {
                candidate = slots.shuffled()
                attempts++
            }
            return if (candidate == slots) slots.drop(1) + slots.first() else candidate
        }
    }
}
