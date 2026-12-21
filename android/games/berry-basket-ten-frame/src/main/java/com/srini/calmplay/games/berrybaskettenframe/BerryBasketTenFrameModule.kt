package com.srini.calmplay.games.berrybaskettenframe

import androidx.compose.runtime.Composable
import com.srini.calmplay.core.designsystem.tokens.CalmAccentToken
import com.srini.calmplay.core.minigamekit.DevelopmentalDomain
import com.srini.calmplay.core.minigamekit.MiniGameContext
import com.srini.calmplay.core.minigamekit.MiniGameDescriptor
import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.core.minigamekit.MiniGameSession

class BerryBasketTenFrameModule : MiniGameModule {
    override val descriptor = MiniGameDescriptor(
        id = "berry-basket-ten-frame",
        title = "Berry Basket",
        accessibilityLabel = "Berry Basket Ten-Frame",
        parentDescription = "A cozy woodland ten-frame tray where toddlers pluck strawberries from a leafy bush to feed a hungry animal friend, building early counting and 5- and 10-frame number sense.",
        developmentalDomains = listOf(
            DevelopmentalDomain.EARLY_COUNTING,
            DevelopmentalDomain.SPATIAL_AND_FINE_MOTOR,
            DevelopmentalDomain.CAUSE_AND_EFFECT,
            DevelopmentalDomain.CALM_IMAGINATION
        ),
        tileTint = CalmAccentToken.TERRACOTTA,
        tileArtworkName = "berry-basket-ten-frame-tile",
        isEnabled = true
    )

    @Composable
    override fun TileArtwork() {
        BerryBasketTileArtwork()
    }

    override fun makeSession(context: MiniGameContext): MiniGameSession {
        val controller = BerryBasketTenFrameController(context = context)
        return MiniGameSession(
            content = { BerryBasketTenFrameView(controller = controller) },
            lifecycle = controller
        )
    }
}
