# Mini-Game Spec: Balance Scale Bridge — Wooden Counterweight & Bridge Crossing (`balance-scale-bridge`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 4+ — On-Demand Plug-and-Play Game Expansion (Game #4)  
**Status:** Built & Verified (Stage 4+ — All Pre-Build & Post-Build Gates Passed)  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `balance-scale-bridge` |
| **Swift Package / Module** | `ios/Packages/Games/BalanceScaleBridge` (`BalanceScaleBridgeModule`) |
| **Tile Title (Child / Accessibility)** | `Balance Bridge` (2 words, 14 chars; Parent Panel displays *Balance Scale Bridge*; 100% wordless-playable) |
| **Parent-Facing Description** | *A chunky wooden balance scale spanning a quiet creek where toddlers add and remove unit blocks to level the bridge and help a little woodland friend cross.* |
| **Developmental Domains (Age 3)** | `earlyCounting`, `causeAndEffect`, `spatialAndFineMotor`, `calmImagination` |
| **Tile Accent Token** | `accentDustySky` / `accentDustySkyTint` (Dusty Sky / Mist Blue in Light; Twilight Sky / Deep Slate in Dark) |
| **Calm Tile Artwork** | Single iconic chunky painted-wood under-slung balance scale centered over a soft dusty-sky creek curve, with a warm ochre `2`-dot weight block in the left hanging cradle and two unit blocks balancing the right hanging cradle (no extra animals or background trees; centered in safe box, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Clear physical beam tilt angle, carved subitizing dots (`1–5`) that illuminate one-by-one as blocks land, gentle over-tip tilt inviting block removal, calm sage (`feedbackGentle`) level-seal glow at the fulcrum, and the living wooden friend trotting smoothly across the leveled bridge work 100% without sound. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#4`. |

---

## 2. CalmPlay Guardrail Alignment (Prompt-to-Montessori Translation)

To faithfully honor the core **Balance Scale Bridge** concept while strictly obeying `AGENTS.md` and Ellie's Design System (`docs/design/design-system.md`), two overstimulating tropes are elevated into tactile Montessori toybox storytelling:

1. **Bridge Crossing Payoff (Replaces Confetti & Neon Checkmark):** Because `AGENTS.md` §2 bans confetti bursts and flashing popups, leveling the wooden beam delivers a far richer age-3 cause-and-effect payoff: the beam **locks flush against both creek banks**, the center wooden fulcrum lights up with a calm **soft sage (`feedbackGentle`) level-seal medallion** (gentle `<= 15%` opacity pulse once), and a waiting **painted wooden woodland friend** happily trots across the leveled bridge to a cozy wooden picnic stump on the far bank!
2. **Damped Wooden Physics (Replaces Rubber-Band Wobble):** Instead of hyperactive spring overshoot (`dampingFraction < 0.80` is banned), each block drop and removal uses **warm, weighted wooden-beam damping** (`response: 0.45, dampingFraction: 0.88` on normal tilts; `response: 0.50, dampingFraction: 0.85` on over-tip settle) so the scale feels like real solid beechwood—visibly responsive, calm, and always resting completely still within `<= 0.8s`.

---

## 3. Play Experience & Multi-Step Physical Loops

### 3.1 Scene Setup (Completely Still Until Touched)
A quiet woodland creek (`accentDustySkyTint` / `accentDustySky` water band) winds gently across the mid-lower canvas between two soft mossy banks (`accentSageTint` / `accentSage`).
- **Center Stage — The Under-Slung Wooden Balance Scale Bridge:** A chunky, hand-carved wooden A-frame fulcrum pedestal stands mid-creek supporting a **broad, flat-topped horizontal wooden bridge beam** (`accentOchre` / warm oak grain). Because the two wooden cradles hang **underneath** the beam ends on short counter-rotated wooden/rope struts (classic under-slung beam balance), the **top bridge walkway stays 100% unobstructed** for the woodland friend to walk cleanly from bank to bank with zero clipping!
  - **Left Hanging Cradle (Fixed Target Weight):** Suspended beneath the left end of the beam sits one **large carved target weight block** displaying **both** a crisp `SF Pro Rounded` numeral (`1`–`5`) AND **matching recessed subitizing dots** in canonical dice/domino arrangements (`1` center, `2` diagonal, `3` triangle/diagonal, `4` square corners, `5` quincunx). Because it is heavier than the empty right cradle, the left end of the bridge beam rests down near the left bank while the right end tilts upward (`~16°` max tilt).
  - **Right Hanging Cradle (Generous Wooden Bowl):** Suspended beneath the tilted-up right end of the beam sits an open, curved wooden cradle bowl ready to receive unit blocks.
  - **Left Bank — Waiting Woodland Friend:** Resting calmly on the left mossy bank (with a `>= 64pt` iPhone / `>= 72pt` iPad tap target) sits a painted wooden toy animal (rotating across 5 curated rounds), facing the bridge toward that round's cozy destination prop on the right bank.
  - **Supply Tray — Neat Pile of Identical Unit Blocks:** Positioned on the right side in Landscape (and in a clean **2-row × 3-column** recessed wooden tray below the creek in iPhone Portrait), the supply tray holds **`targetCount + 2` (capped at `6`, minimum `4`)** identical chunky wooden unit blocks displaying a **single crisp carved center dot** (no tiny numeral clutter), ensuring the toddler can always both **solve the balance** AND **experiment with dropping 1–2 extra blocks** to discover over-tipping!

### 3.2 Three Multi-Step Physical Cause-and-Effect Loops

#### Loop 1 — Counterweight Dragging, Counting & Self-Correcting Over-Tip (Core Loop)
1. **Pick Up & Drop (Dual-Mode Forgiving Input):**
   - **Primary (Forgiving Drag):** Touching any unit block in the supply pile lifts it calmly (`scale 1.05`, subtle `<= 6%` contact shadow, soft wooden *tok* + `.soft` haptic `0.5`). Releasing anywhere within a **generous `>= 56pt` magnetic drop zone** around the right bowl smoothly glides the block into the bowl (`300ms easeInOut`, damped settle). Dropping far outside the bowl simply glides the block gently back to the supply pile (`350ms easeInOut`, zero buzzer/error).
   - **Secondary (Tap-to-Add Fallback for Age-3 Motor Support):** Tapping a unit block in the supply pile glides it smoothly along a gentle arc directly into the right wooden bowl (`380ms easeInOut`).
2. **Physical Tilt, Visual Counting & Acoustic Feedback:**
   - Each block settles neatly into the right bowl (stacked/nestled visibly up to `6` blocks in a clean 2-row wooden pyramid/grid so every single block remains countable at a glance!).
   - As each block lands (`count = 1, 2, ...`):
     - Soft wooden clunk + **ascending warm pentatonic marimba counting tone** via `CalmAcousticCue` (`1 = .marimbaC4`, `2 = .marimbaD4`, `3 = .marimbaE4`, `4 = .marimbaG4`, `5 = .marimbaA4`; for over-tip `count > targetCount`, a soft heavy low wooden thud `.acornDrop`) + `.soft` haptic (`0.6`).
     - **Optional Future Spoken Counting Hook:** In v1, pure ascending offline marimba tones play via `CalmAudioService.playAcousticCue` (zero robotic TTS, zero empty `Resources` folder). If warm human voice clips (`count_1.caf` … `count_5.caf`) are later added to `Bundle.module`, the controller checks `Bundle.module.url(forResource:withExtension:)` before calling `playLocalSound`, falling back seamlessly to the marimba note.
     - **Subitizing Dot Match:** On the large left weight block, the corresponding carved dot (`1..min(rightCount, targetCount)`) softly fills with warm ochre/sage ink, giving instant 1-to-1 visual correspondence (100% mute parity).
     - **Beam Tilt Physics:** The beam angle interpolates smoothly from `theta = -16°` (left heavy) toward `0°` (level) proportional to `(rightCount - targetCount) / max(targetCount, 2)`, clamped to `[-16°, +14°]`, animated with `spring(response: 0.45, dampingFraction: 0.88)`.
3. **Over-Tipped State (`rightCount > targetCount` — Zero Fail State):**
   - Dropping too many blocks tips the right pan **down below level** (`+8°` to `+14°`) with a **playful, gentle heavy-wood settle** (`response: 0.50, dampingFraction: 0.85` — zero harsh shake, zero buzzer, zero red X).
   - The waiting animal on the left bank tilts its head gently (`6°`, `300ms easeInOut`), and the topmost excess block in the right cradle gains a **distinct `accentTerracotta` (`2.5pt`) rim highlight** plus a gentle **`4°` playful tilt** (clearly contrasting against the `accentOchre` block body at `>= 3.0:1`), visually inviting the toddler to remove an extra block.
   - **Unified Bowl Removal Hit Target (`>= 72pt` iPhone / `>= 88pt` iPad):** Tapping **or** dragging anywhere on the right hanging bowl (unified bowl-level hit zone—never requiring tiny per-block precision inside a 4–6 block stack) smoothly lifts and returns the **topmost block** back to the supply tray (`350ms easeInOut`) with a soft wooden `.woodblockTap` and `.soft` haptic (`0.5`), raising the beam back toward level.

#### Loop 2 — Level Lock, Bridge Crossing Payoff & 5-Round Progression
When `rightCount == targetCount` (either by adding up to target OR by removing excess blocks from an over-tipped bowl):
1. **Level Lock (`0ms–450ms`):** The wooden beam eases cleanly to **`0°` horizontal**, aligning flush with the left and right mossy banks while both balanced cradles hang peacefully beneath the deck.
2. **Calm Confirmation (`350ms–700ms`):**
   - A warm wooden latch *click* + **`boardCompleteChime`** (pentatonic marimba chord, `<= -12 LUFS`) + `.soft` haptic (`0.7`).
   - The circular **wooden fulcrum level-medallion** at the center of the beam shifts calmly to **`feedbackGentle` (Calm Moss / Soft Moss)** with a uniform `2.5pt` `inkPrimary` rim, subtle etched balance-bar mark, and a single quiet `<= 15%` opacity halo pulse (settling cleanly; `250ms` opacity-only in Reduce Motion).
   - **Post-Level Settled State:** Once leveled, the balance scale and supply tray remain **calmly locked/settled** for the rest of the round (preventing accidental block removal from stranding the crossing animal); the remaining supply blocks gently fade out (`350ms`) as the chunky wooden **Next Bridge** button takes their place in the tray zone.
3. **Living Bridge Crossing (`450ms–1150ms`):**
   - The waiting wooden woodland friend smoothly trots/waddles across the **unobstructed top wooden bridge deck** from the left bank to the right bank (`~700ms easeInOut`, with a gentle 2-step hop/waddle arc, coming to **100% static rest within `<= 1.2s`** total from lock!).
   - Upon reaching the right bank beside that round's destination prop (carrot patch, lily-pad nook, mossy log, oak stump with acorns, or clover meadow tuft), the friend closes its eyes in a happy curved smile (`◡ ◡`) and plays its gentle animal cue (`rabbitHop`, `duckQuack`, `foxYip`, `squirrelChirp`, or `sheepSoft`).
4. **Child-Paced "Next Bridge" Wooden Toy Button:**
   - **Zero auto-advancing timer.** The completed bridge scene rests peacefully for as long as the child wants to admire it (and tapping the happy friend on the right bank—`>= 64pt` iPhone / `>= 72pt` iPad target—makes it give a calm `300ms` nod with its soft sound).
   - A chunky, toddler-readable **painted wooden forward-arrow toy button** (`>= 76pt × 76pt` iPhone / `>= 88pt × 88pt` iPad, matching `MeadowAnimalSorter`'s friendly wooden arrow button) fades in calmly (`350ms easeInOut`) in the supply tray zone alongside a quiet **5-dot round indicator** (`• ○ ○ ○ ○`, zero text).
   - Tapping the Next Bridge button calmly cross-dissolves (`350ms easeInOut`) to the next curated weight round.

#### Loop 3 — Tactile Counting Hint & Friend Greeting (Layered Discovery)
- **Tap the Big Left Weight Block:** Plays a gentle wooden `.woodblockTap` and illuminates its carved subitizing dots **cumulatively** with soft opacity ramps (`1`, then `1+2`, ..., `1..N`, `160ms` cadence, total `<= 1.0s`, briefly holding before settling smoothly back to match `rightCount`—never blinking/strobing, and collapsing to a `250ms` soft glow when Reduce Motion is enabled).
- **Tap the Waiting Woodland Friend (Before Crossing):** The animal (`>= 64pt` iPhone / `>= 72pt` iPad target) gives a calm, curious nod (`300ms easeInOut`) and emits its soft acoustic cue (`rabbitHop` / `duckQuack` / `foxYip` / `squirrelChirp` / `sheepSoft`), deepening emotional motivation to build the bridge for their friend!

### 3.3 Five Curated Rounds (Gentle Early-Numeracy Sequence)
Starting with `2` (matching the prompt's canonical first impression, immediately graspable by a 3-year-old) and rotating smoothly through `1–5`:

| Round | Target Weight (`N`) | Supply Pile Count | Waiting Woodland Friend | Right-Bank Destination Prop | Friend Acoustic Cue |
| :--- | :---: | :---: | :--- | :--- | :--- |
| **1** | **2** | 4 unit blocks | **Woodland Rabbit** | Crisp carrot patch on mossy mound | `rabbitHop` |
| **2** | **3** | 5 unit blocks | **Meadow Duckling** | Cozy lily-pad water nook | `duckQuack` |
| **3** | **1** | 4 unit blocks | **Little Fox Cub** | Warm mossy hollow log | `foxYip` |
| **4** | **4** | 6 unit blocks | **Foraging Squirrel** | Chunky oak stump with acorns | `squirrelChirp` |
| **5** | **5** | 6 unit blocks | **Tiny Lamb** | Soft clover meadow tuft | `sheepSoft` |

After Round 5, tapping Next Bridge cycles smoothly back to Round 1 (`2 → 3 → 1 → 4 → 5 → 2`).

---

## 4. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

All visuals use **matte painted-wood organic `Path` curves** (`cornerRadius >= 6pt`, zero sharp spikes, zero glossy gradients, `HSB S <= 45%`, `>= 3.0:1` non-text contrast in both Daylight Calm and Dim Airplane Cabin modes).

| Element | Mandatory Visual Landmarks (`Path` Blueprint) | Palette Tokens |
| :--- | :--- | :--- |
| **Wooden Fulcrum & Bridge Beam** | Sturdy trapezoidal A-frame wooden base planted in the creek with rounded chamfered corners (`8pt`), central circular pivot pin (`24pt` diameter), and a **broad, flat-topped wooden plank bridge deck** (`16pt–20pt` tall) with gentle plank end-caps that visually dock flush against the left and right bank ledges when horizontal (`0°`). Center fulcrum carries the circular **level-seal medallion** (`36pt`, shifts from `surfaceSubtle` to `feedbackGentle` on level lock). | Beam & Base: `accentOchre` / `surfaceSubtle` with uniform `2.5pt` rounded `inkPrimary` stroke (ensuring `>= 3.0:1` Light & Dark contrast); Medallion: `surfaceSubtle` → `feedbackGentle` with `2.5pt` `inkPrimary` rim. |
| **Under-Slung Wooden Cradle Bowls (Left & Right)** | Curved, flat-bottomed wooden cradle baskets **suspended beneath** each end of the bridge beam via twin short vertical wooden/rope struts (counter-rotated `-beamAngle` so blocks always sit upright like a real hanging beam balance, leaving the top bridge deck 100% clear for crossing!). Wide flared rim clearly reads as a "bowl/basket" within 1 second. | `surfaceTile` interior with `accentTerracotta` / `accentOchre` wooden cradle rim and `2.5pt` `inkPrimary` rounded outline (`>= 3.0:1` contrast against creek & sky). |
| **Large Target Weight Block (Left Cradle)** | Chunky rounded wooden cube (`>= 64pt` iPhone / `>= 84pt` iPad) nestled inside the left hanging cradle. Features a warm painted face (`accentTerracotta` wood trim on `surfaceTile`), a bold `SF Pro Rounded` numeral (`26pt–36pt`, `inkPrimary`), and **large recessed subitizing dots** (`9pt–12pt` circles with `inkPrimary` rims) in canonical dice patterns that fill cleanly with `feedbackGentle` as unit blocks match them. | `surfaceTile` face, `accentTerracotta` wood trim, `inkPrimary` numeral & dot outlines, `feedbackGentle` matched-dot fill. |
| **Identical Unit Blocks (Supply Tray & Right Cradle)** | Tactile rounded wooden squares (`46pt–56pt` visual in tray, padded to **`>= 64pt` iPhone / `>= 72pt` iPad** hit targets; neatly nested 2-row pyramid inside the right cradle), painted warm beechwood (`accentOchre` / `accentOchreTint` face with `2.5pt` `inkPrimary` rounded stroke) with a **single centered carved dot** (`10pt`, `inkPrimary`). When over-tipped (`rightCount > targetCount`), the topmost excess block displays a distinct **`accentTerracotta` `2.5pt` rim** + subtle `4°` tilt. | `accentOchre` body, `accentOchreTint` recessed face, `inkPrimary` single dot & outline; `accentTerracotta` over-tip highlight. |
| **Woodland Friends (5 Self-Contained Cast Members)** | Implemented as **self-contained organic `Path` views inside `BalanceScaleBridge`** (zero imports from sibling game packages, preserving the strict module DAG) matching CalmPlay's Stage 3.1 storybook craft: **Woodland Rabbit** (tall twin ears & cotton tail), **Meadow Duckling** (wide flat ochre bill & upturned tail), **Little Fox Cub** (pointed ears & warm linen `surfaceTile` / `inkPrimary`-tipped bushy tail—never `#FFFFFF`), **Foraging Squirrel** (large S-curve bushy tail), **Tiny Lamb** (scalloped wool fleece & floppy ears). | Strictly `tokens.json` semantic tokens (`surfaceTile`, `accentTerracotta`, `accentOchre`, `surfaceSubtle`, `inkPrimary`); zero `#FFFFFF`. |
| **Creek & Mossy Banks (2–3 Calm Layers)** | Layer 1: Soft sky/paper backdrop (`canvasPrimary` + `accentDustySkyTint` upper wash). Layer 2: Calm curved creek ribbon (`accentDustySky` @ `30%–40%` opacity with 2 static gentle water-line strokes—zero scrolling/looping animation). Layer 3: Left and right rounded mossy banks (`accentSageTint` / `accentSage`) framing the scale fulcrum. | Strictly `tokens.json` semantic tokens; zero busy patterns. |

---

## 5. Adaptive Layout & Airplane Cabin Ergonomics

| Posture | Layout & Reach Design |
| :--- | :--- |
| **iPhone Portrait** | **Upper-Mid Zone:** Calm sky & creek backdrop (`>= 64pt` top clearance below safe area so top-leading Back-to-Tiles hold button and top-center T-2m wind-down moon never overlap). **Center Stage:** Compact left and right mossy banks (tucked cleanly at the edges so the centered under-slung wooden bridge beam spans `~220pt–250pt`, giving both hanging cradles generous vertical & horizontal room above the lower tray; waiting animal sits on the left bank ledge above the beam line, destination prop on the right bank ledge). Right hanging bowl exposes a **unified `>= 72pt` tap/drag-off removal target**. **Lower Zone:** Recessed wooden supply tray wrapping unit blocks in a clean **2-row × 3-column grid** (`>= 64pt × 64pt` hit targets, `>= 16pt` spacing) comfortably above the bottom home indicator. On level lock + crossing, the supply blocks fade out and the friendly wooden **Next Bridge** button (`>= 76pt × 76pt`) fades into the lower tray area. |
| **iPhone Landscape** | Wide scenic layout: Balance Scale Bridge centered across the creek with waiting animal on the left bank and **neat vertical/clustered wooden supply pile on the right side** (matching the prompt's right-side pile layout!), keeping drag paths short (`<= 140pt`) and respecting horizontal safe-area insets. |
| **iPad Portrait & iPad Landscape (Primary Tray-Table Posture)** | Centered Montessori wooden play stage capped at **`<= 960pt` max width**: generous scale beam (`~420pt–520pt` span), large `>= 88pt` target weight block, right-side (Landscape) or bottom-right (Portrait) wooden supply pile with **`>= 80pt × 80pt` hit targets** (`>= 20pt` spacing) raised cleanly above the lower bezel for resting toddler wrists. Next Bridge wooden button `>= 88pt × 88pt`. |
| **Daylight Calm & Dim Airplane Cabin** | Automatically follows iOS `ColorScheme` via `CoreDesignSystem` tokens (`Warm Oat / Mist Blue` in Light; `Charcoal-Taupe / Deep Slate` in Dark). Zero `#FFFFFF`, zero `#000000`, `HSB S <= 45%`, `>= 3.0:1` silhouette contrast in both modes. |
| **Reduce Motion Support** | When `@Environment(\.accessibilityReduceMotion)` is enabled: beam tilts, block placements/removals, animal bridge crossing, and round transitions convert to calm **`250ms` opacity/state cross-dissolves** without continuous motion arcs or hop oscillations. |

---

## 6. Offline, Audio & Lifecycle Requirements

- **100% Offline & Zero External Dependencies:** Pure SwiftUI + `CoreDesignSystem` + `MiniGameKit` inside `ios/Packages/Games/BalanceScaleBridge`. Zero network calls, zero remote URLs, zero third-party SDKs, zero extra permissions.
- **Audio Contract (`CalmAudioService` & `CalmAcousticCue`):**
  - Adds **5 reusable pitched pentatonic marimba cues** to `CalmAcousticCue` (`MiniGameKit`) and `CalmAcousticSynthesizer.swift`: `.marimbaC4`, `.marimbaD4`, `.marimbaE4`, `.marimbaG4`, `.marimbaA4` (`0.22s` warm sine+triangle wood-marimba decay, peak-normalized `<= -12 LUFS`, lazily cached) for ascending `1–5` block counting.
  - Pairs with existing synthesized offline cues: `.acornDrop` (heavy low wooden thud on over-tip `count > targetCount`), `.woodblockTap` (pick-up, removal, left-block count hint), `.gentleGlideBack` (missed drop return), `.boardCompleteChime` (level lock), and `.rabbitHop`, `.duckQuack`, `.foxYip`, `.squirrelChirp`, `.sheepSoft` (woodland friend greetings & crossing).
  - Respects `MasterAudioMode` (`normalSoft`, `quiet`, `muted`), hardware Silent switch, and Bluetooth headphone unplug. Optional future drop-in voice files (`count_1.caf`…`count_5.caf`) remain supported without shipping an empty `Resources` folder in v1.
- **Haptics Contract (`CalmHapticService`):** Strictly `.soft` impact (`0.5` on pick-up/removal, `0.6` on block land, `0.7` on level lock). Zero `.heavy`, `.rigid`, or error buzzes.
- **Clean Lifecycle & Interruption Resilience (`MiniGameLifecycle`):**
  - Uses discrete SwiftUI state animations (`dampingFraction >= 0.85`, settling `<= 0.8s` / `<= 1.2s`) with **zero** `TimelineView`, `CADisplayLink`, or repeating `Timer` loops (`0%` idle CPU/GPU).
  - All async `Task`s (cumulative dot-hint sequence, bridge crossing completion sequence) are tracked and cancelled deterministically in both `onPause()` and `onExit()`.
  - `onPause()` (backgrounding, Control Center, phone call, or Calm Session Blocker) safely cancels any active drag (`draggingBlockID = nil`, `dragOffset = .zero`) and returns a held block cleanly to its origin with zero stuck drag state.
  - `onExit()` cancels all tasks and calls `context.audio.stopAllForCurrentGame()`. Re-entering from the Home Grid starts cleanly at Round 1 (`target = 2`, `rightCount = 0`).

---

## 7. Testable Acceptance Criteria (`BB-1` – `BB-8`)

| ID | Criterion | Verification Method |
| :--- | :--- | :--- |
| **BB-1** | **Plug-and-Play Module Isolation & Registry:** Lives strictly in `ios/Packages/Games/BalanceScaleBridge` conforming to `MiniGameModule`, registered with 1 line in `GameRegistry.swift`, importing only `SwiftUI`, `CoreDesignSystem`, and `MiniGameKit` (zero sibling-game or `AppShell` imports). | Build inspection + `Package.swift` / `GameRegistry.swift` audit. |
| **BB-2** | **Core Balance Physics & Generous Drop Zone:** Dragging a unit block from the supply pile and releasing within `>= 56pt` of the right bowl smoothly lands it in the bowl, updates `rightCount`, illuminates matching subitizing dots, and tilts the wooden beam smoothly with damped physics (`dampingFraction >= 0.85`, resting within `<= 0.8s`). Tap-to-add fallback works identically. | Unit tests for balance angle/state machine + simulator drag & tap walkthrough. |
| **BB-3** | **Over-Tip Discovery & Block Removal (Zero Fail States):** Dropping more blocks than `targetCount` (`rightCount > targetCount`) tips the right pan gently below horizontal (`+8°…+14°`) with zero buzzer, zero red X, zero shake, and zero penalty. Dragging a block back out (or tapping a block in the right bowl) smoothly returns it to the supply pile and raises the beam back toward level. | Unit tests for `rightCount > targetCount` and removal transitions + UI walkthrough. |
| **BB-4** | **Level Lock & Bridge Crossing Payoff (Zero Confetti):** Matching `rightCount == targetCount` levels the beam to `0°`, shifts the fulcrum medallion to `feedbackGentle`, plays `boardCompleteChime` (when unmuted), and smoothly animates the waiting woodland friend across the bridge to the right bank, settling to **100% static rest within `<= 1.2s`**. Zero confetti, zero flashing, zero auto-advance. | End-to-end completion walkthrough across Rounds 1–5 + static-idle check. |
| **BB-5** | **5 Curated Rounds & Tactile Discoveries:** Rounds progress cleanly (`2 → 3 → 1 → 4 → 5 → 2`) via a chunky wooden **Next Bridge** forward-arrow button (`>= 76pt` iPhone / `>= 88pt` iPad) with 5-dot visual indicator. Tapping the left target block pulses its subitizing dots `1..N` (`<= 1.0s` then static); tapping the waiting animal elicits a calm nod + sound. | Multi-round playthrough + unit tests for round cycling & state reset. |
| **BB-6** | **Unmistakable Organic `Path` Art & Dual-Mode Palette:** Scale, fulcrum, cradle bowls, numbered subitizing blocks, unit blocks, creek banks, and all 5 woodland friends render via organic `Path` curves with `>= 3.0:1` non-text contrast in both Daylight Calm (Light) and Dim Airplane Cabin (Dark) modes, zero `#FFFFFF`/`#000000`, and `HSB S <= 45%`. | Visual & token audit in Light and Dark modes (iPhone + iPad). |
| **BB-7** | **100% Mute Parity, Ergonomics & Reduce Motion:** Full game is 100% clear and satisfying when Muted (or Silent switch ON). All interactive targets meet `>= 64pt` (iPhone) / `>= 72pt` (iPad) with `>= 16pt`/`20pt` spacing, clear of top-leading Back button and top-center T-2m moon. Reduce Motion converts spatial arcs to `250ms` cross-dissolves. | Mute walkthrough + multi-posture layout & Reduce Motion verification. |
| **BB-8** | **100% Offline, Interruption Resilience & Zero Anti-Patterns:** Cold launch in Airplane Mode succeeds with zero network calls; mid-drag interruption safely restores the held block; `onExit()` silences audio immediately; zero timers, scores, streaks, or text dependencies exist. | Airplane Mode test, interruption test, unit tests, and Bharat's read-only audit. |
