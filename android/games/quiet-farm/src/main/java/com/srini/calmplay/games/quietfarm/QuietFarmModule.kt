package com.srini.calmplay.games.quietfarm

import androidx.compose.runtime.Composable
import com.srini.calmplay.core.designsystem.tokens.CalmAccentToken
import com.srini.calmplay.core.minigamekit.DevelopmentalDomain
import com.srini.calmplay.core.minigamekit.MiniGameContext
import com.srini.calmplay.core.minigamekit.MiniGameDescriptor
import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.core.minigamekit.MiniGameSession

/**
 * Stage 3.1 isolated mini-game module: Quiet Farm 2.0 (`quiet-farm`).
 * Tactile wooden-toy farmyard where toddlers feed friendly animals, hatch a speckled egg,
 * gather soft wool, and drive hay in a hitched tractor trailer to the barn.
 */
class QuietFarmModule : MiniGameModule {
    override val descriptor = MiniGameDescriptor(
        id = "quiet-farm",
        title = "Quiet Farm",
        accessibilityLabel = "Quiet Farm",
        parentDescription = "A tactile wooden-toy farmyard where toddlers feed friendly animals, hatch a speckled egg, gather soft wool, and drive hay to the barn.",
        developmentalDomains = listOf(
            DevelopmentalDomain.CAUSE_AND_EFFECT,
            DevelopmentalDomain.AUDITORY_RECOGNITION,
            DevelopmentalDomain.SPATIAL_AND_FINE_MOTOR,
            DevelopmentalDomain.CALM_IMAGINATION
        ),
        tileTint = CalmAccentToken.TERRACOTTA,
        tileArtworkName = "quiet-farm-tile",
        isEnabled = true
    )

    @Composable
    override fun TileArtwork() {
        QuietFarmTileArtwork()
    }

    override fun makeSession(context: MiniGameContext): MiniGameSession {
        val controller = QuietFarmController(context = context)
        return MiniGameSession(
            content = { QuietFarmView(controller = controller) },
            lifecycle = controller
        )
    }
}
