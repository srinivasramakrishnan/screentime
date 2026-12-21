package com.srini.calmplay.games.balancescalebridge

import androidx.compose.runtime.Composable
import com.srini.calmplay.core.designsystem.tokens.CalmAccentToken
import com.srini.calmplay.core.minigamekit.DevelopmentalDomain
import com.srini.calmplay.core.minigamekit.MiniGameContext
import com.srini.calmplay.core.minigamekit.MiniGameDescriptor
import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.core.minigamekit.MiniGameSession

class BalanceScaleBridgeModule : MiniGameModule {
    override val descriptor = MiniGameDescriptor(
        id = "balance-scale-bridge",
        title = "Balance Bridge",
        accessibilityLabel = "Balance Scale Bridge",
        parentDescription = "A chunky wooden balance scale spanning a quiet creek where toddlers add and remove unit blocks to level the bridge and help a little woodland friend cross.",
        developmentalDomains = listOf(
            DevelopmentalDomain.EARLY_COUNTING,
            DevelopmentalDomain.CAUSE_AND_EFFECT,
            DevelopmentalDomain.SPATIAL_AND_FINE_MOTOR,
            DevelopmentalDomain.CALM_IMAGINATION
        ),
        tileTint = CalmAccentToken.DUSTY_SKY,
        tileArtworkName = "balance-scale-bridge-tile",
        isEnabled = true
    )

    @Composable
    override fun TileArtwork() {
        BalanceScaleBridgeTileArtwork()
    }

    override fun makeSession(context: MiniGameContext): MiniGameSession {
        val controller = BalanceScaleBridgeController(context = context)
        return MiniGameSession(
            content = { BalanceScaleBridgeView(controller = controller) },
            lifecycle = controller
        )
    }
}
