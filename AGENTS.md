# CalmPlay (`screentime`) — Project Rules & Domain Context

This file defines the **project-specific** rules, domain constraints, and conventions for **CalmPlay**—consumed by the global `builder-agent-team` skills (`orchestrator-amy`, `pm-srini`, `architect-ram`, `designer-ellie`, `gamedesigner-zack`, `critic`, `ios-jessica`, `android-pavi`, `qa-veena`, `security-bharat`).

See [`docs/PROJECT.md`](docs/PROJECT.md) for current stage gates, active roadmap, and deliverable paths.

---

## 1. Product Mission & Non-Negotiables
- **Target User**: A **3-year-old child** (non-reader) playing calmly during airplane travel and screen-bounded sessions.
- **100% Offline by Construction**: Zero network calls, zero remote URLs/fonts/CDNs, zero ads, zero analytics/telemetry SDKs, zero in-app purchases, zero external links.
- **Instant, Calm Launch**: `< 400ms` cold start to interactive tile grid. Static, muted launch surface matching the daylight/dim-cabin background token—zero white flash, zero spinners, zero splash animations.
- **Zero-Word Autonomy**: No reading required to pick, play, pause, or return to the tile grid. Parent Gate protects settings/exit from accidental toddler taps.

---

## 2. Low-Stimulation Design Guardrails (`designer-ellie` Veto Scope)
- **Palette**: Warm, earthy, storybook-inspired low-saturation colors (`design/tokens/tokens.json`) supporting **Daylight** and **Dim Airplane Cabin (Dark)** modes. Never use pure `#FFFFFF` glare or neon primaries (`#FF00FF`, `#00FF00`).
- **Child-Driven Motion**: Nothing moves unless the child touches it—zero idle bouncing, pulsing, wiggling tiles, or background loops. Gentle easing (`300ms–600ms`), zero strobing, zero confetti, zero screen shakes, zero rapid cuts.
- **Ergonomics**: Touch targets `>= 64pt` / `64.dp` minimum (`88–140` for game tiles) with generous spacing.
- **No Dark Patterns**: Zero fail states, zero countdown timers, zero scores/streaks, zero punitive buzzers, zero endless autoplay.
- **Audio**: Gentle, warm, recognizable acoustic cues; respect hardware mute switch, low volume, and Bluetooth headphones; 100% mute parity.

---

## 3. Game Design & Playability Bar (`gamedesigner-zack` & `critic`)
- **Montessori Toybox Philosophy**: Multi-step physical cause-and-effect stories (feeding, hiding/finding, carrying/placing, transforming)—never lifeless tap-button grids.
- **1-Second "What Is That?" Silhouette Test**: Every animal and prop must have unmistakable silhouette anatomy, not generic programmer blobs.
- **Embedded Age-3 Learning**: Natural early-childhood concepts (animal-to-food, animal-to-habitat/baby, gentle counting 1–5, distinct acoustic character) with 2–3 layered discoveries per toy.
- **Playability Gate**: Every Stage 3.1+ game must score **`>= 8 / 10`** across `critic`'s 6 toddler critique lenses (recognizability, cause-and-effect, zero-word affordance, developmental value, 5-min calm replayability, audio/tactile believability).

---

## 4. Architecture & Platform Conventions (`architect-ram`, `ios-jessica`, `android-pavi`)
- **Plug-and-Play Module Isolation**:
  - **iOS**: Each mini-game lives in its own isolated local Swift Package conforming to the `MiniGame` protocol and registered with 1 entry in `GameRegistry`.
  - **Android (parity/port)**: Isolated Gradle library module (`:games:<game-id>`) with `dynamicColor = false` and zero `INTERNET` / `ACCESS_NETWORK_STATE` permissions in `AndroidManifest.xml`.
- **Game Catalog Sync**: Whenever a new mini-game is added and verified, update **both** `docs/games-log.md` (Built Games table) and `README.md` (Games table).
- **Shared Tokens**: All UI consumes `DesignSystem` derived from `design/tokens/tokens.json` (`SF Pro Rounded` on iOS). Never hardcode raw hex values or ad-hoc animation curves.
- **Key Project Paths**:
  - Product & Specs: `docs/PROJECT.md`, `docs/games-log.md`, `docs/specs/platform-requirements.md`, `docs/specs/games/<game-id>.md`
  - Architecture & ADRs: `docs/architecture/systems-architecture.md`, `docs/architecture/adr/ADR-*.md`
  - Design & Tokens: `docs/design/design-system.md`, `design/tokens/tokens.json`, `design/mockups/*`, `design/assets/*`
  - iOS App & Demo UI Tests: `ios/CalmPlay.xcodeproj`, scheme `CalmPlay`, UI test class `AppShellUITests/CalmPlayDemoUITests`

---

## 5. QA & Security Specifics (`qa-veena` & `security-bharat`)
- **Airplane & Flight Resilience**: Verify Airplane Mode ON, mute switch, Bluetooth headphone connect/disconnect, screen lock, Control Center, and low-battery interruptions.
- **Personal Device Signing**: Flag Apple signing certificate expiry (7-day Free Apple ID vs 1-year Paid Developer / TestFlight) in pre-flight checklists.
- **Hard Offline & Child-Privacy Audit**: Scan for `URLSession`, `NWConnection`, `WKWebView`, `SFSafariViewController`, `INTERNET` permission, `OkHttp`/`Retrofit`/`Ktor`, analytics/crash SDKs, `http://`/`https://` URLs, and unnecessary permissions (`Camera`, `Microphone`, `Location`, `Notifications`).
