package com.srini.calmplay.games.forestfriends

import androidx.compose.runtime.Composable
import com.srini.calmplay.core.designsystem.tokens.CalmAccentToken
import com.srini.calmplay.core.minigamekit.DevelopmentalDomain
import com.srini.calmplay.core.minigamekit.MiniGameContext
import com.srini.calmplay.core.minigamekit.MiniGameDescriptor
import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.core.minigamekit.MiniGameSession

class ForestFriendsModule : MiniGameModule {
    override val descriptor = MiniGameDescriptor(
        id = "forest-friends",
        title = "Forest Friends",
        accessibilityLabel = "Forest Friends",
        parentDescription = "A living storybook woodland clearing where toddlers spot peeking forest clues, feed chunky acorns to a squirrel, and gently turn day into cozy twilight.",
        developmentalDomains = listOf(
            DevelopmentalDomain.CAUSE_AND_EFFECT,
            DevelopmentalDomain.EARLY_COUNTING,
            DevelopmentalDomain.SPATIAL_AND_FINE_MOTOR,
            DevelopmentalDomain.CALM_IMAGINATION
        ),
        tileTint = CalmAccentToken.SAGE,
        tileArtworkName = "forest-friends-tile",
        isEnabled = true
    )

    @Composable
    override fun TileArtwork() {
        ForestFriendsTileArtwork()
    }

    override fun makeSession(context: MiniGameContext): MiniGameSession {
        val controller = ForestFriendsController(context = context)
        return MiniGameSession(
            content = { ForestFriendsView(controller = controller) },
            lifecycle = controller
        )
    }
}
