# Screentime — Offline Calm Toddler Mini-Game Shell (Universal iOS & iPadOS)

A personal, **100% offline Universal iOS & iPadOS app** for a 3-year-old child, built for airplane travel (handheld iPhone and iPad Landscape on a tray table) and calm, bounded play. The app launches instantly into a muted grid of mini-game tiles and is architected as a **plug-and-play shell** so new educational, low-stimulation mini-games can be added as isolated local Swift Packages without touching existing games.

> **Current Stage**: Stage 1 — Research, Requirements, Systems Architecture & Design System (no application code until Stage 1 review is approved).

## Core Principles

- **100% Offline**: Zero network requests, zero remote assets, zero ads, zero external links, zero analytics/telemetry.
- **Instant, Calm Launch**: Zero bright white flash, zero splash animations, immediate transition to the tile grid.
- **Low Stimulation**: Automatic Light/Dark Mode (**Daylight Calm** and **Dim Airplane Cabin**), slow child-initiated motion only, no streaks, flashing, or punitive timers.
- **Age-3 First**: Non-reader friendly, large touch targets, forgiving interactions, no fail states, 100% playable on mute.
- **Parent-Bounded Sessions**: Optional parent-gated Global Session Timer with a gentle visual wind-down cue and persistent Calm Blocker screen.

## Repository Structure

```text
.
├── docs/
│   ├── PROJECT.md                              # Project charter, locked Stage 1 decisions & stage gates
│   ├── specs/
│   │   └── platform-requirements.md            # Product & plug-and-play platform PRD
│   ├── architecture/
│   │   ├── systems-architecture.md             # Universal iOS/iPadOS shell & MiniGame plugin architecture
│   │   └── adr/                                # Architecture Decision Records (ADR-001 through ADR-004)
│   ├── design/
│   │   └── design-system.md                    # Low-stimulation visual, motion, typography & touch guardrails
│   └── research/
│       ├── toddler-games-benchmark.md          # Developmental & low-stimulation toddler game research
│       └── agentic-personas-landscape.md       # Multi-agent workflow & persona governance notes
├── design/
│   ├── README.md                               # Design artifacts overview
│   ├── tooling.md                              # Design tooling notes
│   ├── tokens/tokens.json                      # Shared Light/Dark design tokens
│   └── mockups/                                # Shell UI mockups (HTML + concept art)
└── .agents/skills/                             # Workspace agent personas (Amy, Srini, Ram, Ellie, Jessica, Pavi, Veena, Bharat)
```

## Key Architecture Decisions (ADRs)

- [`ADR-001`](docs/architecture/adr/ADR-001-local-swift-packages-plug-and-play.md) — Local Swift Packages for plug-and-play mini-game isolation
- [`ADR-002`](docs/architecture/adr/ADR-002-universal-iphone-ipad-fullscreen.md) — Universal iPhone & iPad full-screen layout (Split View / Slide Over disabled)
- [`ADR-003`](docs/architecture/adr/ADR-003-offline-session-timer-coordinator.md) — Offline Global Session Timer & persistent Calm Blocker coordinator
- [`ADR-004`](docs/architecture/adr/ADR-004-personal-ios-signing-free-vs-testflight.md) — Personal iOS code-signing strategy (Free Apple ID for Stage 2 local testing vs Paid Developer / TestFlight)

## Stage Roadmap

1. **Stage 1 (Complete / Review)**: Research, PRD, Systems Architecture, ADRs, and Design System.
2. **Stage 2 (Next)**: Universal iPhone + iPad shell app, `DesignSystem` package, `MiniGame` plugin contract, Parent Gate, Global Session Timer, and local Free Apple ID device install.
3. **Stage 3+**: Plug-and-play animal-first mini-games (**Quiet Farm**, **Forest Friends**, **Meadow Animal Sorter**, followed by **Sleepy Forest Pairs**, **Pond & River Sounds**, and **Barn Counting 1–5**).
