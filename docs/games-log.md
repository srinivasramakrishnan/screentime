# CalmPlay — Game Catalog & Build Log

This is the single source of truth for **built mini-games** and **games queued to be built** in CalmPlay.

> **How to add & build a new game:** Invoke `/gamedesigner-zack <your game idea or prompt>`. Zack will log the game here, author `docs/specs/games/<game-id>.md`, run pre-build review gates (`critic`, `designer-ellie`, `architect-ram`), invoke engineering (`ios-jessica` / `android-pavi`) to build the isolated module, run post-build verification (`qa-veena`, `security-bharat`, `designer-ellie`, `critic`), move the entry to **Built Games**, and add the game to the **Games** table in [`README.md`](../README.md) once verified.

---

## Built Games

| # | Game ID | Title | Stage / Version | iOS Module (`ios/Packages/Games/`) | Android Module | Spec | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `quiet-farm` | Quiet Farm | Stage 3.1 (v2.0) | `QuietFarm` (`QuietFarmModule`) | — | [quiet-farm.md](specs/games/quiet-farm.md) | Built |
| 2 | `forest-friends` | Forest Friends | Stage 3.1 (v2.0) | `ForestFriends` (`ForestFriendsModule`) | — | [forest-friends.md](specs/games/forest-friends.md) | Built |
| 3 | `meadow-animal-sorter` | Meadow Animal Sorter | Stage 3.1 (v2.0) | `MeadowAnimalSorter` (`MeadowAnimalSorterModule`) | — | [meadow-animal-sorter.md](specs/games/meadow-animal-sorter.md) | Built |
| 4 | `balance-scale-bridge` | Balance Scale Bridge (`Balance Bridge`) | Stage 4+ (v1.0) | `BalanceScaleBridge` (`BalanceScaleBridgeModule`) | — | [balance-scale-bridge.md](specs/games/balance-scale-bridge.md) | Built |
| 5 | `caterpillar-pattern-train` | Caterpillar Pattern Train (`Pattern Train`) | Stage 4+ (v1.0) | `CaterpillarPatternTrain` (`CaterpillarPatternTrainModule`) | — | [caterpillar-pattern-train.md](specs/games/caterpillar-pattern-train.md) | Built |
| 6 | `berry-basket-ten-frame` | Berry Basket Ten-Frame (`Berry Basket`) | Stage 4+ (v1.0) | `BerryBasketTenFrame` (`BerryBasketTenFrameModule`) | — | [berry-basket-ten-frame.md](specs/games/berry-basket-ten-frame.md) | Built |
| 7 | `size-lineup` | Size Lineup | Stage 4+ (v1.0) | `SizeLineup` (`SizeLineupModule`) | — | [size-lineup.md](specs/games/size-lineup.md) | Built |
| 8 | `color-mixing-cauldron` | Color Mixing Cauldron (`Color Cauldron`) | Stage 4+ (v1.0) | `ColorMixingCauldron` (`ColorMixingCauldronModule`) | — | [color-mixing-cauldron.md](specs/games/color-mixing-cauldron.md) | Built |

---

## Games to Be Built (Backlog)

*No games currently queued. Add an entry below or prompt `/gamedesigner-zack` directly to design and build the next game.*

| Game ID | Title / Prompt | Target Platform(s) | Status | Spec | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| — | — | — | — | — | — |

---

## Status Legend

- **`Idea`** — Logged prompt/concept waiting for design.
- **`In Design`** — Zack (`gamedesigner-zack`) is authoring `docs/specs/games/<game-id>.md`.
- **`In Review`** — Pre-build gate with `critic`, `designer-ellie`, and `architect-ram`.
- **`Building`** — Engineering (`ios-jessica` / `android-pavi`) is implementing the isolated package and unit tests.
- **`QA & Audit`** — Post-build verification with `qa-veena`, `security-bharat`, `designer-ellie`, and `critic`.
- **`Built`** — Verified and registered in `GameRegistry`; moved to **Built Games** and added to `README.md`.
