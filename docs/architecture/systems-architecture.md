# Systems Architecture & iOS Device Installation Guide

> **Author**: Ram (Systems Architect)  
> **Stage**: Stage 1 — Architecture Blueprint (No application code generated yet)  
> **Project**: Offline Calm Toddler Mini-Game Shell (Universal iPhone + iPad — iOS 17.0+ / iPadOS 17.0+, Age 3)  
> **Cross-References**: [Project Charter](../PROJECT.md) · [Platform Requirements](../specs/platform-requirements.md) *(Srini)* · [Design System](../design/design-system.md) & [Design Tokens](../../design/tokens/tokens.json) *(Ellie)* · [ADRs](./adr/) *(Ram)*

---

## 1. Architecture Principles & Tech Stack

This app is a personal, **100% offline iOS shell** designed for a 3-year-old on airplanes and quiet outings. Every architectural choice optimizes for four invariants: **instant calm launch**, **true plug-and-play game isolation**, **structural offline safety**, and **radical simplicity (YAGNI)**.

### 1.1 Tech Stack Decisions

| Layer | Technology Choice | Rationale |
| :--- | :--- | :--- |
| **Language** | **Swift 5.10+ (Swift 6 strict concurrency ready)** | Native performance, compile-time isolation checks, zero bridging overhead. |
| **Shell UI** | **SwiftUI** | Declarative layout for the calm tile grid, parent gate, and game host container; minimal boilerplate. |
| **Mini-Game Rendering** | **SwiftUI**, **SwiftUI `Canvas`**, or **SpriteKit (`SpriteView`)** | Each mini-game picks the right native renderer: SwiftUI for sorting/cards/tapping, `Canvas` for calm drawing/tracing, `SpriteKit` for gentle physics (e.g., wooden blocks, floating clouds). |
| **Minimum OS Target** | **iOS 17.0+ / iPadOS 17.0+ (Universal)** | Single Universal target (`TARGETED_DEVICE_FAMILY = "1,2"`) supporting iPhone and iPad with `@Observable`, modern `SwiftUI.Canvas`, stable `SpriteView`, and streamlined asset symbol generation across iPhone XS/XR/SE (2nd gen)+ and iPad (6th gen)+ / iPad mini (5th gen)+ / iPad Air (3rd gen)+. |
| **Audio** | **AVFoundation (`AVAudioSession`, `AVAudioPlayer`, `AVAudioEngine`)** | Native low-latency local playback with hardware-accelerated `.m4a`/`.caf` decoding and full route/interruption control. |
| **Persistence** | **`UserDefaults` (namespaced) / Local JSON in `Application Support`** | Lightweight, zero-schema-migration local storage for optional per-game state. No CoreData/SwiftData needed unless a future game requires complex graphs (YAGNI). |
| **Third-Party Dependencies** | **Zero (0 external packages)** | Eliminates supply-chain risk, network-capable SDKs, binary bloat, dyld startup latency, and maintenance churn. |
| **Modularity** | **Local Swift Packages (SPM)** | Native Xcode workspace modularity with enforced compile-time visibility boundaries and per-game `Bundle.module` asset isolation. |

### 1.2 Strict YAGNI Boundaries (Explicitly Out of Scope)

- **No backend, cloud sync, or user accounts** (no CloudKit, Firebase, or REST APIs).
- **No analytics, crash reporting SDKs, or telemetry** (rely on local Xcode Organizer / Console logs during development).
- **No dynamic code/asset downloading** (every game and asset ships inside the `.ipa` bundle).
- **No heavy architectural frameworks** (no Redux/TCA, no custom DI containers—simple constructor injection of `MiniGameContext` is sufficient).

---

## 2. Modular Plug-and-Play Architecture

The core architectural goal is **zero-friction extensibility**: adding Game #10 must feel identical to adding Game #1, without touching existing games or risking regressions in the shell.

### 2.1 Repository & Local Swift Package Layout

iOS sources live under `ios/` alongside platform-agnostic `docs/`, `design/`, and `scripts/` so a future `android/` tree (Stage 5/6) drops in cleanly with zero `git mv` churn. Editable vector masters (`.svg`) and uncompressed audio masters (`.wav`) live in `design/assets/` before platform-specific export to iOS `.pdf`/`.caf`/`.m4a` (and future Android Vector Drawables / `.ogg`).

```text
screentime/
├── ios/                              # Native iOS / iPadOS workspace
│   ├── CalmPlay.xcodeproj            # Thin iOS App project referencing local Swift Packages
│   ├── AppShell/                     # Thin executable target (zero game-specific logic)
│   │   ├── CalmPlayApp.swift         # @main entry point & lifecycle wiring
│   │   ├── Registry/
│   │   │   └── GameRegistry.swift    # Single registration list for all mini-games
│   │   ├── Views/
│   │   │   ├── HomeGridView.swift    # Adaptive calm tile grid (LazyVGrid, iPhone + iPad)
│   │   │   ├── GameHostView.swift    # Mounts/unmounts active mini-game + 600ms hold Back-to-Tiles
│   │   │   ├── SessionBlockerOverlay.swift # Calm full-screen timer blocker & subtle T-2m wind-down indicator
│   │   │   └── ParentGateView.swift  # Parent-only 2s hold gate for settings, audio mode & session timer
│   │   ├── Services/
│   │   │   ├── AudioSessionCoordinator.swift # AVAudioSession + 3 Master Audio Modes + headphone-unplug stop
│   │   │   ├── SessionTimerCoordinator.swift # Shell-owned offline-resilient session timer (0 idle redraws)
│   │   │   └── AppSettingsStore.swift        # MasterAudioMode, game visibility/order, timer prefs
│   │   ├── Resources/
│   │   │   └── Assets.xcassets/      # LaunchBackground color set + AppIcon
│   │   └── Info.plist                # Declarative UILaunchScreen & minimal permissions
│   └── Packages/
│       ├── CoreDesignSystem/         # Local SPM: Ellie's design tokens & calm UI primitives
│       │   ├── Package.swift
│       │   └── Sources/CoreDesignSystem/
│       │       ├── Tokens/           # CalmColors, CalmTypography, CalmSpacing, CalmMotion
│       │       ├── Components/       # CalmTileButton, CalmHomeButton, CalmCanvasBackground
│       │       └── Resources/        # Shared calm UI sounds / bundled fonts (if any)
│       ├── MiniGameKit/              # Local SPM: Pure protocol contract & shared services
│       │   ├── Package.swift
│       │   └── Sources/MiniGameKit/
│       │       ├── MiniGameModule.swift
│       │       ├── MiniGameDescriptor.swift
│       │       ├── MiniGameContext.swift
│       │       ├── MiniGameStorage.swift
│       │       └── CalmAudioService.swift
│       └── Games/                    # One isolated Local SPM per mini-game
│           ├── AnimalSounds/         # Example Game #1
│           │   ├── Package.swift
│           │   └── Sources/AnimalSounds/
│           │       ├── AnimalSoundsModule.swift
│           │       ├── AnimalSoundsView.swift
│           │       └── Resources/    # Bundle.module: exported .pdf/.png/.caf/.m4a scoped to this game
│           └── WoodenBlocks/         # Example Game #2
│               ├── Package.swift
│               └── Sources/WoodenBlocks/
│                   └── ...
├── android/                          # Reserved for Stage 5/6 Kotlin/Compose parity (zero git mv churn)
├── design/                           # Shared platform-agnostic design source of truth
│   ├── tokens/tokens.json            # Ellie's canonical design tokens
│   └── assets/                       # Platform-agnostic masters (.svg vectors, .wav audio masters)
├── scripts/                          # Build/export helpers (e.g., token/asset validation)
└── docs/                             # Stage 1+ specs, architecture, ADRs, and design system
```

### 2.2 Module Dependency Graph

Dependencies form a strict Directed Acyclic Graph (DAG). **Sibling games can never import each other, and no game can import `AppShell`.**

```mermaid
flowchart TD
    AppShell["AppShell (iOS App Target)"]
    GameRegistry["GameRegistry (1-line per game)"]
    MiniGameKit["MiniGameKit (Protocol Contract)"]
    CoreDesignSystem["CoreDesignSystem (Ellie's Tokens)"]
    Game1["Games/AnimalSounds (Local SPM)"]
    Game2["Games/WoodenBlocks (Local SPM)"]
    GameN["Games/FutureGameN (Local SPM)"]

    AppShell --> GameRegistry
    AppShell --> MiniGameKit
    AppShell --> CoreDesignSystem
    GameRegistry --> Game1
    GameRegistry --> Game2
    GameRegistry --> GameN

    Game1 --> MiniGameKit
    Game1 --> CoreDesignSystem
    Game2 --> MiniGameKit
    Game2 --> CoreDesignSystem
    GameN --> MiniGameKit
    GameN --> CoreDesignSystem
```

### 2.3 Mini-Game Protocol Contract (`MiniGameKit`)

Every mini-game package exposes a single public entry type conforming to `MiniGameModule`.

```swift
/// Age-3 developmental domain tags (Parent Panel display only; aligned with PRD §6.1).
public enum DevelopmentalDomain: String, Hashable, Sendable, CaseIterable {
    case causeAndEffect
    case auditoryRecognition
    case matchingAndSorting
    case spatialAndFineMotor
    case earlyCounting
    case calmImagination
}

/// Immutable metadata rendered on the calm Home Grid and Parent Panel without instantiating the game.
public struct MiniGameDescriptor: Identifiable, Hashable, Sendable {
    /// Stable reverse-domain or slug identifier (e.g., "quiet-farm" or "com.calmplay.quietfarm").
    /// Used to namespace local storage, parent visibility, and sort order.
    public let id: String

    /// Child-friendly or parent-readable title (used for accessibility & parent settings).
    public let title: LocalizedStringResource

    /// VoiceOver / accessibility label describing the tile.
    public let accessibilityLabel: LocalizedStringResource

    /// 1-sentence developmental summary shown ONLY inside the Parent Panel (never on child screens).
    public let parentDescription: String

    /// 1+ age-3 developmental domain tags shown ONLY inside the Parent Panel (PRD §6.1).
    public let developmentalDomains: [DevelopmentalDomain]

    /// Asset name inside `resourceBundle` for the calm tile illustration (non-reader friendly).
    public let tileArtworkName: String

    /// Muted accent color token from CoreDesignSystem (enforces Ellie's palette).
    public let tileAccentToken: CalmAccentToken

    /// Always pass `Bundle.module` from the game's Swift Package to guarantee asset isolation.
    public let resourceBundle: Bundle

    /// Allows temporarily hiding a game in development without deleting code.
    public let isEnabled: Bool
}

/// Lifecycle hooks invoked by GameHostView for deterministic cleanup and pause/resume.
@MainActor
public protocol MiniGameLifecycle: AnyObject {
    /// Called immediately after the game view appears.
    func onEnter()
    /// Called when the app moves to background, Control Center opens, or audio interrupts.
    func onPause()
    /// Called when returning to active foreground state.
    func onResume()
    /// Optional soft reset (e.g., returning to a fresh canvas without jarring transitions).
    func onReset()
    /// Called immediately before unmount: MUST stop all timers, SpriteKit scenes, and audio.
    func onExit()
}

/// Capabilities injected by AppShell into every mini-game.
@MainActor
public struct MiniGameContext {
    /// Shared calm audio playback service (respects mute switch, volume ceiling, and fade ramps).
    public let audio: any CalmAudioService
    /// Soft, optional tactile feedback helper (light impact only, never buzzing/jarring).
    public let haptics: any CalmHapticService
    /// Sandboxed key-value store strictly prefixed with `game.<descriptor.id>.`.
    public let storage: MiniGameStorage
    /// Allows a game to request a clean return to the Home Grid if needed.
    public let requestExit: () -> Void
}

/// The single plug-and-play entry point every mini-game package must implement.
public protocol MiniGameModule: Sendable {
    var descriptor: MiniGameDescriptor { get }

    /// Lazily creates the game's root SwiftUI view and optional lifecycle controller
    /// ONLY when the child taps the game's tile.
    @MainActor
    func makeSession(context: MiniGameContext) -> MiniGameSession
}

@MainActor
public struct MiniGameSession {
    public let rootView: AnyView
    public let lifecycle: (any MiniGameLifecycle)?
}
```

### 2.4 Central `GameRegistry` (1-Folder + 1-Line Onboarding)

Adding Game #N requires exactly three mechanical steps and **zero edits** to `HomeGridView`, `GameHostView`, or any sibling game:

1. Create `ios/Packages/Games/<NewGame>/` conforming to `MiniGameModule`.
2. Add the local Swift Package to `AppShell` in `ios/CalmPlay.xcodeproj` (`Frameworks, Libraries, and Embedded Content`).
3. Append **1 line** to `GameRegistry.allModules`:

```swift
import MiniGameKit
import AnimalSounds
import WoodenBlocks
// + import NewGame

public enum GameRegistry {
    public static let allModules: [any MiniGameModule] = [
        AnimalSoundsModule(),
        WoodenBlocksModule(),
        // + NewGameModule(),
    ]

    public static var enabledModules: [any MiniGameModule] {
        allModules.filter { $0.descriptor.isEnabled }
    }
}
```

### 2.5 Isolation Guarantees (Assets, State, Memory & Failure)

- **Asset Namespacing**: Each mini-game uses `Bundle.module` via SwiftPM resources. Two games can both include `tap.caf` or `tile_art.pdf` with zero filename collision.
- **State Isolation**: `MiniGameStorage` automatically prefixes every key with `game.<descriptor.id>.` and encodes/decodes `Codable` values defensively. Corrupt or outdated persisted state silently falls back to defaults—never crashing the shell.
- **Memory & Lifecycle Isolation**: `GameHostView` mounts only one `MiniGameSession` at a time. When the child completes the **canonical `600 ms` calm hold** on the Back-to-Tiles Home button (`motion.accidentalExitHomeHoldMs` in `design/tokens/tokens.json`), `GameHostView` calls `lifecycle?.onExit()`, calls `audio.stopAllForCurrentGame()`, and releases the `MiniGameSession` reference so SpriteKit scenes, decoded bitmaps, and audio buffers are deallocated immediately.

---

## 3. Instant, Zero-Flash Launch Architecture

A 3-year-old handing a parent's iPhone back and forth on a plane cannot wait for spinners, splash logos, or jarring white flashes. The app must feel like opening a calm wooden picture book.

### 3.1 Eliminating the White Flash (`UILaunchScreen`)

- **Use `Info.plist` `UILaunchScreen` (not a `.storyboard` and not an artificial SwiftUI splash screen)**:
  ```xml
  <key>UILaunchScreen</key>
  <dict>
      <key>UIColorName</key>
      <string>LaunchBackground</string>
  </dict>
  ```
- **Color Sync with Ellie's Design System (Daylight Calm + Dim Airplane Cabin Mode)**: `LaunchBackground` in `ios/AppShell/Resources/Assets.xcassets` MUST match `color.canvasPrimary` in `design/tokens/tokens.json` for **both** appearances:
  - **Any / Light Appearance (Daylight Calm)**: `#EFE9DD` (*Warm Oat*)
  - **Dark Appearance (Dim Airplane Cabin)**: `#24211E` (*Charcoal-Taupe*)
  - Configuring both appearances in `Assets.xcassets` ensures iOS/iPadOS renders the exact matching matte background from frame 0—eliminating both bright white flashes in Light Mode and jarring cream-to-charcoal flashes in Dim Cabin Dark Mode (PRD FR-1 / AC-1.1 & AC-1.2).
- **Zero Splash Elements**: No logo, no spinner, no `DispatchQueue.main.asyncAfter` delay. The very first SwiftUI frame renders `HomeGridView` on top of the exact same `LaunchBackground` color.

### 3.2 Cold-Start Performance Budget (`< 400 ms`)

| Phase | Target Budget | Architectural Enforcer |
| :--- | :---: | :--- |
| **1. Process & `dyld` Launch** | `120–160 ms` | Zero third-party dynamic frameworks; local Swift Packages link statically into the app binary. |
| **2. `App` Init & Registry Read** | `< 15 ms` | `GameRegistry.enabledModules` holds only lightweight value-type `MiniGameDescriptor` structs. No game views or engines are instantiated. |
| **3. First `HomeGridView` Render** | `80–120 ms` | `LazyVGrid` renders only visible tiles using pre-sized lightweight vector PDF / `@2x/@3x` PNG tile artwork (`< 50 KB` per tile). |
| **4. Deferred Warmups (Post-Frame)** | `0 ms` (off critical path) | `AVAudioSession` configuration runs asynchronously in `.task` *after* the first frame commits, avoiding main-thread `mediaserverd` IPC stalls during cold start. |
| **Total Time to Interactive Grid** | **`< 400 ms`** | Verified on-device with Xcode Instruments (App Launch template). |

### 3.3 Lazy Loading & Lifecycle Sequence (15+ Games Scaling)

Even when 15–20+ mini-games are registered, launch memory stays under `~50 MB` because game assets, SpriteKit scenes, and audio buffers load strictly on demand and unload on exit:

```mermaid
sequenceDiagram
    autonumber
    actor Child
    participant iOS as iOS SpringBoard
    participant Shell as AppShell (HomeGridView)
    participant Host as GameHostView
    participant Game as MiniGameModule (Lazy)
    participant Audio as CalmAudioService

    Child->>iOS: Taps CalmPlay icon
    iOS->>iOS: Displays static UILaunchScreen (LaunchBackground)
    iOS->>Shell: Launches app (static SPM, 0 network calls)
    Shell->>Child: Renders calm tile grid (< 400ms, zero flash)
    Shell-->>Audio: Async .task: prepare AVAudioSession (post-first-frame)

    Child->>Shell: Taps a mini-game tile
    Shell->>Host: Navigates to GameHostView(module)
    Host->>Game: module.makeSession(context)
    Game->>Game: Loads Bundle.module artwork & sounds lazily
    Host->>Game: lifecycle.onEnter()
    Game->>Child: Interactive calm play

    Child->>Host: Completes 600ms calm hold on Back-to-Tiles Home button
    Host->>Game: lifecycle.onExit()
    Host->>Audio: stopAll(fadeOut: 0.15s)
    Host->>Host: Releases MiniGameSession (frees memory)
    Host->>Child: Returns smoothly to HomeGridView
```

---

## 4. 100% Offline & Safety Guarantees

### 4.1 Structural Offline Posture

The app is offline by **architecture**, not merely by policy:

- **Zero Network Stack**: No imports or usage of `Network` (`NWConnection`, `NWPathMonitor`), `CFNetwork`, `URLSession`, `WKWebView`, `SFSafariViewController`, `UIApplication.shared.open`, `StoreKit`, `AdSupport`, or `AppTrackingTransparency`.
- **Minimal `Info.plist` & Entitlements**:
  - No `NSAppTransportSecurity` exceptions.
  - No `NSLocalNetworkUsageDescription`, `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, `NSLocationWhenInUseUsageDescription`, or `NSUserTrackingUsageDescription`.
  - No Push Notifications, Background Modes, or iCloud capabilities.
  - Result: **Zero iOS system permission popups** will ever interrupt a child mid-flight.
- **Static & Automated Stage 2 Guardrails**: Before every commit, milestone, or device install, **Bharat (`security-bharat`)** audits `Package.swift`, `Package.resolved`, `project.pbxproj`, `Info.plist`, and Swift sources for network APIs, `http://`/`https://` strings, unapproved dependencies, unexpected build-phase shell scripts, or PII leakage. Any new dependency requires an approved ADR from Ram and explicit user approval.

### 4.2 100% Local Asset Bundling

- **Master-to-Platform Asset Pipeline**: Keep editable **`.svg` vector masters** and uncompressed **`.wav` audio masters** in `design/assets/` so both iOS and future Android builds export from one canonical source of truth.
- Every iOS image, audio clip, and font lives inside its package's `Resources/` directory and is declared via `.process("Resources")` in `Package.swift`.
- **Recommended iOS Export Formats**:
  - **Illustrations**: Vector PDFs (single-scale, exported from `design/assets/` `.svg` masters) or losslessly/lightly compressed PNG/HEIC `@2x`/`@3x` assets.
  - **Audio**: `.caf` (uncompressed PCM for tiny `< 1s` UI taps) or `.m4a` (AAC 128 kbps for gentle melodies/voice prompts, exported from `design/assets/` `.wav` masters, hardware-decoded with minimal app size).
- **App Size Target**: Keep each mini-game under `2–5 MB` so a 20-game suite stays comfortably under `~80 MB` total on-device.

### 4.3 Airplane-Ready Audio Session Management & Master Audio Modes

Audio mishaps on an airplane (suddenly blasting out of the iPhone speaker when headphones disconnect, or ignoring the parent's silent switch) ruin calm play. `AppSettingsStore` + `AudioSessionCoordinator` expose **3 Master Audio Modes** behind the Parent Panel and enforce four audio safety rules:

```swift
/// Persisted in AppSettingsStore under `shell.audio.masterMode`
public enum MasterAudioMode: String, CaseIterable, Sendable {
    /// Default soft gain ceiling (calibrated to <= -12 LUFS per tokens.json).
    case normalSoft
    /// Additional cabin attenuation (e.g., -6 to -9 dB below normalSoft) for sleeping cabins.
    case quiet
    /// All in-app audio silenced; every game guarantees 100% mute parity.
    case muted
}
```

1. **Master Audio Mode Enforcement (`AppSettingsStore` + `AudioSessionCoordinator`)**:
   - `AppSettingsStore` persists `masterAudioMode: MasterAudioMode` (default `.normalSoft`) and propagates changes immediately to `AudioSessionCoordinator` and `CalmAudioService`.
   - Switching to `.muted` fades out and stops active sounds immediately and suppresses new playback triggers; `.quiet` applies an extra soft gain ceiling for dim airplane cabins.
2. **Default Category: `.ambient`**:
   - Respects the iPhone's physical **Ring/Silent switch** (instant hardware panic-mute for parents).
   - Routes cleanly to **Bluetooth kids' headphones** when paired.
   - Mixes politely without abruptly hijacking system audio.
3. **Optional Parent-Gate Override ("Headphone Mode when Muted")**:
   - Some parents keep their iPhone permanently on Silent while their toddler wears Bluetooth headphones. A hidden parent-gate setting lets them switch to `.playback` with `.mixWithOthers` **only when an external audio route (Bluetooth/wired headphones) is active** (and `masterAudioMode != .muted`), automatically falling back to `.ambient` if headphones disconnect.
4. **Headphone Unplug Safety (`AVAudioSession.routeChangeNotification`)**:
   - Listening for `.oldDeviceUnavailable`: if Bluetooth kids' headphones disconnect or run out of battery mid-flight, `AudioSessionCoordinator` **immediately stops all active playback** so sound never unexpectedly blasts into a quiet airplane cabin.
5. **Interruption & Soft-Envelope Discipline**:
   - Observes `AVAudioSession.interruptionNotification` (pauses active game via `lifecycle.onPause()` during calls/alarms/PA interruptions).
   - `CalmAudioService` caps maximum internal gain per `MasterAudioMode` and applies gentle `100–200 ms` fade-in/fade-out ramps on normal clips, and a `600 ms` fade-out (`250 ms` under Reduce Motion) on session expiration to prevent harsh clicks or startling volume spikes.

### 4.4 Battery, Thermal & Guided Access Compatibility

- **Zero Idle Rendering**: No continuous background particle loops or idle animations. `TimelineView` runs only during active child interaction; `SpriteKit` scenes set `isPaused = true` when idle or backgrounded and cap frame rates (`30–60 fps` max for slow, gentle motion).
- **Respect Auto-Lock**: Keep `UIApplication.shared.isIdleTimerDisabled = false` so the screen sleeps naturally if the child falls asleep on the plane, preserving battery.
- **Edge-Swipe Deferral & iOS Guided Access Ready**:
  - **Edge-Swipe Deferral (PRD FR-6 / AC-6.2)**: `AppShell` defers system edge gestures on the bottom Home Indicator (via a thin `UIViewController` override returning `preferredScreenEdgesDeferringSystemGestures = .bottom`—or `.all` inside `GameHostView`) so a stray single toddler swipe near the bottom edge does not immediately exit the app.
  - **Guided Access** (`Settings > Accessibility > Guided Access`, triple-click side button) is the primary OS-level mechanism to keep a 3-year-old inside the app on an airplane.
  - All interactive touch targets respect iOS/iPadOS Safe Area insets and keep a generous margin away from the bottom Home Indicator and top Control Center edge, minimizing accidental exits even when Guided Access is off.
  - Because the app has zero system permission prompts, zero external links, and zero Share sheets, it operates cleanly inside Guided Access without dead-end modals.

---

## 5. Universal iPhone + iPad Support (iOS 17.0+ / iPadOS 17.0+)

Supporting both **iPhone** and **iPad** is first-class in the architecture—especially valuable for airplane tray tables where an iPad offers a spacious wooden-toy play surface—with **zero separate codebase**.

### 5.1 Single Universal Target & Full-Screen Lockout

- **Single Universal App Target**: Configure `TARGETED_DEVICE_FAMILY = "1,2"` in `ios/CalmPlay.xcodeproj` (`AppShell` target). Both iPhone (`1`) and iPad (`2`) compile from the exact same `ios/AppShell`, `CoreDesignSystem`, `MiniGameKit`, and `ios/Packages/Games/*` modules.
- **Disable Split View & Slide Over (`UIRequiresFullScreen = YES`)**:
  - Add `<key>UIRequiresFullScreen</key><true/>` to `ios/AppShell/Info.plist`.
  - **Why**: On iPadOS, edge swipes and the top multitasking pill (`...`) let a 3-year-old accidentally drag another app into Split View or Slide Over. Setting `UIRequiresFullScreen = YES` disables iPad multitasking gestures at the OS level, keeping the toddler calmly inside the shell even before Guided Access is enabled.

### 5.2 Device-Specific Orientation Policy

iPad is frequently propped in landscape on an airplane tray table, whereas iPhone is primarily held in portrait (with optional landscape for games that opt in):

```xml
<!-- iPhone: Portrait primary + Landscape support (matches PRD AC-2.5 & tokens.json 2-col / 3-col grid) -->
<key>UISupportedInterfaceOrientations</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
    <string>UIInterfaceOrientationLandscapeLeft</string>
    <string>UIInterfaceOrientationLandscapeRight</string>
</array>

<!-- iPad: Full Portrait + Landscape support for airplane tray tables -->
<key>UISupportedInterfaceOrientations~ipad</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
    <string>UIInterfaceOrientationPortraitUpsideDown</string>
    <string>UIInterfaceOrientationLandscapeLeft</string>
    <string>UIInterfaceOrientationLandscapeRight</string>
</array>
```

> **Note**: If a specific future mini-game is best experienced in one orientation on iPhone, `AppShell` can optionally honor a `preferredOrientations` hint on `MiniGameDescriptor` via `UIWindowScene.requestGeometryUpdate` while keeping iPad seamlessly rotatable in all four orientations.

### 5.3 Adaptive Layout Contract (`MiniGameKit`)

Mini-games must **never hardcode iPhone screen widths or pixel coordinates**. Instead, `GameHostView` wraps every mini-game in a responsive SwiftUI container and passes layout metrics (or lets views read `horizontalSizeClass` and `GeometryReader` safe-area bounds) so wooden-toy scenes scale cleanly from **iPhone (~393 pt width)** to **iPad (~820 pt–1024 pt width)** without stretching, distortion, or clipping:

- **Adaptive Home Grid (`HomeGridView`)**: Uses `horizontalSizeClass` (`compact` vs `regular`) to switch smoothly between a 2-column grid on iPhone and a 3–4 column grid on iPad with generous calm padding and minimum touch-target floors from `CoreDesignSystem`.
- **Responsive Play Stage (`MiniGameStageContainer`)**: Provided by `MiniGameKit`, wraps the active game's `rootView` in a safe-area-aware `GeometryReader` that supplies `stageSize: CGSize` and `layoutClass: CalmLayoutClass` (`.compact` vs `.regular`).
  - **SwiftUI / `Canvas` games** compute element sizes proportionally from `stageSize` clamped to min/max tactile bounds (so toys never become tiny on iPhone or comically oversized on a 13" iPad).
  - **SpriteKit games** use `.resizeFill` or aspect-fit logical coordinate scaling inside `stageSize` so physics boundaries always match visible safe-area walls with zero off-screen clipping.
- **Asset Crispness**: Vector PDFs (single-scale) and `@2x`/`@3x` illustrations scale cleanly across iPhone Retina and iPad Liquid Retina displays without pixelation.

### 5.4 Personal Device Install Note (iPad + iPhone Simultaneously)

- **Same Free Apple ID on Both Devices**: You can install and run the app on **both your iPhone and your iPad at the same time** using the exact same Free Apple ID (`Personal Team`) in Xcode.
- **Per-Device Limits**: Apple enforces its Free Apple ID limits **per device**:
  - Maximum **3 active sideloaded apps per device** (so installing CalmPlay on iPhone and iPad uses 1 of 3 slots on each device).
  - **7-day provisioning expiry** applies independently on each device—remember to refresh **both** the iPhone and the iPad from Xcode (USB or Wi-Fi) the night before a trip, or use Option B (Paid Apple Developer Program + Internal TestFlight) to push wireless 90-day builds to both devices in one upload.

---

## 6. Global Session Timer & Calm Blocker Architecture (`SessionTimerCoordinator`)

To support predictable, tear-free screen-time boundaries without duplicating logic across games, session timing is **owned exclusively by `AppShell`** via `SessionTimerCoordinator`. Individual mini-games never implement timer logic, countdown UI, or lockout state.

### 6.1 Ownership & Parent-Gate Configuration

- **`AppShell` Ownership**: `SessionTimerCoordinator` is an `@Observable` `@MainActor` service instantiated once in `CalmPlayApp` and injected into the shell root (`HomeGridView`, `GameHostView`, and `SessionBlockerOverlay`).
- **Parent-Gate Controls**: Timer configuration lives exclusively behind `ParentGateView` (2-second continuous hold). Parents can select:
  - **Presets**: `Off`, `10m`, `15m`, `20m`, `30m`, or **Custom** (1–60 minutes).
  - **Optional Wind-Down**: Toggleable gentle `T - 2 min` visual cue (enabled by default).
  - **Active Actions**: Start / Reset / Extend (`+5m` / `+10m`) / Clear Lockout.

### 6.2 Offline-Resilient State Persistence & Zero-Redraw Scheduling (Anti-Bypass)

Because the app is 100% offline and a toddler (or accidental gesture) may lock the screen, switch apps, or force-quit and reopen the app, timer state cannot rely solely on an in-memory `Timer`. At the same time, **zero per-second `@Observable` redraws** are permitted while the child is playing (protecting idle battery and thermal budgets):

```swift
/// Discrete child-observed phase only (NO `remaining: TimeInterval` on `@Observable` state -> 0 per-second redraws).
public enum SessionTimerState: Equatable, Sendable {
    case off
    case active
    case windingDown  // T <= 120s (optional gentle corner cue)
    case sessionEnded // T <= 0: full-screen calm blocker
}
```

- **Persisted Keys (`UserDefaults` under `shell.sessionTimer.*`)**:
  - `shell.sessionTimer.endEpochSeconds: Double?` (derived from `Date.timeIntervalSince1970`, UTC epoch seconds) — Time-zone-resilient absolute UTC expiration instant so crossing time zones on a flight never shifts or resets the remaining session duration.
  - `shell.sessionTimer.isLockedByTimer: Bool` (`isLockedByTimer`) — Latched `true` the instant `Date.now.timeIntervalSince1970 >= endEpochSeconds` so an expired session remains locked across restarts.
  - `shell.sessionTimer.windDownEnabled: Bool` — Whether the subtle `T - 2 min` cue is active.
- **Event-Driven One-Shot Scheduling (Zero 1-Second Tick)**:
  - `SessionTimerCoordinator` schedules **at most two one-shot transitions** (e.g., via cancellable `Task.sleep` / `DispatchWorkItem`):
    1. One-shot wake at `T - 120s` (when `windDownEnabled == true` and remaining > 120s) to transition `.active -> .windingDown`.
    2. One-shot wake at `T = 0` to latch `isLockedByTimer = true` and transition to `.sessionEnded`.
  - **On-Demand Parent Readout Only**: Remaining minutes are computed on demand (`remainingTime(at: .now)`) **only when `ParentGateView` / Parent Panel is open**, never published to child-facing views.
- **Anti-Bypass Enforcement**:
  - On **cold launch**, **foreground return (`scenePhase == .active`)**, and **one-shot boundary fire**, `SessionTimerCoordinator` re-evaluates against UTC `Date.now.timeIntervalSince1970` and reschedules any remaining one-shot transition:
    1. If `isLockedByTimer == true` -> immediately present `.sessionEnded` (cannot be bypassed by force-quitting and reopening).
    2. Else if let `endEpoch = endEpochSeconds`, and `Date.now.timeIntervalSince1970 >= endEpoch` -> latch `isLockedByTimer = true`, trigger expiration teardown, and present `.sessionEnded` (cannot be bypassed by locking the screen, backgrounding the app, or crossing time zones while time elapses).
    3. Else if `endEpoch - Date.now.timeIntervalSince1970 <= 120` (and wind-down enabled) -> publish `.windingDown` and schedule only the `T = 0` one-shot.
    4. Else -> publish `.active` and schedule the `T - 120s` (if enabled) and `T = 0` one-shots.

### 6.3 Lifecycle Integration & Calm Expiration Sequence

```mermaid
sequenceDiagram
    autonumber
    participant Timer as SessionTimerCoordinator
    participant Shell as AppShell Overlay
    participant Host as GameHostView
    participant Game as Active MiniGame
    participant Audio as AudioSessionCoordinator
    participant Gate as ParentGateView (2s hold)

    Note over Timer: T - 2 min reached (optional)
    Timer->>Shell: Publish .windingDown
    Shell->>Shell: Show subtle muted corner indicator (zero interruption)

    Note over Timer: T = 0 reached
    Timer->>Timer: Persist isLockedByTimer = true
    Timer->>Host: Notify .sessionEnded
    Host->>Game: lifecycle.onPause()
    Host->>Audio: fadeOutAndStop(duration: 0.60s / 0.25s Reduce Motion)
    Timer->>Shell: Present full-screen SessionBlockerOverlay (.sessionEnded)
    Note over Shell: All game & Home Grid touches blocked

    Gate->>Timer: Parent completes 2s hold -> Clear or Extend
    Timer->>Timer: Clear isLockedByTimer / update sessionEndDate
    Shell->>Shell: Dismiss SessionBlockerOverlay smoothly
```

1. **At `T - 2 min` (Optional Wind-Down)**:
   - `SessionTimerCoordinator` transitions to `.windingDown`.
   - `AppShell` fades in (`500 ms`, `easeInOut`) a subtle, non-interactive `moon.zzz` corner indicator (`24pt`, `inkMuted` at `40%` opacity per `design/tokens/tokens.json`) with **zero audio chime, zero flashing/pulsing, zero numeric countdown, and zero interruption** to the child's current play.
2. **At `T = 0` (Calm Session End)**:
   - Persists `isLockedByTimer = true` immediately to `UserDefaults`.
   - Invokes `activeGame.lifecycle?.onPause()` so animations, SpriteKit physics, and interactive loops freeze cleanly without losing canvas state.
   - Instructs `AudioSessionCoordinator` to **gently fade out** active audio over `600 ms` (`250 ms` when Reduce Motion is enabled, synchronized with the blocker cross-dissolve — zero abrupt click or pop).
   - Cross-dissolves (`600 ms` `easeInOut`, or `250 ms` when Reduce Motion is enabled) to the full-screen `SessionBlockerOverlay` (`.sessionEnded`) above the entire shell (`HomeGridView` and `GameHostView`), displaying the dusk surface (`#24211E`), sleeping wooden-toy animal illustration, and calm copy (*"All done for now — the animals are resting"*, per `design/tokens/tokens.json`) with no loud sounds, no countdown guilt, and no toddler-tappable dismissal controls.
3. **Unlocking / Extending**:
   - Only a parent completing the **Parent Gate (2-second continuous hold)** on the blocker overlay can clear `isLockedByTimer`, extend the session (`+5m` / `+10m` / new preset), or turn the timer `Off`.
   - If the session is extended while a game was paused, `AppShell` dismisses the blocker and invokes `activeGame.lifecycle?.onResume()`.

---

## 7. iOS Device Build, Signing & Installation Guide

Because this is a personal app (not distributed on the public App Store), it is installed directly onto the parent's iPhone and/or iPad using Apple's official code-signing mechanisms.

### 7.1 Comparison of Personal iOS / iPadOS Installation Paths

| Option | Cost | Certificate / Build Validity | Multi-Device (Both Parents / iPad) | Setup Friction | Airplane Trip Risk |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Option A: Xcode + Free Apple ID** *(Personal Team)* | **\$0** | **7 days** *(hard Apple limit)* | Plug each device into Mac every 7 days (max 3 sideloaded apps/device) | **Low** (Mac + USB cable, then Wi-Fi) | **HIGH** — App refuses to open ("No Longer Available") if 7 days pass mid-trip! |
| **Option B: Paid Apple Developer Program** *(Xcode Direct or Internal TestFlight)* | **\$99/yr** | **1 year** (Xcode Direct) / **90 days** per build (TestFlight) | **Effortless** — Internal TestFlight installs wirelessly on both parents' iPhones + iPad (no App Review needed for Internal Testing) | **Low–Medium** (one-time Apple Developer enrollment) | **ZERO** — Installed builds run 100% offline for 90 days–1 year with no mid-trip expiry. |
| **Option C: AltStore / SideStore** | **\$0** | **7 days** *(same Free Apple ID limit, auto-refreshed via daemon/VPN)* | Must set up per device; consumes 1 of 3 free app slots | **High** (AltServer on Mac/PC or WireGuard VPN loopback; requires Apple ID login in third-party tool) | **Medium–High** — Refresh fails offline/on airplane Wi-Fi; unnecessary complexity when you own a Mac with Xcode. |

### 7.2 Concrete Recommendation

1. **During Stage 2 Development & Short Local Tests -> Start with Option A (Xcode + Free Apple ID)**: Free, zero enrollment wait, and fast USB/Wi-Fi iteration from your Mac.
2. **Before Any Multi-Day Trip or Regular Family Use -> Upgrade to Option B (Paid Apple Developer Program + Internal TestFlight)**:
   - Completely eliminates the **7-day mid-vacation lockout cliff**.
   - **Internal TestFlight** requires **zero Apple App Review**—upload an archive from Xcode, and both parents' iPhones receive the update wirelessly in ~5 minutes, valid for 90 days completely offline.
   - Skip Option C (AltStore/SideStore): it adds fragile refresh plumbing without solving Apple's 7-day free certificate limit while offline.

### 7.3 One-Time Device & Mac Setup Prerequisites

1. **Mac**: Install **Xcode** (Xcode 15 or newer) from the Mac App Store and sign in with your Apple ID under `Xcode > Settings > Accounts`.
2. **Bundle Identifier**: Set a unique Bundle ID in `AppShell` target settings (e.g., `com.<yourname>.calmplay`) and select your Team (`Personal Team` for Option A, or your paid Developer Team for Option B).
3. **iPhone — Enable Developer Mode** *(required on iOS 16+ for Xcode direct installs)*:
   - Connect iPhone to Mac via USB cable and tap **Trust This Computer**.
   - On iPhone, open `Settings > Privacy & Security > Developer Mode`, toggle **ON**, and restart the iPhone.
4. **iPhone — Trust Developer Profile** *(Option A Free Apple ID only)*:
   - After the first Xcode build & run (`Cmd + R`), open `Settings > General > VPN & Device Management`, tap your Apple ID under *Developer App*, and tap **Trust**.
5. **Optional Convenience**: In Xcode, open `Window > Devices and Simulators`, select your iPhone, and check **Connect via network** so future builds and refreshes work over home Wi-Fi without a cable.

### 7.4 Pre-Flight Checklist (Run the Night Before Traveling)

- [ ] **Check Signing Expiration (iPhone & iPad)**:
  - *If on Option A (Free Apple ID)*: **Re-build and install from Xcode onto both iPhone and iPad the night before departure** to reset the 7-day clock (confirm your trip is `<= 6 days`, or upgrade to Option B).
  - *If on Option B (TestFlight / Paid Direct)*: Open the TestFlight app (or check Xcode) on each device and verify > 14 days remain on the current build.
- [ ] **Airplane Mode Cold-Launch Test**: Turn on **Airplane Mode** on the iPhone/iPad, force-quit the app, and cold-launch it in both Light Mode and Dark Mode (Dim Cabin). Verify instant launch (`< 400 ms`), zero white flash, and zero error dialogs.
- [ ] **Smoke-Test Every Enabled Mini-Game**: Tap every tile on the Home Grid, interact briefly, and complete the `600 ms` calm hold on the Back-to-Tiles Home button to confirm clean exit and return.
- [ ] **Bluetooth Kids' Headphones & Mute Test**:
  - Pair the toddler's Bluetooth headphones and verify calm volume level.
  - Flip the device's **Silent/Mute switch** (or Control Center Silent Mode on iPad) and verify expected behavior.
  - Power off/disconnect the headphones while audio is playing and verify sound stops immediately (never plays through the device speaker).
- [ ] **Verify iOS / iPadOS Guided Access**: Check `Settings > Accessibility > Guided Access` is **ON** with a remembered passcode (and optionally disable Touch on the side/volume buttons if desired). Test triple-clicking the side/top button inside the app.
- [ ] **Check Battery & Storage**: Confirm the iPhone/iPad has sufficient free storage and charge the Bluetooth headphones.

---

## 8. Architecture Decision Records (ADRs)

All non-trivial technical decisions and trade-offs are recorded under `docs/architecture/adr/`. Any Stage 2+ architectural deviation, new dependency, or signing-model change requires an explicit user approval gate and a new or updated ADR.

| ADR | Decision | Status |
| :--- | :--- | :---: |
| [ADR-001](./adr/ADR-001-local-swift-packages-plug-and-play.md) | Local Swift Packages & Central `GameRegistry` for Plug-and-Play Mini-Games | Accepted |
| [ADR-002](./adr/ADR-002-universal-iphone-ipad-fullscreen.md) | Universal iPhone + iPad Target (`1,2`) with `UIRequiresFullScreen` Lockout | Accepted |
| [ADR-003](./adr/ADR-003-offline-session-timer-coordinator.md) | Shell-Owned Offline-Resilient `SessionTimerCoordinator` & Anti-Bypass Persistence | Accepted |
| [ADR-004](./adr/ADR-004-personal-ios-signing-free-vs-testflight.md) | Personal iOS Signing Strategy (Free Apple ID 7-Day vs. Paid Developer / TestFlight) | Accepted |
| [ADR-005](./adr/ADR-005-stage3-animal-games-and-audio.md) | Stage 3 Animal Mini-Game Packages, Offline Calm Audio Synthesis & App Icon Integration | Accepted |

---

## 9. Cross-Persona Alignment & Stage 2 Handoff Contracts

| Counterparty | Contract & Architectural Alignment |
| :--- | :--- |
| **Srini (`pm-srini`)** | Implements PRD FR-1 through FR-7 (`docs/specs/platform-requirements.md`). Every Stage 3+ mini-game must pass Srini's developmental scope check, live in `ios/Packages/Games/<Name>` conforming to `MiniGameModule`, and pass Ellie's Low-Stimulation Gate before being added to `GameRegistry`. |
| **Ellie (`designer-ellie`)** | `CoreDesignSystem` codifies `docs/design/design-system.md` and `design/tokens/tokens.json` into typed Swift tokens (colors, `SF Pro Rounded` scale, touch target floors, damped springs, and wind-down/blocker tokens). `LaunchBackground` matches `canvasPrimary` 1:1 in both Light (`#EFE9DD`) and Dark (`#24211E`) modes. |
| **Jessica (`ios-jessica`)** | Consumes this architecture blueprint, [ADRs](./adr/), and `design/tokens/tokens.json` to implement `ios/AppShell`, `CoreDesignSystem`, `MiniGameKit`, and isolated `ios/Packages/Games/*` in Stage 2+. Must keep zero external dependencies, use `Bundle.module` for all game assets, escalate protocol/contract gaps to Ram, and request explicit user approval before changing signing settings or deployment targets. |
| **Veena (`qa-veena`)** | Verifies Stage 2+ builds with `PASS` / `BLOCK` / `MANUAL CHECK` verdicts against the `< 400 ms` cold-start budget, zero white/mode flash in Light & Dim Cabin Dark modes, age-3 touch targets (`>= 64pt`, tiles `140pt+` iPhone / `180pt+` iPad), iPhone/iPad orientation & `UIRequiresFullScreen` lockout, Airplane Mode cold-launch, headphone disconnect mute safety, `SessionTimerCoordinator` zero-redraw one-shot scheduling & anti-bypass persistence, and the Pre-Flight physical device checklist. |
| **Bharat (`security-bharat`)** | Strictly read-only security & offline auditor before any commit, milestone, or device install. Audits `Package.swift`, `Package.resolved`, `project.pbxproj`, `Info.plist`, and Swift sources for banned network APIs, remote URLs (`http://`/`https://`), telemetry/analytics SDKs, unnecessary permissions/entitlements, unexpected build-phase shell scripts, and child-privacy compliance (0 Critical / 0 High gate). |
| **Pavi (`android-pavi`)** *(Future)* | When an Android port is initiated in Stage 5/6 under `android/`, the same module boundaries (`CoreDesignSystem`, `MiniGameKit`, isolated game modules, central registry, `MasterAudioMode`, and shell-owned `SessionTimerCoordinator`) map cleanly to Gradle feature modules and Jetpack Compose alongside shared `design/tokens/tokens.json` and `design/assets/` masters with zero `git mv` churn. |
