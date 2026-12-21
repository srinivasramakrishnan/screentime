package com.srini.calmplay.core.minigamekit

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

private class InMemoryKeyValueStore : KeyValueStore {
    private val map = mutableMapOf<String, String>()
    override fun getString(key: String): String? = map[key]
    override fun putString(key: String, value: String) { map[key] = value }
    override fun remove(key: String) { map.remove(key) }
    override fun allKeys(): Set<String> = map.keys.toSet()
}

class MiniGameStorageTest {
    @Test
    fun namespacesKeysAndIsolatesSiblingGames() {
        val backing = InMemoryKeyValueStore()
        val farm = MiniGameStorage("quiet-farm", backing)
        val forest = MiniGameStorage("forest-friends", backing)

        farm.putInt("eggsHatched", 3)
        forest.putInt("eggsHatched", 7)

        assertEquals(3, farm.getInt("eggsHatched"))
        assertEquals(7, forest.getInt("eggsHatched"))

        farm.removeAll()

        assertEquals(0, farm.getInt("eggsHatched"))
        assertNull(farm.getString("eggsHatched"))
        assertEquals(7, forest.getInt("eggsHatched"))
    }
}
