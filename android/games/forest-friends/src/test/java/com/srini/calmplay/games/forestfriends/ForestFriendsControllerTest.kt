package com.srini.calmplay.games.forestfriends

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

private class InMemoryStore : KeyValueStore {
    val map = mutableMapOf<String, String>()
    override fun getString(key: String): String? = map[key]
    override fun putString(key: String, value: String) { map[key] = value }
    override fun remove(key: String) { map.remove(key) }
    override fun allKeys(): Set<String> = map.keys.toSet()
}

private class MockAudio : CalmAudioService {
    override var masterMode: MasterAudioMode = MasterAudioMode.NORMAL_SOFT
    val cues = mutableListOf<CalmAcousticCue>()
    var stops = 0
    override fun playAcousticCue(cue: CalmAcousticCue) {
        if (masterMode != MasterAudioMode.MUTED) cues += cue
    }
    override fun fadeOutAndStop(durationMs: Long) { stops++ }
    override fun stopAllForCurrentGame() { stops++ }
}

private class MockHaptics : CalmHapticService {
    var count = 0
    override fun playSoftImpact(intensity: Float) { count++ }
}

@OptIn(ExperimentalCoroutinesApi::class)
class ForestFriendsControllerTest {
    @Test
    fun moduleDescriptorMetadata() {
        val module = ForestFriendsModule()
        assertEquals("forest-friends", module.descriptor.id)
        assertEquals("Forest Friends", module.descriptor.title)
        assertEquals(CalmAccentToken.SAGE, module.descriptor.tileTint)
    }

    @Test
    fun toggleTwilightWakesOwlAndEnablesFireflies() = runTest {
        val audio = MockAudio()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = ForestFriendsController(
            MiniGameContext(audio, MockHaptics(), MiniGameStorage("forest-friends", InMemoryStore())) {},
            scope = scope,
            ownsScope = false
        )

        assertFalse(controller.state.value.isTwilight)
        controller.toggleSkyMode()
        assertTrue(controller.state.value.isTwilight)
        assertTrue(controller.state.value.isOwlAwake)
        assertTrue(CalmAcousticCue.DAY_TWILIGHT_SHIFT in audio.cues)
        assertTrue(CalmAcousticCue.OWL_HOOT in audio.cues)

        controller.tapFirefly(1)
        assertTrue(1 in controller.state.value.glowingFireflies)
        assertEquals(CalmAcousticCue.FIREFLY_CHIME, audio.cues.last())

        controller.onExit()
        assertFalse(controller.hasPendingTasks)
    }

    @Test
    fun acornsForageAndManualBasketReset() = runTest {
        val audio = MockAudio()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = ForestFriendsController(
            MiniGameContext(audio, MockHaptics(), MiniGameStorage("forest-friends", InMemoryStore())) {},
            scope = scope,
            ownsScope = false
        )

        controller.beginDraggingAcorn(0)
        controller.endDraggingAcorn(0, withinBasketTarget = false)
        assertEquals(CalmAcousticCue.GENTLE_GLIDE_BACK, audio.cues.last())
        assertTrue(controller.state.value.collectedAcorns.isEmpty())

        ForestFriendsController.ACORN_IDS.forEach { controller.tapAcorn(it) }
        assertTrue(controller.state.value.allAcornsCollected)

        controller.tapSquirrelOrBasket()
        assertTrue(controller.state.value.collectedAcorns.isEmpty())
        assertEquals(CalmAcousticCue.ACORN_DROP, audio.cues.last())
        controller.onExit()
    }
}
