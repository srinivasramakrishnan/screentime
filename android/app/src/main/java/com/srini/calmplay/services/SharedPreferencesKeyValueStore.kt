package com.srini.calmplay.services

import android.content.Context
import android.content.SharedPreferences
import com.srini.calmplay.core.minigamekit.KeyValueStore

/**
 * Local offline `SharedPreferences`-backed [KeyValueStore] for shell settings and sandboxed game storage.
 */
class SharedPreferencesKeyValueStore(
    private val prefs: SharedPreferences
) : KeyValueStore {

    constructor(context: Context, name: String = DEFAULT_PREFS_NAME) : this(
        context.getSharedPreferences(name, Context.MODE_PRIVATE)
    )

    override fun getString(key: String): String? = prefs.getString(key, null)

    override fun putString(key: String, value: String) {
        prefs.edit().putString(key, value).apply()
    }

    override fun remove(key: String) {
        prefs.edit().remove(key).apply()
    }

    override fun allKeys(): Set<String> = prefs.all.keys.toSet()

    companion object {
        const val DEFAULT_PREFS_NAME = "calmplay_local_prefs"
    }
}
