package com.srini.calmplay.games.berrybaskettenframe

import com.srini.calmplay.core.minigamekit.CalmAcousticCue

enum class BerryWoodlandFriend(
    val accessibilityName: String,
    val acousticCue: CalmAcousticCue
) {
    BEAR("Warm Brown Bear", CalmAcousticCue.BEAR_HUM),
    BUNNY("Woodland Bunny", CalmAcousticCue.RABBIT_HOP),
    SQUIRREL("Foraging Squirrel", CalmAcousticCue.SQUIRREL_CHIRP),
    DEER("Woodland Deer", CalmAcousticCue.DEER_CHIME),
    FOX_CUB("Little Fox Cub", CalmAcousticCue.FOX_YIP)
}

enum class BerryBasketRound(
    val targetCount: Int,
    val friend: BerryWoodlandFriend
) {
    ROUND_1(2, BerryWoodlandFriend.BEAR),
    ROUND_2(3, BerryWoodlandFriend.BUNNY),
    ROUND_3(5, BerryWoodlandFriend.SQUIRREL),
    ROUND_4(6, BerryWoodlandFriend.DEER),
    ROUND_5(8, BerryWoodlandFriend.FOX_CUB),
    ROUND_6(10, BerryWoodlandFriend.BEAR);

    val isTenFrame: Boolean get() = targetCount > 5
    val frameCapacity: Int get() = if (isTenFrame) 10 else 5
    val friendCue: CalmAcousticCue get() = friend.acousticCue

    fun next(): BerryBasketRound = entries[(ordinal + 1) % entries.size]
}

enum class BerryCelebrationPhase {
    PLAYING,
    MUNCHING,
    CELEBRATED
}

data class BerryBasketUiState(
    val isPaused: Boolean = false,
    val currentRound: BerryBasketRound = BerryBasketRound.ROUND_1,
    val placedCount: Int = 0,
    val celebrationPhase: BerryCelebrationPhase = BerryCelebrationPhase.PLAYING,
    val isAnimalNodding: Boolean = false,
    val completedRoundsCount: Int = 0
) {
    val targetCount: Int get() = currentRound.targetCount
    val frameCapacity: Int get() = currentRound.frameCapacity
    val isTenFrame: Boolean get() = currentRound.isTenFrame
    val isRoundComplete: Boolean get() = celebrationPhase != BerryCelebrationPhase.PLAYING
    val isReadyForNextBasket: Boolean get() = celebrationPhase == BerryCelebrationPhase.CELEBRATED
}
