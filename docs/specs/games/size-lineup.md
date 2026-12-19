# Mini-Game Spec: Size Lineup — Montessori Seriation (`size-lineup`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 4+ — On-Demand Plug-and-Play Game Expansion (Game #7)  
**Status:** Built & Verified (Stage 4+ — All Pre-Build & Post-Build Gates Passed)  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `size-lineup` |
| **Swift Package / Module** | `ios/Packages/Games/SizeLineup` (`SizeLineupModule`) |
| **Tile Title (Child / Accessibility)** | `Size Lineup` (2 words, 11 chars; 100% wordless-playable) |
| **Parent-Facing Description** | *A calm Montessori seriation toybox where toddlers line up nesting dolls, carved wooden pine trees, and stacking bowls from shortest to tallest on stepped wooden pedestals.* |
| **Developmental Domains (Age 3)** | `matchingAndSorting`, `spatialAndFineMotor`, `causeAndEffect`, `earlyCounting` |
| **Tile Accent Token** | `accentOchre` / `accentOchreTint` (Muted Ochre / Cream Ochre in Light; Soft Honey / Dark Ochre in Dark) |
| **Calm Tile Artwork** | Three graduated painted-wood nesting dolls standing in ascending order (smallest left to tallest right) atop three stepped wooden pedestals against a warm `accentOchreTint` backdrop (centered in safe box, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Clear size ratios (`1.0x` to `2.2x` height/width progression), stepped left-to-right pedestal heights, faint dashed silhouettes on early rounds, crisp `feedbackGentle` rim highlight on right-sized snap, soft `±4°` damped wobble on wrong-sized placement, and sequential hop + warm golden sunbeam arch payoff all work 100% without sound. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#7`. |

---

## 2. CalmPlay Guardrail Alignment (Prompt-to-Montessori Translation)

To faithfully honor the **Size Lineup (Seriation)** prompt while strictly obeying `AGENTS.md` and Ellie's Design System (`docs/design/design-system.md`):

1. **Calm Golden Sunbeam Arch & Soft Blossom Motes (Replaces Confetti):** `AGENTS.md` §2 explicitly prohibits confetti, strobing, and rapid cuts (`zero confetti`). Once all items stand in order from smallest to biggest, the xylophone plays the **full ascending pentatonic scale** (`C4 → D4 → E4 → G4 → A4`) as each object performs a gentle sequential `6pt` hop (`dampingFraction: 0.88`), accompanied by a **warm golden sunbeam arch** (`accentOchreTint` / `accentOchre` @ `25%` opacity) and **3–4 quiet matte-linen blossom/leaf motes** (`surfaceTile` / `accentOchre`) drifting gently `12pt` upward and settling to **100% static rest within `<= 1.2s`** (zero confetti bursts, zero sparkles, zero auto-advance).
2. **Soft Damped Wobble & Swap/Move Self-Correction (Zero Fail States):** Dropping an object onto a wrong-sized pedestal never plays a buzzer, red X, or punitive shake. Instead, it settles onto that pedestal with a **soft damped wobble** (`±4°` horizontal tilt, `350ms easeInOut`, `dampingFraction: 0.88`, `.gentleGlideBack`, `.soft` haptic `0.5`) and remains **movable and swappable**—matching Montessori self-correction where the child sees the size mismatch (especially against the faint silhouette on early rounds) and can drag it to another pedestal or drag another object onto that pedestal to **swap** them.
3. **Earthy Montessori Materiality:** All pedestals, nesting dolls, pine trees, and stacking bowls use matte `tokens.json` colors (`HSB S <= 45%`, zero `#FFFFFF`, zero `#000000`, `>= 3.0:1` non-text contrast in both Daylight Calm and Dim Airplane Cabin modes).
4. **100% Static Until Touched:** Zero idle bouncing, pulsing, or floating objects. Everything rests calmly on the wooden shelf and tray until the child touches or drags it.

---

## 3. Play Experience & Multi-Step Physical Loops

### 3.1 Scene Setup (Completely Still Until Touched)
A serene Montessori playroom shelf (`canvasPrimary` with a soft `accentOchreTint` upper wall wash and a warm horizontal wooden shelf ledge across the middle of the screen):
- **Upper/Mid Stage — Stepped Wooden Pedestals (3 to 5 in a row):**
  - Arranged cleanly from **shortest on the left to tallest on the right** along the wooden shelf ledge.
  - Pedestal heights step up clearly (`24pt`, `36pt`, `48pt`, `60pt`, `72pt` on iPhone; scaled proportionately on iPad) with warm `surfaceTile` / `surfaceSubtle` carved-wood grain bands and `2pt` `inkPrimary` rounded outlines.
  - **Early Rounds (Rounds 1–3):** Subtle, static faint dashed silhouettes (`borderHairline` / `inkMuted` at `35%` opacity, `1.5pt` dashed outline) sit directly above each pedestal matching the exact shape and size of the object that belongs there.
  - **Later Rounds (Rounds 4–5):** Silhouettes are omitted so the child seriates purely by comparing pedestal heights and object sizes.
- **Lower Stage — Scattered Wooden Toy Tray:**
  - Positioned cleanly below the shelf (`>= 24pt` clear gap, comfortably above the bottom home indicator), a wide warm wooden tray (`surfaceSubtle` with `1pt` `borderHairline`) holds **3 to 5 matching objects** of clearly graduated sizes in a **deterministic scrambled order** (never already sorted left-to-right).
  - Every object exposes a generous **`>= 64pt × 64pt` (iPhone) / `>= 72pt × 72pt` (iPad)** touch target even for the smallest size (`smallest` visual height `~44pt` padded to `>= 64pt` hit area).

### 3.2 Three Multi-Step Physical Cause-and-Effect Loops

#### Loop 1 — Drag, Snap, Soft Wobble & Swap (Core Seriation Loop)
1. **Pick Up & Drag:**
   - Touching any object in the lower tray or any unlocked/misplaced object on a pedestal lifts it calmly (`scale 1.06`, `<= 6%` contact shadow, `.woodblockTap` + `.soft` haptic `0.5`).
   - As the dragged object enters the **generous `>= 44pt` magnetic snap radius** of any pedestal drop zone, that pedestal's top rim softly highlights in `inkSecondary` (`200ms easeOut`; shifting to `feedbackGentle` on snap if correct).
   - **Tap-to-Place Accessibility Fallback:** Tapping an object in the lower tray smoothly glides it (`340ms easeInOut`) to the leftmost empty pedestal; tapping a misplaced object on a pedestal gently returns it to its open tray slot (`340ms easeInOut`).
2. **Right-Sized Pedestal Drop (`object.sizeRank == pedestal.sizeRank`):**
   - Snaps cleanly onto the pedestal (`300ms easeInOut`, `dampingFraction: 0.88`) with a brief `feedbackGentle` rim glow (`300ms`), `.matchSnap` + that pedestal's **ascending xylophone/marimba note** (`C4`, `D4`, `E4`, `G4`, or `A4` from left to right) + `.soft` haptic (`0.6`).
   - Once correctly placed, the object sits securely and calmly (tapping it later plays its xylophone note with a gentle `4pt` hop).
3. **Wrong-Sized Pedestal Drop (`object.sizeRank != pedestal.sizeRank` — Zero Fail State):**
   - Lands on the pedestal with a **soft damped wobble** (`±4°` gentle horizontal tilt, `350ms easeInOut`, `dampingFraction: 0.88`, `.gentleGlideBack` + `.soft` haptic `0.5`, zero buzzer, zero red X).
   - The object remains **unlocked and movable**:
     - The toddler can drag it directly to another pedestal (or back to the tray).
     - **Direct Swap (Misplaced Pedestals Only):** If the toddler drags another object onto an occupied **wrongly placed** pedestal, the two objects **smoothly swap places** (`350ms easeInOut`)—the incoming object evaluates against the pedestal (snapping with xylophone note if right, or wobbling softly if wrong), while the displaced object glides calmly to the incoming object's previous tray slot or pedestal! Dropping an object onto an already **correctly placed (locked)** pedestal gently glides the incoming object back to its origin (`350ms easeInOut`, zero penalty) so correct matches are never undone accidentally.
4. **Released Outside All Pedestals:**
   - Glides gently back to its previous position (`350ms easeInOut`, zero sound penalty).

#### Loop 2 — Ascending Scale Payoff, Sequential Hop & Calm Sunbeam (Goal & Payoff)
When all 3–5 objects stand in order on their matching pedestals (`allMatched == true`):
1. **Sequential Ascending Xylophone Scale & Hop (`0ms–1150ms`):**
   - Plays `.boardCompleteChime` softly at completion lock, then steps left-to-right across pedestals `0 ..< count` (`160ms–200ms` stagger so even 5 items finish strictly `<= 1.2s`):
     - Each object performs one **gentle damped hop** (`6pt` vertical lift, `dampingFraction: 0.88`; soft opacity pulse in Reduce Motion) while playing its **ascending pentatonic xylophone note** (`C4 → D4 → E4 → G4 → A4`).
2. **Calm Golden Sunbeam & Blossom Motes (Zero Confetti):**
   - A soft warm golden sunbeam arch (`accentOchreTint` @ `30%` opacity) fades in behind the lineup (`450ms easeInOut`), and 4 quiet matte-linen blossom/leaf circles (`surfaceTile` & `accentOchre` @ `50%` opacity) drift gently `12pt` upward and fade cleanly to rest—**100% static within `<= 1.2s`**, zero confetti, zero strobing.
3. **Child-Paced "Next Lineup" Button:**
   - **Zero auto-advancing timer.** A chunky painted-wood forward-arrow button (`>= 76pt × 76pt` iPhone / `>= 88pt × 88pt` iPad) fades in calmly (`350ms easeInOut`) in the lower tray zone alongside a quiet **5-dot round indicator** (`• ○ ○ ○ ○`, zero text).

#### Loop 3 — Xylophone Replay & Toy Set Variety (Layered Discovery)
- **Tap Any Correctly Placed Object:** Plays that pedestal's pitched pentatonic xylophone note (`C4`–`A4`) with a single gentle `4pt` hop (`300ms`, `dampingFraction: 0.88`), letting the child play the ascending/descending wooden xylophone scale at their own pace.
- **Tap Completed Lineup Replay (Post-Completion):** Tapping any placed object after completion replays its single note; tapping a full-size wooden **Replay Scale** button (`>= 64pt × 64pt` iPhone / `>= 72pt × 72pt` iPad, spaced `>= 20pt` from the **Next Lineup** button) replays the gentle left-to-right ascending hop & scale (`<= 1.2s` then static).

### 3.3 Five Curated Rounds (3–5 Items, 3 Distinct Montessori Toy Sets)

| Round | Item Count | Montessori Toy Set | Faint Silhouettes | Xylophone Scale Notes |
| :---: | :---: | :--- | :---: | :--- |
| **1** | **3** | **Wooden Nesting Dolls** (Warm Terracotta, Muted Ochre, Dusty Sky shawls) | **Yes** | `C4 – D4 – E4` |
| **2** | **3** | **Carved Pine Trees** (Soft Sage tiered boughs, natural wood trunks) | **Yes** | `C4 – D4 – E4` |
| **3** | **4** | **Turned Wooden Bowls** (Muted Ochre, Warm Terracotta, Soft Sage, Dusty Sky rims) | **Yes** | `C4 – D4 – E4 – G4` |
| **4** | **4** | **Wooden Nesting Dolls** (4 graduated sizes) | **No** | `C4 – D4 – E4 – G4` |
| **5** | **5** | **Carved Pine Trees** (5 graduated sizes) | **No** | `C4 – D4 – E4 – G4 – A4` |

After Round 5, tapping Next Lineup cycles smoothly back to Round 1 (`1 → 2 → 3 → 4 → 5 → 1`).

---

## 4. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

All visuals use **matte painted-wood organic `Path` curves** (`cornerRadius >= 6pt`, zero sharp spikes, zero glossy gradients, `HSB S <= 45%`, `>= 3.0:1` non-text contrast in both Daylight Calm and Dim Airplane Cabin modes).

| Element | Mandatory Visual Landmarks (`Path` Blueprint) | Palette Tokens |
| :--- | :--- | :--- |
| **Stepped Wooden Pedestals** | Clean rounded-top wooden block pedestals (`6pt` corner radius) with a flat top landing lip, subtle horizontal wood-grain groove, and stepped heights from left (shortest) to right (tallest). | `surfaceTile` / `surfaceSubtle` fill, `2pt` `inkPrimary` rounded stroke, `feedbackGentle` rim on snap. |
| **Wooden Nesting Dolls (Matryoshka)** | Classic hourglass-pear silhouette: rounded headscarf hood framing a calm natural-wood (`surfaceTile`) oval face with tiny dot eyes and gentle curved smile, flowing painted shawl/apron body (`accentTerracotta`, `accentOchre`, `accentDustySky`, `accentSage`, `accentSoftPlum`), and a subtle painted wooden belly band/flower dot. | `tokens.json` accents + `surfaceTile` face + `2pt–2.5pt` `inkPrimary` stroke. |
| **Carved Wooden Pine Trees** | Three stacked rounded-lobe evergreen bough tiers (softly curved scallops, never sharp triangles) atop a sturdy rounded wooden trunk cylinder with a small base notch. | `accentSage` / `accentSageTint` boughs + `surfaceSubtle` / `inkSecondary` trunk + `2pt–2.5pt` `inkPrimary` stroke. |
| **Turned Wooden Bowls** | Wide, warm curved-profile lathe-turned bowl with a thicker rounded rim band, softly tapered curved belly, and flat footed base ring—graduated clearly in both width and height. | `tokens.json` accents (`accentOchre`, `accentTerracotta`, `accentSage`, `accentDustySky`) + `surfaceTile` interior rim + `2pt–2.5pt` `inkPrimary` stroke. |
| **Faint Silhouettes (Rounds 1–3)** | Exact scaled outline of the target toy (`1.5pt` dashed `inkMuted` @ `38%` opacity) resting directly atop each pedestal. | `inkMuted` @ `38%` opacity. |

---

## 5. Adaptive Layout & Airplane Cabin Ergonomics

| Posture | Layout & Reach Design |
| :--- | :--- |
| **iPhone Portrait** | **Top Safe Zone:** `>= 64pt` clearance below safe area (clear of top-leading `600ms` hold Back-to-Tiles button and top-center T-2m wind-down moon). **Mid Stage (Pedestal Shelf):** Full-width shelf (`16pt–20pt` outer margins). For **3–4 pedestals** (Rounds 1–4), all pedestals sit in a single horizontal row with **`>= 16pt` gaps** and **`>= 64pt × 64pt`** non-overlapping hit/drop targets. For **5 pedestals** (Round 5), pedestals arrange into a clean **2-row staggered wooden shelf** (top shelf: pedestals 1–3 left-to-right; lower shelf: pedestals 4–5 left-to-right) so every pedestal maintains **`>= 64pt × 64pt`** non-overlapping hit targets and **`>= 16pt`** spacing even on `375pt` iPhone SE widths. **Lower Stage (Tray):** Centered wooden tray (`>= 24pt` below shelf) holding 3–5 scattered objects (`>= 64pt × 64pt` touch targets, `>= 16pt` spacing, wrapped cleanly into a 2-row staggered tray for 4–5 items). |
| **iPhone Landscape** | Wide scenic shelf across upper-center keeping clear of the top-leading **`80pt × 80pt`** Back-to-Tiles safe zone and horizontal safe-area insets; lower tray centered directly beneath with short, effortless vertical drag paths (`<= 120pt`). |
| **iPad Portrait & iPad Landscape (Primary Tray-Table Posture)** | Centered Montessori stage capped at **`<= 960pt` max width**: generous pedestals and `64pt–140pt` tall toys with `>= 72pt × 72pt` minimum touch targets (`80pt–96pt` recommended) and `>= 20pt` spacing. |
| **Daylight Calm & Dim Airplane Cabin** | Automatically follows iOS `ColorScheme` via `CoreDesignSystem` tokens (`Warm Oat / Cream Ochre` in Light; `Charcoal-Taupe / Dark Ochre` in Dark). Zero `#FFFFFF`, zero `#000000`, `HSB S <= 45%`, `>= 3.0:1` silhouette contrast in both modes. |
| **Reduce Motion Support** | When `@Environment(\.accessibilityReduceMotion)` is enabled: snaps, gentle wobbles, swaps, sequential hops, and sunbeam fades convert to calm **`250ms` opacity/state cross-dissolves** (zero spatial bounces or wobbles). |

---

## 6. Offline, Audio & Lifecycle Requirements

- **100% Offline & Zero External Dependencies:** Pure SwiftUI + `CoreDesignSystem` + `MiniGameKit` inside `ios/Packages/Games/SizeLineup`. Zero network calls, zero remote URLs, zero third-party SDKs, zero extra permissions, and **zero modifications required to `MiniGameKit`**.
- **Audio Contract (`CalmAudioService` & Existing `CalmAcousticCue`):**
  - **Ascending Xylophone Scale (Existing Cues):** Pedestal 1 → `.marimbaC4`, Pedestal 2 → `.marimbaD4`, Pedestal 3 → `.marimbaE4`, Pedestal 4 → `.marimbaG4`, Pedestal 5 → `.marimbaA4`.
  - **Interaction & Payoff Cues (Existing Cues):** Pick-up → `.woodblockTap`; right-sized snap → `.matchSnap` + pedestal marimba note; wrong-sized wobble → `.gentleGlideBack`; completion → `.boardCompleteChime` + sequential ascending marimba notes (`C4 → D4 → E4 [→ G4 → A4]`).
  - Respects `MasterAudioMode` (`normalSoft`, `quiet`, `muted`), hardware Silent switch, and Bluetooth headphone unplug.
- **Haptics Contract (`CalmHapticService`):** Strictly `.soft` impact (`0.5` on pick-up / soft wobble / swap, `0.6` on right-sized snap, `0.7` on lineup completion). Zero `.heavy`, `.rigid`, or error buzzes.
- **Clean Lifecycle & Interruption Resilience (`MiniGameLifecycle`):**
  - Uses discrete SwiftUI state animations (`dampingFraction >= 0.85`, settling `<= 1.2s`) with **zero** `TimelineView`, `CADisplayLink`, or repeating `Timer` loops (`0%` idle CPU/GPU).
  - All async `Task`s (sequential ascending scale hop + sunbeam payoff) are stored and cancelled deterministically in `onPause()` and `onExit()`.
  - `onPause()` safely resets any active drag (`draggingItemID = nil`, `dragOffset = .zero`), returning a held object cleanly to its origin with zero stuck state.
  - `onExit()` cancels all tasks and calls `context.audio.stopAllForCurrentGame()`. Re-entering from the Home Grid starts cleanly at Round 1.

---

## 7. Testable Acceptance Criteria (`SL-1` – `SL-8`)

| ID | Criterion | Verification Method |
| :--- | :--- | :--- |
| **SL-1** | **Plug-and-Play Module Isolation & Registry:** Lives strictly in `ios/Packages/Games/SizeLineup` conforming to `MiniGameModule`, registered with 1 line in `GameRegistry.swift`, importing only `SwiftUI`, `CoreDesignSystem`, and `MiniGameKit` (zero sibling-game or `AppShell` imports, zero `MiniGameKit` edits required). | Build inspection + `Package.swift` / `GameRegistry.swift` audit. |
| **SL-2** | **Stepped Pedestals, Silhouettes & Scrambled Tray:** Renders 3–5 pedestals ordered shortest (left) to tallest (right), with faint dashed silhouettes on Rounds 1–3 and no silhouettes on Rounds 4–5, plus a deterministically scrambled lower tray of matching objects. | Unit tests for round setup & scrambled order + visual walkthrough. |
| **SL-3** | **Right-Sized Snap & Ascending Xylophone Notes:** Dragging an object onto its matching pedestal snaps it cleanly (`dampingFraction >= 0.85`), plays `.matchSnap` + its ascending marimba note (`C4`, `D4`, `E4`, `G4`, `A4`), and triggers `.soft` haptic (`0.6`). | Unit tests for placement evaluation + simulator walkthrough. |
| **SL-4** | **Wrong-Sized Soft Wobble & Swap/Move (Zero Fail State):** Dropping an object onto the wrong pedestal triggers a soft damped wobble (`±4°`, `350ms`, `.gentleGlideBack`, zero buzzer/red X) and keeps it movable/swappable; dragging another object onto an occupied wrong pedestal cleanly swaps them. | Unit tests for swap & move state transitions + UI walkthrough. |
| **SL-5** | **Ascending Scale Sequential Hop & Calm Sunbeam Payoff (Zero Confetti):** Once all items stand in order smallest-to-biggest, plays the full ascending xylophone scale as each object hops in sequence (`<= 1.2s`), paired with a calm golden sunbeam arch & soft blossom motes—zero confetti, zero strobing, zero auto-advance. | End-to-end completion walkthrough across Rounds 1–5 + static-idle check. |
| **SL-6** | **Unmistakable Organic `Path` Art & Dual-Mode Palette:** Nesting dolls, pine trees, wooden bowls, and stepped pedestals render via organic `Path` curves with `>= 3.0:1` non-text contrast in Daylight Calm (Light) and Dim Airplane Cabin (Dark) modes, zero `#FFFFFF`/`#000000`, and `HSB S <= 45%`. | Visual & token audit in Light and Dark modes (iPhone + iPad). |
| **SL-7** | **100% Mute Parity, Ergonomics & Reduce Motion:** Full game is 100% playable when Muted. All interactive targets meet `>= 64pt` (iPhone) / `>= 72pt` (iPad), clear of top-leading Back button and top-center T-2m moon. Reduce Motion converts spatial hops/wobbles to `250ms` cross-dissolves. | Mute walkthrough + multi-posture layout & Reduce Motion verification. |
| **SL-8** | **100% Offline, Interruption Resilience & Zero Anti-Patterns:** Cold launch in Airplane Mode succeeds with zero network calls; mid-drag interruption safely restores the held object; `onExit()` cancels tasks and silences audio immediately; zero timers, scores, streaks, or text dependencies exist. | Airplane Mode test, interruption test, unit tests, and Bharat's read-only audit. |
