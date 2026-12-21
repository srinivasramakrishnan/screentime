package com.srini.calmplay.services

import com.srini.calmplay.core.minigamekit.KeyValueStore
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

private class FakeKeyValueStore : KeyValueStore {
    private val map = mutableMapOf<String, String>()
    override fun getString(key: String): String? = map[key]
    override fun putString(key: String, value: String) { map[key] = value }
    override fun remove(key: String) { map.remove(key) }
    override fun allKeys(): Set<String> = map.keys.toSet()
}

@OptIn(ExperimentalCoroutinesApi::class)
class SessionTimerCoordinatorTest {
    @Test
    fun transitionsOnlyAtBoundariesAndPersistsLockout() = runTest {
        var nowEpoch = 1_700_000_000.0
        val store = FakeKeyValueStore()
        val scope = TestScope(StandardTestDispatcher(testScheduler))
        val coordinator = SessionTimerCoordinator(store, scope) { nowEpoch }

        assertEquals(SessionTimerState.OFF, coordinator.state.value)

        coordinator.start(minutes = 10)
        assertEquals(SessionTimerState.ACTIVE, coordinator.state.value)
        val initialTransitions = coordinator.stateTransitionCount

        // Advance to T - 120s (8 minutes)
        nowEpoch += 480.0
        advanceTimeBy(480_000L)
        runCurrent()
        assertEquals(SessionTimerState.WINDING_DOWN, coordinator.state.value)
        assertEquals(initialTransitions + 1, coordinator.stateTransitionCount)

        // Advance to expiration (2 more minutes)
        nowEpoch += 120.0
        advanceTimeBy(120_000L)
        runCurrent()
        assertEquals(SessionTimerState.SESSION_ENDED, coordinator.state.value)
        assertTrue(coordinator.isLockedByTimer)

        // New instance simulates app relaunch: lockout persists
        val relaunched = SessionTimerCoordinator(store, scope) { nowEpoch }
        assertEquals(SessionTimerState.SESSION_ENDED, relaunched.state.value)

        relaunched.extend(minutes = 5)
        assertEquals(SessionTimerState.ACTIVE, relaunched.state.value)

        relaunched.resetAndTurnOff()
        assertEquals(SessionTimerState.OFF, relaunched.state.value)
    }
}
