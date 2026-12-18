# Stage 3 Animal Trio — Visual & Interaction Guardrails

**Owner:** Ellie (`designer-ellie` — Product Designer & Low-Stimulation Steward)  
**Handoff To:** Jessica (`ios-jessica`) · Veena (`qa-veena`) · Ram (`architect-ram`)  
**Scope:** **1. Quiet Farm** (`quiet-farm`), **2. Forest Friends** (`forest-friends`), **3. Meadow Animal Sorter** (`meadow-animal-sorter`)  
**Token Source of Truth:** [`design/tokens/tokens.json`](../../tokens/tokens.json) (`v1.1.0`) & [`docs/design/design-system.md`](../../../docs/design/design-system.md)  
**Visual World:** Matte painted wooden toys & tactile cut-paper picture book — 100% local SwiftUI / `Canvas` / vector artwork, zero external URLs, zero raw ad-hoc hexes outside `CoreDesignSystem.CalmColors`.

---

## 1. Unified Palette Mapping (`CoreDesignSystem.CalmColors`)

All three Stage 3 mini-games must consume **only** semantic tokens from `CoreDesignSystem.CalmColors` (zero hardcoded `#FFFFFF`, `#000000`, or ungrounded hexes). Every token automatically adapts between **Daylight Calm (Light)** and **Dim Airplane Cabin (Dark)** while enforcing Ellie's guardrails:
- Neutrals: **HSB Saturation `<= 18%`**
- Accents & illustrations: **HSB Saturation `<= 45%`**, **HSL Saturation `<= 40%`**
- Anti-glare luminance band: **Light `L_rel <= 0.90`**, **Dark `L_rel >= 0.015`**, **Dark ink `L_rel <= 0.75`**
- Interactive animal & habitat silhouettes: **`>= 3.0:1` WCAG AA Non-Text contrast** against their immediate backdrop in **both** Light and Dark modes.

### 1.1 Critical Dark Mode Rule: `CalmColors.illustrationCream`
Never use `CalmColors.surfaceTile.color` (`#F7F3EB` Light / `#302C28` Dark) for light animal fur, wool, bellies, cheeks, or barn trim — in Dark Mode `#302C28` collapses into `#2C362E` / `#24211E` backdrops (`< 1.3:1` contrast).

Instead, **always use `CalmColors.illustrationCream`** (`#F7F3EB` Light / `#E6DFD3` Dark) for:
- Sheep wool, lamb fleece, cow base coat, chicken highlights, barn door trim
- Fox cheeks, chest bib & tail tip; owl belly & facial disc; rabbit fur; deer spots
- Guaranteed contrast in Dark Mode: **`>= 9.4:1`** against all dark tinted backdrops (`accentSageTint` `#2C362E`, `accentDustySkyTint` `#2A343B`, `accentTerracottaTint` `#3D2E29`, `accentOchreTint` `#3B3427`) while staying under the anti-glare Dark Mode ceiling (`L_rel = 0.743 <= 0.75`).

For animal dot eyes, noses, and calm curved smiles rendered **on top of** `CalmColors.illustrationCream` or mid-tone wood fills, use **`CalmColors.inkPrimary.lightColor` (`#38332E` Warm Espresso)** in **both** Light and Dark modes so faces remain warm, readable, and never invert to glowing white dots (`#38332E` on `#E6DFD3` = `9.33:1`).

### 1.2 Per-Game Token Assignments

| Surface / Subject | `CalmColors` Token | Light (Daylight Calm) | Dark (Dim Cabin) |
| :--- | :--- | :--- | :--- |
| **Shared Scene Canvas** | `CalmColors.canvasPrimary.color` | `#EFE9DD` | `#24211E` |
| **Shared Light Fur / Wool / Trim** | `CalmColors.illustrationCream` | `#F7F3EB` | `#E6DFD3` |
| **Shared Animal Eyes / Smiles** | `CalmColors.inkPrimary.lightColor` | `#38332E` | `#38332E` |
| **Shared Subtle Hairline / Tray Border** | `CalmColors.borderHairline.color` | `#D8CFC0` | `#47413B` |
| **Shared Gentle Glow / Match Confirm** | `CalmColors.feedbackGentle.color` (`<= 15%` opacity) | `#76947D` | `#82A189` |

#### Game 1: Quiet Farm (`quiet-farm`) — Tile Accent: `.terracotta`
- **Background Layers (max 3):**
  1. Soft Sky Wash (`top 38%`): `CalmColors.accentDustySkyTint.color` (`#DCE5EB` / `#2A343B`)
  2. Distant Rolling Hill: `CalmColors.accentSageTint.color` (`#DDE6DF` / `#2C362E`)
  3. Foreground Pasture: `CalmColors.accentSage.color` at `22%` opacity over `CalmColors.canvasPrimary.color` (or solid `CalmColors.surfaceSubtle.color` `#E4DCCE` / `#3B3631` dirt farmyard path)
- **Subjects:**
  - **Wooden Barn + Peek-a-Boo Double Doors:** `CalmColors.accentTerracotta.color` (`#B8806E` / `#C28B79`), roof & interior recess `CalmColors.inkSecondary.lightColor` (`#635B52`) / `CalmColors.surfaceSubtle.darkColor` (`#3B3631`), trim `CalmColors.illustrationCream`.
  - **Sheep:** `CalmColors.illustrationCream` scalloped wool, `CalmColors.inkSecondary.lightColor` (`#635B52`) face & hooves (on Dark backdrops, outline or halo wool cleanly so face reads inside cream fleece).
  - **Cow:** `CalmColors.illustrationCream` body, `CalmColors.inkSecondary.lightColor` (`#635B52`) organic spots, `CalmColors.accentTerracottaTint.lightColor` / `CalmColors.accentTerracotta.color` soft muzzle.
  - **Chicken:** `CalmColors.accentOchre.color` (`#B89D68` / `#C2A874`) body, `CalmColors.accentTerracotta.color` small comb, `CalmColors.illustrationCream` wing accent.
  - **Slow Wooden Tractor:** `CalmColors.accentDustySky.color` (`#7393A8` / `#81A0B5`) cab/hood, `CalmColors.accentOchre.color` hubs, `CalmColors.inkPrimary.lightColor` wheels.

#### Game 2: Forest Friends (`forest-friends`) — Tile Accent: `.sage`
- **Background Layers (max 3):**
  1. Canopy Sky Wash (`top 34%`): `CalmColors.accentSageTint.color` (`#DDE6DF` / `#2C362E`)
  2. Soft Woodland Ridge: `CalmColors.accentSage.color` at `28%` opacity over `CalmColors.canvasPrimary.color`
  3. Mossy Clearing Floor: `CalmColors.canvasPrimary.color` (`#EFE9DD` / `#24211E`) with `CalmColors.surfaceSubtle.color` (`#E4DCCE` / `#3B3631`) path
- **Habitats & Woodland Friends (5 peek-a-boo stations):**
  - **Hollow Tree + Owl:** Bark in `CalmColors.inkSecondary.lightColor` (`#635B52`), hollow interior `CalmColors.canvasPrimary.darkColor` (`#24211E`), foliage `CalmColors.accentSage.color`; Owl in `CalmColors.accentSoftPlum.color` (`#8F7894` / `#9E87A3`) with `CalmColors.illustrationCream` facial disc & belly.
  - **Mossy Log + Fox:** Log in `CalmColors.accentOchreTint.darkColor` / `CalmColors.inkMuted.color` (`#8C8377` / `#7D756B`) with `CalmColors.accentSage.color` moss cap; Fox in `CalmColors.accentTerracotta.color` with `CalmColors.illustrationCream` cheeks & tail tip.
  - **Berry Bush + Bear:** Bush in `CalmColors.accentSage.color` with muted `CalmColors.accentSoftPlum.color` berries; Bear in `CalmColors.accentOchre.color` (`#B89D68` / `#C2A874`) with `CalmColors.illustrationCream` muzzle.
  - **Acorn Pile + Squirrel:** Acorns in `CalmColors.accentOchre.color` & `CalmColors.inkSecondary.lightColor`; Squirrel in `CalmColors.accentTerracotta.color` with `CalmColors.accentOchreTint.lightColor` / `CalmColors.illustrationCream` belly.
  - **Fern Thicket + Deer:** Ferns in `CalmColors.accentSage.color`; Deer in `CalmColors.accentOchre.color` with `CalmColors.illustrationCream` tail & back spots.

#### Game 3: Meadow Animal Sorter (`meadow-animal-sorter`) — Tile Accent: `.ochre`
- **Background Layers (max 2):**
  1. Upper Meadow Canvas: `CalmColors.canvasPrimary.color` (`#EFE9DD` / `#24211E`) with a soft `CalmColors.accentOchreTint.color` (`#EFE7D4` / `#3B3427`) horizon wash
  2. Lower Wooden Piece Tray: `CalmColors.surfaceTile.color` (`#F7F3EB` / `#302C28`) with `1pt` `CalmColors.borderHairline.color` stroke and `24pt` iPhone / `28pt` iPad continuous corner radius
- **4 Animal-to-Habitat Pairs (Distinct Silhouettes + Distinct On-Token Hues for Non-Reader Clarity):**
  1. **Lamb (`CalmColors.illustrationCream`) -> Wooden Barn (`CalmColors.accentTerracotta.color`)**
  2. **Owl (`CalmColors.accentSoftPlum.color` + `illustrationCream` face) -> Hollow Tree (`CalmColors.accentSage.color`)**
  3. **Duckling (`CalmColors.accentOchre.color`) -> Quiet Pond (`CalmColors.accentDustySky.color`)**
  4. **Rabbit (`CalmColors.illustrationCream` + `accentTerracotta` inner ears) -> Earth Burrow (`CalmColors.surfaceSubtle.color` + `CalmColors.accentSage.color` grass rim)**

---

## 2. Layout Proportions Across Devices & Orientations

Every mini-game runs inside `GameHostView`, which renders the calm top-leading **Back-to-Tiles** button (`64pt` hit / `56pt` visual on iPhone, `16pt` safe inset; `72pt` hit / `64pt` visual on iPad, `24pt` safe inset) and the optional top-center/trailing **T-2m sleepy moon** cue (`24pt`, `40%` opacity `inkMuted`).

### 2.1 Global Play-Area Safe Envelope

| Metric | iPhone Portrait | iPhone Landscape | iPad Landscape (Primary Tray-Table) |
| :--- | :--- | :--- | :--- |
| **Max Interactive Content Width** | Full width (`100%`) | Full width (minus safe-area horizontal insets) | **`960pt` centered** (background layers bleed full-width edge-to-edge; interactive animals & drop zones stay within `960pt` centered reach envelope) |
| **Outer Horizontal Padding** | `20pt` (`24pt` on `>= 414pt`) | `24pt` + safe-area insets | `40pt` + safe-area insets |
| **Top Interactive Clearance** | `76pt` below top safe area (clears Home button & wind-down moon) | `68pt` below top safe area | `88pt` below top safe area |
| **Bottom Palm Buffer** | `24pt` above bottom safe area | `20pt` above bottom safe area | `32pt` above bottom safe area |
| **Min Inter-Object Spacing** | `20pt` (`>= 16pt` hard floor) | `20pt` | `24pt` (`>= 20pt` hard floor) |

### 2.2 Per-Game Spatial Composition

| Game | iPhone Portrait | iPhone Landscape | iPad Landscape (`<= 960pt` centered) |
| :--- | :--- | :--- | :--- |
| **Quiet Farm** | Upper-center Wooden Barn (`156pt × 136pt`) resting on horizon; 4 foreground subjects (Sheep, Cow, Chicken, Tractor) in a balanced `2 × 2` pasture grid below (`88pt–104pt` each). | Barn left-center (`148pt × 128pt`); 4 animals/tractor arranged in a gentle staggered arc across mid/lower pasture (`76pt–92pt` each). | Centered `960pt` stage: Barn upper-center (`240pt × 210pt`); Sheep, Cow, Chicken, and Tractor spaced cleanly along a wide rolling pasture arc (`104pt–124pt` each, `>= 28pt` apart). |
| **Forest Friends** | 5 woodland habitats arranged in a calm `2 – 1 – 2` staggered clearing (`88pt–104pt` each) so no foliage overlaps an adjacent hit zone. | 5 habitats arranged in a `3` (upper clearing) + `2` (lower clearing) staggered layout (`80pt–96pt` each). | Centered `960pt` stage: `3` upper habitats (Hollow Tree, Berry Bush, Fern Thicket) + `2` foreground habitats (Mossy Log, Acorn Pile), `108pt–128pt` each with generous `>= 32pt` breathing room. |
| **Meadow Animal Sorter** | Upper ~62%: `2 × 2` grid of 4 Habitat Drop Zones (`120pt–140pt` each). Lower ~28%: Centered wooden piece tray holding 4 draggable animals (`76pt–84pt` each, `16pt–20pt` spacing). | Upper ~58%: Single horizontal row of 4 Habitat Drop Zones (`104pt–124pt` each). Lower ~30%: Centered wooden piece tray with 4 animals (`72pt–84pt` each). | Centered `960pt` stage: Upper ~58% single horizontal row of 4 Habitat Drop Zones (`160pt–188pt` each, `24pt` gutter); Lower ~30% centered wooden tray (`<= 640pt` wide) with 4 animals (`96pt–112pt` each). |

---

## 3. Touch Targets, Forgiveness & Child-Initiated Motion Budgets

### 3.1 Touch Targets & Forgiveness Rules
- **Interactive Animals & Peek-a-Boo Habitats:**
  - **iPhone Minimum:** **`>= 72pt × 72pt`** (`84pt–104pt` recommended)
  - **iPad Minimum:** **`>= 88pt × 88pt`** (`96pt–124pt` recommended)
  - Always apply `.contentShape(Rectangle())` / expanded frame so visual limbs, ears, or foliage tails never create dead tap spots.
- **Meadow Animal Sorter Drop Zones & Snap Forgiveness:**
  - Habitat drop-zone visual & hit frame: **`>= 104pt × 104pt` iPhone** / **`>= 140pt × 140pt` iPad**.
  - **Magnetic Snap Radius:** **`>= 36pt`** from target habitat center on iPhone (**`>= 44pt`** recommended on iPad) — if the animal's drag release point lands within the habitat frame **or** within `36pt` of its center, smoothly snap it home.
  - **Zero Fail State on Non-Match:** Dropping an animal outside its matching habitat produces **zero buzzer, zero red X, zero shake**. The piece simply glides calmly back to its tray slot (`350ms easeInOut`).
  - **Single-Finger Only:** Support tap-to-pick + tap-habitat fallback *in addition* to single-finger drag if helpful, never require pinch, rotate, or double-tap.

### 3.2 Child-Initiated Animation Budgets

| Interaction | Allowed Timing & Curve | Reduce Motion Fallback (`accessibilityReduceMotion`) |
| :--- | :--- | :--- |
| **Idle State (Untouched)** | **100% STATIC.** Zero idle loops, zero blinking, zero swaying trees, zero drifting clouds, zero "tap me!" pulses. | Identical (100% static). |
| **Tactile Press Feedback** | `150ms–200ms easeOut`, scale `0.97` (soft wooden block press). | `150ms` subtle opacity shift (`0.92`) — no scale. |
| **Animal Tap Reaction** *(Quiet Farm / Forest Friends)* | **`300ms–500ms easeInOut`** (or damped spring `response: 0.45, dampingFraction: 0.88`, strictly `>= 0.85`). E.g., gentle ear wiggle, barn doors swing open, soft nod, or slow tractor roll (`<= 800ms` settling, hard rest ceiling `<= 1200ms`). | **`250ms` opacity cross-dissolve** between resting pose and awake/revealed pose (zero translation/rotation/scale). |
| **Peek-a-Boo Reveal** *(Barn Doors / Foliage)* | Foliage parts gently (`350ms easeInOut`) and woodland friend rises smoothly (`400ms easeInOut`), then comes to a complete rest. | **`250ms` opacity cross-dissolve** revealing the hidden animal calmly in place. |
| **Sorter Drag & Snap Home** *(Meadow Animal Sorter)* | Lift scale `1.04` (`150ms easeOut`); snap into habitat (`350ms easeInOut`); single gentle **`CalmColors.feedbackGentle` glow at `<= 15%` opacity** (`400ms` fade in/out, then static). | No lift scale; direct **`250ms` opacity cross-dissolve** into the habitat slot + gentle `<= 15%` static tint confirm. |
| **All 4 Matched (Gentle Reset)** | Quiet pause (`600ms`), optional calm "Play Again" wooden reset pebble (`>= 72pt` iPhone / `>= 88pt` iPad) or child-initiated tap to reset — **zero confetti, zero fireworks, zero "GREAT JOB!!" banner, zero auto-advance countdown**. | Same, using `250ms` opacity cross-dissolve on reset. |

**Strictly Banned (Automatic Design Veto):** Any idle loop (`repeatForever`), confetti/particle bursts, starbursts, screen shake, rubber-band spring overshoot (`dampingFraction < 0.85`), rapid scene cuts (`< 200ms`), timers, scores, streaks, or error buzzers.

---

## 4. Calm Audio & Haptics Guidance

- **Acoustic Palette (100% Local Bundled `.caf` / `.m4a` or Offline Synthesized Soft Acoustic Tones):**
  - Warm wooden marimba / kalimba **pentatonic scale** (`C4, D4, E4, G4, A4, C5`) so rapid toddler taps always harmonize gently.
  - Soft wooden block *tok* on sorter snap and barn-door latch.
  - Gentle natural foley (soft muted leaf rustle, quiet warm acoustic animal cues — never loud barnyard screeches, cartoon boings, or nagging voiceovers).
- **Loudness & Session Policy:**
  - Peak integrated loudness capped at **`<= -12 LUFS`** so sudden taps never startle the child or airplane seatmates.
  - **Zero background music loops** (`backgroundMusicAllowed = false`).
  - Route exclusively through `MiniGameContext.audio` (`AVAudioSession.Category.ambient`), honoring the hardware Silent switch and the Parent Gate Master Audio Mode (**Normal Soft**, **Quiet**, **Muted**).
  - Clean teardown: stop all active sounds immediately on `onDisappear`, Back-to-Tiles exit, headphone unplug, or Calm Blocker activation.
- **100% Mute Parity:** Every single tap, reveal, and habitat match must deliver a complete, charming **visual response** (doors opening, woodland friend peeking out, animal settling into its habitat with a soft `<= 15%` glow) so the entire game is 100% playable and rewarding with audio muted.
- **Haptics:** Use **only** `UIImpactFeedbackGenerator(style: .soft)` (`intensity: 0.5–0.7`) on meaningful physical moments (snapping a sorter animal home, opening barn doors, revealing a woodland friend). Never use `.heavy`, `.rigid`, or `.error` haptics.

---

## 5. Pre-Merge Sign-Off Gate (Ellie's Quick Audit Checklist for Stage 3)

Before `ios-jessica` hands any Stage 3 mini-game to `qa-veena`:
- [ ] Zero raw hexes outside `CalmColors`; `CalmColors.illustrationCream` used for all light animal fur/wool/chests; Dark Mode silhouette contrast verified `>= 3.0:1`.
- [ ] Verified in **iPhone Portrait**, **iPhone Landscape**, and **iPad Landscape** (`<= 960pt` centered reach envelope) with zero clipping under Home button, Dynamic Island, or home indicator.
- [ ] All interactive animals & drop zones `>= 72pt` (iPhone) / `>= 88pt` (iPad); sorter magnetic snap radius `>= 36pt`.
- [ ] Zero idle animations (`repeatForever` absent); all child-initiated motion within `300ms–500ms` (`<= 1200ms` hard rest ceiling); `@Environment(\.accessibilityReduceMotion)` wired to `250ms` cross-dissolves.
- [ ] Audio `<= -12 LUFS`, zero background loops, zero buzzers, 100% playable on mute.
