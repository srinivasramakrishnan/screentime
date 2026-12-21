# ADR-006: Android Kotlin / Jetpack Compose Architecture & Parity Strategy

- **Status**: Proposed (Ready for implementation; toolchain setup pending user approval)
- **Date**: 2026-12-20
- **Owner**: Ram (`architect-ram`) — in collaboration with Pavi (`android-pavi`)
- **Cross-References**: [AGENTS.md](../../../AGENTS.md) · [Systems Architecture](../systems-architecture.md) · [ADR-001](./ADR-001-local-swift-packages-plug-and-play.md) · [ADR-003](./ADR-003-offline-session-timer-coordinator.md) · [ADR-005](./ADR-005-stage3-animal-games-and-audio.md) · [design/tokens/tokens.json](../../../design/tokens/tokens.json)

---

## 1. Context

CalmPlay's iOS/iPadOS shell and all 12 plug-and-play mini-games are complete and verified on Apple platforms. The project now begins its native **Android** port under `android/` (the directory reserved in [systems-architecture.md](../systems-architecture.md#21-repository--local-swift-package-layout) with zero `git mv` churn).

Key environmental and architectural facts discovered during analysis:
1. **Zero external binary media assets on iOS**: All 12 mini-games use procedural vector illustrations (`Canvas`/`Path`), and all 39 sound cues (`CalmAcousticCue`) are synthesized in pure Swift (`CalmAcousticSynthesizer.swift`). This dramatically simplifies Android parity — no `.png`/`.m4a` asset pipeline is required to start; Jetpack Compose `Canvas` and a pure-Kotlin PCM synthesizer mirror iOS 1:1.
2. **Local toolchain status**: On this workstation, neither a JDK, Gradle, nor the Android SDK (`adb`, `sdkmanager`, Android Studio) is currently installed. Per `android-pavi` boundaries, no network downloads or SDK installs are performed without explicit user approval.
3. **Hard invariants (`AGENTS.md`)**: 100% offline, zero `INTERNET` / `ACCESS_NETWORK_STATE` permissions, zero analytics/telemetry SDKs, `dynamicColor = false` (strict `tokens.json` palette fidelity), `< 400ms` calm cold start with zero white flash, `>= 64.dp` touch targets, and isolated plug-and-play Gradle feature modules.

---

## 2. Decision

Adopt a **native Kotlin + Jetpack Compose multi-module Gradle project** under `android/` with strict DAG isolation matching the iOS Swift Package architecture:

### 2.1 Gradle Module Topology

```text
android/
├── settings.gradle.kts
├── build.gradle.kts
├── gradle.properties
├── gradle/
│   └── libs.versions.toml         # Single version catalog (zero network/telemetry deps)
├── core/
│   ├── designsystem/              # :core:designsystem  (Mirrors CoreDesignSystem SPM)
│   └── minigamekit/               # :core:minigamekit   (Mirrors MiniGameKit SPM)
├── games/                         # :games:<game-id>    (1 isolated Android library per game)
│   └── (quiet-farm, forest-friends, meadow-animal-sorter, ...)
└── app/                           # :app                (Mirrors iOS AppShell + GameRegistry)
```

- **Strict DAG rule**: Sibling `:games:*` modules may depend only on `:core:minigamekit` and `:core:designsystem`. No game may depend on `:app` or another game.
- **Registry rule**: `:app` exposes a single `GameRegistry.allModules: List<MiniGameModule>` list (1 line per game).

### 2.2 SDK & Dependency Policy (Zero Third-Party Bloat)

| Setting / Library | Value | Rationale |
| :--- | :--- | :--- |
| `minSdk` | `26` (Android 8.0) | Covers virtually all family tablets/phones, native `AudioFocusRequest`, clean `java.time` / epoch APIs. |
| `compileSdk` / `targetSdk` | `35` (Android 15) | Current Play/edge-to-edge baseline; bump only with user approval. |
| **JVM Target** | Java `17` | Standard AGP 8.x baseline. |
| **UI** | AndroidX Jetpack Compose BOM + Material 3 | Zero third-party UI kits; `dynamicColor = false` enforced in `CalmTheme`. |
| **Splash Screen** | `androidx.core:core-splashscreen` | Guarantees instant, calm, zero-flash handoff matching `canvasPrimary` (`#EFE9DD` light / `#24211E` dark). |
| **Coroutines / Lifecycle** | `kotlinx-coroutines-android`, `androidx.lifecycle:lifecycle-runtime-compose` | `StateFlow` + `collectAsStateWithLifecycle` + cancellable one-shot timer tasks. |
| **Tests** | `junit:junit` (JVM unit tests) + Compose UI tests (when SDK available) | Zero network mocking needed. |
| **Explicitly Banned** | `OkHttp`, `Retrofit`, `Ktor`, `WebView`, Firebase/Crashlytics, Compose dynamic colors, AdMob, Play Billing | Enforced structurally by omitting them from `libs.versions.toml` and `AndroidManifest.xml`. |

### 2.3 Manifest & Offline Enforcement (`:app/src/main/AndroidManifest.xml`)

- Explicitly omit `android.permission.INTERNET` and `android.permission.ACCESS_NETWORK_STATE` (and use `tools:node="remove"` defensively if needed against transitive merges).
- Omit `CAMERA`, `RECORD_AUDIO`, `ACCESS_*_LOCATION`, `POST_NOTIFICATIONS`, and backup/cloud sync flags (`android:allowBackup="false"`).
- Enable `android:supportsRtl="true"`, single-task launch, and edge-to-edge handling with system light/dark mode (`DayNight`) following the device automatically.

### 2.4 Core Service Parity

1. **`CoreDesignSystem` (`:core:designsystem`)**:
   - All 19 dual-mode color tokens from `design/tokens/tokens.json` v1.1.0 (`Warm Oat #EFE9DD` / `Charcoal-Taupe #24211E`, etc.), mapped into a custom Material 3 `ColorScheme` with `dynamicColor = false`.
   - Rounded typography scale (`FontFamily.Default` with friendly rounded metrics; note: bundled rounded `.ttf` font can be added later via ADR if visual QA requests closer parity to `SF Pro Rounded` — no Google Fonts network fetch!).
   - `CalmSpacing`, `CalmRadii`, `CalmTouchTargets`, `CalmLayout.resolvedColumnCount(...)` (phone portrait 2, phone landscape 3, tablet portrait 3, tablet landscape 3/4 centered shelf), `CalmMotion`, `CalmSessionBoundaryTokens`.
   - Reusable Compose primitives: `CalmCanvasBackground`, `CalmTileCard`, `CalmHoldRing` (used for both 600ms Back-to-Tiles and 2.0s Parent Gate).
2. **`MiniGameKit` (`:core:minigamekit`)**:
   - 1:1 Kotlin parity for `DevelopmentalDomain`, `MiniGameDescriptor`, `MiniGameLifecycle`, `MiniGameSession`, `MiniGameContext`, `MiniGameStorage` (sandboxed `SharedPreferences` strictly prefixed `game.<gameID>.`), `MasterAudioMode`, `CalmAcousticCue` (all 39 cues), `CalmAudioService`, `CalmHapticService`.
3. **Offline Acoustic Synthesizer (`CalmAcousticSynthesizer.kt` in `:app`)**:
   - Pure-Kotlin 16-bit PCM synthesis (22,050 Hz mono, cached in memory per cue on demand) played through `AudioTrack` (`MODE_STATIC`) capped at 4 concurrent voices.
   - Zero bundled raw files required for initial parity; optional `res/raw/` drop-in override support retained by cue name.
   - `AudioSessionCoordinator` enforces `MasterAudioMode`, listens to `AudioManager.ACTION_AUDIO_BECOMING_NOISY` (headphone unplug immediate stop), and handles `AudioFocusRequest` interruptions cleanly.
4. **Offline-Resilient Session Timer (`SessionTimerCoordinator.kt` in `:app`)**:
   - Exact ADR-003 parity: persists UTC epoch seconds + boolean lockout latch in `SharedPreferences`.
   - Exposes discrete `StateFlow<SessionTimerState>` (`Off`, `Active`, `WindingDown`, `SessionEnded`) — **zero per-second state emissions**.
   - Uses at most 2 cancellable coroutine one-shot delays (`T - 120s` and `T = 0`) + re-evaluation on launch/resume (`Lifecycle.Event.ON_START`).
5. **Parent Gate & Curation (`AppSettingsStore.kt` in `:app`)**:
   - Persists custom tile order, hidden tiles (enforcing at least 1 visible tile), `MasterAudioMode`, and `headphonePlaybackOverride` locally in `SharedPreferences`.
   - Protected by the 2.0s `CalmHoldRing` Parent Gate.

---

## 3. Phased Porting Plan

1. **Phase 0 (This deliverable)**: ADR-006 + complete Gradle multi-module scaffold (`:core:designsystem`, `:core:minigamekit`, `:app` shell, services, UI, and unit tests).
2. **Phase 1 (Toolchain & First Build)**: User installs JDK 17 + Android Studio / Android SDK (or approves `brew install`). Run `./gradlew testDebugUnitTest assembleDebug` and verify zero-flash launch on an AVD or physical Android device.
3. **Phase 2 (Stage 3.1 Animal Trio)**: Port `:games:quiet-farm`, `:games:forest-friends`, and `:games:meadow-animal-sorter` with full Compose `Canvas` illustrations, tests, and `critic` / `qa-veena` / `security-bharat` gates.
4. **Phase 3 (Stage 4+ Expansion)**: Port the remaining 9 games in batches of 3, registering 1 line each in `GameRegistry` and updating the **Android Module** column in `docs/games-log.md`.

---

## 4. Device Signing & Installation Notes

- **Local Development / Testing (Free, $0)**: Debug APKs generated via `./gradlew assembleDebug` install directly onto personal Android phones/tablets over USB (`adb install`) with zero certificate expiration (unlike iOS Free Apple ID's 7-day limit).
- **Personal Release APK**: Optionally generate a local keystore stored outside git (`*.jks` / `*.keystore` gitignored) for optimized R8 release builds. Requires explicit user approval before configuring signing blocks.
- **Play Store**: Out of scope for personal offline family use (YAGNI).

---

## 5. Consequences & Reversal Cost

- **Pros**: Mirrors iOS architecture 1:1; zero external binary assets or network SDKs; debug APKs never expire offline on trips; sibling games remain strictly isolated.
- **Cons / Trade-offs**: Vector illustrations from SwiftUI `Canvas` must be hand-ported to Compose `Canvas` (high craftsmanship, ~15–20k LOC across all 12 games). Doing it in phases (Stage 3.1 trio first) keeps quality high and reviews manageable.
- **Reversal Cost**: Low — everything is isolated under `android/` and `docs/architecture/adr/ADR-006-*.md`, with zero changes to `ios/` or `design/tokens/tokens.json`.
