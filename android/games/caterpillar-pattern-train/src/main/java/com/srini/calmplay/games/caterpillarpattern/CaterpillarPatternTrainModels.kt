package com.srini.calmplay.games.caterpillarpattern

import com.srini.calmplay.core.designsystem.tokens.CalmColorToken
import com.srini.calmplay.core.designsystem.tokens.CalmColors
import com.srini.calmplay.core.minigamekit.CalmAcousticCue

enum class PatternBeadKind(
    val colorToken: CalmColorToken,
    val marimbaCue: CalmAcousticCue,
    val accessibilityName: String
) {
    TERRACOTTA_RING(CalmColors.accentTerracotta, CalmAcousticCue.MARIMBA_C4, "Warm terracotta ring bead"),
    DUSTY_SKY_DIAMOND(CalmColors.accentDustySky, CalmAcousticCue.MARIMBA_E4, "Dusty sky diamond bead"),
    OCHRE_LEAF(CalmColors.accentOchre, CalmAcousticCue.MARIMBA_G4, "Muted ochre leaf bead"),
    SAGE_CLOVER(CalmColors.accentSage, CalmAcousticCue.MARIMBA_D4, "Soft sage clover bead"),
    SOFT_PLUM_CRESCENT(CalmColors.accentSoftPlum, CalmAcousticCue.MARIMBA_A4, "Soft plum crescent bead")
}

enum class PatternCompletionPayoff {
    GARDEN_TRAIN_CHUG,
    BUTTERFLY_UNFOLD
}

enum class CompletionAnimationPhase {
    IDLE,
    CHUG_MOVING,
    CHUG_DOCKED,
    BUTTERFLY_UNFOLDED
}

enum class PatternTrainRound(
    val ruleLabel: String,
    val promptSegments: List<PatternBeadKind>,
    val expectedTailSlots: List<PatternBeadKind>,
    val trayChoices: List<PatternBeadKind>,
    val payoff: PatternCompletionPayoff
) {
    ROUND_1(
        ruleLabel = "AB",
        promptSegments = listOf(PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.DUSTY_SKY_DIAMOND, PatternBeadKind.TERRACOTTA_RING),
        expectedTailSlots = listOf(PatternBeadKind.DUSTY_SKY_DIAMOND, PatternBeadKind.TERRACOTTA_RING),
        trayChoices = listOf(PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.DUSTY_SKY_DIAMOND),
        payoff = PatternCompletionPayoff.GARDEN_TRAIN_CHUG
    ),
    ROUND_2(
        ruleLabel = "AB",
        promptSegments = listOf(PatternBeadKind.OCHRE_LEAF, PatternBeadKind.SAGE_CLOVER, PatternBeadKind.OCHRE_LEAF),
        expectedTailSlots = listOf(PatternBeadKind.SAGE_CLOVER, PatternBeadKind.OCHRE_LEAF),
        trayChoices = listOf(PatternBeadKind.OCHRE_LEAF, PatternBeadKind.SAGE_CLOVER, PatternBeadKind.TERRACOTTA_RING),
        payoff = PatternCompletionPayoff.BUTTERFLY_UNFOLD
    ),
    ROUND_3(
        ruleLabel = "AB",
        promptSegments = listOf(PatternBeadKind.DUSTY_SKY_DIAMOND, PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.DUSTY_SKY_DIAMOND),
        expectedTailSlots = listOf(PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.DUSTY_SKY_DIAMOND, PatternBeadKind.TERRACOTTA_RING),
        trayChoices = listOf(PatternBeadKind.DUSTY_SKY_DIAMOND, PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.OCHRE_LEAF),
        payoff = PatternCompletionPayoff.GARDEN_TRAIN_CHUG
    ),
    ROUND_4(
        ruleLabel = "AAB",
        promptSegments = listOf(PatternBeadKind.SAGE_CLOVER, PatternBeadKind.SAGE_CLOVER, PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.SAGE_CLOVER),
        expectedTailSlots = listOf(PatternBeadKind.SAGE_CLOVER, PatternBeadKind.TERRACOTTA_RING),
        trayChoices = listOf(PatternBeadKind.SAGE_CLOVER, PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.DUSTY_SKY_DIAMOND),
        payoff = PatternCompletionPayoff.BUTTERFLY_UNFOLD
    ),
    ROUND_5(
        ruleLabel = "ABC",
        promptSegments = listOf(PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.OCHRE_LEAF, PatternBeadKind.SOFT_PLUM_CRESCENT),
        expectedTailSlots = listOf(PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.OCHRE_LEAF, PatternBeadKind.SOFT_PLUM_CRESCENT),
        trayChoices = listOf(PatternBeadKind.TERRACOTTA_RING, PatternBeadKind.OCHRE_LEAF, PatternBeadKind.SOFT_PLUM_CRESCENT),
        payoff = PatternCompletionPayoff.GARDEN_TRAIN_CHUG
    );

    fun next(): PatternTrainRound = entries[(ordinal + 1) % entries.size]
}

data class PatternTrainUiState(
    val isPaused: Boolean = false,
    val currentRound: PatternTrainRound = PatternTrainRound.ROUND_1,
    val filledTailBeads: List<PatternBeadKind> = emptyList(),
    val echoHighlightedIndex: Int? = null,
    val completionPhase: CompletionAnimationPhase = CompletionAnimationPhase.IDLE,
    val completedRoundsCount: Int = 0
) {
    val allFilledSegments: List<PatternBeadKind> get() = currentRound.promptSegments + filledTailBeads
    val expectedNextBead: PatternBeadKind?
        get() = currentRound.expectedTailSlots.getOrNull(filledTailBeads.size)
    val isRoundComplete: Boolean
        get() = filledTailBeads.size >= currentRound.expectedTailSlots.size
}
