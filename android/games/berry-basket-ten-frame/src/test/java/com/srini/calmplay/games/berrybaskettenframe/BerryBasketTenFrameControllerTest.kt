package com.srini.calmplay.games.berrybaskettenframe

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

private class BerryStore : KeyValueStore {
    val map = mutableMapOf<String, String>()
    override fun getString(key: String): String? = map[key]
    override fun putString(key: String, value: String) { map[key] = value }
    override fun remove(key: String) { map.remove(key) }
    override fun allKeys(): Set<String> = map.keys.toSet()
}

private class BerryAudio : CalmAudioService {
    override var masterMode: MasterAudioMode = MasterAudioMode.NORMAL_SOFT
    val cues = mutableListOf<CalmAcousticCue>()
    override fun playAcousticCue(cue: CalmAcousticCue) { if (masterMode != MasterAudioMode.MUTED) cues += cue }
    override fun fadeOutAndStop(durationMs: Long) {}
    override fun stopAllForCurrentGame() {}
}

private class BerryHaptics : CalmHapticService {
    override fun playSoftImpact(intensity: Float) {}
}

@OptIn(ExperimentalCoroutinesApi::class)
class BerryBasketTenFrameControllerTest {
    @Test
    fun plucksBerriesCelebratesAndAdvancesRound() = runTest {
        val module = BerryBasketTenFrameModule()
        assertEquals("berry-basket-ten-frame", module.descriptor.id)
        assertEquals(CalmAccentToken.TERRACOTTA, module.descriptor.tileTint)

        val audio = BerryAudio()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = BerryBasketTenFrameController(
            MiniGameContext(audio, BerryHaptics(), MiniGameStorage("berry-basket-ten-frame", BerryStore())) {},
            scope = scope,
            ownsScope = false
        )

        assertTrue(controller.tapBushBerry())
        assertEquals(1, controller.state.value.placedCount)
        assertTrue(controller.removeLastBerry())
        assertEquals(0, controller.state.value.placedCount)

        assertTrue(controller.tapBushBerry())
        assertTrue(controller.tapBushBerry())
        assertEquals(BerryCelebrationPhase.MUNCHING, controller.state.value.celebrationPhase)
        assertTrue(CalmAcousticCue.BOARD_COMPLETE_CHIME in audio.cues)

        advanceTimeBy(1000L); runCurrent()
        assertTrue(controller.state.value.isReadyForNextBasket)
        assertTrue(CalmAcousticCue.MUNCH_CRUNCH in audio.cues)

        controller.tapNextBasket()
        assertEquals(BerryBasketRound.ROUND_2, controller.state.value.currentRound)
        assertFalse(controller.state.value.isRoundComplete)
        controller.onExit()
    }
}
