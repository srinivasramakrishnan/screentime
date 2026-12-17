# ADR-001: Local Swift Packages & Central Registry for Plug-and-Play Mini-Games

- **Status**: Accepted
- **Date**: 2026-12-17
- **Author**: Ram (Systems Architect)
- **Counterparties**: `ios-jessica` (implementation), `designer-ellie` (token enforcement), `security-bharat` (dependency/isolation audit), `qa-veena` (regression isolation)
- **Related**: [Systems Architecture](../systems-architecture.md) · [Platform Requirements](../../specs/platform-requirements.md)

---

## Context

The app is a personal, 100% offline iOS & iPadOS shell for a 3-year-old child that will grow from 1–3 starter mini-games to 15–20+ mini-games over time. Adding, disabling, or removing a mini-game must never require editing sibling games or core shell views, must prevent asset filename collisions (e.g., `tap.caf`, `tile_art.pdf`), and must keep cold start under `400 ms` with zero third-party dependencies.

## Decision

1. **Local Swift Package (SPM) per module**:
   - `Packages/CoreDesignSystem`: Shared Swift tokens and calm UI primitives generated/aligned from `design/tokens/tokens.json`.
   - `Packages/MiniGameKit`: Pure protocol contract (`MiniGameModule`, `MiniGameDescriptor`, `MiniGameLifecycle`, `MiniGameContext`, `MiniGameStorage`, `CalmAudioService`, `MiniGameStageContainer`).
   - `Packages/Games/<GameName>`: One isolated local Swift Package per mini-game, statically linked into `AppShell`.
2. **Strict DAG**: `AppShell` → `GameRegistry` → `Packages/Games/*` → (`MiniGameKit`, `CoreDesignSystem`). Sibling games cannot import each other; no game can import `AppShell`.
3. **Bundle & State Isolation**: Every game loads its own assets exclusively from `Bundle.module` and stores optional local state through `MiniGameStorage` prefixed with `game.<descriptor.id>.`.
4. **1-Line Central Registration**: Adding a game requires creating `Packages/Games/<NewGame>/`, linking the local package to `AppShell`, and appending 1 entry to `GameRegistry.allModules`.
5. **Lazy Instantiation**: `GameRegistry` exposes lightweight value-type `MiniGameDescriptor` metadata at launch; `makeSession(context:)` is invoked only when the child taps a tile and torn down on exit (`lifecycle?.onExit()` + audio stop).

## Alternatives Considered

| Alternative | Why Not Chosen |
| :--- | :--- |
| **Single-target folders inside `AppShell`** | No compiler-enforced boundary against cross-game imports; global asset catalog risks filename collisions; harder to verify per-game isolation. |
| **Dynamic Frameworks (`.framework` / `.xcframework`)** | Increases `dyld` cold-start latency (hurting the `< 400 ms` budget) and adds unnecessary Xcode embedding complexity for a personal app. |
| **Runtime reflection / plugin discovery** | Fragile under Swift dead-code stripping, harder to audit statically for `security-bharat`, and violates YAGNI compared to a 1-line `GameRegistry` array. |

## Consequences

- **Positive**: Compile-time isolation between games; zero asset collisions via `Bundle.module`; static linking preserves `< 400 ms` cold start; zero external SPM dependencies makes `security-bharat` audits trivial.
- **Trade-offs**: Each new mini-game requires a minimal boilerplate `Package.swift` and one Xcode local package link step in `AppShell`.

## Reversal Cost

**Low–Medium.** Because every mini-game already conforms to `MiniGameModule` and accesses assets through `descriptor.resourceBundle`, collapsing packages into a single target or moving to a multi-target single `Package.swift` workspace later would require moving folders and updating imports without rewriting game logic.
