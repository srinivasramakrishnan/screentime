package com.srini.calmplay.games.balancescalebridge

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

private class BridgeStore : KeyValueStore {
    val map = mutableMapOf<String, String>()
    override fun getString(key: String): String? = map[key]
    override fun putString(key: String, value: String) { map[key] = value }
    override fun remove(key: String) { map.remove(key) }
    override fun allKeys(): Set<String> = map.keys.toSet()
}

private class BridgeAudio : CalmAudioService {
    override var masterMode: MasterAudioMode = MasterAudioMode.NORMAL_SOFT
    val cues = mutableListOf<CalmAcousticCue>()
    override fun playAcousticCue(cue: CalmAcousticCue) { if (masterMode != MasterAudioMode.MUTED) cues += cue }
    override fun fadeOutAndStop(durationMs: Long) {}
    override fun stopAllForCurrentGame() {}
}

private class BridgeHaptics : CalmHapticService {
    override fun playSoftImpact(intensity: Float) {}
}

@OptIn(ExperimentalCoroutinesApi::class)
class BalanceScaleBridgeControllerTest {
    @Test
    fun metadataAndAnglePhysics() {
        val module = BalanceScaleBridgeModule()
        assertEquals("balance-scale-bridge", module.descriptor.id)
        assertEquals(CalmAccentToken.DUSTY_SKY, module.descriptor.tileTint)
        assertEquals(0f, BalanceScaleBridgeController.beamAngleDegrees(2, 2))
        assertTrue(BalanceScaleBridgeController.beamAngleDegrees(0, 2) < 0f)
        assertTrue(BalanceScaleBridgeController.beamAngleDegrees(3, 2) >= 8f)
    }

    @Test
    fun balancesBridgeAndAdvancesRound() = runTest {
        val audio = BridgeAudio()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = BalanceScaleBridgeController(
            MiniGameContext(audio, BridgeHaptics(), MiniGameStorage("balance-scale-bridge", BridgeStore())) {},
            scope = scope,
            ownsScope = false
        )

        controller.tapSupplyBlock(0)
        assertEquals(CalmAcousticCue.MARIMBA_C4, audio.cues.last())
        controller.tapSupplyBlock(1)
        assertTrue(controller.state.value.isLeveled)

        advanceTimeBy(500L)
        runCurrent()
        assertTrue(controller.state.value.isRoundComplete)
        assertTrue(CalmAcousticCue.BOARD_COMPLETE_CHIME in audio.cues)

        controller.tapNextBridge()
        assertEquals(BridgeRound.ROUND_2, controller.state.value.currentRound)
        assertFalse(controller.state.value.isRoundComplete)
        controller.onExit()
    }
}
