package com.srini.calmplay.games.caterpillarpattern

import androidx.compose.runtime.Composable
import com.srini.calmplay.core.designsystem.tokens.CalmAccentToken
import com.srini.calmplay.core.minigamekit.DevelopmentalDomain
import com.srini.calmplay.core.minigamekit.MiniGameContext
import com.srini.calmplay.core.minigamekit.MiniGameDescriptor
import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.core.minigamekit.MiniGameSession

class CaterpillarPatternTrainModule : MiniGameModule {
    override val descriptor = MiniGameDescriptor(
        id = "caterpillar-pattern-train",
        title = "Pattern Train",
        accessibilityLabel = "Caterpillar Pattern Train",
        parentDescription = "A smiling painted-wood caterpillar train where toddlers complete calm color-and-shape patterns to help it chug to its garden station or unfold into a patterned butterfly.",
        developmentalDomains = listOf(
            DevelopmentalDomain.MATCHING_AND_SORTING,
            DevelopmentalDomain.CAUSE_AND_EFFECT,
            DevelopmentalDomain.SPATIAL_AND_FINE_MOTOR,
            DevelopmentalDomain.CALM_IMAGINATION
        ),
        tileTint = CalmAccentToken.SAGE,
        tileArtworkName = "caterpillar-pattern-train-tile",
        isEnabled = true
    )

    @Composable
    override fun TileArtwork() {
        CaterpillarPatternTrainTileArtwork()
    }

    override fun makeSession(context: MiniGameContext): MiniGameSession {
        val controller = CaterpillarPatternTrainController(context = context)
        return MiniGameSession(
            content = { CaterpillarPatternTrainView(controller = controller) },
            lifecycle = controller
        )
    }
}
