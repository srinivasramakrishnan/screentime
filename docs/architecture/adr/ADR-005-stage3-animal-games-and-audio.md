# ADR-005: Stage 3 Animal Mini-Game Packages, Offline Calm Audio Synthesis & App Icon Integration

- **Status**: Accepted
- **Date**: 2026-12-18
- **Author**: Ram (Systems Architect)
- **Counterparties**: `ios-jessica` (implementation), `designer-ellie` (icon renders, visual & loudness tokens), `pm-srini` (Stage 3 game specs), `qa-veena` (isolated `swift test` & device verification), `security-bharat` (zero-dependency & offline audit)
- **Related**: [Systems Architecture](../systems-architecture.md) · [ADR-001](./ADR-001-local-swift-packages-plug-and-play.md) · [ADR-002](./ADR-002-universal-iphone-ipad-fullscreen.md)

---

## Context

Stage 2 delivered the production `AppShell`, `CoreDesignSystem`, `MiniGameKit`, and two placeholder stub packages (`QuietFarmStub`, `ForestFriendsStub`). Stage 3 replaces those stubs with three real, calm, age-3 animal mini-games, introduces warm offline acoustic feedback, and ships Ellie's finalized App Icon across Light, Dark, and Tinted iOS/iPadOS appearances—all while preserving zero third-party dependencies, `< 400 ms` cold start, strict package isolation, and 100% airplane-offline reliability.

## Decision

### 1. Isolated Local Swift Packages for the Stage 3 Trio

Replace the two Stage 2 stub packages cleanly with three self-contained local Swift Packages under `ios/Packages/Games/`:

| Package Path | Swift Module | `descriptor.id` | `swift test` Target |
| :--- | :--- | :--- | :--- |
| `ios/Packages/Games/QuietFarm` | `QuietFarm` | `quiet-farm` | `QuietFarmTests` |
| `ios/Packages/Games/ForestFriends` | `ForestFriends` | `forest-friends` | `ForestFriendsTests` |
| `ios/Packages/Games/MeadowAnimalSorter` | `MeadowAnimalSorter` | `meadow-animal-sorter` | `MeadowAnimalSorterTests` |

- **Stub Removal**: Remove `QuietFarmStub` and `ForestFriendsStub` from `ios/Packages/Games/`, `ios/project.yml` (`packages` and `CalmPlay.dependencies`), and `ios/AppShell/Registry/GameRegistry.swift`.
- **1-Line Registry Wiring**: `GameRegistry.allModules` registers `[QuietFarmModule(), ForestFriendsModule(), MeadowAnimalSorterModule()]` with zero edits to `HomeGridView`, `GameHostView`, or `SessionTimerCoordinator`.
- **Strict Dependency DAG**: Each game package's `Package.swift` depends **exclusively** on `MiniGameKit` and `CoreDesignSystem` (`path: "../../MiniGameKit"`, `path: "../../CoreDesignSystem"`). Zero sibling game imports, zero `AppShell` imports, and zero external SPM dependencies.
- **Asset & Storage Isolation**: Any game-specific media lives in `Sources/<Game>/Resources/` (`.process("Resources")`, loaded via `Bundle.module`). Optional state uses `context.storage` (`MiniGameStorage`), automatically namespaced under `game.<descriptor.id>.`.

### 2. Offline Calm Sound Synthesis & Bundled Audio Strategy (Zero Dependencies)

Deliver warm wooden-block taps, pentatonic marimba chimes, and gentle animal-inspired acoustic cues **100% offline with zero external audio libraries** by routing all playback through `AudioSessionCoordinator` (`CalmAudioService`):

1. **Primary Pattern — Pure-Swift In-Memory WAV PCM Synthesis + `AVAudioPlayer(data:)`**:
   - Extend `CalmAudioService` in `MiniGameKit` with a typed cue API (e.g., `playCalmCue(_ cue: CalmSoundCue, volume: Float)`) alongside existing `playLocalSound(named:extension:in:bundle:volume:)`.
   - Synthesize short (`80–650 ms`), 16-bit linear PCM mono WAV buffers in pure Swift (no C/C++ or third-party DSP libraries) using warm sine/triangle harmonics, soft attack/decay envelopes (`15–25 ms` fade-in, smooth exponential decay, zero clipping), and peak/RMS scaling calibrated to **`<= -12 LUFS`** (peak `<= -3 dBFS`).
   - Cache synthesized `Data` buffers lazily on first play per cue (`< 2 MB` memory ceiling; `0 ms` cold-start cost) and play via `AVAudioPlayer(data:)` inside `AudioSessionCoordinator`.
2. **Optional Bundled Clips (`.m4a` / `.wav` / `.caf`)**:
   - Games may also ship small, offline-mastered `.wav`/`.caf`/`.m4a` clips in `Bundle.module` (normalized to `<= -12 LUFS`) played via `playLocalSound(named:extension:in:bundle:volume:)`.
   - Synthesized cues double as zero-asset fallback so no missing resource ever causes silent failure or crashes.
3. **Unified Safety Pipeline (Automatic Compliance)**:
   - Because both `AVAudioPlayer(data:)` and `AVAudioPlayer(contentsOf:)` share `AudioSessionCoordinator.activePlayers`, every Stage 3 cue automatically inherits:
     - **`MasterAudioMode` enforcement**: `.normalSoft` (`0.75` gain ceiling), `.quiet` (`0.35` cabin attenuation), and `.muted` (`0.0` immediate suppression + 100% visual mute parity).
     - **Hardware Silent switch compliance**: `.ambient` `AVAudioSession` category by default (with optional parent-gate `.playback` override only while external headphones are active).
     - **Headphone-unplug instant stop**: `AVAudioSession.routeChangeNotification` `.oldDeviceUnavailable` immediately stops all active players so cabin speakers never blast.
     - **Interruption & session-end fade**: `AVAudioSession.interruptionNotification` stops playback and pauses the active game; session expiration applies `fadeOutAndStop(duration:)` (`600 ms` / `250 ms` Reduce Motion).
     - **Zero idle audio graph**: Unlike an always-running `AVAudioEngine`, `AVAudioPlayer` consumes zero CPU/battery when the child is not actively tapping.

### 3. App Icon Integration (iOS 18+ Universal Single-Size Format)

Wire Ellie's rendered `1024×1024` Light, Dark, and Tinted PNGs directly into `ios/AppShell/Resources/Assets.xcassets/AppIcon.appiconset/`:

- **Files**: `AppIcon-Light.png` (opaque `1024×1024`), `AppIcon-Dark.png` (opaque `1024×1024`), `AppIcon-Tinted.png` (monochrome/grayscale `1024×1024` per Apple HIG).
- **`Contents.json`**:
  ```json
  {
    "images" : [
      {
        "filename" : "AppIcon-Light.png",
        "idiom" : "universal",
        "platform" : "ios",
        "size" : "1024x1024"
      },
      {
        "appearances" : [
          {
            "appearance" : "luminosity",
            "value" : "dark"
          }
        ],
        "filename" : "AppIcon-Dark.png",
        "idiom" : "universal",
        "platform" : "ios",
        "size" : "1024x1024"
      },
      {
        "appearances" : [
          {
            "appearance" : "luminosity",
            "value" : "tinted"
          }
        ],
        "filename" : "AppIcon-Tinted.png",
        "idiom" : "universal",
        "platform" : "ios",
        "size" : "1024x1024"
      }
    ],
    "info" : {
      "author" : "xcode",
      "version" : 1
    }
  }
  ```
- **Build Wiring**: `ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon` is already set in `ios/project.yml`. No `Info.plist` changes or legacy multi-size icon exports are required; Xcode compiles all iPhone and iPad sizes from the universal `1024×1024` set.

### 4. Testing Contract for Stage 3

Each Stage 3 game package MUST ship an isolated SwiftPM `.testTarget` executable via `swift test` (fast, headless, zero simulator dependency):

- **Targets**: `QuietFarmTests`, `ForestFriendsTests`, `MeadowAnimalSorterTests`.
- **Mandatory Coverage per Game Package**:
  1. **State Transitions**: Verify every core toddler interaction (taps, habitat sorts, toggles, `onReset()`) deterministically updates state.
  2. **Zero Fail States**: Verify rapid/repeated taps, out-of-order inputs, and mismatched drops never enter an error state, penalty counter, lockout, or crash—always returning gently to a calm, playable state.
  3. **`MiniGameStorage` Isolation**: Verify persistence uses an injected `UserDefaults(suiteName:)` scoped strictly under `game.<descriptor.id>.`, leaves sibling keys untouched, and falls back safely to defaults on corrupt data.
  4. **Clean `onExit()` Teardown**: Verify `lifecycle.onExit()` (and `onPause()`) cancels pending tasks/timers, triggers `audio.stopAllForCurrentGame()` via a mock `CalmAudioService`, and leaves zero active work.
  5. **Mute Parity**: Verify interactions succeed cleanly when `CalmAudioService.masterMode == .muted`.
- **Shell Regression Check**: Update `AppShellUnitTests` to assert `GameRegistry.allModules` registers the three Stage 3 modules (`quiet-farm`, `forest-friends`, `meadow-animal-sorter`) with unique IDs and zero stub modules remaining.

## Alternatives Considered

| Alternative | Why Not Chosen |
| :--- | :--- |
| **Always-on `AVAudioEngine` synth graph** | Keeps audio hardware/DSP awake when idle, increasing airplane battery drain and complicating `.oldDeviceUnavailable` / interruption teardown compared to `AVAudioPlayer(data:)`. |
| **Third-party audio/synth SDK (e.g., AudioKit)** | Violates the zero-dependency rule, inflates binary size and `dyld` launch time, and introduces unnecessary supply-chain audit surface for `security-bharat`. |
| **Putting all 3 games in one shared `AnimalGames` package** | Breaks ADR-001's 1-package-per-game boundary, risks accidental cross-game coupling, and prevents independent `swift test` execution per game. |
| **Legacy multi-resolution AppIcon slices** | Unnecessary maintenance overhead on iOS 17+/18+ where Xcode's universal `1024×1024` Light/Dark/Tinted catalog handles both iPhone and iPad cleanly. |

## Consequences

- **Positive**: True plug-and-play isolation for all three real games; zero external dependencies; sub-millisecond cached calm acoustic feedback fully governed by `AudioSessionCoordinator` safety rules; fast headless `swift test` verification per game; polished iOS/iPadOS Light/Dark/Tinted Home Screen icons.
- **Trade-offs**: Pure-Swift synthesized cues are intentionally simple wooden/marimba/melodic motifs rather than photorealistic field recordings; richer animal recordings can be dropped into `Bundle.module` at any time via `playLocalSound` without changing game architecture.

## Reversal Cost

**Low.** `CalmAudioService` abstracts playback behind a protocol, so swapping synthesized WAV buffers for bundled `.m4a`/`.caf` recordings (or an on-demand `AVAudioEngine` backend) requires zero changes to mini-game views or `AppShell` routing.
