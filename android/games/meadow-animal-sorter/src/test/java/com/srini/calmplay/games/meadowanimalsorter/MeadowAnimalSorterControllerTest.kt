package com.srini.calmplay.games.meadowanimalsorter

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import com.srini.calmplay.core.designsystem.tokens.CalmAccentToken
import com.srini.calmplay.core.minigamekit.CalmAcousticCue
import com.srini.calmplay.core.minigamekit.CalmAudioService
import com.srini.calmplay.core.minigamekit.CalmHapticService
import com.srini.calmplay.core.minigamekit.KeyValueStore
import com.srini.calmplay.core.minigamekit.MasterAudioMode
import com.srini.calmplay.core.minigamekit.MiniGameContext
import com.srini.calmplay.core.minigamekit.MiniGameStorage
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

private class SorterMemoryStore : KeyValueStore {
    val map = mutableMapOf<String, String>()
    override fun getString(key: String): String? = map[key]
    override fun putString(key: String, value: String) { map[key] = value }
    override fun remove(key: String) { map.remove(key) }
    override fun allKeys(): Set<String> = map.keys.toSet()
}

private class SorterMockAudio : CalmAudioService {
    override var masterMode: MasterAudioMode = MasterAudioMode.NORMAL_SOFT
    val cues = mutableListOf<CalmAcousticCue>()
    var stops = 0
    override fun playAcousticCue(cue: CalmAcousticCue) {
        if (masterMode != MasterAudioMode.MUTED) cues += cue
    }
    override fun fadeOutAndStop(durationMs: Long) { stops++ }
    override fun stopAllForCurrentGame() { stops++ }
}

private class SorterMockHaptics : CalmHapticService {
    override fun playSoftImpact(intensity: Float) {}
}

@OptIn(ExperimentalCoroutinesApi::class)
class MeadowAnimalSorterControllerTest {
    @Test
    fun moduleDescriptorMetadata() {
        val module = MeadowAnimalSorterModule()
        assertEquals("meadow-animal-sorter", module.descriptor.id)
        assertEquals("Animal Sorter", module.descriptor.title)
        assertEquals(CalmAccentToken.OCHRE, module.descriptor.tileTint)
    }

    @Test
    fun completesBoardWithTapAndDragAndCyclesToNextBoard() = runTest {
        val audio = SorterMockAudio()
        val store = SorterMemoryStore()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = MeadowAnimalSorterController(
            MiniGameContext(audio, SorterMockHaptics(), MiniGameStorage("meadow-animal-sorter", store)) {},
            shuffler = { it.reversed() },
            scope = scope,
            ownsScope = false
        )

        val slots = controller.state.value.currentSlots
        // Wrong target gently glides back
        controller.tapPiece(slots[0])
        controller.tapTarget(slots[1])
        assertEquals(CalmAcousticCue.GENTLE_GLIDE_BACK, audio.cues.last())
        assertTrue(controller.state.value.placedSlotIds.isEmpty())

        // Drag slot 0 onto matching frame with snap margin
        val targetFrame = Rect(100f, 100f, 200f, 200f)
        controller.beginDrag(slots[0])
        assertTrue(controller.endDrag(slots[0], Offset(230f, 150f), mapOf(slots[0].id to targetFrame)))
        assertTrue(slots[0].id in controller.state.value.placedSlotIds)

        // Complete remaining slots via tap-to-match
        slots.drop(1).forEach { slot ->
            controller.tapPiece(slot)
            controller.tapTarget(slot)
        }
        assertTrue(controller.state.value.isBoardComplete)
        assertEquals(CalmAcousticCue.BOARD_COMPLETE_CHIME, audio.cues.last())
        assertEquals(1, controller.state.value.completedRoundsCount)

        controller.tapNextBoard()
        assertEquals(SorterBoard.FAVORITE_FOODS, controller.state.value.currentBoard)
        assertFalse(controller.state.value.isBoardComplete)
        controller.onExit()
        assertFalse(controller.hasPendingTasks)
    }
}
