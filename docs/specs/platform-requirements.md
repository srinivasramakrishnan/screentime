# Platform Requirements & Plug-and-Play Mini-Game Spec (PRD)

**Author:** Srini (Product Manager)  
**Stage:** Stage 1 — Product Requirements Definition (Documentation Only; No Application Code)  
**Platform:** Personal Universal iOS & iPadOS App (iPhone + iPad)  
**Related Specs:**
- Project Charter & Locked Stage 1 Decisions: `docs/PROJECT.md`
- Industry Research & Starter Game Shortlist: `docs/research/toddler-games-benchmark.md`
- Visual, Sensory & Low-Stimulation Standards: `docs/design/design-system.md` *(owned by Ellie)*
- iOS Technical Architecture & Device Installation: `docs/architecture/systems-architecture.md` *(owned by Ram)*
- Acceptance Testability Sign-Off: `qa-veena` | Offline & Privacy Audit: `security-bharat`

---

## 1. Product Vision & Goals

Build a small, personal, **100% offline Universal iOS & iPadOS mini-game shell** installed on a parent's iPhone or iPad for a **3-year-old child**, purpose-built for **airplane travel** (both handheld iPhone play and iPad Landscape on an airplane tray table) and calm, screen-bounded play.

The product succeeds when:
1. **Handoff takes under 2 seconds:** The parent taps the app icon, and the app opens instantly to a calm, warm tile grid—no bright flash, no splash animation, no login, no network spinner.
2. **The child plays independently and calmly:** A non-reading 3-year-old can pick any mini-game tile, explore at their own pace with zero fail states, and hand the device back without a dopamine-withdrawal meltdown.
3. **Adding future mini-games is effortless:** The shell acts as a durable plug-and-play container so Game #2, #5, or #15 can be added cleanly without modifying existing mini-games.

---

## 2. Target Personas

### Persona A: The 3-Year-Old Player (Primary User)
- **Capabilities:** Non-reader; developing fine motor control (tapping, dragging, simple matching); thrives on clear cause-and-effect and open-ended exploration.
- **Constraints:** Prone to resting a palm on screen edges, mashing buttons, or accidentally swiping system edges; easily overstimulated by bright flashes, loud sounds, or urgent timers—especially when tired in an airplane cabin.
- **Needs:** Large, forgiving visual tiles; immediate, gentle feedback; zero failure penalties; calm return to the tile shelf.

### Persona B: The Traveling Parent (Facilitator & Curator)
- **Context:** Seated on an airplane (often in dim cabin lighting, with Airplane Mode enabled, no Wi-Fi, and sleeping seatmates nearby) or preparing an iPhone or iPad before a trip (including propping an iPad in Landscape on an airplane tray table).
- **Constraints:** Needs zero pre-flight sync headaches; cannot afford battery drain on their primary device; needs to prevent accidental exits into personal apps/messages or stray iPad multitasking overlays.
- **Needs:** Guaranteed 100% offline readiness, instant mute/audio control, ability to hide or reorder games for the child's mood/age, optional parent-set session time boundaries with a calm wind-down, and smooth compatibility with iOS and iPadOS Guided Access.

---

## 3. Core User Journeys

### Journey 1: Instant Calm Launch (Pre-Flight or Mid-Flight Handoff)
1. Parent enables Airplane Mode (optional: activates iOS / iPadOS Guided Access and/or sets a Global Session Timer) and taps the app icon.
2. App opens immediately to the calm **Tile Grid**—no white/bright launch flash, no animated logo sequence, no loading spinners.
3. Parent hands the iPhone to the 3-year-old or props the iPad in Landscape on the airplane tray table.

### Journey 2: Toddler Picks, Plays, and Returns to the Tile Grid
1. Child sees a clean grid of large, illustrated, wordless **Mini-Game Tiles**.
2. Child taps a tile; the shell transitions calmly into the selected mini-game.
3. Child plays freely at their own pace (no punitive in-game timers, scores, or fail states).
4. When ready to switch games, the child (or parent) uses the unobtrusive, accidental-tap-resistant **Back-to-Tiles** control to return calmly to the Tile Grid.

### Journey 3: Parent-Gated Controls & Curation
1. From the Tile Grid (or from the Calm Blocker Screen), the parent activates the subtle **Parent Gate** (designed to be ignored by and unreachable via random toddler taps).
2. Inside the **Parent Panel**, the parent can:
   - Set **Master Audio Mode** (Normal Soft / Quiet / Muted).
   - Configure the optional **Global Session Timer** (Off by default; quick presets: `10 min`, `15 min`, `20 min`, `30 min`, plus `+5 min` / Reset) or clear/extend an active Calm Blocker.
   - **Show or Hide** individual mini-games (e.g., hide sound-focused games during a red-eye flight).
   - **Reorder** mini-game tiles so current favorites appear first.
   - View a concise **Airplane & Guided Access Checklist** (reminder on how to triple-click to lock the iPhone or iPad into the app).
3. Parent closes the Parent Panel and immediately returns to the calm Tile Grid.

### Journey 4: Calm Screen-Off Transition (Manual or Session-Bounded)
1. **Manual Handoff:** When it is time to put the device away (e.g., meal service or landing), the parent invites the child to finish their current tap/action. Because no mini-game has punitive timers, streaks, or cliffhangers, the parent can lock the screen cleanly at any moment without breaking a reward loop.
2. **Parent-Engaged Session Boundary (Optional):** If the parent enabled the Global Session Timer, the child sees a gentle, subtle visual wind-down cue with 2 minutes remaining (no ticking clock, no alarm). When time is up, the app transitions smoothly to the **Calm Blocker Screen** (*"All done for now — the animals are resting"*), peacefully pausing gameplay and audio so the parent isn't the "bad guy" snatching the screen away.

---

## 4. Functional Requirements & Acceptance Criteria

### FR-1: Instant Calm Launch
- **Requirement:** Cold-launching or resuming the app must display the Tile Grid immediately (or the Calm Blocker Screen if a parent-set session has expired) with zero splash animations, zero onboarding wizards, and zero bright white launch flashes—adapting automatically to the iPhone or iPad's current Light/Dark appearance (**Decision #1**).
- **Acceptance Criteria:**
  - **AC-1.1:** Cold launch transitions directly from the appearance-matched calm launch surface (Daylight Calm in Light Mode, Dim Airplane Cabin in Dark Mode) to the interactive Tile Grid (or active Calm Blocker Screen) with no intermediate splash screen, logo animation, or modal dialog.
  - **AC-1.2:** In a completely dark room (airplane cabin test) on both iPhone and iPad, cold launch displays zero pure-white or high-luminance flash frames between icon tap and the interactive Tile Grid.
  - **AC-1.3:** Resuming the app from background returns smoothly to the child's last calm state (or the Calm Blocker Screen if the session timer expired while backgrounded) with zero visual flicker.

### FR-2: Wordless Toddler Tile Grid (Universal iPhone + iPad)
- **Requirement:** The home screen presents all enabled mini-games as a calm grid of large, illustrated tiles requiring zero reading ability, adapting cleanly across iPhone and iPad screen sizes and orientations.
- **Acceptance Criteria:**
  - **AC-2.1:** Every enabled mini-game is represented by a large visual tile with clear pictorial affordance; no text is required for the child to recognize or select a game.
  - **AC-2.2:** Touch targets and spacing satisfy Ellie's age-3 touch-target standards (`docs/design/design-system.md`), forgiving imprecise taps and resting palms on both iPhone and iPad.
  - **AC-2.3:** The grid scales cleanly from 1 tile up to 20+ tiles (verified with 1, 6, and 20 tiles: zero clipping or overlap, and gentle vertical scroll when tiles exceed one screen with no aggressive bounce or snap-back).
  - **AC-2.4:** The Tile Grid contains zero ads, zero locked/upsell tiles, zero badges/notification dots, and zero external links.
  - **AC-2.5:** **Universal Responsive Layout:** The Tile Grid and mini-game container render cleanly on both **iPhone** (Portrait and Landscape) and **iPad** (Portrait and Landscape), with first-class visual balance and comfortable reach in **iPad Landscape** (the primary airplane tray-table posture).

### FR-3: Mini-Game Container & Accidental-Tap-Resistant Exit
- **Requirement:** Selecting a tile opens the mini-game in a full-screen calm play surface with a consistent, unobtrusive way to return to the Tile Grid that resists accidental toddler bumps.
- **Acceptance Criteria:**
  - **AC-3.1:** Every mini-game runs inside the shell's standardized container and inherits the shell's Master Audio Mode automatically.
  - **AC-3.2:** A consistent Back-to-Tiles control is available in every mini-game, positioned away from primary play zones; a single accidental tap or edge brush does not exit the mini-game, and only the deliberate exit gesture defined by Ellie returns to the Tile Grid.
  - **AC-3.3:** Exiting a mini-game cleanly stops all mini-game audio and animations and returns calmly to the Tile Grid without jarring transitions.
  - **AC-3.4:** Re-entering a mini-game starts in a clean, ready-to-play state with no residual artifacts from the prior session.

### FR-4: Parent Gate & Curation Panel
- **Requirement:** Administrative controls live behind a calm, toddler-resistant Parent Gate accessible from the Tile Grid and the Calm Blocker Screen.
- **Acceptance Criteria:**
  - **AC-4.1:** The Parent Gate trigger is visually understated so it does not attract a 3-year-old's attention, and requires an adult-level deliberate action (e.g., press-and-hold + simple adult confirmation) that rapid random tapping or swiping cannot unlock.
  - **AC-4.2:** Inside the Parent Panel, the parent can toggle Master Audio (including instant **Mute All**), configure the **Global Session Timer** (FR-7), toggle individual mini-games **Visible/Hidden**, and **Reorder** tiles.
  - **AC-4.3:** Changes to visibility, order, audio, and active session timer / blocker state persist locally across app restarts and Airplane Mode cycles.
  - **AC-4.4:** The Parent Panel prevents hiding the last remaining visible mini-game (at least 1 tile must remain enabled), guaranteeing the child never lands on an empty screen.
  - **AC-4.5:** The Parent Panel includes a brief, static offline reference card explaining how to start/stop **iOS and iPadOS Guided Access** for flights; it contains zero external web links.

### FR-5: 100% Offline & Airplane-Mode Guarantee
- **Requirement:** The shell and all bundled mini-games must operate with zero network dependency at all times.
- **Acceptance Criteria:**
  - **AC-5.1:** **Cold Airplane Mode Test:** With Airplane Mode ON, Wi-Fi OFF, Cellular OFF, and Bluetooth OFF, force-quitting and relaunching the app allows launching the Tile Grid, opening every mini-game, and using all Parent Panel controls with zero errors, spinners, or missing assets.
  - **AC-5.2:** Zero outbound network requests are attempted at launch, during gameplay, or in the Parent Panel.
  - **AC-5.3:** All artwork, fonts, audio clips, and configuration data are 100% bundled locally inside the app.

### FR-6: Accidental-Exit, iPad Multitasking Lockout & System Interruption Resilience
- **Requirement:** The app must minimize accidental exits or multitasking distractions by a 3-year-old on both iPhone and iPad, and handle iOS/iPadOS system interruptions gracefully.
- **Acceptance Criteria:**
  - **AC-6.1:** **iOS & iPadOS Guided Access Parity:** The app works cleanly under both iOS Guided Access (iPhone) and iPadOS Guided Access (iPad, Portrait and Landscape) with no layout clipping, blocked hit targets, or broken gestures.
  - **AC-6.2:** Edge-swipe gestures near the bottom home indicator are deferred/minimized where iOS/iPadOS permits so stray toddler swipes do not immediately exit the app.
  - **AC-6.3:** **iPad Multitasking Disabled:** iPad **Split View**, **Slide Over**, and multi-window resizing are disabled so the app always occupies full-screen focus and stray edge gestures on a tray table cannot pull another app over the play surface.
  - **AC-6.4:** System interruptions (20%/10% low-battery alerts, screen lock, brief backgrounding) pause audio cleanly and resume smoothly without crashing, duplicating audio, or entering an unresponsive state.

### FR-7: Parent-Engaged Global Session Timer & Calm Blocker
- **Policy Distinction (Explicit):** *Punitive in-game countdown timers* (per-level clocks, speed pressure, "time's up" fail states) remain **strictly banned** across every mini-game. In contrast, a **parent-controlled global session boundary** is a core calm-parenting feature that helps parents set clear, predictable screen-time expectations with a 3-year-old without abrupt device snatching.
- **Requirement:** Parents can optionally activate a global session timer behind the Parent Gate that provides a gentle wind-down cue before smoothly transitioning the entire app into a calm, persistent blocker screen.
- **Acceptance Criteria:**
  - **AC-7.1 (Parent-Gated Controls & Defaults):** The Global Session Timer is **Off by default** and configurable exclusively inside the Parent Panel. It provides quick presets of **`10 min`**, **`15 min`**, **`20 min`**, and **`30 min`**, plus **`+5 min`** extension and **Reset / Turn Off** controls.
  - **AC-7.2 (No Ticking Clock Visible to Child):** No ticking numeric countdown, digital clock, or urgent progress bar is ever visible to the child on the Tile Grid or inside any mini-game.
  - **AC-7.3 (Gentle 2-Minute Wind-Down Cue):** When 2 minutes remain in an active session, the shell displays a subtle, non-startling visual wind-down cue (visual design governed by Ellie in `docs/design/design-system.md`) with **zero alarms, buzzers, flashing, or sudden audio cues**, helping the child prepare for the transition.
  - **AC-7.4 (Calm Blocker Screen):** When the session time elapses, the shell smoothly presents a full-screen **Calm Blocker Screen** (*"All done for now — the animals are resting"*), peacefully pausing all active mini-game interaction and fading out all audio.
  - **AC-7.5 (Persistence & Time-Zone Resilience):** Both an active session countdown and the expired Calm Blocker state persist locally across app backgrounding, force-quit, and relaunch (including in Airplane Mode), and track elapsed duration rather than wall-clock time-of-day so crossing airplane time zones neither prematurely triggers nor stalls the boundary.
  - **AC-7.6 (Parent-Gate-Only Clearance):** Toddler taps, drags, or back gestures cannot dismiss the Calm Blocker Screen. Only unlocking the **Parent Gate** allows the parent to clear/reset the blocker or extend play (e.g., `+5 min` or a new preset).

---

## 5. Non-Functional Requirements & Acceptance Criteria

### NFR-1: Launch Speed & Responsiveness
- **AC-NFR-1.1:** Cold launch from icon tap to first interactive Tile Grid frame completes in **under 1.0 second** on the target iPhone and iPad.
- **AC-NFR-1.2:** Tile taps produce calm visual feedback in **under 100 ms**.

### NFR-2: Automatic Light/Dark Mode & Universal Airplane Cabin Ergonomics *(Locked Decision #1)*
- **Decision #1 (Locked):** The shell and all mini-games support **Automatic Light/Dark Mode** following iOS/iPadOS system appearance—**Daylight Calm** in Light Mode and **Dim Airplane Cabin** in Dark Mode. No manual in-app theme toggle is required.
- **AC-NFR-2.1 (Light Mode — Daylight Calm):** All screens and tiles use warm, muted paper/linen tones that remain soft and glare-free without harsh pure white surfaces.
- **AC-NFR-2.2 (Dark Mode — Dim Airplane Cabin):** Tested at low screen brightness in a dark room, all shell screens, launch surfaces, tiles, and the Calm Blocker Screen remain clearly legible without eye strain, harsh contrast spikes, or blinding highlights.
- **AC-NFR-2.3 (Live Appearance Switching):** Switching iOS/iPadOS system appearance updates the shell and active mini-game cleanly without flicker or state loss. Exact color tokens and contrast limits are governed by Ellie's Design System (`docs/design/design-system.md`).
- **AC-NFR-2.4 (Universal Airplane Ergonomics):** Layouts are comfortable for both handheld iPhone play and **iPad Landscape propped on an airplane tray table** at toddler arm's reach, with generous edge padding so resting palms or tray-table bezels do not trigger accidental exits.

### NFR-3: Battery & Thermal Politeness
- **AC-NFR-3.1:** During a 5-minute idle observation on the Tile Grid, inside a mini-game, or on the Calm Blocker Screen (including with an active Global Session Timer), the app performs **zero continuous idle animations, zero background polling, and zero per-second UI redraw loops**, keeping idle CPU/GPU usage near zero so a 4–6 hour flight does not noticeably drain or warm the parent's iPhone or iPad.

### NFR-4: Audio Politeness & Mute Parity
- **AC-NFR-4.1:** The app respects both device mute controls (iPhone hardware Silent switch / iPad Control Center mute) and the in-app **Mute** toggle.
- **AC-NFR-4.2:** All audio is soft, organic, and dynamically capped with zero sudden volume spikes.
- **AC-NFR-4.3 (100% Mute Parity):** Every shell interaction, the 2-minute wind-down cue, the Calm Blocker Screen, and every mini-game remain completely understandable and enjoyable with audio muted.

### NFR-5: Privacy & Zero Permissions
- **AC-NFR-5.1:** The app requests **zero iOS/iPadOS runtime permissions** (no Camera, Microphone, Location, Photos, Contacts, Notifications, or Local Network) and collects **zero analytics or crash telemetry**.

### NFR-6: Modularity & Regression Isolation
- **AC-NFR-6.1:** Adding, hiding, or removing a mini-game requires **zero modifications** to any other mini-game's files or behavior. Architectural enforcement is defined by Ram (`docs/architecture/systems-architecture.md`).

---

## 6. Plug-and-Play Mini-Game Onboarding Spec

To make the shell a durable platform where new mini-games can be added cleanly over months and years, every mini-game must follow this standardized onboarding contract and lifecycle.

### 6.1 Required Mini-Game Package (What Every Game Must Supply)
Each mini-game is proposed and delivered as a self-contained unit supplying:

| Field / Asset | Required? | Description & Rules |
| :--- | :---: | :--- |
| **Unique Stable ID** | Yes | Immutable slug (e.g., `quiet-farm`) used to persist parent visibility and sort order safely across updates. |
| **Parent-Facing Metadata** | Yes | Short human-readable name (e.g., *"Quiet Farm"*), 1-sentence developmental description, and 1+ age-3 developmental domain tag(s) (shown **only** in the Parent Panel). |
| **Calm Tile Artwork** | Yes | Locally bundled, wordless illustration representing the toy/game clearly to a 3-year-old; must follow Ellie's palette and framing standards. |
| **Self-Contained Play Surface** | Yes | The interactive mini-game experience itself, consuming shared design tokens and respecting the shell's Master Audio Mode and Back-to-Tiles lifecycle. |
| **Bundled Local Assets** | Yes | Any game-specific illustrations or soft foley audio clips packaged locally inside the game's module—zero remote URLs. |
| **Mute Parity Declaration** | Yes | Explicit confirmation that the game's core loop is 100% playable and rewarding with sound muted. |
| **Default Catalog Settings** | Yes | Default enabled state (`visible` by default) and suggested initial sort position. |

### 6.2 Registration & Shell Integration Lifecycle
1. **Register in One Place:** Adding a new mini-game registers its metadata and entry point in a single central shell catalog (exact technical mechanism defined by Ram in `docs/architecture/systems-architecture.md`).
2. **Automatic Shell Surfacing:** Once registered, the shell automatically:
   - Displays the game's tile on the Toddler Tile Grid (respecting parent visibility/order preferences).
   - Lists the game in the Parent Panel with Show/Hide and Reorder controls.
   - Wraps the game in the standard calm container, Master Audio control, and Back-to-Tiles navigation.
3. **Zero Ripple Effect:** No existing mini-game's files, assets, or behavior are touched.

### 6.3 Mandatory Multi-Persona Onboarding Gate
Coordinated by **Amy (`orchestrator-amy`)**, every new mini-game must pass five explicit sign-offs before merge and installation onto the parent's iPhone or iPad:

1. **Srini (`pm-srini`) — Product & Age-3 Developmental Gate:**
   - Authors the mini-game proposal spec (`docs/specs/games/<game-id>.md`) mapping to at least one age-3 developmental domain from `docs/research/toddler-games-benchmark.md`.
   - Verifies **zero** banned anti-patterns (no punitive in-game timers, scores, fail states, confetti bursts, ads, or text-dependent child UX).
   - Verifies 100% mute parity and ergonomic fit on both iPhone and iPad (including iPad Landscape on an airplane tray table) during light turbulence.
2. **Ellie (`designer-ellie`) — Low-Stimulation Design Gate:**
   - Audits against `docs/design/design-system.md` (muted Daylight Calm & Dim Airplane Cabin palettes, touch-target sizes, child-initiated slow motion, dim-cabin comfort, wordless affordance).
3. **Ram (`architect-ram`) — Architecture & Module Contract Gate:**
   - Audits against `docs/architecture/systems-architecture.md` (conforms to module contract, 100% bundled local assets, clean teardown on exit, zero edits to sibling games).
4. **Veena (`qa-veena`) — QA Verification & Testability Gate:**
   - Confirms acceptance criteria in `docs/specs/games/<game-id>.md` are testable prior to implementation by **Jessica (`ios-jessica`)**, then executes build/test checks, Cold Airplane Mode Test, Dark-Room Launch Test, and Mute Parity verification before sign-off.
5. **Bharat (`security-bharat`) — Security, Privacy & Offline-Guarantee Gate:**
   - Runs strictly read-only audit verifying zero network calls, zero remote URLs, zero external links, zero runtime permissions, and zero analytics/telemetry SDKs.

### 6.4 Parent Curation Behavior (Show/Hide & Reordering)
- **Hiding a Game:** Toggling a game off in the Parent Panel immediately removes its tile from the Toddler Tile Grid while preserving its saved order if re-enabled later.
- **Reordering Games:** Parents can move tiles up/down in the Parent Panel so favorite or travel-specific games sit at the top of the grid.
- **Safe Guardrail:** The Parent Panel will not allow hiding the final visible tile, ensuring the child always has at least one playable tile.
- **New Game Arrival:** When a newly installed app version includes a brand-new mini-game, it automatically appears at the end of the enabled Tile Grid without disrupting the parent's existing custom order or hidden selections.

---

## 7. Out-of-Scope for Stage 2 (Shell MVP)

To keep Stage 2 focused, fast to verify, and rock-solid on the user's iPhone and iPad, the following are **explicitly out of scope** for Stage 2:
- **Full Mini-Game Content:** Stage 2 builds the shell, design tokens, parent gate, Global Session Timer & Calm Blocker, and 1–2 lightweight verification/stub tiles to prove the plug-and-play contract. Full educational mini-games begin in Stage 3.
- **App Store Distribution:** Personal device installation only (provisioning/signing flow defined by Ram).
- **Cloud Sync, Accounts, or Multi-Child Profiles:** Single local device state only.
- **Usage Analytics or Screen-Time History Dashboards:** Zero tracking or historical usage logs; parents set real-time boundaries via the built-in Global Session Timer (FR-7) and iOS/iPadOS Guided Access.
- **iPad Split View, Slide Over & Multi-Window Support:** Intentionally disabled (see AC-6.3) so the app always runs full-screen across iPhone and iPad and toddlers cannot accidentally invoke multitasking overlays.
- **Manual In-App Theme Switcher:** Per **Decision #1**, the app follows iOS/iPadOS system Light/Dark appearance automatically (Daylight Calm + Dim Airplane Cabin modes governed by Ellie), so no separate in-app theme toggle is built for Stage 2.

---

## 8. Phased Roadmap

| Stage | Scope & Deliverables | Exit Gate |
| :--- | :--- | :--- |
| **Stage 1 (Current)** | Industry Benchmarking (`toddler-games-benchmark.md`), Platform PRD (`platform-requirements.md`), Systems Architecture (`systems-architecture.md`), Design System (`design-system.md`). | `qa-veena` confirms AC testability; `security-bharat` confirms offline/privacy alignment; user reviews and approves all Stage 1 docs. |
| **Stage 2 (Shell MVP)** | **Jessica (`ios-jessica`)** builds Universal iPhone + iPad shell app: instant calm launch, responsive Tile Grid, Automatic Light/Dark Mode design tokens, plug-and-play module registry, Back-to-Tiles container, Parent Gate & curation controls, Global Session Timer (2-min wind-down + persistent Calm Blocker), 1–2 stub verification tiles. Installed locally via **Free Apple ID** (7-day re-sign). | Passes `designer-ellie` Low-Stimulation Gate, `qa-veena` verification (Cold Airplane Mode Test, Dark-Room Launch Test, iPad Landscape Tray-Table & Multitasking-Disabled Test, Guided Access Parity Test, Calm Blocker Force-Quit & Time-Zone Persistence Test, 5-min Idle Battery Check), and `security-bharat` Offline/Privacy Audit before device install. |
| **Stage 3 (First Starter Set — Animal-First)** | Coordinated by **Amy (`orchestrator-amy`)**: add the first 3 full animal-based mini-games from the curated shortlist: **1. Quiet Farm**, **2. Forest Friends**, **3. Meadow Animal Sorter** (each scoped in `docs/specs/games/<game-id>.md`). | Each game passes the 5-persona gate (Srini, Ellie, Ram, Veena, Bharat) individually. |
| **Stage 4+ (On-Demand Expansion)** | Iteratively plug in new calm mini-games on demand via `/gamedesigner-zack` and tracked in `docs/games-log.md`, plus optional parent-recorded voice cues and Android parity (`android-pavi`) when scheduled. | Zero changes to shell or sibling games; passes full persona & Critic (`>= 8/10`) gate. |

---

## 9. Cross-Persona Handoff Notes & Open Questions

### 9.1 Handoff to Ellie (`designer-ellie`)
- **Owned Decisions:** Exact color tokens and contrast ceilings for **Daylight Calm** (Light Mode) and **Dim Airplane Cabin** (Dark Mode) in `docs/design/design-system.md`; touch-target minimums and safe-edge spacing for iPhone handheld and iPad Landscape tray-table postures; Back-to-Tiles deliberate exit gesture (AC-3.2); understated Parent Gate trigger and adult confirmation UX (AC-4.1); subtle 2-minute wind-down visual cue (AC-7.3); and Calm Blocker Screen visual layout (AC-7.4).
- **Open Question for Ellie:** Should the 2-minute wind-down cue be a soft ambient visual indicator (e.g., a gentle moon/cloud motif along the top safe area) so it never feels like a ticking progress bar to a 3-year-old?

### 9.2 Handoff to Ram (`architect-ram`)
- **Owned Decisions:** Single-place mini-game catalog and module isolation enforcement (Section 6.2, NFR-6); Free Apple ID (7-day re-sign) local device installation runbook for Stage 2; disabling iPad Split View, Slide Over, and multi-window resizing (AC-6.3); edge-swipe deferral behavior (AC-6.2); and low-power elapsed-duration persistence for the Global Session Timer & Calm Blocker across force-quit and time-zone changes (AC-7.5, AC-NFR-3.1).
- **Open Question for Ram:** Confirm that Stage 2's 1–2 stub verification tiles can validate full catalog registration, Show/Hide, Reorder, and Clean Teardown (AC-3.3, AC-3.4) without bloating the shell bundle.

### 9.3 Handoff to Veena (`qa-veena`)
- **Action Requested (Stage 1 Exit):** Review all numbered acceptance criteria (`AC-1.1` through `AC-7.6` and `AC-NFR-1.1` through `AC-NFR-6.1`) and confirm every criterion is objectively testable prior to Stage 2 kickoff.
- **Stage 2 Verification Matrix Expected:** Cold Airplane Mode Test (AC-5.1), Dark-Room Launch Flash Test (AC-1.2, AC-NFR-2.2), iPad Landscape Tray-Table & Multitasking Lockout Test (AC-2.5, AC-6.3), Guided Access Parity Test (AC-6.1), Calm Blocker Force-Quit & Time-Zone Persistence Test (AC-7.5, AC-7.6), 5-Minute Idle Battery/Animation Check (AC-NFR-3.1), and 100% Mute Parity Test (AC-NFR-4.3).

### 9.4 Handoff to Bharat (`security-bharat`)
- **Action Requested (Stage 2+ Audit):** Verify zero outbound network calls (AC-5.2), 100% locally bundled assets with zero remote URLs (AC-5.3), zero external web links inside the Parent Panel Guided Access card (AC-4.5), zero runtime permissions requested (AC-NFR-5.1), and zero analytics/telemetry SDKs.

### 9.5 Open Questions for the User (Before Stage 2 Kickoff)
1. **Target Test Devices & OS Versions:** Which exact iPhone and iPad models (and iOS/iPadOS versions) will be used for Stage 2 Free Apple ID local testing?
2. **Parent Voiceover Scope:** Confirm whether optional parent-recorded animal voice cues are deferred to **Stage 4+** (keeping Stage 2 and Stage 3 strictly zero-permission with no Microphone entitlement needed).
