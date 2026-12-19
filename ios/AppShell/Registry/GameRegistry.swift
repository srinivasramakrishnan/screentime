import BalanceScaleBridge
import BerryBasketTenFrame
import CaterpillarPatternTrain
import ColorMixingCauldron
import ForestFriends
import MeadowAnimalSorter
import MiniGameKit
import QuietFarm
import SizeLineup

/// Central plug-and-play registry for all bundled mini-game modules (1 line per game).
public enum GameRegistry {
    public static let allModules: [any MiniGameModule] = [
        QuietFarmModule(),
        ForestFriendsModule(),
        MeadowAnimalSorterModule(),
        BalanceScaleBridgeModule(),
        BerryBasketTenFrameModule(),
        CaterpillarPatternTrainModule(),
        SizeLineupModule(),
        ColorMixingCauldronModule()
    ]

    public static var enabledModules: [any MiniGameModule] {
        allModules.filter { $0.descriptor.isEnabled }
    }
}
