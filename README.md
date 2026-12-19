# CalmPlay (`screentime`) — Offline Calm Toddler Mini-Game Shell (Universal iOS & iPadOS)

A personal, **100% offline Universal iOS & iPadOS app** for a 3-year-old child, built for airplane travel (handheld iPhone and iPad Landscape on a tray table) and calm, bounded play. The app launches instantly into a muted grid of mini-game tiles and is architected as a **plug-and-play shell** so new educational, low-stimulation mini-games can be added as isolated local Swift Packages without touching existing games.

## Core Principles

- **100% Offline**: Zero network requests, zero remote assets, zero ads, zero external links, zero analytics/telemetry.
- **Instant, Calm Launch**: Zero bright white flash, zero splash animations, immediate transition to the tile grid.
- **Low Stimulation**: Automatic Light/Dark Mode (**Daylight Calm** and **Dim Airplane Cabin**), slow child-initiated motion only, no streaks, flashing, or punitive timers.
- **Age-3 First**: Non-reader friendly, large touch targets, forgiving interactions, no fail states, 100% playable on mute.
- **Parent-Bounded Sessions**: Optional parent-gated Global Session Timer with a gentle visual wind-down cue and persistent Calm Blocker screen.

## Games

> Keep this list in sync with [`docs/games-log.md`](docs/games-log.md) whenever a new mini-game is added.

| # | Game | ID | Description | Spec |
| :--- | :--- | :--- | :--- | :--- |
| 1 | **Quiet Farm** | `quiet-farm` | Tactile wooden-toy farmyard where toddlers feed friendly animals, hatch a speckled egg, gather soft wool, and drive hay to the barn. | [quiet-farm.md](docs/specs/games/quiet-farm.md) |
| 2 | **Forest Friends** | `forest-friends` | Living woodland clearing where toddlers spot peeking forest clues, feed chunky acorns to a squirrel, and gently switch between day and cozy twilight. | [forest-friends.md](docs/specs/games/forest-friends.md) |
| 3 | **Meadow Animal Sorter** | `meadow-animal-sorter` | Three rotating Montessori wooden-inset boards where toddlers match animals to their homes, favorite foods, and parents. | [meadow-animal-sorter.md](docs/specs/games/meadow-animal-sorter.md) |
| 4 | **Balance Scale Bridge** | `balance-scale-bridge` | Chunky wooden balance scale spanning a quiet creek where toddlers add and remove unit blocks (`1–5`) to level the bridge and help a woodland friend cross. | [balance-scale-bridge.md](docs/specs/games/balance-scale-bridge.md) |
| 5 | **Caterpillar Pattern Train** | `caterpillar-pattern-train` | Smiling painted-wood caterpillar train where toddlers complete color-and-shape patterns (`AB`, `AAB`, `ABC`) with a musical pattern echo to chug into a garden station or unfold into a patterned butterfly. | [caterpillar-pattern-train.md](docs/specs/games/caterpillar-pattern-train.md) |
| 6 | **Berry Basket Ten-Frame** | `berry-basket-ten-frame` | Cozy woodland 5-frame expanding to a 2×5 10-frame where toddlers pluck strawberries from a leafy bush to feed a hungry animal friend with ascending pentatonic counting and crunchy munching. | [berry-basket-ten-frame.md](docs/specs/games/berry-basket-ten-frame.md) |
| 7 | **Size Lineup** | `size-lineup` | Montessori seriation toybox where toddlers line up nesting dolls, carved pine trees, and turned wooden bowls from shortest to tallest on stepped pedestals with an ascending xylophone scale and calm sunbeam payoff. | [size-lineup.md](docs/specs/games/size-lineup.md) |
| 8 | **Color Cauldron** | `color-mixing-cauldron` | Storybook paint-mixing cauldron where toddlers drag or tap primary tempera paint blobs (terracotta red, honey yellow, dusty blue) into two drop-in wells to discover secondary colors and paint waiting woodland friends. | [color-mixing-cauldron.md](docs/specs/games/color-mixing-cauldron.md) |
| 9 | **Sticker Box** | `reusable-sticker-sandbox` | Open-ended reusable sticker book with 4 switchable backdrops (Farm, Forest, Beach, Kitchen), 20 chunky stickers inspired by CalmPlay's worlds, playful tap animations, soft poof dismiss, and a zero-permission camera saving snapshots to an in-app gallery. | [reusable-sticker-sandbox.md](docs/specs/games/reusable-sticker-sandbox.md) |
| 10 | **Path Tracer** | `path-letter-tracer` | Calm garden tracing toybox where toddlers guide a friendly bee, snail, or ladybug along wide dotted pre-writing paths and big rounded letters to bloom a flower or leaf—pausing softly wherever their finger lifts. | [path-letter-tracer.md](docs/specs/games/path-letter-tracer.md) |
| 11 | **Vehicle Jobs** | `vehicle-job-mapper` | Wooden toybox matching board where toddlers tap to hear a fire truck, tractor, and ferry, then match each vehicle to its job (campfire clearing, muddy farm field, river dock) to watch calm action loops and a horn-honk blossom payoff. | [vehicle-job-mapper.md](docs/specs/games/vehicle-job-mapper.md) |
| 12 | **Weather Closet** | `weather-dress-up-closet` | Cozy dress-up room with a big weather window (rain, snow, sunny beach, gusty wind) and a 6-item closet where toddlers drag or tap clothes onto a buddy, giggle at silly mismatches that stay worn, and tap the door to step outside and play. | [weather-dress-up-closet.md](docs/specs/games/weather-dress-up-closet.md) |

## Running on a Test Device (iPhone / iPad)

### Prerequisites

- **Mac** with **Xcode 15+** signed into your Apple ID (`Xcode > Settings > Accounts`).
- **iPhone or iPad** running **iOS / iPadOS 17.0+** and a USB cable for initial pairing.

### One-Time Device Setup

1. Connect your iPhone or iPad to your Mac via USB and tap **Trust This Computer** on the device.
2. On the device, enable **Developer Mode**: `Settings > Privacy & Security > Developer Mode` → toggle **ON** and restart the device.
3. *(Optional)* In Xcode, open `Window > Devices and Simulators`, select your device, and check **Connect via network** so future builds can deploy over Wi-Fi.

### Build & Install from Xcode

1. Open [`ios/CalmPlay.xcodeproj`](ios/CalmPlay.xcodeproj) in Xcode.
2. Select the **CalmPlay** target → **Signing & Capabilities** → choose your **Team** (`Personal Team` for a Free Apple ID, or your Paid Apple Developer Team) and set a unique Bundle Identifier if needed (default: `com.srini.calmplay`).
3. Select your connected iPhone or iPad as the run destination and press **`Cmd + R`** to build and launch.
4. *(First install on a Free Apple ID only)* On the device, go to `Settings > General > VPN & Device Management`, tap your Apple ID under **Developer App**, and tap **Trust**.

### Build from the Command Line (Optional)

1. Copy [`ios/Local.xcconfig.example`](ios/Local.xcconfig.example) to `ios/Local.xcconfig` and set your `DEVELOPMENT_TEAM` ID (`ios/Local.xcconfig` is gitignored).
2. Build for a connected device:

   ```bash
   xcodebuild \
     -project ios/CalmPlay.xcodeproj \
     -scheme CalmPlay \
     -xcconfig ios/Local.xcconfig \
     -destination 'platform=iOS,name=<Your Device Name>' \
     -allowProvisioningUpdates \
     build
   ```

3. If you add or modify Swift Package entries in [`ios/project.yml`](ios/project.yml), regenerate the Xcode project with `xcodegen generate --spec ios/project.yml --project ios`.

### Signing Expiry & Travel Notes

- **Free Apple ID (`Personal Team`, \$0)**: Provisioning profiles expire after **7 days** per device (up to 3 sideloaded apps per device). Re-install from Xcode the night before short trips (`<= 6 days`).
- **Paid Apple Developer Program (\$99/yr)**: Direct Xcode installs remain valid for **1 year** offline; Internal TestFlight builds install wirelessly with no App Review and remain valid for **90 days** offline.
- For the full pre-flight checklist (Airplane Mode cold-launch, Bluetooth headphones, mute switch, and Guided Access), see [`docs/architecture/systems-architecture.md`](docs/architecture/systems-architecture.md#7-ios-device-build-signing--installation-guide).

## Repository Structure

```text
.
├── AGENTS.md                           # Project rules, guardrails & game-catalog conventions
├── ios/
│   ├── CalmPlay.xcodeproj              # Universal iOS & iPadOS Xcode project
│   ├── project.yml                     # XcodeGen project specification
│   ├── Local.xcconfig.example          # Local signing template for CLI builds
│   ├── AppShell/                       # Shell UI, GameRegistry, Parent Gate & Session Timer
│   ├── AppShellUnitTests/              # Unit tests
│   ├── AppShellUITests/                # UI & demo tests
│   └── Packages/
│       ├── CoreDesignSystem/           # Shared Daylight / Dim Cabin design tokens & primitives
│       ├── MiniGameKit/                # Plug-and-play MiniGameModule protocol
│       └── Games/                      # Isolated local Swift Packages (1 per mini-game)
├── design/
│   ├── tokens/tokens.json              # Shared Light/Dark design tokens
│   ├── assets/                         # Editable vector & audio masters
│   └── mockups/                        # Shell UI mockups & concept art
├── docs/
│   ├── PROJECT.md                      # Project charter & locked platform decisions
│   ├── games-log.md                    # Game catalog & build log
│   ├── specs/                          # Platform PRD & per-game specs
│   ├── architecture/                   # Systems architecture & device install guide
│   ├── design/                         # Low-stimulation design system
│   └── research/                       # Developmental & playability research
└── scripts/                            # Asset optimization utilities
```
