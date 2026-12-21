package com.srini.calmplay.core.minigamekit

/**
 * Minimal key-value backing interface so `MiniGameStorage` is trivially unit-testable on the JVM.
 */
interface KeyValueStore {
    fun getString(key: String): String?
    fun putString(key: String, value: String)
    fun remove(key: String)
    fun allKeys(): Set<String>
}

/**
 * Sandboxed key-value store strictly prefixed with `game.<gameID>.`.
 */
class MiniGameStorage(
    val gameID: String,
    private val store: KeyValueStore
) {
    val keyPrefix: String = "game.$gameID."

    fun namespacedKey(key: String): String = "$keyPrefix$key"

    fun putString(key: String, value: String) {
        store.putString(namespacedKey(key), value)
    }

    fun getString(key: String, defaultValue: String? = null): String? {
        return store.getString(namespacedKey(key)) ?: defaultValue
    }

    fun putBoolean(key: String, value: Boolean) {
        store.putString(namespacedKey(key), value.toString())
    }

    fun getBoolean(key: String, defaultValue: Boolean = false): Boolean {
        return store.getString(namespacedKey(key))?.toBooleanStrictOrNull() ?: defaultValue
    }

    fun putInt(key: String, value: Int) {
        store.putString(namespacedKey(key), value.toString())
    }

    fun getInt(key: String, defaultValue: Int = 0): Int {
        return store.getString(namespacedKey(key))?.toIntOrNull() ?: defaultValue
    }

    fun remove(key: String) {
        store.remove(namespacedKey(key))
    }

    /** Removes all keys belonging strictly to this mini-game's namespace. */
    fun removeAll() {
        store.allKeys()
            .filter { it.startsWith(keyPrefix) }
            .forEach { store.remove(it) }
    }
}
