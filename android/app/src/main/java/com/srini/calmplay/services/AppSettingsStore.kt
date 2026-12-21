package com.srini.calmplay.services

import com.srini.calmplay.core.minigamekit.KeyValueStore
import com.srini.calmplay.core.minigamekit.MasterAudioMode
import com.srini.calmplay.core.minigamekit.MiniGameModule
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * Persists parent curation (tile visibility, custom order) and Master Audio Mode locally.
 * Mirrors iOS `AppSettingsStore` 1:1.
 */
class AppSettingsStore(
    private val store: KeyValueStore
) {
    object Keys {
        const val GAME_ORDER = "shell.games.order"
        const val HIDDEN_GAMES = "shell.games.hidden"
        const val MASTER_AUDIO_MODE = "shell.audio.masterMode"
        const val HEADPHONE_PLAYBACK_OVERRIDE = "shell.audio.headphonePlaybackOverride"
    }

    private val _orderedGameIds = MutableStateFlow(decodeList(store.getString(Keys.GAME_ORDER)))
    val orderedGameIds: StateFlow<List<String>> = _orderedGameIds.asStateFlow()

    private val _hiddenGameIds = MutableStateFlow(decodeList(store.getString(Keys.HIDDEN_GAMES)).toSet())
    val hiddenGameIds: StateFlow<Set<String>> = _hiddenGameIds.asStateFlow()

    private val _masterAudioMode = MutableStateFlow(
        store.getString(Keys.MASTER_AUDIO_MODE)
            ?.let { raw -> MasterAudioMode.entries.firstOrNull { it.name == raw } }
            ?: MasterAudioMode.NORMAL_SOFT
    )
    val masterAudioMode: StateFlow<MasterAudioMode> = _masterAudioMode.asStateFlow()

    private val _headphonePlaybackOverride = MutableStateFlow(
        store.getString(Keys.HEADPHONE_PLAYBACK_OVERRIDE)?.toBooleanStrictOrNull() ?: false
    )
    val headphonePlaybackOverride: StateFlow<Boolean> = _headphonePlaybackOverride.asStateFlow()

    fun orderedModules(registeredModules: List<MiniGameModule>): List<MiniGameModule> {
        val enabled = registeredModules.filter { it.descriptor.isEnabled }
        val byId = enabled.associateBy { it.descriptor.id }
        val result = mutableListOf<MiniGameModule>()
        val seen = mutableSetOf<String>()

        for (id in _orderedGameIds.value) {
            val module = byId[id]
            if (module != null && seen.add(id)) {
                result += module
            }
        }
        for (module in enabled) {
            if (seen.add(module.descriptor.id)) {
                result += module
            }
        }
        return result
    }

    /** Guarantees at least 1 module remains visible when any are registered (PRD AC-4.4). */
    fun visibleModules(registeredModules: List<MiniGameModule>): List<MiniGameModule> {
        val ordered = orderedModules(registeredModules)
        val hidden = _hiddenGameIds.value
        val visible = ordered.filter { it.descriptor.id !in hidden }
        if (visible.isEmpty() && ordered.isNotEmpty()) {
            return listOf(ordered.first())
        }
        return visible
    }

    fun isGameVisible(gameId: String): Boolean = gameId !in _hiddenGameIds.value

    fun canHideGame(gameId: String, registeredModules: List<MiniGameModule>): Boolean {
        if (!isGameVisible(gameId)) return true
        return visibleModules(registeredModules).size > 1
    }

    fun setGameVisibility(
        gameId: String,
        isVisible: Boolean,
        registeredModules: List<MiniGameModule>
    ): Boolean {
        val next = _hiddenGameIds.value.toMutableSet()
        if (isVisible) {
            next.remove(gameId)
        } else {
            if (!canHideGame(gameId, registeredModules)) return false
            next.add(gameId)
        }
        _hiddenGameIds.value = next
        store.putString(Keys.HIDDEN_GAMES, encodeList(next.sorted()))
        return true
    }

    fun moveGame(
        id: String,
        direction: Int,
        registeredModules: List<MiniGameModule>
    ) {
        val ids = orderedModules(registeredModules).map { it.descriptor.id }.toMutableList()
        val currentIndex = ids.indexOf(id)
        if (currentIndex == -1) return
        val targetIndex = currentIndex + direction
        if (targetIndex !in ids.indices) return
        val tmp = ids[currentIndex]
        ids[currentIndex] = ids[targetIndex]
        ids[targetIndex] = tmp
        _orderedGameIds.value = ids
        store.putString(Keys.GAME_ORDER, encodeList(ids))
    }

    fun setMasterAudioMode(mode: MasterAudioMode) {
        _masterAudioMode.value = mode
        store.putString(Keys.MASTER_AUDIO_MODE, mode.name)
    }

    fun setHeadphonePlaybackOverride(enabled: Boolean) {
        _headphonePlaybackOverride.value = enabled
        store.putString(Keys.HEADPHONE_PLAYBACK_OVERRIDE, enabled.toString())
    }

    private fun encodeList(items: List<String>): String = items.joinToString(separator = ",")

    private fun decodeList(raw: String?): List<String> =
        raw?.split(',')?.map { it.trim() }?.filter { it.isNotEmpty() }.orEmpty()
}
