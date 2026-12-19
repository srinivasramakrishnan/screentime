# Mini-Game Spec: Color Mixing Cauldron (`color-mixing-cauldron`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 4+ — On-Demand Plug-and-Play Game Expansion (Game #8)  
**Status:** Built & Verified (Stage 4+ — All Pre-Build & Post-Build Gates Passed)  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `color-mixing-cauldron` |
| **Swift Package / Module** | `ios/Packages/Games/ColorMixingCauldron` (`ColorMixingCauldronModule`) |
| **Tile Title (Child / Accessibility)** | `Color Cauldron` (2 words, 14 chars; Parent Panel displays *Color Mixing Cauldron*; 100% wordless-playable) |
| **Parent-Facing Description** | *A calm storybook paint cauldron where toddlers mix primary paint blobs (terracotta red, honey yellow, dusty blue) to discover secondary colors and paint waiting woodland friends.* |
| **Developmental Domains (Age 3)** | `causeAndEffect`, `spatialAndFineMotor`, `calmImagination` |
| **Tile Accent Token** | `accentSoftPlum` / `accentSoftPlumTint` (Soft Plum / Pale Lavender in Light; Dusk Plum / Deep Plum in Dark) |
| **Calm Tile Artwork** | Single iconic matte storybook cauldron (`surfaceSubtle` body, `2.5pt` `inkPrimary` outline, gentle curved handles) filled with a calm two-tone swirl of `accentSage` and `accentOchre`, with two small resting paint droplets (`accentOchre` + `accentDustySky`) beside its base, centered on `accentSoftPlumTint` wash (zero text, zero bubbles in idle, centered in safe box, `>= 20pt` inset, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Two visual drop-in wells above the cauldron display the dropped primary color blobs side-by-side (`[Primary A] + [Primary B]`), the cauldron liquid visibly swirls into the mixed color, non-target discovery mixes remain in the cauldron with a clear water-cup **Rinse** icon (`>= 64pt`), and target mixes visibly paint-arc onto the waiting unpainted linen-bisque object—working 100% without sound. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#8`. |

---

## 2. CalmPlay Guardrail Alignment (Prompt-to-Montessori Translation)

To faithfully deliver every tactile beat of **Color Mixing Cauldron** while strictly obeying `AGENTS.md` and Ellie's Design System (`docs/design/design-system.md`), five prompt details are intentionally crafted for age-3 nervous-system calm:

1. **Calm Paint-Bloom Celebration (Replaces Confetti):** Because `AGENTS.md` §2 and Ellie's Design Gate strictly ban confetti explosions, strobing, and particle bursts, completing the target color rewards the child with a warm, storybook transformation: a smooth paint-arc (`400ms easeInOut`) carries the mixed color from the cauldron onto the waiting unpainted object, transforming it into its rich secondary color with a gentle damped settle (`dampingFraction: 0.88`) and **5 soft matte paint-blossom droplets** (`12pt–15pt`, `surfaceTile` / target tint) that float gently upward `24pt–32pt` and fade out over `700ms`, coming to **100% static rest within `<= 1.2s`** (replaced by a single `250ms` soft glow cross-dissolve under Reduce Motion).
2. **Storybook Tempera Palette (Replaces Neon Primaries & Pure White):** Pure `#FF0000`, `#0000FF`, `#FFD600`, and `#FFFFFF` are strictly banned. All colors are consumed via `CoreDesignSystem` (`CalmColorToken` / `design/tokens/tokens.json`)—zero raw hex literals in game views.
   - Waiting unpainted objects use **Unpainted Linen Bisque** (`surfaceTile`: `#F7F3EB` Light / `#302C28` Dark) with a crisp `2.5pt` `inkPrimary` outline (`>= 7.0:1` contrast).
   - **Three Primary Paint Blobs** (all `HSB S <= 45%`, `HSL S <= 40%`):
     - **Terracotta Red:** `accentTerracotta` (`#B8806E` Light / `#C28B79` Dark; HSB S `40.2%`)
     - **Honey Yellow:** `accentOchre` (`#B89D68` Light / `#C2A874` Dark; HSB S `43.5%`)
     - **Dusty Blue:** `accentDustySky` (`#7393A8` Light / `#81A0B5` Dark; HSB S `31.5%`)
   - **Three Secondary Mixed Colors** (all `HSB S <= 45%`, `HSL S <= 40%`):
     - **Sage Green** (Yellow + Blue): `accentSage` (`#76947D` Light / `#82A189` Dark; HSB S `20.3%`)
     - **Warm Apricot Orange** (Red + Yellow): `CalmColorToken` (`#BF9270` Light / `#C69D7F` Dark; Light HSB S `41.4%` / HSL S `38.2%`; Dark HSB S `35.9%` / HSL S `38.4%`)
     - **Soft Plum Purple** (Red + Blue): `accentSoftPlum` (`#8F7894` Light / `#9E87A3` Dark; HSB S `18.9%`)
3. **Child-Driven Motion (Zero Idle Bubbling):** At rest, the cauldron is **100% still**—zero continuous boiling loops, zero pulsing blobs, zero floating bobbing objects. The cauldron gently swirls (`450ms easeInOut`) and lifts 3 calm matte bubbles **only** when the child drops a paint blob or taps the cauldron, settling completely still within `<= 700ms`.
4. **Wordless "Rinse" Affordance & Non-Reader Play:** A 3-year-old cannot read `"Rinse"` or `"Yellow and blue make green!"`. The Rinse control is an unmistakable **Water-Pouring Cup / Droplet icon** (`>= 68pt` iPhone / `>= 80pt` iPad) in `accentDustySkyTint` with `2.5pt` `inkPrimary` outline—zero text required. The two drop-in wells above the cauldron visually preserve `[Blob 1] + [Blob 2]` so the child *sees* the color equation at a glance.
5. **Warm Acoustic Mixing Cues + Optional Voice Hook (100% Offline):** Mixing plays `waterSplash` + harmonic pentatonic `CalmAcousticCue` tones (`marimbaC4` + `marimbaE4` for discovery; `boardCompleteChime` for target match; `milkPour` for gentle water rinse). The controller accepts `resourceBundle: Bundle? = nil` so optional warm human voice clips (e.g., `mix_yellow_blue_green.caf`) can drop in seamlessly via `CalmAudioService.playLocalSound` without shipping an empty `Resources` folder or unbacked `Bundle.module` in v1.

---

## 3. Play Experience & Multi-Step Physical Loops

### 3.1 Scene Setup (100% Still Until Touched)
A calm art-table / woodland studio canvas (`canvasPrimary` backdrop with a soft `surfaceSubtle` wooden tabletop band at the bottom `28%` of the screen):
- **Top Center — Waiting Unpainted Object & Target Color Swatch:**
  - Floating/resting calmly on a soft wooden shelf/pedestal above the cauldron sits an **unpainted linen-bisque (`surfaceTile`) storybook object** (`>= 96pt` visual size, `>= 72pt` tap target) with a crisp `2.5pt` `inkPrimary` outline and unmistakable silhouette:
    - **Round 1 (Target: Sage Green):** Unpainted **Pond Frog** sitting calmly with big rounded eyes, webbed feet, and a soft smile.
    - **Round 2 (Target: Warm Apricot Orange):** Unpainted **Storybook Pumpkin** with rounded ribs, curly stem, and a cozy leaf.
    - **Round 3 (Target: Soft Plum Purple):** Unpainted **Garden Butterfly** with rounded symmetrical upper/lower wings and gentle curled antennae.
    - **Round 4 (Target: Sage Green):** Unpainted **Leafy Pear / Turtle** — let's use **Garden Turtle** (domed shell with scute ridges, friendly head, 4 stubby legs) so every round features a beloved, distinct silhouette!
    - **Round 5 (Target: Warm Apricot Orange):** Unpainted **Cozy Fox Cub** (pointed ears, bushy tail, rounded snout).
    - **Round 6 (Target: Soft Plum Purple):** Unpainted **Woodland Plum / Berry Owl** — let's use **Sleepy Barn Owl** (heart-shaped facial disc, ear tufts, folded wings).
  - Directly beside the unpainted object sits a small, quiet **Target Color Swatch Medallion** (`32pt` circular paint dab with `2pt` `inkPrimary` border) showing the **target secondary color** (e.g., Sage Green for Frog, Apricot Orange for Pumpkin, Soft Plum for Butterfly) so a non-reader immediately knows *what color* the object is waiting for, even on mute. The swatch medallion is included inside the waiting object's unified `>= 72pt` tap target so tapping either the object or the swatch triggers the same anticipatory nod + swatch pulse.
- **Center Stage — Two Drop-In Wells & The Mixing Cauldron:**
  - Directly above the cauldron rim sit **two circular recessed drop-in wells** (`56pt` visual wells inside `>= 64pt` iPhone / `>= 72pt` iPad hit zones, `surfaceSubtle` interior, `2pt` `borderHairline` dashed/recessed ring), visually linked to the cauldron with a subtle curved pour-guide.
  - Below the wells sits the **Storybook Ceramic Cauldron** (`>= 140pt` wide on iPhone, `>= 180pt` wide on iPad), rendered with a rounded pot belly, flared rim, two side handles, and a calm water/paint surface inside (`surfaceSubtle` when empty, tinted with the first blob or mixed color as blobs are added).
  - Beside the cauldron (to the trailing side, `>= 68pt` iPhone / `>= 80pt` iPad, `>= 20pt` clear of the cauldron and blobs) sits the **Water-Cup Rinse Button** (hidden or gently dimmed at `35%` opacity when the cauldron is empty; crisp and tactile as soon as `>= 1` blob is inside).
- **Bottom Wooden Shelf — Three Primary Paint Blobs:**
  - Resting on the lower wooden tabletop are **3 generous, organic paint-blob droplets** (`>= 76pt × 76pt` iPhone / `>= 92pt × 92pt` iPad, `>= 20pt` spacing):
    1. **Terracotta Red** (`accentTerracotta`)
    2. **Honey Yellow** (`accentOchre`)
    3. **Dusty Blue** (`accentDustySky`)
  - Each blob has a soft organic teardrop/puddle `Path` silhouette, `2.5pt` `inkPrimary` outline, and a tiny matte cream highlight crescent (`surfaceTile @ 35%`, zero glossy specular).

### 3.2 Three Multi-Step Physical Cause-and-Effect Loops

#### Loop 1 — Drag or Tap Two Primary Blobs, Swirl & Mix (Core Loop)
1. **Pick & Drop Blob 1 (Dual-Mode Forgiving Input):**
   - **Primary (Drag):** Dragging any primary paint blob lifts it (`scale 1.08`, soft `<= 6%` contact shadow, `.woodblockTap` + `.soft` haptic `0.5`). Dropping it within `>= 48pt` of either empty drop-in well—or anywhere over the cauldron body—smoothly glides it into **Well #1** (`300ms easeInOut`), fills the cauldron base with that primary color + a gentle single ripple (`350ms`), and plays `.waterSplash` + `marimbaC4`.
   - **Tap-to-Drop Fallback (Age-3 Motor Support):** Tapping a primary paint blob arcs it smoothly (`360ms easeInOut`) into the next open well.
   - **Missed Drop:** Dropping far outside the wells/cauldron gently glides the blob back to its shelf spot (`350ms easeInOut`, `.gentleGlideBack`).
2. **Pick & Drop Blob 2 & Automatic Swirl:**
   - The child drags or taps a **second primary paint blob** (can be a different primary *or* the same primary!) into **Well #2**.
   - As Blob 2 lands (`0ms–450ms`):
     - Both wells gently pulse (`1.04`, `200ms`) and the cauldron liquid **swirls smoothly** (`450ms easeInOut` dual-tone spiral blend) into the resulting mixed color, lifting **3 calm matte bubbles** (`350ms` rise & fade, settling 100% still).
     - Plays `.waterSplash` layered with a warm harmonic two-note chime (`marimbaE4` + `marimbaG4`, or optional `mix_<a_b_result>.caf`).

#### Loop 2 — Discovery Celebration & Rinse vs. Target Paint-Splash Payoff
- **Case A — Fun Discovery Mix (Non-Target Color or Same-Color Deeper Shade):**
  - **Zero buzzer, zero "wrong" indicator!** The cauldron proudly displays the discovered color (e.g., Purple when Frog wanted Green, or Deep Honey when mixing Yellow + Yellow), gives a cozy `280ms` settle nod (`dampingFraction: 0.88`), and emits **2 soft discovery sparkles/droplets** (`surfaceTile`, `500ms` fade) with a warm `marimbaE4` + `deerChime` discovery cue.
  - The **Water-Cup Rinse Button** gently highlights (`1.0` opacity) so the child can tap it anytime to pour fresh water (`milkPour` sound + `350ms` calm clear) and try another mix! (Tapping a third primary blob while 2 are already in the cauldron also gently rinses and starts fresh with that new blob, preventing stuck states!)
- **Case B — Target Color Match (e.g., Yellow + Blue → Sage Green for Frog):**
  1. **Paint Arc to Object (`0ms–400ms`):** Input locks briefly (`<= 1.1s`) as a smooth arc of target paint glides from the cauldron up onto the unpainted friend, filling its silhouette from bisque-white to rich secondary color (`400ms easeInOut`).
  2. **Coming-to-Life Settle & Paint-Bloom (`450ms–1150ms`):**
     - The newly painted object performs a single gentle, unmistakable life cue:
       - **Frog:** Happy blink + single soft `10pt` hop settle (`dampingFraction: 0.88`) + `waterSplash` / `marimbaC5`.
       - **Pumpkin:** Cozy warm `accentOchreTint` lantern halo + tiny curly sage vine leaf unfurl.
       - **Butterfly:** Single calm `350ms` wing-open & settle.
       - **Turtle / Fox / Owl:** Happy curved eyes (`◡ ◡`) + gentle head-tilt nod.
     - **5 soft matte paint-blossom droplets** (`12pt–15pt`) drift gently upward `24pt–32pt` and fade out (`700ms easeOut`), coming to **100% static rest within `<= 1.2s`** (replaced by a single `250ms` `feedbackGentle` glow under Reduce Motion).
     - Plays `.boardCompleteChime` + `.soft` haptic (`0.7`).
  3. **Child-Paced "Next Toy" Button:**
     - Zero auto-advance timer! The child can tap the painted friend anytime to replay its happy settle + sound.
     - A chunky wooden **Next Arrow** button (`>= 76pt` iPhone / `>= 88pt` iPad) fades in calmly (`350ms`) beside a quiet **6-dot round indicator** (`• • • • • •`).
     - Tapping Next after Round 6 (Sleepy Barn Owl) calmly cycles back to Round 1 (Pond Frog) so 5-minute sessions never hit a dead end.

#### Loop 3 — Curious Cauldron Stir & Waiting Object Peek (Layered Discovery)
- **Tap the Cauldron Anytime:** Gives the wooden ladle a gentle `300ms easeInOut` stir + `.waterSplash` (if liquid is present) or `.woodblockTap` (if empty).
- **Tap the Waiting Object (or Target Swatch Medallion) Anytime (Before Match):** The unpainted friend gives a gentle `300ms` anticipatory nod + `.woodblockTap`, and its **Target Color Swatch Medallion** softly scales `1.12` (`300ms easeInOut`) to remind the child which color it's waiting for.
- **Tap Either Filled Drop-In Well:** Gently pops that single blob back out (`300ms`, `.gentleGlideBack`) if only 1 blob is in, or triggers the **Rinse** if 2 are in—giving toddlers effortless, frustration-free undo.

---

## 4. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

All visuals use **matte painted-wood / storybook organic `Path` curves** (`cornerRadius >= 6pt`, uniform **`2.5pt` `inkPrimary`** strokes, `HSB S <= 45%`, `HSL S <= 40%`, `>= 3.0:1` non-text contrast in both Daylight Calm and Dim Airplane Cabin modes), self-contained inside `ColorMixingCauldron`:

1. **Storybook Cauldron:** Wide rounded pot belly with flat-bottomed ceramic foot, flared rolled rim (`12pt` lip), two curved side ear-handles, and a recessed oval liquid surface inside + resting wooden ladle handle peeking from the side.
2. **Primary Paint Blobs (3):** Organic rounded paint-puddle/droplet `Path` silhouettes with subtle asymmetric curves (distinct from rigid circles) + tiny `surfaceTile @ 35%` crescent highlight.
3. **Waiting Objects (6 Distinct Silhouettes):**
   - **Pond Frog:** Wide rounded head with raised brow-eye domes, tucked plump body, bent hind legs, and front webbed toes.
   - **Storybook Pumpkin:** 3-lobed plump gourd silhouette with curved vertical rib lines, sturdy curved stem, and single curled tendril leaf.
   - **Garden Butterfly:** Rounded thorax/abdomen, large scalloped upper wings + smaller rounded lower wings, and two curved knobbed antennae.
   - **Garden Turtle:** High domed shell with 3 geometric scute plates, extended friendly head with dot eye, 4 stubby legs, and tiny tail.
   - **Cozy Fox Cub:** Triangular pointed ears with inner ear triangles, rounded cheek-tuft face, seated body, and curled fluffy tail with tip band.
   - **Sleepy Barn Owl:** Rounded feathered body, heart-shaped facial disc, two small ear tufts, curved beak, and folded wing arcs.
4. **Water-Cup Rinse Button:** Tilted ceramic/wooden cup silhouette with a single clean water droplet arc (`accentDustySky` fill, `2.5pt` `inkPrimary` outline).

---

## 5. Responsive Layout (iPhone + iPad Adaptive)

- **iPhone Portrait (`375pt–430pt` wide):** Vertical stack: Top waiting object + swatch medallion -> Center 2 drop-in wells + cauldron (with Rinse cup trailing) -> Bottom shelf with 3 primary paint blobs (`>= 76pt` each, `>= 20pt` spacing).
- **iPhone Landscape (`height < 420pt`):** Compact two-column stage: Left column holds the waiting object + unified swatch medallion (`>= 72pt`); Right column holds the 2 drop-in wells (`>= 64pt`) + cauldron (`>= 120pt`) with the **Rinse cup (`>= 64pt`) anchored directly beside the cauldron**, above the 3 primary paint blobs along the bottom shelf (`>= 64pt` targets, `>= 16pt` spacing), verified to fit cleanly inside safe-area `height < 420pt`.
- **iPad Portrait & Landscape (Tray-Table Posture):** Centered `<= 840pt` stage with generous `>= 88pt` primary paint blobs, `>= 180pt` cauldron, and `>= 80pt` Rinse & Next buttons, keeping all drags within comfortable age-3 reach.

---

## 6. Testable Acceptance Criteria (for `qa-veena`, `security-bharat`, `designer-ellie`, `critic`)

1. **Color & Motion Compliance:** Zero banned hexes (`#FFFFFF`, `#000000`, `#FF0000`, `#0000FF`, `#FFD600`, neon primaries); all fills `HSB S <= 45%` and `HSL S <= 40%`; zero idle animations when untouched; zero confetti bursts; celebration settles completely still within `<= 1.2s`; Reduce Motion collapses motion to `<= 250ms` opacity cross-dissolves.
2. **Color Mixing Logic (Unit Tested):** All 9 ordered primary pairs `(R, Y, B) × (R, Y, B)` map deterministically (`Y+B == B+Y == .green`, `R+Y == Y+R == .orange`, `R+B == B+R == .purple`, same+same == `.deeperPrimary(p)`), and target matching correctly distinguishes discovery mixes from target mixes across all 6 rounds.
3. **Ergonomics & Forgiving Input:** Every interactive target (3 primary blobs, 2 drop-in wells, cauldron, waiting object, Rinse button, Next button) is `>= 64pt × 64pt` on iPhone and `>= 72pt × 72pt` on iPad, with `>= 48pt` magnetic drop snap and tap-to-drop fallback.
4. **100% Mute Parity & Offline Guarantee:** Fully playable with `MasterAudioMode.muted`; zero network APIs, zero remote URLs, zero external dependencies; `MiniGameLifecycle` (`onEnter`, `onPause`, `onResume`, `onReset`, `onExit`) cleanly resets/stops all audio and timers.
5. **Playability Bar:** Must score `>= 8.0 / 10` across `critic`'s 6 toddler critique lenses.
