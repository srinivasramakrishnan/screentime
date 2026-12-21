package com.srini.calmplay.games.caterpillarpattern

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
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

private class PatternStore : KeyValueStore {
    val map = mutableMapOf<String, String>()
    override fun getString(key: String): String? = map[key]
    override fun putString(key: String, value: String) { map[key] = value }
    override fun remove(key: String) { map.remove(key) }
    override fun allKeys(): Set<String> = map.keys.toSet()
}

private class PatternAudio : CalmAudioService {
    override var masterMode: MasterAudioMode = MasterAudioMode.NORMAL_SOFT
    val cues = mutableListOf<CalmAcousticCue>()
    override fun playAcousticCue(cue: CalmAcousticCue) { if (masterMode != MasterAudioMode.MUTED) cues += cue }
    override fun fadeOutAndStop(durationMs: Long) {}
    override fun stopAllForCurrentGame() {}
}

private class PatternHaptics : CalmHapticService {
    override fun playSoftImpact(intensity: Float) {}
}

@OptIn(ExperimentalCoroutinesApi::class)
class CaterpillarPatternTrainControllerTest {
    @Test
    fun completesABPatternWithEchoOnMismatch() = runTest {
        val module = CaterpillarPatternTrainModule()
        assertEquals("caterpillar-pattern-train", module.descriptor.id)
        assertEquals(CalmAccentToken.SAGE, module.descriptor.tileTint)

        val audio = PatternAudio()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = CaterpillarPatternTrainController(
            MiniGameContext(audio, PatternHaptics(), MiniGameStorage("caterpillar-pattern-train", PatternStore())) {},
            scope = scope,
            ownsScope = false
        )

        // Round 1 expects: dustySkyDiamond (index 1), terracottaRing (index 0)
        assertFalse(controller.tapTrayBead(0))
        assertTrue(CalmAcousticCue.GENTLE_GLIDE_BACK in audio.cues)
        advanceTimeBy(800L); runCurrent()

        assertTrue(controller.tapTrayBead(1))
        assertTrue(controller.tapTrayBead(0))
        assertTrue(controller.state.value.isRoundComplete)
        assertTrue(CalmAcousticCue.BOARD_COMPLETE_CHIME in audio.cues)

        controller.tapNextTrain()
        assertEquals(PatternTrainRound.ROUND_2, controller.state.value.currentRound)
        controller.onExit()
    }
}
