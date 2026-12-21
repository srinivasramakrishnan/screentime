package com.srini.calmplay.registry

import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.games.balancescalebridge.BalanceScaleBridgeModule
import com.srini.calmplay.games.berrybaskettenframe.BerryBasketTenFrameModule
import com.srini.calmplay.games.caterpillarpattern.CaterpillarPatternTrainModule
import com.srini.calmplay.games.forestfriends.ForestFriendsModule
import com.srini.calmplay.games.meadowanimalsorter.MeadowAnimalSorterModule
import com.srini.calmplay.games.quietfarm.QuietFarmModule

/**
 * Central plug-and-play registry for all bundled Android mini-game modules (1 line per game).
 */
object GameRegistry {
    val allModules: List<MiniGameModule> = listOf(
        QuietFarmModule(),
        ForestFriendsModule(),
        MeadowAnimalSorterModule(),
        BalanceScaleBridgeModule(),
        CaterpillarPatternTrainModule(),
        BerryBasketTenFrameModule()
    )

    val enabledModules: List<MiniGameModule>
        get() = allModules.filter { it.descriptor.isEnabled }
}
