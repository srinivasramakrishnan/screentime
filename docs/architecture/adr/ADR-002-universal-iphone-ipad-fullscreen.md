# ADR-002: Universal iPhone + iPad Target with Full-Screen Lockout

- **Status**: Accepted
- **Date**: 2026-12-17
- **Author**: Ram (Systems Architect)
- **Counterparties**: `ios-jessica` (implementation), `designer-ellie` (responsive layout & touch tokens), `qa-veena` (iPhone/iPad & Guided Access verification)
- **Related**: [Systems Architecture](../systems-architecture.md) · [Platform Requirements](../../specs/platform-requirements.md) · [Design Tokens](../../../design/tokens/tokens.json)

---

## Context

The app is used on both a parent's **iPhone** (handheld, primarily Portrait with Landscape support) and an **iPad** (frequently propped in Landscape on an airplane tray table). On iPadOS, stray toddler edge swipes or taps on the top multitasking pill (`...`) can trigger Split View or Slide Over, pulling other apps onto the screen and breaking calm play.

## Decision

1. **Single Universal Target**: Configure `AppShell` with `TARGETED_DEVICE_FAMILY = "1,2"` targeting **iOS 17.0+ / iPadOS 17.0+**. Both iPhone and iPad share the exact same `AppShell`, `CoreDesignSystem`, `MiniGameKit`, and `Packages/Games/*` codebase.
2. **Disable iPad Multitasking (`UIRequiresFullScreen = YES`)**: Set `<key>UIRequiresFullScreen</key><true/>` in `AppShell/Info.plist` so iPadOS disables Split View, Slide Over, and multi-window resizing at the OS level.
3. **Orientation Support**:
   - **iPhone**: Portrait primary, with Landscape Left/Right supported (`UISupportedInterfaceOrientations`).
   - **iPad**: Full Portrait + Portrait Upside Down + Landscape Left/Right (`UISupportedInterfaceOrientations~ipad`) for airplane tray-table ergonomics.
4. **Adaptive Stage Contract**: `HomeGridView` adapts columns and margins via `horizontalSizeClass` and `CoreDesignSystem` tokens (2 cols iPhone Portrait / 3 cols iPhone Landscape; 3 cols iPad Portrait / 3–4 cols iPad Landscape capped at `960pt` max width). `MiniGameStageContainer` provides safe-area `stageSize` and `CalmLayoutClass` so games never hardcode iPhone pixel coordinates.
5. **Edge-Swipe Deferral**: Defer bottom/system edge gestures (`preferredScreenEdgesDeferringSystemGestures`) in `AppShell` so stray swipes near the Home Indicator require a second deliberate swipe, complementing iOS/iPadOS Guided Access.

## Alternatives Considered

| Alternative | Why Not Chosen |
| :--- | :--- |
| **iPhone-only target (compatibility zoom on iPad)** | Letterboxed/scaled UI on iPad wastes the tray-table canvas, degrades touch ergonomics, and fails PRD FR-2 / AC-2.5. |
| **Separate iPad target or codebase** | Doubles maintenance and testing surface with zero architectural benefit (violates YAGNI). |
| **Allowing iPad Split View / Slide Over (`UIRequiresFullScreen = NO`)** | Lets a 3-year-old accidentally open Messages, Safari, or the Dock via edge swipes, failing PRD FR-6 / AC-6.3. |

## Consequences

- **Positive**: One codebase serves both devices with native Retina/Liquid Retina crispness; iPad tray-table play is locked full-screen even before Guided Access is enabled; `MiniGameStageContainer` prevents games from clipping on smaller iPhones or over-stretching on 13" iPads.
- **Trade-offs**: Every mini-game must be verified by `qa-veena` in both compact (iPhone) and regular (iPad Landscape) layouts.

## Reversal Cost

**Low.** `TARGETED_DEVICE_FAMILY`, `UIRequiresFullScreen`, and supported orientations are declarative Xcode / `Info.plist` settings. Removing iPad support or re-enabling multitasking later is a single-line config change (though relaxing `UIRequiresFullScreen` would require auditing all games for arbitrary narrow Split View widths).
