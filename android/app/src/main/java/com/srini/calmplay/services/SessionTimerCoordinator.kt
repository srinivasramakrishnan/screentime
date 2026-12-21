package com.srini.calmplay.services

import com.srini.calmplay.core.designsystem.tokens.CalmSessionBoundaryTokens
import com.srini.calmplay.core.minigamekit.KeyValueStore
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlin.math.max
import kotlin.math.min

/**
 * Discrete child-observed session phase only (zero per-second state emissions).
 * Mirrors iOS `SessionTimerState` (ADR-003).
 */
enum class SessionTimerState {
    OFF,
    ACTIVE,
    WINDING_DOWN,
    SESSION_ENDED
}

/**
 * Shell-owned, offline-resilient session timer coordinator (ADR-003).
 * Uses at most 2 cancellable one-shot coroutine delays (`T - 120s` and `T = 0`)
 * plus re-evaluation on launch and foreground return.
 */
class SessionTimerCoordinator(
    private val store: KeyValueStore,
    private val scope: CoroutineScope,
    private val clockEpochSeconds: () -> Double = { System.currentTimeMillis() / 1000.0 }
) {
    object Keys {
        const val END_EPOCH_SECONDS = "shell.sessionTimer.endEpochSeconds"
        const val IS_LOCKED_BY_TIMER = "shell.sessionTimer.isLockedByTimer"
        const val WIND_DOWN_ENABLED = "shell.sessionTimer.windDownEnabled"
    }

    private val _state = MutableStateFlow(SessionTimerState.OFF)
    val state: StateFlow<SessionTimerState> = _state.asStateFlow()

    private val _windDownEnabled = MutableStateFlow(
        store.getString(Keys.WIND_DOWN_ENABLED)?.toBooleanStrictOrNull() ?: run {
            store.putString(Keys.WIND_DOWN_ENABLED, "true")
            true
        }
    )
    val windDownEnabled: StateFlow<Boolean> = _windDownEnabled.asStateFlow()

    var stateTransitionCount: Int = 0
        private set

    var onSessionEnded: (() -> Unit)? = null
    var onSessionUnlocked: (() -> Unit)? = null

    private var windDownJob: Job? = null
    private var expirationJob: Job? = null

    init {
        evaluateNow()
    }

    val endEpochSeconds: Double?
        get() = store.getString(Keys.END_EPOCH_SECONDS)?.toDoubleOrNull()

    val isLockedByTimer: Boolean
        get() = store.getString(Keys.IS_LOCKED_BY_TIMER)?.toBooleanStrictOrNull() ?: false

    /** Computes remaining seconds strictly on demand (ONLY for the open Parent Panel). */
    fun remainingSeconds(atEpochSeconds: Double = clockEpochSeconds()): Double? {
        if (isLockedByTimer) return 0.0
        val end = endEpochSeconds ?: return null
        return max(0.0, end - atEpochSeconds)
    }

    fun start(minutes: Int) {
        val clampedMinutes = minutes.coerceIn(1, 60)
        val wasLocked = _state.value == SessionTimerState.SESSION_ENDED || isLockedByTimer
        val targetEpoch = clockEpochSeconds() + (clampedMinutes * 60.0)
        store.putString(Keys.END_EPOCH_SECONDS, targetEpoch.toString())
        store.putString(Keys.IS_LOCKED_BY_TIMER, "false")
        evaluateNow()
        if (wasLocked && _state.value != SessionTimerState.SESSION_ENDED) {
            onSessionUnlocked?.invoke()
        }
    }

    fun extend(minutes: Int) {
        val additional = max(1, minutes) * 60.0
        val now = clockEpochSeconds()
        val wasLocked = _state.value == SessionTimerState.SESSION_ENDED || isLockedByTimer
        val existing = endEpochSeconds
        val base = if (existing != null && existing > now && !isLockedByTimer) existing else now
        store.putString(Keys.END_EPOCH_SECONDS, (base + additional).toString())
        store.putString(Keys.IS_LOCKED_BY_TIMER, "false")
        evaluateNow()
        if (wasLocked && _state.value != SessionTimerState.SESSION_ENDED) {
            onSessionUnlocked?.invoke()
        }
    }

    fun resetAndTurnOff() {
        val wasLocked = _state.value == SessionTimerState.SESSION_ENDED || isLockedByTimer
        cancelScheduledJobs()
        store.remove(Keys.END_EPOCH_SECONDS)
        store.putString(Keys.IS_LOCKED_BY_TIMER, "false")
        transition(SessionTimerState.OFF)
        if (wasLocked) {
            onSessionUnlocked?.invoke()
        }
    }

    fun setWindDownEnabled(enabled: Boolean) {
        _windDownEnabled.value = enabled
        store.putString(Keys.WIND_DOWN_ENABLED, enabled.toString())
        evaluateNow()
    }

    fun evaluateNow() {
        cancelScheduledJobs()

        if (isLockedByTimer) {
            val previous = _state.value
            transition(SessionTimerState.SESSION_ENDED)
            if (previous != SessionTimerState.SESSION_ENDED) {
                onSessionEnded?.invoke()
            }
            return
        }

        val endEpoch = endEpochSeconds ?: run {
            transition(SessionTimerState.OFF)
            return
        }

        val remaining = endEpoch - clockEpochSeconds()
        if (remaining <= 0.0) {
            store.putString(Keys.IS_LOCKED_BY_TIMER, "true")
            val previous = _state.value
            transition(SessionTimerState.SESSION_ENDED)
            if (previous != SessionTimerState.SESSION_ENDED) {
                onSessionEnded?.invoke()
            }
            return
        }

        val threshold = CalmSessionBoundaryTokens.WIND_DOWN_TRIGGER_SECONDS.toDouble()
        if (_windDownEnabled.value && remaining <= threshold) {
            transition(SessionTimerState.WINDING_DOWN)
            expirationJob = scheduleOneShot(remaining)
        } else {
            transition(SessionTimerState.ACTIVE)
            if (_windDownEnabled.value) {
                windDownJob = scheduleOneShot(remaining - threshold)
            }
            expirationJob = scheduleOneShot(remaining)
        }
    }

    fun dispose() {
        cancelScheduledJobs()
    }

    private fun transition(newState: SessionTimerState) {
        if (_state.value == newState) return
        _state.value = newState
        stateTransitionCount += 1
    }

    private fun scheduleOneShot(delaySeconds: Double): Job? {
        if (delaySeconds <= 0.0) return null
        val delayMs = (min(delaySeconds, 86_400.0) * 1000.0).toLong()
        return scope.launch {
            delay(delayMs)
            evaluateNow()
        }
    }

    private fun cancelScheduledJobs() {
        windDownJob?.cancel()
        windDownJob = null
        expirationJob?.cancel()
        expirationJob = null
    }
}
