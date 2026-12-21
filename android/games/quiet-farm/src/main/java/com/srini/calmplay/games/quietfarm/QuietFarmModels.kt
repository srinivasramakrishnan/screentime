package com.srini.calmplay.games.quietfarm

import com.srini.calmplay.core.minigamekit.CalmAcousticCue

enum class FarmAnimal(
    val acousticCue: CalmAcousticCue,
    val accessibilityLabel: String
) {
    SHEEP(CalmAcousticCue.SHEEP_SOFT, "Wooly sheep"),
    COW(CalmAcousticCue.COW_LOW, "Gentle cow"),
    HEN(CalmAcousticCue.HEN_CLUCK, "Little hen");

    val preferredFood: FarmFood
        get() = when (this) {
            SHEEP -> FarmFood.CLOVER
            COW -> FarmFood.HAY
            HEN -> FarmFood.GRAIN
        }
}

enum class FarmFood(
    val targetAnimal: FarmAnimal,
    val accessibilityLabel: String
) {
    HAY(FarmAnimal.COW, "Hay bundle"),
    GRAIN(FarmAnimal.HEN, "Golden grain"),
    CLOVER(FarmAnimal.SHEEP, "Clover tuft")
}

enum class BarnRevealKind(val rawValue: Int) {
    HAY_AND_CHICK(0),
    RESTING_LAMB(1);

    fun next(): BarnRevealKind =
        if (this == HAY_AND_CHICK) RESTING_LAMB else HAY_AND_CHICK

    companion object {
        fun fromRawValue(value: Int): BarnRevealKind =
            entries.firstOrNull { it.rawValue == value } ?: HAY_AND_CHICK
    }
}

enum class HenNestState {
    EMPTY,
    SPECKLED_EGG,
    HATCHED_CHICK
}

enum class TrailerCargo {
    HAY_BALE,
    EMPTY,
    CHICK_PASSENGER,
    LAMB_PASSENGER
}

data class QuietFarmUiState(
    val isPaused: Boolean = false,
    val isBarnOpen: Boolean = false,
    val barnReveal: BarnRevealKind = BarnRevealKind.HAY_AND_CHICK,
    val deliveredHayCount: Int = 0,
    val isBarnDeliveryHighlighted: Boolean = false,
    val activeAnimals: Set<FarmAnimal> = emptySet(),
    val feedingAnimals: Set<FarmAnimal> = emptySet(),
    val animalTriggerCounts: Map<FarmAnimal, Int> = emptyMap(),
    val selectedFood: FarmFood? = null,
    // Cow + Milk Pail loop
    val isMilkPailFilled: Boolean = false,
    val isMilkPailSwirling: Boolean = false,
    // Hen + Egg + Baby Chick loop
    val henNestState: HenNestState = HenNestState.EMPTY,
    val isChickHopping: Boolean = false,
    // Sheep + Wool Tuft + Woven Wool Basket loop
    val hasWoolTuftReady: Boolean = false,
    val woolBasketCount: Int = 0,
    val isWoolBasketResetting: Boolean = false,
    // Tractor + Hitched Trailer loop
    val tractorProgress: Float = QuietFarmController.INITIAL_TRACTOR_PROGRESS,
    val tractorWheelDegrees: Float = 0f,
    val isTractorMoving: Boolean = false,
    val trailerCargo: TrailerCargo = TrailerCargo.HAY_BALE
)
