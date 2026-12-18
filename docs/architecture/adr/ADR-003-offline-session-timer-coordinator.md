# ADR-003: Shell-Owned Offline-Resilient Session Timer Coordinator

- **Status**: Accepted
- **Date**: 2026-12-17
- **Author**: Ram (Systems Architect)
- **Counterparties**: `ios-jessica` (implementation), `designer-ellie` (wind-down & calm blocker tokens), `qa-veena` (anti-bypass & lifecycle verification), `security-bharat` (local-only persistence audit)
- **Related**: [Systems Architecture](../systems-architecture.md) · [Platform Requirements](../../specs/platform-requirements.md) · [Design Tokens](../../../design/tokens/tokens.json)

---

## Context

Per PRD FR-7, punitive in-game countdown timers remain strictly banned, while an optional **parent-controlled Global Session Timer** helps parents establish predictable, tear-free screen-time boundaries. Because the app is 100% offline and a toddler may lock the screen, background the app, or force-quit and relaunch it, an in-memory `Timer` alone can be bypassed or lost.

## Decision

1. **Exclusive `AppShell` Ownership**: Implement `SessionTimerCoordinator` as a single `@Observable` `@MainActor` service inside `ios/AppShell`. Individual mini-games never see, render, or manage session timers. Child-observed `@Observable` state (`SessionTimerState`) exposes **only discrete phases** (`.off`, `.active`, `.windingDown`, `.sessionEnded`) with **no `remaining: TimeInterval`** property so child views incur zero per-second redraws. Remaining minutes are computed on demand (`remainingTime(at: .now)`) *only* when the Parent Panel is open.
2. **Persisted Anti-Bypass State (`UserDefaults` under `shell.sessionTimer.*`)**:
   - `shell.sessionTimer.endEpochSeconds: Double?` (UTC epoch seconds from `Date.timeIntervalSince1970`) — Time-zone-resilient absolute UTC expiration instant so crossing time zones on a flight never shifts session duration.
   - `shell.sessionTimer.isLockedByTimer: Bool` — Latched `true` once `Date.now.timeIntervalSince1970 >= endEpochSeconds` so force-quitting and reopening cannot clear the blocker.
   - `shell.sessionTimer.windDownEnabled: Bool` — Toggles the subtle `T - 2 min` cue (enabled by default).
3. **Event-Driven One-Shot Scheduling (Zero 1-Second Foreground Tick)**: Schedule **at most two cancellable one-shot transitions** (`T - 120s` wind-down and `T = 0` blocker), and re-evaluate against UTC `Date.now.timeIntervalSince1970` on **cold launch** and **foreground return (`scenePhase == .active`)** (zero background modes, zero idle polling).
4. **Calm Expiration Choreography**:
   - At `T - 2 min`: Show a subtle, non-interactive `moon.zzz` corner indicator (`inkMuted` at 40% opacity, `500 ms` fade-in, zero sound, zero numeric countdown).
   - At `T = 0`: Latch `isLockedByTimer = true`, call `activeGame.lifecycle?.onPause()`, fade out active audio over `600 ms` (`250 ms` under Reduce Motion), and cross-dissolve (`600 ms`, or `250 ms` under Reduce Motion) to the full-screen `SessionBlockerOverlay` (*"All done for now — the animals are resting"*).
5. **Parent-Gate Unlock**: Only completing the 2-second continuous hold on `ParentGateView` clears `isLockedByTimer`, extends the session (`+5m` / `+10m`), or turns the timer `Off`. Extending resumes the paused game via `lifecycle?.onResume()`.

## Alternatives Considered

| Alternative | Why Not Chosen |
| :--- | :--- |
| **In-memory `Timer` / `Task.sleep` only** | Easily bypassed by force-quitting or sleeping the device; loses lockout state across app restarts. |
| **iOS `Screen Time` / `FamilyControls` API** | Requires special Apple entitlements, Screen Time setup, and system modals that break calm UX and add unnecessary complexity (YAGNI). |
| **1-second foreground `Timer` publishing `remaining`** | Causes unnecessary per-second SwiftUI body re-evaluations and idle battery drain across child-facing views (blocked by QA). |
| **Per-game timer handling** | Duplicates logic across every package, risks inconsistent audio fade-out, and violates the strict ban on in-game timer logic. |

## Consequences

- **Positive**: Zero timer code inside `ios/Packages/Games/*`; zero per-second idle redraws; survives screen lock, backgrounding, force-quit, and airplane time-zone changes with zero Background Modes or network calls; aligns 1:1 with Ellie's calm wind-down and blocker tokens (`600 ms` / `250 ms` Reduce Motion).
- **Trade-offs**: Wall-clock UTC epoch comparison (`Date.now.timeIntervalSince1970`) assumes the parent does not manually change the iOS system clock backward (acceptable for a 3-year-old threat model).

## Reversal Cost

**Low.** `SessionTimerCoordinator` is isolated behind `AppShell` and communicates with games strictly through the existing `MiniGameLifecycle.onPause()` / `onResume()` hooks. Replacing or removing the coordinator requires zero changes to `MiniGameKit` or any mini-game package.
