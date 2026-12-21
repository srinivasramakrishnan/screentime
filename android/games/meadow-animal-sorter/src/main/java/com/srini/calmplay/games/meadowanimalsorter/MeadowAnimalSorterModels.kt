package com.srini.calmplay.games.meadowanimalsorter

import com.srini.calmplay.core.minigamekit.CalmAcousticCue

enum class SorterPieceKind {
    COW, OWL, DUCK, RABBIT, BEAR, SQUIRREL, CHICK, CALF, DUCKLING, LAMB
}

enum class SorterTargetKind(val rawKey: String) {
    // Board 1 — Animal Homes
    BARN("barn"),
    TREE_HOLLOW("treeHollow"),
    POND("pond"),
    BURROW("burrow"),
    // Board 2 — Favorite Foods
    CARROT("carrot"),
    BERRIES("berries"),
    HAY("hay"),
    ACORN("acorn"),
    // Board 3 — Baby to Parent
    HEN("hen"),
    COW("cow"),
    DUCK("duck"),
    SHEEP("sheep")
}

data class SorterSlot(
    val board: SorterBoard,
    val piece: SorterPieceKind,
    val target: SorterTargetKind,
    val matchSoundCues: List<CalmAcousticCue>,
    val pieceAccessibilityLabel: String,
    val targetAccessibilityLabel: String
) {
    val id: String get() = target.rawKey
}

enum class SorterBoard(
    val rawValue: Int,
    val accessibilityTitle: String
) {
    ANIMAL_HOMES(0, "Animal Homes"),
    FAVORITE_FOODS(1, "Favorite Foods"),
    BABY_TO_PARENT(2, "Baby to Parent");

    fun next(): SorterBoard = when (this) {
        ANIMAL_HOMES -> FAVORITE_FOODS
        FAVORITE_FOODS -> BABY_TO_PARENT
        BABY_TO_PARENT -> ANIMAL_HOMES
    }

    val slots: List<SorterSlot>
        get() = when (this) {
            ANIMAL_HOMES -> listOf(
                SorterSlot(this, SorterPieceKind.COW, SorterTargetKind.BARN, listOf(CalmAcousticCue.COW_LOW), "Wooden cow piece", "Gabled barn home for cow"),
                SorterSlot(this, SorterPieceKind.OWL, SorterTargetKind.TREE_HOLLOW, listOf(CalmAcousticCue.OWL_HOOT), "Wooden owl piece", "Leafy tree hollow home for owl"),
                SorterSlot(this, SorterPieceKind.DUCK, SorterTargetKind.POND, listOf(CalmAcousticCue.DUCK_QUACK, CalmAcousticCue.WATER_SPLASH), "Wooden duck piece", "Lily-pad pond home for duck"),
                SorterSlot(this, SorterPieceKind.RABBIT, SorterTargetKind.BURROW, listOf(CalmAcousticCue.RABBIT_HOP), "Wooden rabbit piece", "Grassy hillside burrow home for rabbit")
            )

            FAVORITE_FOODS -> listOf(
                SorterSlot(this, SorterPieceKind.RABBIT, SorterTargetKind.CARROT, listOf(CalmAcousticCue.MUNCH_CRUNCH), "Wooden rabbit piece", "Crisp carrot for rabbit"),
                SorterSlot(this, SorterPieceKind.BEAR, SorterTargetKind.BERRIES, listOf(CalmAcousticCue.BEAR_HUM), "Wooden bear piece", "Woodland berries for bear"),
                SorterSlot(this, SorterPieceKind.COW, SorterTargetKind.HAY, listOf(CalmAcousticCue.COW_LOW), "Wooden cow piece", "Golden hay bale for cow"),
                SorterSlot(this, SorterPieceKind.SQUIRREL, SorterTargetKind.ACORN, listOf(CalmAcousticCue.SQUIRREL_CHIRP), "Wooden squirrel piece", "Chunky acorn for squirrel")
            )

            BABY_TO_PARENT -> listOf(
                SorterSlot(this, SorterPieceKind.CHICK, SorterTargetKind.HEN, listOf(CalmAcousticCue.CHICK_PEEP), "Wooden baby chick piece", "Mother hen waiting for baby chick"),
                SorterSlot(this, SorterPieceKind.CALF, SorterTargetKind.COW, listOf(CalmAcousticCue.COW_LOW), "Wooden little calf piece", "Mother cow waiting for little calf"),
                SorterSlot(this, SorterPieceKind.DUCKLING, SorterTargetKind.DUCK, listOf(CalmAcousticCue.DUCK_QUACK), "Wooden fuzzy duckling piece", "Mother duck waiting for fuzzy duckling"),
                SorterSlot(this, SorterPieceKind.LAMB, SorterTargetKind.SHEEP, listOf(CalmAcousticCue.SHEEP_SOFT), "Wooden tiny lamb piece", "Mother sheep waiting for tiny lamb")
            )
        }
}
