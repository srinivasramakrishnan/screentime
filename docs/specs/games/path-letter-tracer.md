# Mini-Game Spec: Path & Letter Tracer (`path-letter-tracer`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 4+ — On-Demand Plug-and-Play Game Expansion (Game #9)  
**Status:** Built & Verified (Stage 4+ — All Pre-Build & Post-Build Gates Passed; `Critic` 8.9/10)  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `path-letter-tracer` |
| **Swift Package / Module** | `ios/Packages/Games/PathLetterTracer` (`PathLetterTracerModule`) |
| **Tile Title (Child / Accessibility)** | `Path Tracer` (2 words, 11 chars; Parent Panel displays *Path & Letter Tracer*; 100% wordless-playable) |
| **Parent-Facing Description** | *A calm garden tracing toybox where toddlers guide a friendly bee, snail, or ladybug along wide dotted paths and big rounded letters to bloom a flower or leaf—pausing softly wherever their finger lifts.* |
| **Developmental Domains (Age 3)** | `spatialAndFineMotor`, `causeAndEffect`, `calmImagination` *(reuses existing `MiniGameKit` `DevelopmentalDomain` cases with zero shared-package edits)* |
| **Tile Accent Token** | `accentSage` / `accentSageTint` (Soft Sage / Pale Sage in Light; Moonlit Sage / Deep Moss in Dark) |
| **Calm Tile Artwork** | Single iconic matte storybook **Honeybee** (`accentOchre` body with `inkPrimary` stripes and soft `surfaceTile` wing) resting at the start of a gentle curving dotted trail (`borderHairline` / `inkMuted`) leading toward a soft **Bloom Flower** (`accentTerracotta` petals, `accentOchre` center), centered on `accentSageTint` wash (zero text, zero idle motion, `>= 20pt` safe inset, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Visual progress fills the dotted track segment-by-segment with muted storybook ribbon paint or tiny matte blossoms, the guide character physically moves along the path and rests right where the finger lifts, the end flower visibly unfolds and blooms with 5 calm floating petals, and traced letters remain clearly displayed alongside their matching iconic silhouette (Cloud, Owl, Sun, Leaf, Apple, Mushroom)—working 100% without sound. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#9`. |

---

## 2. CalmPlay Guardrail Alignment (Prompt-to-Montessori Translation)

To faithfully deliver every tactile beat of **Path & Letter Tracer** while strictly obeying `AGENTS.md` and Ellie's Design System (`docs/design/design-system.md`), six prompt details are intentionally crafted for age-3 nervous-system calm:

1. **Calm Petal-Bloom Celebration (Replaces Confetti):** Because `AGENTS.md` §2 and Ellie's Design Gate strictly ban confetti explosions, strobing, and particle bursts, reaching the end flower/leaf rewards the child with a gentle botanical celebration: the guide performs a **single smooth little loop-arc (`480ms easeInOut`)** before landing softly on the destination, the bud **unfolds into a bloom (`400ms easeInOut`)**, and **5 soft matte garden petals** (`12pt–15pt`, `accentTerracottaTint`, `accentOchreTint`, `accentSoftPlumTint`, `surfaceTile`) drift gently upward `24pt–32pt` and fade out over `700ms`—coming to **100% static rest within `<= 1.2s`** (replaced by a single `250ms` `feedbackGentle` glow cross-dissolve under Reduce Motion).
2. **Steady Matte Sage Start Medallion (Replaces Neon/Glowing Green Dot):** Pure neon green (`#00FF00`) and pulsing glows are strictly banned. The start dot is a **static matte `accentSage` (`#76947D` / `#82A189`) circle** (`40pt` visual inside a `>= 64pt` hit target) framed by a `3pt` `surfaceTile` halo ring and `2.5pt` `inkPrimary` outline (`>= 3.0:1` non-text contrast). Zero idle pulsing or breathing loops.
3. **Muted Storybook Ribbon & Blossom Trail (Replaces Bright Rainbow Gradient):** High-saturation rainbow gradients and pure primaries are prohibited by `design/tokens/tokens.json`. As the child traces, the path fills with **one of two calm, child-toggleable trails**:
   - **Ribbon Trail:** Soft, matte segmented bands cycling smoothly through CalmPlay's 5 approved accent tokens (`accentSage`, `accentOchre`, `accentTerracotta`, `accentSoftPlum`, `accentDustySky` — all `HSB S <= 45%`, `HSL S <= 40%`).
   - **Blossom Trail:** Tiny flat matte garden daisies/tulips (`14pt–18pt`) stamped calmly at intervals along the traced ribbon.
4. **Rising Pentatonic Notes (Replaces Continuous Musical Hum):** Rather than a continuous synthesized hum/buzz that can grate in an airplane cabin, advancing along the track plays **gentle discrete pentatonic acoustic notes** (soft marimba/kalimba: `C4 → D4 → E4 → G4 → A4 → C5` mapped evenly across normalized progress `0.0 → 1.0`). Respects the hardware Silent switch (`AVAudioSession.Category.ambient`) and `MasterAudioMode.muted`.
5. **Local-Only Letter Sound Hook (Zero Network / Zero TTS):** `PathLetterTracerViewController` accepts `resourceBundle: Bundle? = nil` so warm human phonetic voice clips (e.g., `phoneme_c.caf`, `phoneme_o.caf`, `phoneme_s.caf`, `phoneme_l.caf`, `phoneme_a.caf`, `phoneme_m.caf`) can drop in seamlessly via `CalmAudioService.playLocalSound` in the future without shipping an unbacked `Bundle.module` or calling remote speech APIs. When present, `boardCompleteChime` plays at `0ms` and the phoneme clip plays sequentially at `+420ms` (cancelled on pause/exit) so audio cues never overlap. In v1 without audio clips, completing a letter path plays a gentle harmonic completion chime (`boardCompleteChime`) while resting the bold, rounded `SF Pro Rounded` letter form (using a **single-story handwritten `ɑ`** for lowercase `a`) next to its matching **canonical anchor silhouette** (`C` → Cloud, `O` → Owl, `S` → Sun, `L` → Leaf, `a` → Apple, `m` → Mushroom).
6. **Child-Driven Motion & Lift-to-Pause Persistence:** At rest, the scene is **100% still**—zero hovering bee buzz loops, zero marching ants on the dotted line, zero pulsing start dot. Lifting the child's finger pauses the guide character **at exact normalized progress `t`** (`0.0 <= t <= 1.0`) with **zero reset to start**. She can resume anytime by grabbing near the guide or tapping softly further along the track.

---

## 3. Play Experience & Multi-Step Physical Loops

### 3.1 Scene Setup (100% Still Until Touched)
A calm garden paper tabletop canvas (`canvasPrimary` backdrop with a soft `surfaceTile` framed tracing mat occupying the central stage, `24pt` continuous rounded corners, `1pt` `borderHairline` border):

- **Top Utility Row (Quiet, Wordless Icon Controls, Zero Clutter):**
  - Top-leading: Shell-owned **Calm Home Button** (never obstructed).
  - Top-center: Quiet **6–8 dot round indicator** showing the current path inside the **Garden Journey** (no score, no text).
  - Top-trailing (inset clear of Parent Gate): **Trail Mode Toggle** (`>= 64pt` iPhone / `>= 72pt` iPad) — switches between **Ribbon Icon** (segmented storybook ribbon) and **Flower Icon** (meadow blossoms) anytime with a gentle `250ms` visual switch.
- **Center Tracing Mat — Thick Dotted Track, Guide & Destination:**
  - **Start Medallion (`t = 0.0`):** Steady matte `accentSage` circle (`40pt` visual inside a **`>= 64pt` iPhone / `>= 72pt` iPad** hit target) framed by a `3pt` `surfaceTile` halo ring and crisp `2.5pt` `inkPrimary` outline. After completion, tapping the Start Medallion smoothly resets the current path (`300ms easeInOut`) so a child can re-trace their favorite path or letter anytime.
  - **Dotted Track (`0.0 → 1.0`):** Generous **`28pt`–`36pt` visual stroke width** with quiet **static rounded directional chevron-dashes** spaced along the tangent so a 3-year-old instantly sees *which way* to go on loops and curves (`O`, `a`, `S`, Spiral) without any idle animation. Rendered in `inkMuted` at **full / `>= 75%` opacity in Dark Mode** (never dim `borderHairline`) so the track remains unmistakable in a dim airplane cabin. Effective lateral touch corridor is clamped per path/mat to `min(targetRadius, halfMinNonAdjacentGap * 0.85)` (targeting **`>= 56pt` on iPhone / `>= 64pt` on iPad** on open paths while guaranteeing zero self-overlap on spirals).
  - **Guide Character (sits at current `t`, rotating gently along path tangent):**
    - Rotates naturally across rounds so replay stays fresh and delightful, each with a subtle **pentatonic register shift** (all inside `CalmAcousticCue`):
      1. **Honeybee** (`accentOchre` striped body, `surfaceTile` wings, calm dot eyes; brighter `E4 → E5` progression) → leads to **Coneflower / Daisy Bloom** (`accentTerracotta` petals)
      2. **Garden Snail** (`accentTerracotta` spiral shell, `accentOchreTint` body, stubby antennae; warm lower `C4 → C5` progression) → leads to **Dewy Fern Leaf** (`accentSage`)
      3. **Meadow Ladybug** (`accentTerracotta` spotted carapace, `inkPrimary` head/dots; cozy middle `D4 → D5` progression) → leads to **Clover / Garden Leaf** (`accentSage`)
  - **Destination Bud/Leaf (`t = 1.0`):** Sits calmly in its **closed/resting state** until reached (`>= 64pt` visual inside **`>= 64pt` iPhone / `>= 72pt` iPad** hit target, crisp `2.5pt` `inkPrimary` outline).
- **Bottom Shelf — Calm Selector Row (Optional Direct Exploration):**
  - Two small, generous, child-safe **`>= 64pt` iPhone / `>= 72pt` iPad** rounded wooden buttons anchored cleanly at the bottom edge with `>= 20pt` spacing:
    - **Guide Picker Cycle Button** (tapping calmly cycles the active guide between **Bee → Snail → Ladybug** right where it sits on the path, with a gentle `250ms` swap and soft `.woodblockTap` — zero progress loss!).
    - **Path Set Toggle** (wordless concrete icon toggle: switches between a **mini wavy curve icon** [Pre-Writing Paths] and a **rounded `C` + tiny cloud icon** [Early Letters], avoiding abstract `Aa` text for non-readers).
  - *Note:* When a path is completed, the chunky wooden **Next Arrow** button (`>= 72pt` iPhone / `>= 84pt` iPad) fades in calmly (`350ms`) on the trailing side of the bottom shelf (zero auto-advance timer!).

### 3.2 Curated Path & Letter Pack (12 Paths = 6 Pre-Writing + 6 Early Letters)
Every path is represented as a **normalized polyline of sampled `CGPoint` waypoints** in `[0, 1] × [0, 1]` mat space (with smooth arc-length parameterization) so layout scales cleanly from iPhone SE to 13" iPad Landscape with zero clipping or precision loss.

**Pre-Writing Pack (6 Paths — Fine-Motor Progression):**
1. **Gentle Straight Path** (Bee → Flower): Horizontal left-to-right calm warm-up line.
2. **Rolling Meadow Curve** (Snail → Leaf): Smooth single sine-arch wave.
3. **Sunny Hill Rainbow Arc** (Ladybug → Flower): Wide upward arch.
4. **Stepping Zigzag** (Bee → Leaf): 3 generous soft-cornered mountain peaks (rounded joins, never sharp spikes).
5. **Lazy River S-Wave** (Snail → Flower): Smooth flowing S-curve across the mat.
6. **Garden Spiral Curl** (Ladybug → Leaf): Wide, forgiving open spiral (**`1.25` open turns**) into the center leaf so adjacent rings stay well separated on compact iPhone mats.

**Early Letters Pack (6 Single-Stroke-Friendly Rounded Letters — Uppercase & Lowercase):**
Each letter displays a quiet **anchor silhouette medallion** (`>= 48pt` visual inside a padded **`>= 64pt` iPhone / `>= 72pt` iPad** hit target) in the safe interior corner of the mat (top-trailing on Portrait, top-leading interior/header-adjacent on Landscape — clear of `t=0`, `t=1`, and resting palms) that gently nods concurrently with the completion bloom when the letter finishes:
1. **`C`** (Bee → Flower, *Cloud*) — Single sweeping rounded arc.
2. **`O`** (Snail → Leaf, *Owl*) — Wide calm circular loop with an explicit **`~24°` angular gap** between `t=0` Start Medallion and `t=1` Destination Leaf so both read unmistakably without colliding.
3. **`S`** (Ladybug → Flower, *Sun*) — Flowing serpentine curve.
4. **`L`** (Bee → Leaf, *Leaf*) — Two-segment rounded down-and-across path.
5. **`a`** (Snail → Flower, *Apple*) — Classic **single-story handwritten `ɑ`** (rounded bowl + right vertical tail) rendered identically in *both* the traced stroke and the anchor badge (never a double-story typographic `a`).
6. **`m`** (Ladybug → Leaf, *Mushroom*) — Gentle double-arch hops across the mat.

*(All 6 letters are single-continuous-path friendly so a 3-year-old never has to lift and guess stroke order. Additional multi-stroke letters can plug cleanly into the static `TracerPathCatalog` later.)*

### 3.3 Three Multi-Step Physical Cause-and-Effect Loops

#### Loop 1 — Touch, Drag & Lift-to-Pause Tracing (Core Loop)
1. **Grab the Guide (Forgiving Start):**
   - Touching within **`>= 56pt`** of the paused guide character lifts it slightly (`scale 1.07`, soft `.woodblockTap` + `.soft` haptic `0.5`).
   - Touching directly on the dotted track slightly ahead of the guide (`progress > currentProgress` within `<= 0.18` normalized step) gently glides the guide forward to that finger point—helping younger toddlers who tap rather than sustain long drags.
2. **Drag Along the Wide Corridor:**
   - As the finger moves, project it onto the **nearest point on the path segment window** `[currentProgress, min(1.0, currentProgress + 0.14)]` (monotonic forward progress window prevents accidentally skipping an entire letter like `O` or `S` by cutting straight from start to finish!).
   - Wide lateral forgiveness: the finger can drift up to **`>= 56pt`** away from the track centerline and the guide still follows smoothly without dropping or showing any "off-track" error!
   - As progress crosses each `12.5%` milestone (`1/8` segments):
     - The traced path fills cleanly up to `currentProgress` with the active trail (**Muted Storybook Ribbon** or **Ribbon + Matte Blossoms**).
     - Plays the next **rising pentatonic acoustic note** (`marimbaC4`, `D4`, `E4`, `G4`, `A4`, `C5`, `D5`, `E5` via soft warm tones, capped `<= -12 LUFS`).
     - Fires a soft tactile micro-pulse (`.soft` haptic `0.5`, throttled so it never buzzes continuously).
3. **Lift Finger = Calm Pause (Zero Reset):**
   - Lifting the finger anywhere on the path (`0.0 < t < 1.0`) **freezes the guide right where she stopped**, preserving 100% of the painted trail behind her.
   - Zero countdown, zero snapping back to `0.0`, zero "keep going!" nag prompt.

#### Loop 2 — Completion Loop-Arc, Flower Bloom & Letter Anchor Payoff
When `currentProgress >= 0.96` (snapping cleanly to `1.0` so toddlers never stall at 99%):
1. **Guide Loop-Arc (`0ms–520ms`):** The guide character glides smoothly through a **single gentle loop-arc** (`480ms easeInOut`, `<= 32pt` radius loop above the destination) and lands calmly on top of the flower/leaf. (Under Reduce Motion: gentle `250ms` opacity cross-dissolve onto the perch.)
2. **Flower / Leaf Bloom (`150ms–650ms`):**
   - Closed **Flower Bud** smoothly unfurls its rounded petals (`scale 0.7 → 1.0`, petal spread `400ms easeInOut`) into a warm full bloom.
   - Resting **Leaf** smoothly unfurls to lush full width with 2 tiny matte dewdrop highlights (`surfaceTile @ 50%`).
3. **Calm Garden Petal Float (`300ms–1000ms`):**
   - **5 soft matte garden petals** (`12pt–15pt`; rendered in `accentTerracotta`/`accentOchre`/`accentSoftPlum` at `0.65` opacity with subtle `1pt` `inkMuted` edge in Dark Mode for crisp legibility against `surfaceTile`) drift calmly upward `24pt–32pt` and fade out over `700ms easeOut`, settling **100% still within `<= 1.2s`**.
4. **Audio Payoff:**
   - Plays `.boardCompleteChime` at `0ms` (plus optional `phoneme_<id>.caf` sequentially at `+420ms` when present in `resourceBundle`, cancelled cleanly on pause/exit), and `.soft` haptic `0.7`.
5. **Letter Anchor Nod (Letters Pack Only, Runs Concurrently):**
   - The quiet rounded letter + its companion **anchor silhouette** (`Cloud`, `Owl`, `Sun`, `Leaf`, `Apple`, `Mushroom`) perform a gentle `300ms` scale-nod (`1.0 → 1.08 → 1.0`, suppressed to a `250ms` opacity cross-dissolve under Reduce Motion) running **concurrently** inside the `<= 1.2s` completion window.
6. **Child-Paced Replay or Next:**
   - Tapping the bloomed flower/leaf or resting guide replays the calm nod + chime anytime.
   - A chunky wooden **Next Arrow** button (`>= 72pt` iPhone / `>= 84pt` iPad) fades in calmly (`350ms`) with zero auto-advance timer. Tapping **Next** moves cleanly to the next path/letter (wrapping around calmly after path #6).

#### Loop 3 — Companion Swap, Trail Style & Anchor Peek (Layered Discovery)
- **Tap the Guide Picker Button Anytime:** Swaps between **Honeybee**, **Garden Snail**, and **Meadow Ladybug** right in place on the path—with distinct subtle tactile cue (`woodblockTap` / soft chime)—keeping all traced progress intact!
- **Tap the Trail Mode Toggle Anytime:** Instantly toggles the already-traced trail (and upcoming strokes) between **Storybook Ribbon** and **Meadow Blossoms** so toddlers delight in seeing their finished path transform with flowers.
- **Tap the Destination Bud or Letter Anchor Anytime:** Gives the waiting flower/leaf a gentle `250ms` welcoming nod + soft `.woodblockTap`, inviting the child forward without nagging arrows or text.

---

## 4. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

All visuals use **matte painted-wood / storybook organic `Path` curves** (`cornerRadius >= 6pt`, uniform **`2.5pt` `inkPrimary`** strokes, `HSB S <= 45%`, `HSL S <= 40%`, `>= 3.0:1` non-text contrast in both Daylight Calm and Dim Airplane Cabin modes), self-contained inside `PathLetterTracer`:

1. **Honeybee:** Plump oval `accentOchre` body with 2 clean curved `inkPrimary` stripes, rounded `inkPrimary` head with two tiny curled antennae, 2 soft translucent `surfaceTile` teardrop wings, and a tiny dot eye + gentle curved smile.
2. **Garden Snail:** Rounded curled `accentTerracotta` spiral shell sitting atop a smooth elongated `accentOchreTint` body foot, rounded head end, 2 gentle curved eyestalks with dot tips, and a soft smile.
3. **Meadow Ladybug:** Smooth domed `accentTerracotta` carapace with a clean center split line and 4 balanced `inkPrimary` round spots, rounded `inkPrimary` head cap with 2 short antennae, and tiny tucked side feet.
4. **Flower (Closed Bud → Full Bloom):** Curved `accentSage` stem + 2 rounded leaves; 6 plump rounded `accentTerracotta` / `accentSoftPlum` petals radiating from an `accentOchre` center disc that spreads open smoothly on completion.
5. **Garden Leaf (Resting → Unfurled):** Smooth pointed-oval `accentSage` leaf with gentle central midrib and 3 subtle diagonal vein strokes + 2 calm matte dewdrops when unfurled.
6. **6 Letter Anchor Silhouettes:**
   - **Cloud (`C`):** 3 soft overlapping rounded lobes in `accentDustySkyTint`.
   - **Owl (`O`):** Rounded body, heart facial disc, tiny ear tufts, folded wings.
   - **Sun (`S`):** Matte `accentOchre` disc with 8 short rounded stubby rays.
   - **Leaf (`L`):** Rounded `accentSage` leaf silhouette with center rib.
   - **Apple (`a`):** Plump dimpled `accentTerracotta` fruit with short stem & small leaf.
   - **Mushroom (`m`):** Rounded `accentTerracotta` cap with 3 `surfaceTile` spots over a plump cream stem.

---

## 5. Responsive Layout (iPhone + iPad Adaptive)

- **iPhone Portrait (`375pt–430pt` wide):**
  - Calm centered vertical layout: Quiet top dot progress + Trail Toggle (`>= 64pt`) -> Generous square-ish tracing mat (`width - 40pt`, height `<= 58%` of safe area) -> Bottom shelf with Guide Picker, Path/Letter Set Toggle, and Next Arrow (when complete) — all `>= 64pt × 64pt` with `>= 16pt` spacing.
- **iPhone Landscape (`height < 420pt`):**
  - Compact layout maximizing the horizontal tracing mat: Quiet top row (`<= 56pt`, keeping the `>= 64pt` Trail Mode Toggle hit target clear of the shell `parentGateTrigger`) -> Wide rectangular tracing mat (`width - 64pt`, fills remaining safe height) with the **Letter Anchor Medallion** (`>= 48pt` visual inside padded `>= 64pt` hit target) tucked safely in the mat's top-leading interior corner (never overlapping `t=0`, `t=1`, or bottom-edge resting palms) -> Compact trailing/bottom control rail keeping all buttons **`>= 64pt × 64pt`**, verified free of Dynamic Island / home indicator clipping.
- **iPad Portrait & Landscape (Tray-Table Posture):**
  - Centered `<= 860pt` tracing mat with generous `>= 72pt–84pt` control buttons, `>= 20pt` spacing, and thick `36pt` visual track width (`64pt` hit corridor) so outstretched toddler hands trace effortlessly on an airplane tray table.

---

## 6. Testable Acceptance Criteria (for `qa-veena`, `security-bharat`, `designer-ellie`, `critic`)

1. **Color & Motion Compliance:** Zero banned hexes (`#FFFFFF`, `#000000`, `#FF0000`, `#00FF00`, `#0000FF`, `#FFD600`, neon primaries); zero rainbow gradients; all fills `HSB S <= 45%` and `HSL S <= 40%`; zero idle animations when untouched; zero confetti bursts; loop-arc + petal-bloom settles completely still within `<= 1.2s`; Reduce Motion collapses motion to `<= 250ms` opacity cross-dissolves.
2. **Tracing Math & Lift-to-Pause Logic (Unit Tested):**
   - Normalized arc-length polyline sampling accurately maps `progress` (`0.0...1.0`) to points and tangent angles for all 12 paths (6 pre-writing + 6 letters).
   - Forward monotonic projection window prevents skipping across closed/curved letters (`O`, `S`, `a`, `m`) in a single jump.
   - Lateral forgiveness corridor (`>= 56pt` on open paths; clamped to `min(targetRadius, halfMinNonAdjacentGap * 0.85)` on spirals) accepts wobbly toddler drags without dropping progress or jumping adjacent rings.
   - Lifting the finger preserves exact `currentProgress` (zero reset to `0.0`).
   - Completion threshold (`>= 0.96`) snaps cleanly to `1.0` and triggers completion exactly once per path.
   - Guide swap and trail-style toggle preserve `currentProgress` cleanly without resetting.
3. **Ergonomics & Forgiving Input:** Every interactive control (Trail Toggle, Guide Picker, Set Toggle, Next Arrow, Start Medallion, Destination Bloom) is `>= 64pt × 64pt` on iPhone and `>= 72pt × 72pt` on iPad with `>= 16pt` (`20pt` iPad) spacing; monotonic forward tap-ahead fallback supports toddlers who tap instead of dragging.
4. **100% Mute Parity & Offline Guarantee:** Fully playable with `MasterAudioMode.muted`; zero network APIs, zero remote URLs, zero TTS/Speech frameworks, zero external dependencies; `MiniGameLifecycle` (`onEnter`, `onPause`, `onResume`, `onReset`, `onExit`) cleanly resets/stops audio and timers.
5. **Playability Bar:** Must score `>= 8.0 / 10` across `critic`'s 6 toddler critique lenses.
