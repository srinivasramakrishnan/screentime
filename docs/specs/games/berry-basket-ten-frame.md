# Mini-Game Spec: Berry Basket Ten-Frame (`berry-basket-ten-frame`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 4+ — On-Demand Plug-and-Play Game Expansion (Game #6)  
**Status:** Built & Verified (Stage 4+ — All Pre-Build & Post-Build Gates Passed)  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `berry-basket-ten-frame` |
| **Swift Package / Module** | `ios/Packages/Games/BerryBasketTenFrame` (`BerryBasketTenFrameModule`) |
| **Tile Title (Child / Accessibility)** | `Berry Basket` (2 words, 12 chars; Parent Panel displays *Berry Basket Ten-Frame*; 100% wordless-playable) |
| **Parent-Facing Description** | *A cozy woodland ten-frame tray where toddlers pluck strawberries from a leafy bush to feed a hungry animal friend, building early counting and 5- and 10-frame number sense.* |
| **Developmental Domains (Age 3)** | `earlyCounting`, `spatialAndFineMotor`, `causeAndEffect`, `calmImagination` |
| **Tile Accent Token** | `accentTerracotta` / `accentTerracottaTint` (Warm Terracotta / Blush Clay in Light; Muted Clay / Warm Umber in Dark) |
| **Calm Tile Artwork** | Single iconic carved-wood berry basket/tray holding three plump storybook strawberries (warm terracotta bodies with uniform `2.5pt` `inkPrimary` outline, sage leaf caps, ochre seeds) nestled softly on a blush-clay/warm-umber tile wash (zero extra animals, numerals, or busy bush clutter; centered in safe box, `>= 20pt` inset, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Large target numeral paired with 1-to-1 subitizing berry-pips in the animal's wooden speech bubble, high-contrast active target bowls vs. flat inactive structural indents, slot illumination (`feedbackGentle`) on snap, calm grouped pip-glow on tapping the animal, animated crunchy munching with happy curved eyes (`◡ ◡`), and calm floating berry-blossom petals work 100% without sound. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#5`. |

---

## 2. CalmPlay Guardrail Alignment (Prompt-to-Montessori Translation)

To faithfully deliver every tactile beat of **Berry Basket Ten-Frame** while strictly obeying `AGENTS.md` and Ellie's Design System (`docs/design/design-system.md`), three prompt details are intentionally crafted for age-3 nervous-system calm:

1. **Calm Woodland Blossom Drift (Replaces Confetti Pops):** Because `AGENTS.md` §2 and Ellie's Design Gate strictly ban confetti explosions and particle bursts, filling the target count rewards the child with a warmer, storybook celebration: the hungry animal cheers with a gentle damped nod (`dampingFraction: 0.88`), munches the berries with crunchy sound effects, closes its eyes in a cozy smile (`◡ ◡`), and **5 soft matte berry-blossom petals** (`surfaceTile` / `accentTerracottaTint` / `accentOchreTint`) drift gently upward `24pt–36pt` and fade out over `700ms`—coming to **100% static rest within `<= 1.2s`** (replaced by a single `250ms` soft glow cross-dissolve under Reduce Motion).
2. **Storybook Berry Palette (Replaces Neon Red):** "Bright strawberries" are rendered in Ellie's warm, matte **Warm Terracotta / Muted Clay** (`accentTerracotta`, HSB S `40.2% <= 45%`) with a uniform **`2.5pt` `inkPrimary`** outline, **Soft Sage** (`accentSage`) calyx leaves, and **Muted Ochre** (`accentOchreTint` / `surfaceTile`) seeds—seated visually over **`accentSageTint` (Light) / `Deep Moss` (Dark)** leaf highlights inside the bush so every berry maintains `>= 3.0:1` non-text silhouette contrast in both Daylight Calm and Dim Airplane Cabin modes with zero `#FF0000` glare.
3. **Harmonic Pentatonic Counting + Optional Voice Hook (100% Offline, Zero Robotic TTS):** Every snapped berry plays an ascending warm pentatonic marimba counting tone (`1–5`: `C4–A4`; `6–10`: `C5–A5`, reusing `CalmAcousticSynthesizer`'s `0.22s` `renderMarimbaNote`, peak-normalized `<= -12 LUFS`) synced with the illuminated slot and target-bubble pip. The controller accepts an optional `resourceBundle: Bundle? = nil` parameter so future warm human voice clips (`count_1.caf` … `count_10.caf`) can drop in seamlessly via `CalmAudioService.playLocalSound` (without referencing an unbacked `Bundle.module` or shipping an empty `Resources` folder in v1).

---

## 3. Play Experience & Multi-Step Physical Loops

### 3.1 Scene Setup (100% Still Until Touched)
A quiet woodland clearing with 2–3 calm background layers (`canvasPrimary` soft paper sky, gentle rolling `accentSageTint` hill curve, warm `surfaceSubtle` mossy ground band):
- **Left Side — Hungry Woodland Animal & Target Number Bubble:**
  - Resting calmly on the left mossy meadow sits a painted wooden woodland friend (rotating across **5 distinct curated friends** over 6 rounds: **Warm Brown Bear**, **Woodland Bunny**, **Foraging Squirrel**, **Woodland Deer**, and **Little Fox Cub**), facing the berry tray with curious dot eyes and a gentle expectant expression (`>= 64pt` iPhone / `>= 72pt` iPad tap target).
  - Positioned cleanly **above the wooden berry tray** (linked toward the animal with a soft rounded pointer tail) sits a **large carved wooden target bubble** (`surfaceTile` fill, `2.5pt` `inkPrimary` border, `16pt` corner radius, generous width `>= 164pt` on iPhone Portrait) displaying:
    - A bold `SF Pro Rounded` target numeral (`2`, `3`, `5`, `6`, `8`, or `10`; `32pt–42pt`, `inkPrimary`), paired cleanly beside (or stacked above in narrow widths)
    - Matching **subitizing berry-pips** (`9pt–11pt` circles with `>= 4pt` spacing) arranged in canonical 5-frame (`1×5`) or 10-frame (`2×5`) rows—unfilled `borderHairline` outlines at start, filling one-by-one with `accentTerracotta` as berries land in the tray (100% non-reader & mute parity!).
- **Center Stage — Expandable Wooden 5-Frame / 2×5 10-Frame Tray:**
  - **Rounds 1–3 (5-Frame):** A chunky horizontal carved-wood tray (`accentOchre` frame, `surfaceSubtle` interior) containing **5 clearly structured circular slots** in a single `1×5` row.
  - **Rounds 4–6 (2×5 10-Frame Expansion):** The tray smoothly expands to **two stacked rows of 5 slots (`2×5 = 10` slots)** separated by a calm wooden mid-rail, letting the toddler visually discover "five on top, plus more on the bottom!"
  - **Unmistakable Active vs. Inactive Woodcraft Contrast (`< 1s` Visual Affordance):**
    - **Active target slots (`1…targetCount`)** are bright, deeply recessed **`surfaceTile` circular wooden bowls** with a crisp `2.5pt` `inkSecondary` rim and a clear carved strawberry imprint (`32%` opacity), immediately inviting berries inside.
    - **Inactive structural slots (`(targetCount+1)…frameCapacity`)** are **shallow, flat `surfaceSubtle` wood-grain indents** with a quiet `1pt` `borderHairline` ring and **zero berry imprint**—preserving the full 5-frame / 10-frame spatial model while making "how many bowls to fill" unmistakable in `< 1s`.
- **Right Side (Landscape / iPad) or Lower-Right Meadow Zone (iPhone Portrait) — Wild Strawberry Bush:**
  - A lush, rounded matte woodland bush (`accentSage` layered foliage silhouettes with generous `accentSageTint` leaf pillows behind each berry for `>= 3.0:1` contrast, plus 2–3 tiny matte `surfaceTile` strawberry flowers) holding **at most 6 plump, generously spaced ripe strawberries** at a time (4–6 berries on compact iPhone SE Landscape heights `< 400pt` so every target stays `>= 64pt` with `>= 16pt` spacing).
  - **Ergonomic Bush Replenishment (Zero Crowding on 10-Frame Rounds):** Whenever a plucked berry snaps into the tray during 6–10 rounds and more berries are still needed, a fresh ripe strawberry calmly blossoms onto a vacated leaf perch (`300ms easeInOut` opacity + subtle scale-in, strictly triggered by the child's drop—zero idle motion).

### 3.2 Three Multi-Step Physical Cause-and-Effect Loops

#### Loop 1 — Pluck, Drag, Magnetic Snap, Animal-Drop Assist & Count (Core Loop)
1. **Pluck & Drag (Dual-Mode Forgiving Input):**
   - **Primary (Forgiving Drag):** Touching any strawberry on the bush plucks it cleanly (`scale 1.08`, soft `<= 6%` contact shadow, `.leafRustle` + `.soft` haptic `0.5`).
   - **Tray-Wide Magnetic Snap (`>= 48pt` Radius):** Dropping a berry anywhere within `>= 48pt` of an empty active bowl—or anywhere over the wooden tray bounds—magnetically glides it into the **next empty active bowl** (strictly canonical left-to-right, top-to-bottom order) over `300ms easeInOut` (`dampingFraction: 0.88`).
   - **Hungry-Animal Drop Assist (Age-3 Instinct Support):** If the child drags a strawberry **directly onto the hungry woodland animal**, the animal gives a happy anticipation nod + soft greeting hum and **gently glides the berry into the next empty active bowl** (`320ms easeInOut`)—rewarding the child's natural feeding instinct instead of rejecting the berry!
   - **Missed Drop:** Dropping far outside both the tray and the animal gently glides the berry back onto its bush perch (`350ms easeInOut`, `.gentleGlideBack`, zero error/buzzer).
   - **Secondary (Tap-to-Pick Fallback for Age-3 Motor Support):** Tapping any strawberry on the bush glides it smoothly along a calm arc (`380ms easeInOut`) directly into the next empty active bowl.
2. **Slot Illumination & Ascending Count:**
   - As each strawberry lands (`filledCount = 1…targetCount`):
     - The bowl softly warms to `accentSageTint` with a `2.5pt` `feedbackGentle` rim.
     - The corresponding berry-pip in the target bubble above fills with warm `accentTerracotta`, giving immediate 1-to-1 visual counting feedback.
     - Plays `.matchSnap` layered with the **ascending pentatonic marimba counting tone** (`1 = marimbaC4`, `2 = marimbaD4`, `3 = marimbaE4`, `4 = marimbaG4`, `5 = marimbaA4`, `6 = marimbaC5`, `7 = marimbaD5`, `8 = marimbaE5`, `9 = marimbaG5`, `10 = marimbaA5`, or optional bundled `count_<N>.caf`) + `.soft` haptic (`0.6`).
     - The hungry animal's eyes shift calmly toward the tray and its ears perk slightly (`220ms easeOut`) in quiet anticipation.
3. **Joyful Recount Tap & Tray-Level LIFO Drag-Out (Zero Accidental Undos, Full `>= 64pt` Ergonomics):**
   - **Single Tap on Filled Tray Region (Unified `>= 64pt`-Tall Hit Zone):** Toddlers love poking placed berries to admire or count them—so tapping anywhere on the filled portion of the tray **never accidentally undoes a berry**! Instead, it plays the warm counting marimba tone for `filledCount` + a cozy `1.04` settle pulse (`200ms easeOut`) on the most recently placed berry.
   - **Drag Out from Filled Tray Region (Unified LIFO Put-Back):** Dragging out from the filled tray region (unified `>= 64pt`-tall hit zone—never requiring tiny `< 64pt` per-slot precision on iPhone Portrait) cleanly lifts the **most recently placed strawberry (LIFO)** and glides it back to an open perch on the bush (`350ms easeInOut`, `.woodblockTap`, `.soft` haptic `0.5`), preserving clean left-to-right ten-frame filling with zero mid-row holes.

#### Loop 2 — Target Fill, Crunchy Munch Payoff & Calm Blossom Drift
When `filledCount == targetCount`:
1. **Warm Basket Lock (`0ms–300ms`):**
   - Input on the bush and tray softly locks for the munching celebration so stray touches cannot interrupt the story.
   - The target bubble rim shifts to `feedbackGentle` with a single quiet `<= 15%` opacity halo pulse, playing `.boardCompleteChime` + `.soft` haptic (`0.7`).
2. **Animal Cheer & Crunchy Munch (`300ms–1050ms`):**
   - The woodland animal leans happily toward the tray (`dampingFraction: 0.88`), opens and closes its mouth in **2 calm munch beats** while the placed strawberries glide cleanly in a smooth wave toward the animal and vanish as eaten, accompanied by two warm **`.munchCrunch`** cues (`350ms` and `650ms`) + `.soft` haptic (`0.5`).
   - Upon finishing the last berry, the animal settles upright with happy curved eyes (`◡ ◡`), a soft rosy cheek blush (`accentTerracotta` @ `25%`), and plays its signature gentle sound (`bearHum`, `rabbitHop`, `squirrelChirp`, `deerChime`, or `foxYip`).
3. **Calm Woodland Blossom Drift (`450ms–1150ms` — Ellie-Safe Celebration):**
   - **5 matte storybook strawberry-blossom petals** (`surfaceTile` petals with tiny `accentOchre` centers, `12pt–16pt`) float gently upward `24pt–36pt` above the tray and animal and dissolve softly (`700ms easeOut`), coming to **100% static rest within `<= 1.2s`** total from lock. (Under Reduce Motion, collapses to a single `250ms` `feedbackGentle` opacity glow.)
4. **Child-Paced "Next Basket" Wooden Button:**
   - **Zero auto-advancing timer.** The full, happy animal rests calmly beside the clean wooden tray for as long as the child wants (tapping the happy animal gives a cozy `300ms` tummy-pat nod + its gentle sound).
   - A chunky **painted wooden forward-arrow toy button** (`>= 76pt × 76pt` iPhone / `>= 88pt × 88pt` iPad) fades in calmly (`350ms easeInOut`) in the bush zone alongside a quiet **6-dot round indicator** (`• • •  ○ ○ ○`, visually grouping the 5-frame trio and 10-frame trio with zero text).
   - Tapping Next Basket calmly cross-dissolves (`350ms easeInOut`) to the next round.

#### Loop 3 — Calm Grouped Target Replay & Tactile Bush Rustle (Layered Discovery)
- **Tap the Hungry Animal Anytime (Before Completion):**
  - Plays the animal's soft greeting (`bearHum`, `rabbitHop`, `squirrelChirp`, `deerChime`, or `foxYip`) and gives a gentle `300ms` nod toward the target bubble above the tray.
  - Triggers a **calm, age-3-paced target-count replay** (always finishing and settling completely still within `<= 1.15s`, zero rapid strobing):
    - **5-Frame Rounds (`N <= 5`):** Target bubble softly scales to `1.04` (`220ms`) and illuminates its `1…N` berry-pips sequentially at a calm **`180ms` cadence** (`<= 900ms` total) paired with ascending marimba tones (`C4…A4` or optional `count_<N>.caf`).
    - **10-Frame Rounds (`N > 5`):** Illuminates the **entire top row of 5 pips together as one calm unit (`250ms`)** with a warm soft two-note fifth (`marimbaC4` + `marimbaG4`), pauses `180ms`, then steps the **bottom-row remainder pips (`6…N`)** at a calm **`160ms` cadence** (`marimbaC5…marimbaA5`, total `<= 1.15s`), teaching the exact Montessori **"5 + more"** mental model!
    - Smoothly returns the pips to reflect `filledCount` upon completion. (Under Reduce Motion, pulses the bubble opacity softly once over `250ms`.)
- **Tap the Target Number Bubble:** Triggers the exact same calm target-count replay.
- **Tap the Bush Foliage (Outside Berries):** Gives the bush a gentle `220ms` `2°` leaf sway + `.leafRustle`, rewarding curious exploration without ever moving on its own.

### 3.3 Six Curated Rounds (5-Frame → 2×5 10-Frame Progression Across 5 Distinct Friends)
Starts with an immediately graspable **5-frame** (`2`, `3`, `5`) featuring Bear, Bunny, and Squirrel, then expands smoothly to the **2×5 10-frame** (`6`, `8`, `10`) introducing Woodland Deer and Little Fox Cub before Bear returns for the cozy `10`-berry finale:

| Round | Frame Layout | Target Count (`N`) | Woodland Animal | Animal Acoustic Cue | Pedagogical Milestone |
| :---: | :---: | :---: | :--- | :--- | :--- |
| **1** | **5-Frame (`1×5`)** | **2** | **Warm Brown Bear** | `bearHum` | Immediate subitizing (`2` of `5`) |
| **2** | **5-Frame (`1×5`)** | **3** | **Woodland Bunny** | `rabbitHop` | Counting to `3` with 2 flat inactive indents |
| **3** | **5-Frame (`1×5`)** | **5** | **Foraging Squirrel** | `squirrelChirp` | Filling a complete **5-frame**! |
| **4** | **10-Frame (`2×5`)** | **6** | **Woodland Deer** | `deerChime` | First **10-frame**: full top row of `5` + `1` more |
| **5** | **10-Frame (`2×5`)** | **8** | **Little Fox Cub** | `foxYip` | Top row of `5` + `3` on bottom row |
| **6** | **10-Frame (`2×5`)** | **10** | **Warm Brown Bear** | `bearHum` | Filling the entire **2×5 10-frame**! |

After Round 6, tapping Next Basket cycles smoothly back to Round 1 (`2 → 3 → 5 → 6 → 8 → 10 → 2`).

---

## 4. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

All visuals use **matte painted-wood organic `Path` curves** (`cornerRadius >= 6pt`, zero sharp spikes, zero glossy gradients, uniform **`2.5pt` `inkPrimary`** rounded strokes, `HSB S <= 45%`, `>= 3.0:1` non-text contrast in both Daylight Calm and Dim Airplane Cabin modes), implemented as **self-contained views inside `BerryBasketTenFrame`** (zero sibling-game imports).

| Element | Mandatory Visual Landmarks (`Path` Blueprint) | Palette Tokens |
| :--- | :--- | :--- |
| **Wild Strawberries** | Plump rounded heart/teardrop berry silhouette (`Path` bezier curves, never a plain circle), topped with a 5-point soft rounded **leafy green calyx crown** (`accentSage`) and short stem, speckled with 5–6 tiny matte **ovoid seeds** (`accentOchreTint` / `surfaceTile`). Uniform `2.5pt` `inkPrimary` stroke guarantees crisp `>= 3.0:1` separation on the bush and tray. | Berry body: `accentTerracotta` + `2.5pt` `inkPrimary` stroke; Calyx: `accentSage`; Seeds: `accentOchreTint` / `surfaceTile`. |
| **Strawberry Bush** | Layered 3-cloud organic scalloped woodland foliage silhouette (`accentSage` base + generous `accentSageTint` (Light) / `Deep Moss` (Dark) leaf pillows seated behind every berry perch for high contrast), accented by 2–3 tiny 5-petal matte strawberry blossoms (`surfaceTile` + `accentOchre` center). | `accentSage`, `accentSageTint`, `2.5pt` `inkPrimary` outline, `surfaceTile` blossoms. |
| **Wooden 5-Frame / 10-Frame Tray** | Hand-carved rounded rectangular beechwood tray (`cornerRadius 18pt`) with thick wooden outer walls (`accentOchre`, `2.5pt` `inkPrimary` stroke), recessed matte bed (`surfaceSubtle`), and a subtle horizontal divider rail in `2×5` mode. **Active target bowls (`1…targetCount`)** render as bright recessed `surfaceTile` circles with `2.5pt` `inkSecondary` rims and a clear `32%` carved berry imprint; **inactive structural slots (`targetCount+1…capacity`)** render as shallow flat `surfaceSubtle` indents with a quiet `1pt` `borderHairline` ring and **zero berry imprint**. Filled bowls warm to `accentSageTint` with a `2.5pt` `feedbackGentle` rim. | Frame: `accentOchre` + `2.5pt` `inkPrimary`; Active bowls: `surfaceTile` + `inkSecondary`; Inactive indents: `surfaceSubtle` + `borderHairline`; Filled ring: `feedbackGentle` + `accentSageTint`. |
| **Target Number Bubble** | Rounded wooden speech-bubble plaque (`surfaceTile`, `2.5pt` `inkPrimary` border, soft pointer tail angled toward the animal) combining a bold `SF Pro Rounded` numeral (`inkPrimary`) and a comfortably spaced `1×5` or `2×5` pip array (`9pt–11pt` circles, `>= 4pt` gaps) mirroring the tray below. | `surfaceTile`, `inkPrimary`, `accentTerracotta` (filled pips), `borderHairline` (empty pips), `feedbackGentle` (complete lock). |
| **Woodland Animals (5 Self-Contained Cast Members)** | Matte painted-wood organic `Path` silhouettes with uniform `2.5pt` `inkPrimary` strokes, calm dot eyes (`• •` waiting / `◡ ◡` happy munching), animated oval mouth during munching, and unmistakable landmarks: **Warm Brown Bear** (broad rounded dome head, twin semicircular top ears with inner recesses, light snout & oval nose, cozy round belly), **Woodland Bunny** (two tall gently curved upright ears with blush inner ears, round cheeks, fluffy cotton tail), **Foraging Squirrel** (large S-curve bushy tail rising behind back, pointed ears, cheek tufts), **Woodland Deer** (graceful long neck, slender rounded antlers, large leaf-shaped ears, speckled fawn back with `surfaceTile` spots), **Little Fox Cub** (tall triangular pointed ears, warm linen `surfaceTile` cheek bib, bushy tail with `surfaceTile` tip—never `#FFFFFF`). | Strictly `tokens.json` tokens (`accentOchre`, `accentTerracotta`, `surfaceTile`, `surfaceSubtle`, `inkPrimary`, `inkSecondary`); zero `#FFFFFF` / `#000000`. |
| **Calm Woodland Blossom Petals (Celebration)** | 5 tiny rounded 5-petal matte berry blossoms (`12pt–16pt`) drifting gently upward and fading out (`700ms easeOut`)—zero neon confetti, zero starbursts. | `surfaceTile`, `accentTerracottaTint`, `accentOchre` center dot. |

---

## 5. Adaptive Layout & Airplane Cabin Ergonomics

Wrapped in `MiniGameStageContainer` from `MiniGameKit` (zero hardcoded screen widths; `>= 64pt` top clearance below safe area so top-leading Back-to-Tiles hold button and top-center `T-2m` moon never overlap).

| Posture | Layout & Reach Design |
| :--- | :--- |
| **iPhone Portrait** | **Upper-Mid Band:** Woodland animal on the left (`~100pt` wide, `>= 64pt` tap target) beside the generous **Target Number Bubble** (`>= 164pt` wide, numeral + spaced `1×5`/`2×5` pips). **Center Stage:** Full-width carved wooden **5-Frame (`1×5`)** or **10-Frame (`2×5`)** tray (`~340pt–353pt` wide within `20pt` margins; unified tray-level `>= 64pt`-tall hit zone for magnetic drop, recount tap, and LIFO drag-off—never requiring tiny `< 64pt` per-slot precision!). **Lower Meadow Band:** Lush **Strawberry Bush** cleanly above the bottom home indicator with **6 ripe strawberries** in a generous `2×3` staggered cluster (`>= 64pt × 64pt` hit targets, `>= 16pt` spacing). On completion, the bush softly steps back and the chunky wooden **Next Basket** button (`>= 76pt × 76pt`) fades into the lower zone. |
| **iPhone Landscape** | **Left-to-Right Storybook Stage (Matches Prompt 1:1):** Hungry animal on the **left** (`~104pt` wide), **Target Number Bubble** centered directly above the **5-Frame / 10-Frame tray** in the **center**, and the **Strawberry Bush** on the **right** (`>= 64pt` hit targets, `>= 16pt` spacing; smoothly displaying `4` berries in a `2×2` cluster on compact `< 400pt` heights like iPhone SE Landscape and `6` berries on taller screens, replenishing cleanly on drop), keeping drag paths short (`<= 160pt`) and respecting horizontal safe-area insets. |
| **iPad Portrait & iPad Landscape (Primary Tray-Table Posture)** | Centered Montessori wooden play stage capped at **`<= 960pt` max width**: generous left-to-right stage with large woodland animal (`~160pt–190pt`), crisp `>= 88pt`-tall Target Bubble above a spacious **5-Frame / 10-Frame tray** (`~72pt–84pt` visual slots, unified `>= 72pt`-tall hit zone), and lush right-side (or lower-right in Portrait) **Strawberry Bush** with **`>= 76pt × 76pt` hit targets** (`>= 20pt` spacing) raised cleanly above the bottom bezel for resting toddler wrists. Next Basket wooden button `>= 88pt × 88pt`. |
| **Daylight Calm & Dim Airplane Cabin** | Automatically follows iOS `ColorScheme` via `CoreDesignSystem` tokens (`Warm Oat / Blush Clay / Soft Sage` in Light; `Charcoal-Taupe / Warm Umber / Deep Moss` in Dark). Zero `#FFFFFF`, zero `#000000`, `HSB S <= 45%`, `>= 3.0:1` silhouette contrast in both modes. |
| **Reduce Motion Support** | When `@Environment(\.accessibilityReduceMotion)` is enabled: berry drags/taps, slot lights, munching sequence, blossom celebration, and round transitions convert to calm **`250ms` opacity/state cross-dissolves** without floating petal trajectories or bounce motion. |

---

## 6. Offline, Audio & Lifecycle Requirements

- **100% Offline & Zero External Dependencies:** Pure SwiftUI + `CoreDesignSystem` + `MiniGameKit` inside `ios/Packages/Games/BerryBasketTenFrame`. Zero network calls, zero remote URLs, zero third-party SDKs, zero extra permissions.
- **Audio Contract (`CalmAudioService` & `CalmAcousticCue`):**
  - Extends `CalmAcousticCue` (`MiniGameKit`) and `CalmAcousticSynthesizer.swift` with **5 upper-octave pentatonic marimba cues** (`.marimbaC5` `523.25 Hz`, `.marimbaD5` `587.33 Hz`, `.marimbaE5` `659.25 Hz`, `.marimbaG5` `783.99 Hz`, `.marimbaA5` `880.00 Hz`) routed directly through the existing `0.22s` `renderMarimbaNote(frequency:)` helper (peak-normalized `<= -12 LUFS`, lazily cached) so counts `1–10` form a timbrally seamless two-octave pentatonic scale.
  - Reuses existing offline cues: `.leafRustle` (bush pluck & foliage tap), `.matchSnap` (magnetic slot snap), `.woodblockTap` (LIFO berry put-back), `.gentleGlideBack` (missed drop return), `.munchCrunch` (animal munching payoff), `.boardCompleteChime` (basket complete), and `.bearHum`, `.rabbitHop`, `.squirrelChirp`, `.deerChime`, `.foxYip` (all 5 woodland friends).
  - Injects an optional `resourceBundle: Bundle? = nil` on the controller so future warm spoken counting files (`count_1.caf` … `count_10.caf`) work via `resourceBundle?.url(forResource:withExtension:)` without referencing an unbacked `Bundle.module` or shipping an empty `Resources` folder in v1.
  - Respects `MasterAudioMode` (`normalSoft`, `quiet`, `muted`), hardware Silent switch, and Bluetooth headphone unplug.
- **Haptics Contract (`CalmHapticService`):** Strictly `.soft` impact (`0.5` on pluck/put-back/munch, `0.6` on magnetic slot snap, `0.7` on target fill). Zero `.heavy`, `.rigid`, or error buzzes.
- **Clean Lifecycle & Interruption Resilience (`MiniGameLifecycle`):**
  - Discrete SwiftUI state animations (`dampingFraction >= 0.85`, settling `<= 0.8s` / `<= 1.2s`) with **zero** `TimelineView`, `CADisplayLink`, or repeating `Timer` loops (`0%` idle CPU/GPU).
  - All async `Task`s (target-count pip-replay sequence, munching & blossom completion sequence) are tracked and cancelled deterministically in both `onPause()` and `onExit()`.
  - `onPause()` safely cancels any active drag (`draggingBerryID = nil`, `dragOffset = .zero`), returning a held strawberry cleanly to its bush perch with zero stuck drag state.
  - `onExit()` cancels all tasks and calls `context.audio.stopAllForCurrentGame()`. Re-entering from the Home Grid starts cleanly at Round 1 (5-frame, target `2`, Bear).

---

## 7. Testable Acceptance Criteria (`BBT-1` – `BBT-8`)

| ID | Criterion | Verification Method |
| :--- | :--- | :--- |
| **BBT-1** | **Plug-and-Play Module Isolation & Registry:** Lives strictly in `ios/Packages/Games/BerryBasketTenFrame` conforming to `MiniGameModule`, registered with 1 line in `GameRegistry.swift`, importing only `SwiftUI`, `CoreDesignSystem`, and `MiniGameKit` (zero sibling-game or `AppShell` imports). Updates `AppShellUnitTests` cue count (`31 -> 36`) and registry expectations (`4 -> 5`). | Build inspection + `Package.swift` / `GameRegistry.swift` audit + `AppShellUnitTests`. |
| **BBT-2** | **Forgiving Drag, Magnetic Snap, Animal-Drop Assist & Tap-to-Pick:** Dragging a strawberry from the bush and releasing within `>= 48pt` of an empty bowl, over the tray, **or directly onto the hungry animal** smoothly glides it into the next empty active bowl (`300ms easeInOut`), warms the bowl to `feedbackGentle`, fills the matching target-bubble pip, and plays the ascending pentatonic count tone (`1–10`). Dropping far outside glides the berry back (`350ms`). Tap-to-pick fallback works identically. | Unit tests for state machine, snap & animal-drop assist + simulator walkthrough. |
| **BBT-3** | **Joyful Recount Tap, LIFO Drag-Out & 5→10-Frame Progression:** Tapping the filled tray region plays a warm recount pulse + tone (never accidentally undoing); dragging out from the unified `>= 64pt`-tall tray region cleanly returns the topmost berry (LIFO) to the bush. Rounds 1–3 display a `1×5` 5-frame (`targets: 2, 3, 5`) with high-contrast active bowls vs. flat inactive indents; Rounds 4–6 expand to a `2×5` 10-frame (`targets: 6, 8, 10`) across 5 distinct woodland friends, cycling back to Round 1 after Round 6. | Unit tests for recount, LIFO removal, round configs & replenishment + multi-round walkthrough. |
| **BBT-4** | **Crunchy Munch Payoff & Calm Blossom Drift (Zero Confetti):** Filling `filledCount == targetCount` locks input, plays `.boardCompleteChime`, animates the animal cheering and munching the berries with `.munchCrunch` cues, floats 5 matte storybook blossom petals softly (`700ms`), and settles to **100% static rest within `<= 1.2s`**. Zero confetti explosions, zero flashing, zero auto-advance; child advances via the chunky wooden **Next Basket** button (`>= 76pt` iPhone / `>= 88pt` iPad). | End-to-end completion walkthrough across 5-frame and 10-frame rounds + static-idle check. |
| **BBT-5** | **Calm Grouped Tap-Animal & Tap-Bubble Target Replay:** Tapping the hungry animal (or target number bubble) anytime before completion plays the animal's soft cue, nods toward the bubble, and replays the target pips calmly (`180ms` sequential for `N <= 5`; top row of 5 illuminated together `250ms` + `180ms` pause + `160ms` bottom-row remainder steps for `N > 5`, always `<= 1.15s` then static). Tapping the happy animal after munching gives a calm nod + sound. | Interactive walkthrough + unit tests for grouped replay state & cancellation. |
| **BBT-6** | **Unmistakable Organic `Path` Art & Dual-Mode Palette:** Strawberries (heart silhouette, sage calyx, seeds, uniform `2.5pt` `inkPrimary` stroke over `accentSageTint` leaf pillows), leafy bush, carved wooden 5-/10-frame tray, target bubble, and all 5 woodland animals render via organic `Path` curves with `>= 3.0:1` non-text contrast in both Daylight Calm (Light) and Dim Airplane Cabin (Dark) modes, zero `#FFFFFF`/`#000000`, and `HSB S <= 45%`. | Visual & token audit in Light and Dark modes (iPhone + iPad). |
| **BBT-7** | **100% Mute Parity, Ergonomics & Reduce Motion:** Full game is 100% clear and satisfying when Muted (or Silent switch ON). All interactive targets meet `>= 64pt` (iPhone) / `>= 72pt` (iPad) with `>= 16pt`/`20pt` spacing (including compact iPhone SE Landscape bush layout), clear of top-leading Back button and top-center `T-2m` moon. Reduce Motion converts spatial arcs and blossom drift to `250ms` cross-dissolves. | Mute walkthrough + multi-posture layout & Reduce Motion verification. |
| **BBT-8** | **100% Offline, Interruption Resilience & Zero Anti-Patterns:** Cold launch in Airplane Mode succeeds with zero network calls; mid-drag interruption safely restores the held strawberry; `onPause()`/`onExit()` cancel all tasks and silence audio immediately; zero timers, scores, streaks, or text dependencies exist. | Airplane Mode test, interruption test, unit tests, and Bharat's read-only audit. |
