# Mini-Game Spec: Caterpillar Pattern Train — Wooden Pattern Sequencing (`caterpillar-pattern-train`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 4+ — On-Demand Plug-and-Play Game Expansion (Game #5)  
**Status:** Built & Verified (Stage 4+ — All Pre-Build & Post-Build Gates Passed)  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `caterpillar-pattern-train` |
| **Swift Package / Module** | `ios/Packages/Games/CaterpillarPatternTrain` (`CaterpillarPatternTrainModule`) |
| **Tile Title (Child / Accessibility)** | `Pattern Train` (2 words, 13 chars; Parent Panel displays *Caterpillar Pattern Train*; 100% wordless-playable) |
| **Parent-Facing Description** | *A smiling painted-wood caterpillar train where toddlers complete calm color-and-shape patterns to help it chug to its garden station or unfold into a patterned butterfly.* |
| **Developmental Domains (Age 3)** | `matchingAndSorting`, `causeAndEffect`, `spatialAndFineMotor`, `calmImagination` |
| **Tile Accent Token** | `accentSage` / `accentSageTint` (Soft Sage / Pale Sage in Light; Moonlit Sage / Deep Moss in Dark) |
| **Calm Tile Artwork** | Single iconic painted-wood smiling caterpillar with twin curled antennae, warm natural-wood (`surfaceTile`) head, two alternating round wooden body beads (`accentTerracotta` with carved ring + `accentDustySky` with carved rounded diamond), and tiny wooden wheels resting on a soft curved leaf rail (centered in safe box, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Distinct muted color + carved wooden shape-emblem pairings (color-blind and low-light safe), crisp dashed wooden tail sockets, sequential visual bead lift during Pattern Echo on mismatch, gentle wave ripple on match, and full visual Garden Train Chug / Butterfly Wing Unfold payoffs work 100% without sound. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#5`. |

---

## 2. CalmPlay Guardrail Alignment (Prompt-to-Montessori Translation)

To faithfully honor the **Caterpillar Pattern Train** concept while strictly obeying `AGENTS.md` and Ellie's Design System (`docs/design/design-system.md`), five raw prompt details are translated into tactile Montessori wooden-toy storytelling:

1. **Earthy Dual-Coded Pattern Beads (Replaces Pure Red/Blue Primaries):** Pure `#FF0000` / `#0000FF` are banned (`HSB S <= 45%`). Each pattern color uses an official `tokens.json` accent paired with an unmistakable **carved wooden shape emblem** (color + shape dual coding for pre-readers, color-blind accessibility, and Dim Cabin contrast `>= 3.0:1`):
   - **Warm Terracotta** (`accentTerracotta`) + **Carved Ring** ("Red")
   - **Dusty Sky** (`accentDustySky`) + **Carved Rounded Diamond** ("Blue")
   - **Muted Ochre** (`accentOchre`) + **Carved Leaf-Drop** ("Gold")
   - **Soft Sage** (`accentSage`) + **Carved Rounded Clover** ("Green")
   - **Soft Plum** (`accentSoftPlum`) + **Carved Crescent** ("Plum")
2. **Static Dashed Wooden Socket (Replaces Idle "Glowing" Outline):** Because `idleMotionAllowed = false`, the missing tail slot is **100% static when untouched**—rendered as a crisp `2.5pt` dashed `inkSecondary` ring over a recessed `surfaceSubtle` wooden peg well. Only while the child actively drags a bead within the generous magnetic zone (`>= 56pt`) does the socket softly tint its border to `feedbackGentle` (`200ms easeOut`).
3. **Calm Musical Pattern Echo (Replaces Cartoon "Boing" & Nagging Voice):** Instead of a bouncy rubber-band spring (`dampingFraction < 0.80` banned) or cartoon boing/buzzer, dropping a non-matching bead glides it calmly back to its wooden tray slot (`350ms easeInOut`, `.gentleGlideBack`). Immediately after, the caterpillar runs a **child-triggered rhythmic Pattern Echo** (`<= 1.1s` total): each existing body bead in order from front to tail gives a gentle `4pt` vertical lift (`200ms` stagger, `dampingFraction: 0.88`) while playing its **unique pentatonic marimba note** (e.g., `C4 – E4 – C4` for Terracotta – Sky – Terracotta), letting the toddler *see and hear* the pattern rhythm with zero scolding or fail states.
4. **Damped Wooden Wiggle (Replaces Hyperactive Shake):** Matching a bead locks it into the socket (`300ms easeInOut`, `dampingFraction: 0.88`) with `.matchSnap` + its pentatonic marimba note + `.soft` haptic (`0.6`), triggering a single soft front-to-back wooden-bead wave ripple (`4pt` lift per bead, settling 100% still within `<= 700ms`).
5. **Storybook Train Chug & Butterfly Unfold (Replaces Sparkle Particles):** Because sparkles, starbursts, and confetti are banned (`design-system.md` §5.3 & §7.2), completing all 2–3 missing tail segments delivers two rich, tactile matte-wood payoffs (alternating across the 5 rounds):
   - **Garden Train Chug (Rounds 1, 3, 5):** The wooden caterpillar train glides smoothly along the twig rail (`750ms–800ms easeInOut`, `.tractorRoll` + `.boardCompleteChime`) to dock beside a cozy leafy garden station on the right (with the station subtly sliding into frame on compact iPhone Portrait widths so the train enjoys a generous `60pt–90pt` chug travel), emitting **3 quiet matte-linen wooden-toy cloud puffs** (`surfaceTile` @ `45%` opacity drifting up `16pt` and fading out—zero sparkles/glitter!) before resting 100% still (`<= 1.2s`).
   - **Patterned Butterfly Unfold (Rounds 2, 4):** The caterpillar settles onto its sunny garden leaf as its tiny wooden wheels smoothly tuck/fade away (`250ms easeInOut`) and **two large, symmetrical painted-wood butterfly wings**—carrying the exact **pattern colors & carved motifs** the child just completed—unfold calmly behind its body (`600ms easeInOut`, `.leafRustle` + `.boardCompleteChime`) and lift `20pt` above the leaf to rest peacefully (`<= 1.2s`).

---

## 3. Play Experience & Multi-Step Physical Loops

### 3.1 Scene Setup (Completely Still Until Touched)
A serene storybook garden canvas (`canvasPrimary` with a soft `accentSageTint` sky-meadow horizon wash and a gentle curved wooden twig/rail track spanning the middle of the screen).
- **Center Stage — The Smiling Wooden Caterpillar Train:** Stretched horizontally along the twig rail from left to right:
  - **Caterpillar Head (Left/Front):** Chunky rounded painted-wood head (`accentOchre` / `accentSage` accent trim, `2.5pt` `inkPrimary` stroke) with two curled wooden antennae, calm dot eyes, warm curved smile, tiny rosy terracotta cheek dot, and a little carved leaf-chimney tuft on top. Tapping the head (`>= 64pt` iPhone / `>= 72pt` iPad hit target) plays the caterpillar's **Musical Pattern Echo** at any time!
  - **Filled Body Segments (2–4 beads):** Connected round wooden beads nestled along the rail, each with a tiny carved wooden wheel tucked beneath and its unmistakable dual-coded color + carved shape emblem.
  - **Missing Tail Slot(s) (2–3 dashed sockets):** Extending smoothly behind the filled segments on the twig rail:
    - The **active next slot** (immediately behind the last filled bead) displays a crisp `2.5pt` dashed `inkSecondary` circle over a recessed `surfaceSubtle` peg well (`>= 64pt` iPhone / `>= 72pt` iPad hit/snap zone).
    - Any subsequent remaining slots in the round appear as quieter `1.5pt` dashed `borderHairline` outlines (`60%` opacity), showing how many beads remain ("1, 2 more!") with zero text or numbers.
- **Lower Stage — Recessed Wooden Bead Tray:** Positioned cleanly below the rail (`>= 20pt` clear gap, comfortably above the bottom home indicator), a warm rounded wooden tray (`surfaceSubtle` with `1pt` `borderHairline`) holds **2 or 3 loose wooden pattern beads** (`>= 68pt × 68pt` iPhone / `>= 84pt × 84pt` iPad touch targets, `>= 20pt` spacing). Each tray bead represents a distinct color+shape choice for the round (replenishing cleanly after a correct placement so the child can complete 2–3 slots without running out of pieces).

### 3.2 Three Multi-Step Physical Cause-and-Effect Loops

#### Loop 1 — Pattern Bead Dragging, Match Snap & Self-Correcting Pattern Echo (Core Loop)
1. **Pick Up & Drop (Dual-Mode Forgiving Input):**
   - **Primary (Forgiving Drag):** Touching any loose bead in the lower wooden tray lifts it calmly (`scale 1.06`, `<= 6%` contact shadow, soft `.woodblockTap` + `.soft` haptic `0.5`). As the dragged bead enters the **generous `>= 56pt` magnetic snap radius** of the active dashed tail slot, the slot rim softly shifts to `feedbackGentle` (`200ms easeOut`).
   - **Secondary (Tap-to-Try Fallback for Age-3 Motor Support):** Tapping a bead in the tray smoothly glides it along a gentle arc directly to the active dashed tail slot (`340ms easeInOut`), running the exact same match or gentle-return feedback as dragging.
   - **Released Far Outside Slot:** Gently glides back to its tray well (`350ms easeInOut`, zero sound penalty).
2. **Matching Bead Dropped (`bead.kind == activeSlot.expectedKind`):**
   - The bead snaps neatly onto the caterpillar's tail (`300ms easeInOut`, `dampingFraction: 0.88`), revealing its tiny wooden wheel underneath and locking into the body chain.
   - Audio & Haptics: Warm `.matchSnap` + that bead's **distinct pentatonic marimba tone** (`C4`, `E4`, `G4`, `D4`, or `A4`) + `.soft` haptic (`0.6`).
   - **Happy Caterpillar Wiggle:** A single damped front-to-back wave ripple (`4pt` gentle vertical lift per segment, `90ms` stagger, `dampingFraction: 0.88`) travels down the caterpillar's body while its antennae give a warm `6°` nod, coming to **100% static rest within `<= 700ms`**.
   - If another missing slot remains, the next dashed socket smoothly activates (`250ms easeInOut`) while the tray bead gently reappears in its well (`250ms` opacity fade) ready for the next drag.
3. **Non-Matching Bead Dropped (`bead.kind != activeSlot.expectedKind` — Zero Fail State):**
   - The bead **glides gently back** to its wooden tray well (`350ms easeInOut`, `.gentleGlideBack`, zero buzzer, zero red X, zero shake, zero sad face).
   - **Rhythmic Pattern Echo (`<= 1.2s` hard ceiling):** Immediately after the glide starts, the caterpillar's **existing filled segments** highlight in order from front to tail (`200ms` per bead for 3–4 beads, tightening to `155ms` per bead when 5–6 beads are filled so the full sequence + settle finishes strictly `<= 1.2s`): each bead lifts `4pt` with a soft `1.08` scale pulse (`dampingFraction: 0.88`; opacity halo in Reduce Motion) and plays its **distinct pentatonic marimba note** (`C4 – E4 – C4…`). The active dashed slot gives one quiet `<= 15%` border highlight at the beat where the missing piece belongs, then returns to 100% stillness—teaching the pattern rhythm musically and visually with 100% mute parity! Any new touch or drag immediately cancels an in-flight Pattern Echo or wave ripple so toddler input is never blocked.

#### Loop 2 — Completion Payoff (Garden Train Chug / Butterfly Unfold) & Child-Paced Next Round
When the final missing tail segment of the round snaps into place:
1. **Joyful Completion Lock (`0ms–350ms`):** The final bead snaps in with `.boardCompleteChime` + `.soft` haptic (`0.7`), the caterpillar's eyes curve into a peaceful happy smile (`◡ ◡`), and the lower tray beads softly fade out (`300ms easeInOut`).
2. **Alternating Storybook Payoff (`300ms–1150ms`, settling 100% still within `<= 1.2s`):**
   - **Garden Train Chug (Rounds 1, 3, 5):** Plays soft `.tractorRoll` as the completed caterpillar train glides smoothly rightward along the wooden twig rail (`750ms–800ms easeInOut`, `60pt–90pt` travel) to dock beside a cozy **garden destination prop** (mossy berry bush, wooden acorn arch, or twilight clover patch). Three small matte-linen cloud puffs (`surfaceTile` @ `45%` opacity, `10pt–16pt` circles) drift gently up `16pt` from the leaf chimney and fade cleanly away—zero sparkles or particles.
   - **Patterned Butterfly Unfold (Rounds 2, 4):** Plays soft `.leafRustle` as the tiny wooden wheels smoothly tuck/fade away (`250ms easeInOut`) and two large, symmetrical **painted-wood butterfly wings**—decorated with the exact **pattern colors & carved shape motifs** the toddler just assembled—unfold gracefully behind the caterpillar's body (`600ms easeInOut`, `dampingFraction: 0.88`) and lift the butterfly `20pt` above the twig rail to rest calmly in open-wing splendor.
3. **Child-Paced "Next Train" Wooden Toy Button:**
   - **Zero auto-advancing timer.** The completed train or butterfly rests peacefully for as long as the child wishes to admire or tap it.
   - A chunky painted-wood **Next Train** forward-arrow button (`>= 76pt × 76pt` iPhone / `>= 88pt × 88pt` iPad) fades in calmly (`350ms easeInOut`) in the lower tray zone alongside a quiet **5-dot round indicator** (`• ○ ○ ○ ○`, zero text).
   - Tapping Next Train smoothly cross-dissolves (`350ms easeInOut`) into the next curated pattern round.

#### Loop 3 — Musical Caterpillar Play & Post-Completion Greeting (Layered Discovery)
- **Tap the Caterpillar Head or Any Filled Segment (Mid-Round):** Tapping the head plays the full **Musical Pattern Echo** across all currently filled segments (`<= 1.1s` then static), letting the toddler replay the musical pattern melody anytime! Tapping any individual filled segment plays its single pentatonic marimba note with a gentle `300ms` `4pt` hop—turning the caterpillar itself into a calm Montessori pentatonic xylophone!
- **Tap the Completed Train or Butterfly (Post-Completion):** Tapping the docked train gives a gentle `300ms` wooden-wheel rock + `.woodblockTap`; tapping the resting butterfly gives one calm `450ms` wing-fold-and-open flutter + `.leafRustle` (settling immediately to static rest).

### 3.3 Five Curated Rounds (Gentle Early-Patterning Progression)

| Round | Pattern Rule | Visible Prompt Segments | Missing Tail Slots | Tray Choices | Bead Palette & Carved Motifs | Completion Payoff |
| :---: | :---: | :--- | :---: | :---: | :--- | :--- |
| **1** | `AB` | `A – B – A` | **2** (`B`, `A`) | **2** (`A`, `B`) | `A`: Warm Terracotta (Ring, `C4`)<br>`B`: Dusty Sky (Diamond, `E4`) | **Garden Train Chug** → Berry Station |
| **2** | `AB` | `A – B – A` | **2** (`B`, `A`) | **3** (`A`, `B`, distractor `C`) | `A`: Muted Ochre (Leaf, `G4`)<br>`B`: Soft Sage (Clover, `D4`)<br>`C`: Warm Terracotta (Ring) | **Butterfly Unfold** (Ochre & Sage wings) |
| **3** | `AB` | `A – B – A` | **3** (`B`, `A`, `B`) | **3** (`A`, `B`, distractor `C`) | `A`: Dusty Sky (Diamond, `E4`)<br>`B`: Warm Terracotta (Ring, `C4`)<br>`C`: Muted Ochre (Leaf) | **Garden Train Chug** → Acorn Station |
| **4** | `AAB` | `A – A – B – A` | **2** (`A`, `B`) | **3** (`A`, `B`, distractor `C`) | `A`: Soft Sage (Clover, `D4`)<br>`B`: Warm Terracotta (Ring, `C4`)<br>`C`: Dusty Sky (Diamond) | **Butterfly Unfold** (Sage & Terracotta wings) |
| **5** | `ABC` | `A – B – C` | **3** (`A`, `B`, `C`) | **3** (`A`, `B`, `C`) | `A`: Warm Terracotta (Ring, `C4`)<br>`B`: Muted Ochre (Leaf, `G4`)<br>`C`: Soft Plum (Crescent, `A4`) | **Garden Train Chug** → Lavender Station |

After Round 5, tapping Next Train cycles smoothly back to Round 1 (`1 → 2 → 3 → 4 → 5 → 1`).

---

## 4. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

All visuals use **matte painted-wood organic `Path` curves** (`cornerRadius >= 6pt`, zero sharp spikes, zero glossy gradients, `HSB S <= 45%`, `>= 3.0:1` non-text contrast in both Daylight Calm and Dim Airplane Cabin modes).

| Element | Mandatory Visual Landmarks (`Path` Blueprint) | Palette Tokens |
| :--- | :--- | :--- |
| **Caterpillar Head (Locomotive Front)** | Friendly plump rounded oval head slightly taller than body beads, painted in **neutral natural unpainted wood** (`surfaceTile` across all 5 rounds so it never collides visually with any pattern bead color!), with **twin curved wooden antennae** ending in soft round knobs, a cute curved **leaf-chimney tuft** at the crown, calm minimalist dot eyes (`◡ ◡` curved smile on completion), gentle curved smile, soft rosy terracotta cheek dot, and a small carved wooden front wheel underneath (tucked away on Butterfly Unfold). | Natural-wood `surfaceTile` fill with uniform `2.5pt` rounded `inkPrimary` stroke, `inkSecondary` trim, `accentTerracotta` tiny cheek dot (zero specular gloss). |
| **Pattern Body Beads & Tray Beads** | Chunky round wooden beads with `2.5pt` `inkPrimary` rounded outlines, subtle inner rim ring, a tiny dark-wood wheel (`inkSecondary` / `surfaceSubtle` with `inkPrimary` hub) tucked beneath placed body beads (fading smoothly away on Butterfly Unfold), and a **large, high-contrast centered carved shape motif** (`CalmColors.illustrationCream` fill with uniform `2.0pt–2.5pt` rounded `inkPrimary` outline for crisp Light & Dark contrast): **Ring** (`accentTerracotta`), **Rounded Diamond** (`accentDustySky`), **Leaf-Drop** (`accentOchre`), **Rounded Clover** (`accentSage`), **Crescent** (`accentSoftPlum`). | Strictly `tokens.json` accents + `CalmColors.illustrationCream` + `inkPrimary` (`>= 3.0:1` Light & Dark). |
| **Missing Tail Socket (Dashed Slot)** | Active slot: crisp `2.5pt` dashed circle (`dash: [6, 5]`, round caps) in `inkSecondary` over a recessed `surfaceSubtle` peg well with a tiny quiet center peg dot (`6pt`, `inkMuted`). Shifts rim to `feedbackGentle` (`3pt` solid/dashed) only while a dragged bead hovers within `>= 56pt`. Subsequent future slots: quiet `1.5pt` dashed `borderHairline` outline at `60%` opacity. | `surfaceSubtle`, `inkSecondary`, `borderHairline`, `feedbackGentle` (active hover only). |
| **Painted-Wood Butterfly Wings (Rounds 2 & 4)** | Four large, rounded organic scalloped wing lobes (upper forewings + lower hindwings) emerging symmetrically behind the caterpillar body, divided into clean matte-wood panels painted in the round's **exact completed pattern colors** with matching **carved motif medallions** on each wingtip. | Round's exact pattern tokens (`accentOchre`, `accentSage`, `accentTerracotta`) + `2.5pt` `inkPrimary` rounded outline. |
| **Garden Twig Rail & Destination Stations (2–3 Calm Layers)** | Layer 1: Soft paper/meadow backdrop (`canvasPrimary` + subtle `accentSageTint` upper wash). Layer 2: Gentle rolling meadow hill (`accentSageTint` / `surfaceSubtle` curve). Layer 3: Horizontal curved wooden twig-rail track (`inkMuted` / `borderHairline` with small static wooden leaf accents) leading to a quiet destination prop on the right edge (berry cluster, wooden acorn arch, or clover tuft). | Strictly `tokens.json` semantic tokens; zero busy patterns, zero idle motion. |

---

## 5. Adaptive Layout & Airplane Cabin Ergonomics

| Posture | Layout & Reach Design |
| :--- | :--- |
| **iPhone Portrait** | **Top Safe Zone:** `>= 64pt` clearance below safe area (clear of top-leading `600ms` hold Back-to-Tiles button and top-center T-2m wind-down moon). **Mid Stage (Caterpillar Rail):** Full-width rail (`20pt` outer margins, `~335pt–353pt` span) comfortably fitting the caterpillar head + 5–6 slightly overlapping beads (`~46pt–54pt` visual diameter, with the active dashed slot exposing a padded **`>= 64pt × 64pt`** hit/drop zone and `>= 56pt` magnetic snap radius). **Lower Stage (Wooden Bead Tray):** Centered horizontal wooden tray below the rail (`>= 24pt` vertical separation) holding 2–3 loose beads with **`>= 68pt × 68pt`** touch targets and **`>= 20pt`** spacing, well above the bottom home indicator. On completion, tray beads fade out and the wooden **Next Train** button (`>= 76pt × 76pt`) fades in. |
| **iPhone Landscape** | Wide scenic garden rail across the upper-center keeping the caterpillar head clear of the top-leading **`80pt × 80pt`** Back-to-Tiles corner safe zone (`64pt` hit + `16pt` inset) and respecting horizontal safe-area insets, with generous bead sizing (`~56pt–64pt`) and the recessed wooden bead tray centered cleanly below with short, effortless drag paths (`<= 120pt`). |
| **iPad Portrait & iPad Landscape (Primary Tray-Table Posture)** | Centered Montessori stage capped at **`<= 960pt` max width**: generous caterpillar head + 5–6 chunky wooden beads (`~72pt–88pt` visual diameter) along a wide garden twig rail, with the lower wooden bead tray raised cleanly above the bottom bezel for resting toddler wrists (`>= 84pt × 84pt` bead touch targets, `>= 24pt` spacing, `>= 88pt × 88pt` Next Train button). |
| **Daylight Calm & Dim Airplane Cabin** | Automatically follows iOS `ColorScheme` via `CoreDesignSystem` tokens (`Warm Oat / Pale Sage` in Light; `Charcoal-Taupe / Deep Moss` in Dark). Zero `#FFFFFF`, zero `#000000`, `HSB S <= 45%`, `>= 3.0:1` silhouette contrast in both modes. |
| **Reduce Motion Support** | When `@Environment(\.accessibilityReduceMotion)` is enabled: bead drags/snaps, gentle returns, Pattern Echo highlights, Train Chug arrival, and Butterfly Wing Unfold convert to calm **`250ms` opacity/state cross-dissolves** (zero continuous wave lifts or sliding travel arcs). |

---

## 6. Offline, Audio & Lifecycle Requirements

- **100% Offline & Zero External Dependencies:** Pure SwiftUI + `CoreDesignSystem` + `MiniGameKit` inside `ios/Packages/Games/CaterpillarPatternTrain`. Zero network calls, zero remote URLs, zero third-party SDKs, zero extra permissions, and **zero modifications required to `MiniGameKit`** (reuses existing offline synthesized `CalmAcousticCue` cases!).
- **Audio Contract (`CalmAudioService` & Existing `CalmAcousticCue`):**
  - **Pattern Bead Pentatonic Voices (Existing Cues):** Warm Terracotta → `.marimbaC4`, Soft Sage → `.marimbaD4`, Dusty Sky → `.marimbaE4`, Muted Ochre → `.marimbaG4`, Soft Plum → `.marimbaA4`.
  - **Interaction & Payoff Cues (Existing Cues):** Pick-up & train tap → `.woodblockTap`; match snap → `.matchSnap` + bead marimba note; wrong-color glide back → `.gentleGlideBack` (followed by sequential bead marimba notes for Pattern Echo); Train Chug payoff → `.tractorRoll` + `.boardCompleteChime`; Butterfly Unfold & wing tap → `.leafRustle` + `.boardCompleteChime`.
  - Respects `MasterAudioMode` (`normalSoft`, `quiet`, `muted`), hardware Silent switch, and Bluetooth headphone unplug.
- **Haptics Contract (`CalmHapticService`):** Strictly `.soft` impact (`0.5` on pick-up / segment tap, `0.6` on match snap, `0.7` on round completion). Zero `.heavy`, `.rigid`, or error buzzes.
- **Clean Lifecycle & Interruption Resilience (`MiniGameLifecycle`):**
  - Uses discrete SwiftUI state animations (`dampingFraction >= 0.85`, settling `<= 1.2s`) with **zero** `TimelineView`, `CADisplayLink`, or repeating `Timer` loops (`0%` idle CPU/GPU).
  - All async `Task`s (Pattern Echo sequential highlight, happy wave ripple, Train Chug / Butterfly Unfold sequence) are stored and cancelled deterministically in `onPause()` and `onExit()`.
  - `onPause()` (backgrounding, Control Center, Calm Session Blocker) safely resets any active drag (`draggingBeadID = nil`, `dragOffset = .zero`), returning a held bead cleanly to its tray slot with zero stuck state.
  - `onExit()` cancels all tasks and calls `context.audio.stopAllForCurrentGame()`. Re-entering from the Home Grid starts cleanly at Round 1.

---

## 7. Testable Acceptance Criteria (`CP-1` – `CP-8`)

| ID | Criterion | Verification Method |
| :--- | :--- | :--- |
| **CP-1** | **Plug-and-Play Module Isolation & Registry:** Lives strictly in `ios/Packages/Games/CaterpillarPatternTrain` conforming to `MiniGameModule`, registered with 1 line in `GameRegistry.swift`, importing only `SwiftUI`, `CoreDesignSystem`, and `MiniGameKit` (zero sibling-game or `AppShell` imports, zero `MiniGameKit` edits required). | Build inspection + `Package.swift` / `GameRegistry.swift` audit. |
| **CP-2** | **Core Drag/Tap Pattern Matching & Forgiving Snap:** Dragging a matching bead from the tray within `>= 56pt` of the active dashed tail slot (or tapping the tray bead) snaps it smoothly onto the caterpillar (`dampingFraction >= 0.85`), plays `.matchSnap` + its pentatonic marimba note, runs a gentle damped wave ripple (`<= 700ms` settle), and activates the next missing slot. | Unit tests for pattern state machine & round progression + simulator walkthrough. |
| **CP-3** | **Gentle Mismatch Return & Musical Pattern Echo (Zero Fail States):** Dropping or tapping a non-matching bead glides it calmly back to the tray (`350ms easeInOut`, `.gentleGlideBack`, zero buzzer/red X/shake) and triggers the caterpillar's sequential Pattern Echo across existing filled segments (`<= 1.1s` total, then 100% static). | Unit tests for mismatch handling & Pattern Echo sequence + UI walkthrough. |
| **CP-4** | **Dual Completion Payoffs (Train Chug & Butterfly Unfold — Zero Sparkles):** Completing all 2–3 missing slots triggers the **Garden Train Chug** (Rounds 1, 3, 5 — smooth rail glide + 3 matte-linen cloud puffs) or **Patterned Butterfly Unfold** (Rounds 2, 4 — symmetrical patterned wings), settling to **100% static rest within `<= 1.2s`**. Zero sparkles, zero confetti, zero auto-advance. | End-to-end completion walkthrough across Rounds 1–5 + static-idle check. |
| **CP-5** | **5 Curated Rounds & Musical Xylophone Discovery:** Rounds progress cleanly (`AB` 2-slot → `AB` 2-slot w/ distractor → `AB` 3-slot → `AAB` 2-slot → `ABC` 3-slot → loops to Round 1) via a chunky wooden **Next Train** button (`>= 76pt` iPhone / `>= 88pt` iPad) with 5-dot indicator. Tapping the caterpillar head replays Pattern Echo; tapping individual filled beads plays their pentatonic notes. | Multi-round playthrough + unit tests for round cycling & state reset. |
| **CP-6** | **Unmistakable Organic `Path` Art, Dual-Coded Motifs & Dual-Mode Palette:** Caterpillar head, dual-coded color+shape beads, dashed wooden sockets, twig rail, garden stations, and patterned butterfly wings render via organic `Path` curves with `>= 3.0:1` non-text contrast in both Daylight Calm (Light) and Dim Airplane Cabin (Dark) modes, zero `#FFFFFF`/`#000000`, and `HSB S <= 45%`. | Visual & token audit in Light and Dark modes (iPhone + iPad). |
| **CP-7** | **100% Mute Parity, Ergonomics & Reduce Motion:** Full game is 100% playable and rewarding when Muted (or Silent switch ON). All interactive targets meet `>= 64pt` (iPhone) / `>= 72pt` (iPad) with `>= 16pt`/`20pt` spacing, clear of top-leading Back button and top-center T-2m moon. Reduce Motion converts spatial arcs/waves to `250ms` cross-dissolves. | Mute walkthrough + multi-posture layout & Reduce Motion verification. |
| **CP-8** | **100% Offline, Interruption Resilience & Zero Anti-Patterns:** Cold launch in Airplane Mode succeeds with zero network calls; mid-drag interruption safely restores the held bead; `onExit()` cancels tasks and silences audio immediately; zero timers, scores, streaks, or text dependencies exist. | Airplane Mode test, interruption test, unit tests, and Bharat's read-only audit. |
