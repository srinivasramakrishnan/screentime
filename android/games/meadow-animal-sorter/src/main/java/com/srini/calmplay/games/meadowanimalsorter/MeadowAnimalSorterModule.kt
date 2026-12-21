package com.srini.calmplay.games.meadowanimalsorter

import androidx.compose.runtime.Composable
import com.srini.calmplay.core.designsystem.tokens.CalmAccentToken
import com.srini.calmplay.core.minigamekit.DevelopmentalDomain
import com.srini.calmplay.core.minigamekit.MiniGameContext
import com.srini.calmplay.core.minigamekit.MiniGameDescriptor
import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.core.minigamekit.MiniGameSession

class MeadowAnimalSorterModule : MiniGameModule {
    override val descriptor = MiniGameDescriptor(
        id = "meadow-animal-sorter",
        title = "Animal Sorter",
        accessibilityLabel = "Meadow Animal Sorter",
        parentDescription = "Three rotating Montessori wooden-inset boards where toddlers match animals to their real homes, favorite foods, and loving parents.",
        developmentalDomains = listOf(
            DevelopmentalDomain.MATCHING_AND_SORTING,
            DevelopmentalDomain.SPATIAL_AND_FINE_MOTOR,
            DevelopmentalDomain.CAUSE_AND_EFFECT
        ),
        tileTint = CalmAccentToken.OCHRE,
        tileArtworkName = "meadow-animal-sorter-tile",
        isEnabled = true
    )

    @Composable
    override fun TileArtwork() {
        MeadowAnimalSorterTileArtwork()
    }

    override fun makeSession(context: MiniGameContext): MiniGameSession {
        val controller = MeadowAnimalSorterController(context = context)
        return MiniGameSession(
            content = { MeadowAnimalSorterView(controller = controller) },
            lifecycle = controller
        )
    }
}
