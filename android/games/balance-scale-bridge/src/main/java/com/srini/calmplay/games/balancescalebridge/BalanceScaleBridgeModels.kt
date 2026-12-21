package com.srini.calmplay.games.balancescalebridge

import com.srini.calmplay.core.minigamekit.CalmAcousticCue

enum class BridgeWoodlandFriend(val accessibilityName: String) {
    RABBIT("Woodland Rabbit"),
    DUCKLING("Meadow Duckling"),
    FOX_CUB("Little Fox Cub"),
    SQUIRREL("Foraging Squirrel"),
    LAMB("Tiny Lamb")
}

enum class BridgeRound(
    val targetCount: Int,
    val friend: BridgeWoodlandFriend,
    val friendCue: CalmAcousticCue
) {
    ROUND_1(2, BridgeWoodlandFriend.RABBIT, CalmAcousticCue.RABBIT_HOP),
    ROUND_2(3, BridgeWoodlandFriend.DUCKLING, CalmAcousticCue.DUCK_QUACK),
    ROUND_3(1, BridgeWoodlandFriend.FOX_CUB, CalmAcousticCue.FOX_YIP),
    ROUND_4(4, BridgeWoodlandFriend.SQUIRREL, CalmAcousticCue.SQUIRREL_CHIRP),
    ROUND_5(5, BridgeWoodlandFriend.LAMB, CalmAcousticCue.SHEEP_SOFT);

    val supplyCount: Int
        get() = (targetCount + 2).coerceIn(4, 6)

    fun next(): BridgeRound = entries[(ordinal + 1) % entries.size]
}

enum class FriendCrossingPhase {
    WAITING_ON_LEFT,
    CROSSING_BRIDGE,
    RESTING_ON_RIGHT
}

data class BalanceScaleBridgeUiState(
    val isPaused: Boolean = false,
    val currentRound: BridgeRound = BridgeRound.ROUND_1,
    val placedBlockIds: List<Int> = emptyList(),
    val isRoundComplete: Boolean = false,
    val showFulcrumHalo: Boolean = false,
    val friendPhase: FriendCrossingPhase = FriendCrossingPhase.WAITING_ON_LEFT,
    val isFriendNodding: Boolean = false,
    val dotHintCount: Int? = null,
    val completedRoundsCount: Int = 0
) {
    val allSupplyBlockIds: List<Int> get() = (0 until currentRound.supplyCount).toList()
    val availableSupplyBlockIds: List<Int> get() = allSupplyBlockIds.filter { it !in placedBlockIds }
    val rightCount: Int get() = placedBlockIds.size
    val targetCount: Int get() = currentRound.targetCount
    val isOverTipped: Boolean get() = rightCount > targetCount
    val isLeveled: Boolean get() = rightCount == targetCount
    val filledSubitizingDotCount: Int get() = (dotHintCount ?: rightCount).coerceAtMost(targetCount)
    val beamAngleDegrees: Float get() = BalanceScaleBridgeController.beamAngleDegrees(rightCount, targetCount)
}
