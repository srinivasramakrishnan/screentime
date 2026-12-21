package com.srini.calmplay.games.quietfarm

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
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

private class InMemoryStore : KeyValueStore {
    val data = mutableMapOf<String, String>()
    override fun getString(key: String): String? = data[key]
    override fun putString(key: String, value: String) { data[key] = value }
    override fun remove(key: String) { data.remove(key) }
    override fun allKeys(): Set<String> = data.keys.toSet()
}

private class MockCalmAudioService : CalmAudioService {
    override var masterMode: MasterAudioMode = MasterAudioMode.NORMAL_SOFT
    val playedCues = mutableListOf<CalmAcousticCue>()
    var stopAllCallCount = 0

    override fun playAcousticCue(cue: CalmAcousticCue) {
        if (masterMode != MasterAudioMode.MUTED) playedCues += cue
    }

    override fun fadeOutAndStop(durationMs: Long) {
        stopAllCallCount += 1
    }

    override fun stopAllForCurrentGame() {
        stopAllCallCount += 1
    }
}

private class MockCalmHapticService : CalmHapticService {
    var impactCount = 0
    override fun playSoftImpact(intensity: Float) {
        impactCount += 1
    }
}

@OptIn(ExperimentalCoroutinesApi::class)
class QuietFarmControllerTest {
    @Test
    fun moduleDescriptorMetadata() {
        val module = QuietFarmModule()
        assertEquals("quiet-farm", module.descriptor.id)
        assertEquals("Quiet Farm", module.descriptor.title)
        assertEquals(CalmAccentToken.TERRACOTTA, module.descriptor.tileTint)
        assertTrue(module.descriptor.isEnabled)
    }

    @Test
    fun barnDoorToggleAndRevealAlternation() = runTest {
        val audio = MockCalmAudioService()
        val haptics = MockCalmHapticService()
        val store = InMemoryStore()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = QuietFarmController(
            MiniGameContext(audio, haptics, MiniGameStorage("quiet-farm", store)) {},
            scope = scope,
            ownsScope = false
        )

        val firstReveal = controller.state.value.barnReveal
        assertFalse(controller.state.value.isBarnOpen)

        controller.tapBarn()
        assertTrue(controller.state.value.isBarnOpen)
        assertNotEquals(firstReveal, controller.state.value.barnReveal)
        assertEquals(CalmAcousticCue.BARN_DOOR, audio.playedCues.last())
        assertEquals(1, haptics.impactCount)

        controller.tapBarn()
        assertFalse(controller.state.value.isBarnOpen)
        assertEquals(2, audio.playedCues.size)
        controller.onExit()
    }

    @Test
    fun feedCowFillsMilkPailAndFollowsUpWithCowLow() = runTest {
        val audio = MockCalmAudioService()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = QuietFarmController(
            MiniGameContext(audio, MockCalmHapticService(), MiniGameStorage("quiet-farm", InMemoryStore())) {},
            scope = scope,
            ownsScope = false
        )

        controller.tapFood(FarmFood.HAY)
        assertEquals(FarmFood.HAY, controller.state.value.selectedFood)
        controller.tapAnimal(FarmAnimal.COW)

        assertNull(controller.state.value.selectedFood)
        assertTrue(controller.state.value.isMilkPailFilled)
        assertEquals(CalmAcousticCue.MUNCH_CRUNCH, audio.playedCues.last())

        advanceTimeBy(340L)
        runCurrent()
        assertTrue(CalmAcousticCue.COW_LOW in audio.playedCues)

        controller.tapMilkPail()
        assertFalse(controller.state.value.isMilkPailFilled)
        assertTrue(controller.state.value.isMilkPailSwirling)
        assertEquals(CalmAcousticCue.MILK_POUR, audio.playedCues.last())
        controller.onExit()
    }

    @Test
    fun feedHenLaysEggHatchesChickAndSheepFillsWoolBasket() = runTest {
        val audio = MockCalmAudioService()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = QuietFarmController(
            MiniGameContext(audio, MockCalmHapticService(), MiniGameStorage("quiet-farm", InMemoryStore())) {},
            scope = scope,
            ownsScope = false
        )

        assertTrue(controller.dropFood(FarmFood.GRAIN, onto = FarmAnimal.HEN))
        assertEquals(HenNestState.SPECKLED_EGG, controller.state.value.henNestState)

        controller.tapEggOrChick()
        assertEquals(HenNestState.HATCHED_CHICK, controller.state.value.henNestState)
        assertEquals(CalmAcousticCue.EGG_CRACK, audio.playedCues.last())

        advanceTimeBy(260L)
        runCurrent()
        assertTrue(CalmAcousticCue.CHICK_PEEP in audio.playedCues)

        for (expected in 1..QuietFarmController.MAX_WOOL_BASKET_COUNT) {
            assertTrue(controller.dropFood(FarmFood.CLOVER, onto = FarmAnimal.SHEEP))
            controller.tapWoolTuft()
            assertEquals(expected, controller.state.value.woolBasketCount)
        }
        controller.tapWoolBasket()
        assertEquals(0, controller.state.value.woolBasketCount)
        controller.onExit()
    }

    @Test
    fun mismatchedFoodGlidesBackAndTractorDeliversToOpenBarn() = runTest {
        val audio = MockCalmAudioService()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = QuietFarmController(
            MiniGameContext(audio, MockCalmHapticService(), MiniGameStorage("quiet-farm", InMemoryStore())) {},
            scope = scope,
            ownsScope = false
        )

        assertFalse(controller.dropFood(FarmFood.HAY, onto = FarmAnimal.HEN))
        assertEquals(CalmAcousticCue.GENTLE_GLIDE_BACK, audio.playedCues.last())

        controller.updateTractorDrag(0.0f)
        assertEquals(0, controller.state.value.deliveredHayCount)

        controller.tapBarn()
        assertEquals(1, controller.state.value.deliveredHayCount)
        assertEquals(TrailerCargo.EMPTY, controller.state.value.trailerCargo)

        controller.updateTractorDrag(0.95f)
        assertEquals(TrailerCargo.HAY_BALE, controller.state.value.trailerCargo)

        controller.onExit()
        assertFalse(controller.hasPendingTasks)
        assertTrue(audio.stopAllCallCount >= 1)
    }

    @Test
    fun muteParityAndNamespaceIsolation() = runTest {
        val audio = MockCalmAudioService().apply { masterMode = MasterAudioMode.MUTED }
        val store = InMemoryStore()
        val sibling = MiniGameStorage("forest-friends", store)
        sibling.putString("sentinel", "untouched")

        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val controller = QuietFarmController(
            MiniGameContext(audio, MockCalmHapticService(), MiniGameStorage("quiet-farm", store)) {},
            scope = scope,
            ownsScope = false
        )

        controller.tapBarn()
        controller.dropFood(FarmFood.HAY, onto = FarmAnimal.COW)
        assertTrue(controller.state.value.isBarnOpen)
        assertTrue(controller.state.value.isMilkPailFilled)
        assertTrue(audio.playedCues.isEmpty())
        assertEquals("untouched", sibling.getString("sentinel"))
        assertTrue("game.quiet-farm.lastBarnRevealIndex" in store.data)
        controller.onExit()
    }
}
