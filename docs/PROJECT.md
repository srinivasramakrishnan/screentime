# Project Charter: Offline Calm Toddler Mini-Game Shell (Universal iOS & iPadOS)

> **Current Stage**: Stage 4+ — On-Demand Plug-and-Play Game Expansion (Shell + Stage 3.1 trio built; see [`docs/games-log.md`](games-log.md))

## 1. Vision
A small, personal, **100% offline Universal iOS & iPadOS app** loaded onto a parent's **iPhone and iPad** for a **3-year-old child**, designed primarily for **airplane travel** (both handheld iPhone play and iPad Landscape on an airplane tray table) and calm, bounded play. The app opens instantly to a calm grid of mini-game tiles, and is architected as a **plug-and-play shell** so new educational, low-stimulation mini-games can be added over time without touching existing games.

## 2. Non-Negotiable Constraints
- **100% Offline**: Zero network requests, zero remote assets, zero ads, zero external links, zero analytics.
- **Instant, Calm Launch**: Zero white/bright flash, zero splash animations, immediate transition to the tile grid.
- **Low Stimulation**: Muted, warm color palette; slow, child-initiated motion only; no rapid cuts, flashing, streaks, punitive in-game timers, or reward-loop dark patterns.
- **Age-3 First**: Non-reader friendly, large touch targets, forgiving interactions, no fail states, 100% playable on mute.
- **Plug-and-Play Extensibility**: Adding a new mini-game must be self-contained and governed by a clear multi-persona contract.

## 3. Locked Stage 1 Product & Platform Decisions
The following Stage 1 decisions are locked and govern Stage 2+ execution across all personas:
1. **Universal iPhone + iPad Support**: First-class layouts for handheld iPhone (Portrait/Landscape) and iPad (Portrait/Landscape, prioritizing iPad Landscape on an airplane tray table), with iPad Split View, Slide Over, and multi-window resizing disabled.
2. **Automatic Light/Dark Mode**: Follows iOS/iPadOS system appearance automatically — **Daylight Calm** in Light Mode and **Dim Airplane Cabin** in Dark Mode — with no manual in-app theme toggle.
3. **Animal-First Stage 3 Trio & On-Demand Expansion**: Stage 3/3.1 shipped the first three calm animal worlds (**1. Quiet Farm**, **2. Forest Friends**, **3. Meadow Animal Sorter**). All future games are tracked on demand in [`docs/games-log.md`](games-log.md) and initiated via `/gamedesigner-zack`.
4. **Parent-Engaged Global Session Timer & Calm Blocker**: Optional, parent-gated session boundary (Off by default; presets `10`, `15`, `20`, `30` min plus `+5 min` / Reset) with zero visible ticking clock, a gentle 2-minute visual wind-down cue, and a persistent Calm Blocker screen across close/relaunch. (Punitive per-game timers remain strictly banned.)
5. **Free Apple ID for Stage 2 Local Testing**: Stage 2 builds are signed and installed onto the parent's personal iPhone and iPad using a Free Apple ID (`$0` cash, 7-day Xcode re-signing) for local testing before deciding whether to upgrade to a `$99/yr` Apple Developer Program membership.

## 4. Team Personas & Orchestrator (Workspace Skills in `.agents/skills/`)
| Persona | Skill ID | Role | Access Level | Default Model Tier | Skill Path |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Amy** | `orchestrator-amy` | Team Orchestrator (Stage-Gate & Loop Coordinator) | Read-only coordinator | Gemini 4 Neon (High) | `.agents/skills/orchestrator-amy/SKILL.md` |
| **Srini** | `pm-srini` | Product Manager | Docs only (`docs/`) | Gemini 4 Neon (High) | `.agents/skills/pm-srini/SKILL.md` |
| **Ram** | `architect-ram` | Systems Architect | Read code; write specs/ADRs (`docs/architecture/`) | Gemini 4 Neon (High/Extra High) | `.agents/skills/architect-ram/SKILL.md` |
| **Ellie** | `designer-ellie` | Product Designer & Low-Stimulation Steward | Design & docs (`design/`, `docs/design/`) | Gemini 4 Neon (High) | `.agents/skills/designer-ellie/SKILL.md` |
| **Zack** | `gamedesigner-zack` | Toddler Game Designer & Montessori Play Architect | Game design docs (`docs/specs/games/`, `docs/design/game-loops/`) | Gemini 4 Neon (High) | `.agents/skills/gamedesigner-zack/SKILL.md` |
| **Critic** | `critic` | Brutal Toddler Playability & UX Critic | Strictly read-only | Gemini 4 Neon (High) | `.agents/skills/critic/SKILL.md` |
| **Jessica** | `ios-jessica` | iOS Engineer | iOS source, packages & tests (`swift`/`xcodebuild`) | Gemini 4 Hydrogen | `.agents/skills/ios-jessica/SKILL.md` |
| **Pavi** | `android-pavi` | Android Engineer | Android source, Gradle modules & tests (`./gradlew`) | Gemini 4 Hydrogen | `.agents/skills/android-pavi/SKILL.md` |
| **Veena** | `qa-veena` | QA Verifier (Test Architect & Reality Checker) | Read-only + test execution | Gemini 4 Neon (High) | `.agents/skills/qa-veena/SKILL.md` |
| **Bharat** | `security-bharat` | Security & Offline-Guarantee Auditor | Strictly read-only | Gemini 4 Neon (High) | `.agents/skills/security-bharat/SKILL.md` |

## 5. Stage Gates (GSD & BMad-Loop Inspired Lifecycle)
- **Stage 1 (Current)**: Parallel execution by **Srini (`pm-srini`)**, **Ram (`architect-ram`)**, and **Ellie (`designer-ellie`)** to produce durable research, PRD, systems architecture, and design system specs, with testability review by **Veena (`qa-veena`)** and offline/privacy alignment with **Bharat (`security-bharat`)**. **Gate**: User reviews and approves Stage 1 deliverables.
- **Stage 2 (Pending Approval)**: **Jessica (`ios-jessica`)** builds the Universal iPhone + iPad shell app (instant calm launch, responsive tile grid, Automatic Light/Dark Mode `DesignSystem` tokens, `MiniGame` plugin contract, Parent Gate & curation controls, Global Session Timer & persistent Calm Blocker, and 1–2 stub/starter tiles) installed locally via Free Apple ID; **Pavi (`android-pavi`)** covers Android parity/porting when scheduled. Parallel gate checks run by **Veena (`qa-veena`)**, **Bharat (`security-bharat`)**, and **Ellie (`designer-ellie`)** before device install.
- **Stage 3 (Animal-First Trio — Critiqued)**: Build the initial three plug-and-play animal mini-games (**Quiet Farm**, **Forest Friends**, **Meadow Animal Sorter**) via **Amy (`orchestrator-amy`)**, each conforming to **Ram's** `MiniGame` module contract, **Ellie's** Design Gate, **Veena's** QA Gate, and **Bharat's** Security Gate. Audited by **Critic (`critic`)** at `2.5/10` (`docs/research/stage3-critic-critique.md`), triggering Stage 3.1.
- **Stage 3.1 (Playability & Delight Overhaul)**: Redesign and rebuild **Quiet Farm**, **Forest Friends**, and **Meadow Animal Sorter** via **Srini (`pm-srini`)**, **Zack (`gamedesigner-zack`)**, **Ellie (`designer-ellie`)**, and **Jessica (`ios-jessica`)** to replace primitive blobs, sterile sine-wave beeps, and lifeless tap-buttons with unmistakable silhouettes, warm distinct acoustic cues, and rich multi-step physical toybox stories. **Gate**: Every Stage 3.1 game must pass **Critic's** 6-lens playability bar (`>= 8/10`) in addition to **Ellie's** Low-Stimulation Design Gate, **Veena's** QA Gate, and **Bharat's** Security & Offline-Guarantee Gate.
- **Stage 4+ (On-Demand Expansion)**: Track built and queued games in [`docs/games-log.md`](games-log.md). Add new plug-and-play mini-games on demand by prompting **Zack (`/gamedesigner-zack <prompt>`)** (or via **Amy (`orchestrator-amy`)**), where Zack logs the game, authors `docs/specs/games/<game-id>.md`, runs pre-build checks (**Critic**, **Ellie**, **Ram**), invokes engineering (**Jessica** / **Pavi**) to build the isolated module, runs post-build verification (**Veena**, **Bharat**, **Ellie**, **Critic** `>= 8/10`), and updates both `docs/games-log.md` and `README.md`.
