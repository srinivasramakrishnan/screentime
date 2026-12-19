# Mini-Game Spec: Vehicle-to-Job Mapper (`vehicle-job-mapper`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 4+ — On-Demand Plug-and-Play Game Expansion  
**Status:** Built & Verified (Stage 4+ — All Pre-Build & Post-Build Gates Passed: `critic` 8.6/10, `designer-ellie` PASS, `qa-veena` PASS, `security-bharat` PASS)  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `vehicle-job-mapper` |
| **Swift Package / Module** | `ios/Packages/Games/VehicleJobMapper` (`VehicleJobMapperModule`) |
| **Tile Title (Child / Accessibility)** | `Vehicle Jobs` (2 words, 12 chars; Parent Panel displays *Vehicle-to-Job Mapper*; 100% wordless-playable) |
| **Parent-Facing Description** | *A calm wooden toybox matching board where toddlers tap to hear a fire truck, tractor, and ferry, then match each vehicle to its job to watch it work.* |
| **Developmental Domains (Age 3)** | `matchingAndSorting`, `causeAndEffect`, `spatialAndFineMotor`, `auditoryRecognition`, `calmImagination` *(exact valid `MiniGameKit.DevelopmentalDomain` cases)* |
| **Tile Accent Token** | `tileTint: .terracotta` (`accentTerracotta` / `accentTerracottaTint`: Warm Terracotta / Blush Clay in Light; Muted Clay / Warm Umber in Dark) |
| **Calm Tile Artwork** | Single iconic painted wooden fire truck facing right (`accentTerracotta` body, `accentOchre` roof ladder, rounded cab window, two bold `inkPrimary` wheels) centered on `accentTerracottaTint` wash (zero text, zero flashing lights, `>= 20pt` inset, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Tapping any parked vehicle triggers a subtle press-scale and calm visual sound-puff cue; destination scenes feature unmistakable visual storytelling (campfire embers, furrowed soil & wheat, river channel & wooden dock); matching triggers distinct living action loops (water arc cooling embers to steam, tractor harvesting golden wheat bundles, ferry gliding across calm ripples); completing all 3 triggers a calm drifting blossom/star payoff and a chunky painted wooden Play Again button—working 100% without sound. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#9` (or next available slot in `GameRegistry`). |

---

## 2. CalmPlay Guardrail Alignment (Prompt-to-Montessori Translation)

To faithfully deliver every beat of **Vehicle-to-Job Mapper** while strictly obeying `AGENTS.md` and Ellie's Design System (`docs/design/design-system.md`), four prompt details are intentionally crafted for age-3 nervous-system calm:

1. **Calm Storybook Blossom-Drift Celebration (Replaces Confetti Burst):** Because `AGENTS.md` §2 and Ellie's Design Gate strictly ban confetti explosions, strobing, and screen shakes, matching all 3 vehicles rewards the child with a warm **3-vehicle horn-honk chord** paired with **6 soft matte storybook stars & leaves** (`12pt–16pt` in `accentOchre`, `accentSage`, and `accentDustySky`) that drift gently upward/sideways `24pt–36pt` and fade out softly over `900ms`, settling to **100% static rest within `<= 1.2s`** (replaced by a single `250ms` `feedbackGentle` glow cross-dissolve under Reduce Motion).
2. **Gentle Toybox Sounds (Replaces Harsh Emergency Siren):** Real-world vehicle cues are rendered as warm, recognizable, low-stimulation acoustic toys (`<= -12 LUFS`, routed through `CalmAudioService` under `.ambient` category):
   - **Fire Truck:** Warm mellow two-tone wooden-flute/chime *"wee-woo"* (never a harsh or loud emergency alarm).
   - **Tractor:** Soft, rhythmic low wooden engine *"chug-chug-chug"*.
   - **Ferry:** Warm mellow low-brass/woodwind boat horn *"tooo-tooo"*.
3. **Cozy Storybook Campfire (Replaces Bright/Scary Fire):** The campfire destination renders a calm stone-ringed storybook campfire with crossed logs and muted `accentTerracotta` / `accentOchre` layered flame silhouettes (HSB S `<= 45%`, zero neon red/orange, zero rapid flickering, 100% static at rest). Misting it with the fire truck's `accentDustySky` water arc turns the flames into cozy resting coals with `2` gentle curling `1.5pt` `inkMuted`-stroked steam wisps.
4. **Child-Driven Motion & Tokenized Palette (Zero Idle Loops):** Parked vehicles, campfire flames, wheat stalks, and river ripples are **100% still at rest**. All colors derive exclusively from `CoreDesignSystem` (`CalmColorToken` / `design/tokens/tokens.json`)—zero raw hex literals, zero `#FFFFFF` glare, zero `#000000`.

---

## 3. Play Experience & Multi-Step Physical Loops

### 3.1 Scene Setup (100% Still Until Touched)
A clean two-zone wooden playboard on `canvasPrimary`:
- **Upper Zone — 3 Distinct Destination Scene Plaques:**
  Each plaque is a rounded painted-wood card (`surfaceTile`, `.continuous` corner style with `20pt` radius for nested plaques / `24pt` iPhone / `28pt` iPad matching `radii.cornerStyle`, `1pt` `borderHairline` rim, subtle `<= 6%` contact shadow in Light Mode) framing a miniature storybook scene beside an unmistakable **carved/recessed parking pocket** (`surfaceSubtle` interior, `1.5pt` dashed `inkMuted` rounded border):
  1. **Campfire Clearing** (stone-ringed cozy campfire with crossed logs & muted `accentTerracotta`/`accentOchre` flames on `accentSageTint` ground, plus a tappable background pine tree).
  2. **Muddy Farm Field** (warm `surfaceSubtle` soil mound with `inkSecondary` clod speckles & bold `2pt` furrowed grooves, `4` standing `accentOchre` wheat stalks outlined in `inkPrimary` against a calm **`accentDustySkyTint`** sky band so golden wheat pops clearly in 1 second, plus a tappable wooden fence post).
  3. **River Dock** (calm `accentDustySkyTint` river channel curving between `accentSageTint` banks with a slatted `accentOchre` wooden dock pier & pilings, plus a tappable wooden mooring bollard / fish-ripple spot).
- **Lower Zone — Tactile Recessed Parking Bay:**
  A wide `surfaceSubtle` wooden parking shelf holding **3 chunky parked wooden vehicles** in **shuffled order** on every load/replay (guaranteed never all aligned directly beneath their targets):
  1. **Fire Truck** (`accentTerracotta`)
  2. **Tractor** (`accentSage`)
  3. **Ferry** (`accentDustySky` & `surfaceTile`)

### 3.2 Three Multi-Step Physical Cause-and-Effect Loops

#### Loop 1 — Tap-to-Hear & Environmental Curiosity (Acoustic & Scene Discovery)
1. **Tap a Parked Vehicle:** Plays its warm, distinct toy sound (`fireTruckWeeWoo`, `tractorChug`, or `ferryHorn`), fires a `.soft` haptic (`0.55`), presses gently (`scale 0.97` → `1.0`, `180ms easeOut`), and emits a crisp visual sound-puff (`2` rounded **`1.5pt–2pt` `inkMuted` stroke** arcs lifting `10pt` and fading over `400ms`, settling completely still—high contrast in both Daylight and Dim Cabin modes for 100% mute parity).
2. **Tap a Destination Scene Prop (Calm Secondary Discovery):** Every plaque hides **1 quiet background discovery tap** (zero idle motion, settles still within `<= 600ms`) so replay stays rewarding well past 2 minutes:
   - **Campfire Pine:** Gently nods once, dropping a tiny `accentOchre` acorn/pine-needle puff (`<= 500ms`) + `.leafRustle`.
   - **Farm Fence Post:** Pops a tiny friendly peeking `inkMuted` field mouse silhouette (or soft `inkSecondary` soil puff) behind the post (`<= 600ms`) + `.woodblockTap`.
   - **River Bollard / Water:** Expands `2` calm `inkMuted`/`accentDustySky` concentric fish ripples beside the dock (`<= 600ms`) + `.waterSplash`.

#### Loop 2 — Forgiving Drag or Tap-to-Match (Vehicle-to-Job Action Loop)
Dual-mode Age-3 input keeps play effortless on both handheld iPhones and iPad tray tables:
- **Primary (Forgiving Drag-and-Drop):** Touching a parked vehicle lifts it (`scale 1.05`, soft `<= 6%` shadow, `.woodblockTap`). Dropping within **`>= 44pt` snap radius** of its matching destination scene (exceeding `dragSnapRadiusMinPt: 36`) glides it smoothly into the scene (`350ms easeInOut`, `dampingFraction: 0.88`).
- **Tap-Vehicle-Then-Tap-Scene Fallback:** Tapping an unplaced vehicle selects it calmly (soft `2.5pt` `accentTerracotta` / accent halo + `4pt` lift, zero flashing) while also playing its vehicle sound. Tapping its matching destination scene drives it smoothly up (`400ms easeInOut`). Tapping a different parked vehicle switches selection calmly.
- **Zero Fail States (Gentle Self-Correction):** Dropping on a non-matching scene (or empty space) or tapping a non-matching scene glides the vehicle gently back to its parking bay (`350ms easeInOut`, `.gentleGlideBack`). Zero buzzers, zero red X overlays, zero screen shake, zero penalty counters.

Each correct match triggers its **distinct living action loop (`<= 1.15s`, settling 100% still):**

| Vehicle | Destination Scene | Living Action Loop (`<= 1.15s`) & Warm Acoustic Cue |
| :--- | :--- | :--- |
| **Fire Truck** | **Campfire Clearing** | Parks beside the stone ring, tilts its wooden roof ladder slightly (`8°`), arcs a smooth `accentDustySky` water stream onto the campfire (`450ms easeInOut`); flames dissolve into cozy resting embers (`inkMuted` / `surfaceSubtle`) with `2` curling **`1.5pt` `inkMuted`/`inkSecondary` stroked** steam wisps (`450ms easeOut`, visible on both light & dark plaques) and settle still. Sound: warm *hiss-splash* + gentle two-tone *wee-woo* chime. |
| **Tractor** | **Muddy Farm Field** | Parks at the left edge of the furrowed soil, chugs smoothly rightward across the field (**`850ms–950ms easeInOut`** so toddlers watch every furrow turn!), clearing dark muddy furrow strips and transforming the standing wheat into `3` neat tied golden `accentOchre` wheat bundles (`dampingFraction: 0.88`), settling still. Sound: soft rhythmic *chug-chug* + wooden *rustle-pop*. |
| **Ferry** | **River Dock** | Eases snugly alongside the slatted wooden dock pier, then glides serenely along the `accentDustySkyTint` river channel toward the opposite grassy bank (`700ms easeInOut`) leaving `2` gentle trailing **`inkMuted`/`accentDustySky`** water ripples that expand and fade softly, settling still beside the far bank landing post (`ferryAtFarBank = true`). Sound: warm low *tooo-tooo* boat horn + soft *lap-splash*. |

#### Loop 3 — Interactive Re-Trigger & 3-of-3 Horn-Honk Payoff
1. **Re-Trigger Matched Jobs Anytime:** Tapping any already-matched vehicle in its destination scene playfully re-runs its gentle mini-action (`<= 1.0s`, settles still) + toy sound:
   - Fire truck mists one soft puff of water & **`inkMuted`-stroked** steam over the warm coals.
   - Tractor puffs a tiny **`1.5pt` `inkMuted`-stroked** smoke ring and gives a joyful gentle rock over the wheat bundles.
   - Ferry glides calmly across the river to the **opposite** dock (toggling explicit `ferryAtFarBank: Bool` state so it always sails smoothly without teleporting!) and blows its warm *tooo-tooo* horn!
2. **All 3 Matched Celebration (`<= 1.2s` Rest Ceiling):**
   - Plays a cheerful, warm **3-vehicle horn-honk chord** (soft sequential *wee-woo* → *chug-toot* → *tooo-tooo* resolving into a cozy pentatonic wooden marimba major chord, `<= -12 LUFS`) + `.soft` haptic (`0.7`).
   - Simultaneously triggers a subtle single-beat nod across all 3 matched scenes (gentle steam puff, wheat bundle sway, single dock ripple).
   - **6 soft matte storybook stars & leaves** (`12pt–16pt` in `accentOchre`, `accentSage`, `accentDustySky`) drift gently upward `24pt–36pt` and fade out softly over `900ms`, settling completely still.
   - **Wordless Replay Button:** A chunky, tactile **painted wooden curved-arrow Play Again button** (`>= 76pt × 76pt` iPhone / `>= 88pt × 88pt` iPad, `accentTerracottaTint` pill with bold rounded `inkPrimary` replay arrow, zero text) fades calmly into the lower parking bay (`350ms easeInOut`). Tapping it cross-dissolves (`350ms`) to a fresh round with **newly shuffled bottom parking order**.

---

## 4. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

Every vehicle and destination prop is crafted as layered organic SwiftUI `Path` illustrations with crisp `2pt–2.5pt` `inkPrimary` storybook outlines (`>= 3.0:1` non-text contrast in both Daylight Calm and Dim Airplane Cabin modes)—**never** primitive stacked rectangles or generic icons.

| Subject | Mandatory Anatomical Landmarks (`Path` Blueprint) |
| :--- | :--- |
| **Fire Truck** | Facing right; rounded **`accentTerracotta` body** with stepped driver cab and rounded `accentDustySkyTint` windshield/window; unmistakable **angled wooden roof ladder** (`accentOchre` side rails + `4` rungs); **two bold round wheels** (`inkPrimary` tires, `surfaceTile` hubcaps); subtle side rolled-hose circle; tiny static `accentOchre` dome lamp on cab roof. |
| **Tractor** | Facing right; **unmistakable oversized rear wheel + smaller front wheel** (`inkPrimary` tires, `accentOchre` rims with hub dot); tall upright **front engine hood** with notched grille and a short **curved smokestack pipe** on top; open curved **`accentSage` cab canopy** with `accentOchre` roof trim and visible steering wheel post. |
| **Ferry** | Wide, flat **double-deck passenger boat hull** (`accentDustySky` lower hull, `accentTerracotta` waterline stripe, `surfaceTile` upper deck cabin); **central elevated wheelhouse** with rounded roof and `4` evenly spaced rounded passenger windows (**`3` bold windows on compact iPhone width** for instant clarity) (`accentDustySkyTint` fill, `inkPrimary` trim); chunky little stubby funnel stack; sloped bow/stern boarding ramps. |
| **Campfire Scene** | Rounded `surfaceTile` wooden plaque (`.continuous` corner style); `accentSageTint` meadow ground with `2` layered rounded woodland pine silhouettes (`accentSage` @ `55%`—verify cozy separation in Dim Airplane Cabin mode) in background; ring of `5` smooth rounded campfire stones (`inkMuted` / `surfaceSubtle`); two crossed wooden logs (`inkSecondary`); `2`-layer organic rounded flames with distinct teardrop/licking tips (`accentTerracotta` outer + `accentOchre` inner, `2pt` `inkPrimary` outline) that transition to resting warm coals + `2` curling **`1.5pt` `inkMuted`-stroked** steam wisps after matching. |
| **Muddy Farm Field Scene** | Rounded `surfaceTile` wooden plaque (`.continuous` corner style); calm **`accentDustySkyTint` sky band** for crisp figure-ground contrast; rounded `surfaceSubtle` muddy earth mound with `inkSecondary` soil-clod speckles and `3` bold curved furrow grooves (`2pt–2.5pt` `inkSecondary`/`inkPrimary`); `4` standing golden wheat stalks (`accentOchre` stems + `2pt` `inkPrimary`-outlined teardrop grain heads) that transform into `3` neat tied golden bundles (`accentOchre` with `inkSecondary` twine band); tiny wooden fence post on back edge (tappable curiosity prop). |
| **River Dock Scene** | Rounded `surfaceTile` wooden plaque (`.continuous` corner style); curving `accentDustySkyTint` calm river band separating two `accentSageTint` grassy riverbanks; **slatted wooden dock pier** (`accentOchre` planks + vertical pilings) extending from the near bank; small wooden mooring bollard on both the near and far banks (tappable curiosity prop). |

---

## 5. Adaptive Layout & Airplane Cabin Ergonomics

| Posture | Layout & Reach Design |
| :--- | :--- |
| **iPhone Portrait** | **Upper Zone:** **3 stacked full-width scenic strip bands** (`height >= 92pt–104pt` each, `>= 16pt` vertical gutters matching `spacing.inGameObjectSpacingMinPt`, clear of top-leading Back-to-Tiles hold button and top-center 2-min wind-down moon cue). Each strip places the illustrated miniature scene on the leading side and a crisp recessed/dashed parking pocket (`borderHairline`/`inkMuted`) on the trailing side so every silhouette—especially the Ferry's `3` bold windows, wheelhouse, and ramps—remains unmistakable at a glance. **Lower Zone:** Tactile Recessed Parking Bay holding `3` parked wooden vehicles side-by-side (`>= 80pt × 72pt` hit targets, `>= 16pt` spacing), inset above the home indicator safe area. |
| **iPhone Landscape** | Wide `3`-column upper row of Destination Scene Plaques (`>= 180pt` wide) above the `3`-vehicle horizontal Parking Bay (`>= 88pt` hit targets, `>= 20pt` spacing) with full horizontal safe-area insets. |
| **iPad Portrait & iPad Landscape (Primary Tray-Table Posture)** | Centered Montessori wooden board capped at `<= 960pt` max width: `3` spacious side-by-side Destination Scene Plaques (`>= 240pt × 190pt` each, `24pt` gutters) above the raised wooden Parking Bay (`>= 110pt × 92pt` vehicle targets, `>= 32pt` spacing) comfortably clear of resting wrists on an airplane tray table. Replay wooden button `>= 88pt × 88pt`. |
| **Daylight Calm & Dim Airplane Cabin** | Consumes `DesignSystem` tokens exclusively (`canvasPrimary`, `surfaceTile`, `surfaceSubtle`, `borderHairline`, `inkPrimary`, `inkSecondary`, `inkMuted`, `accentTerracotta`/`Tint`, `accentSage`/`Tint`, `accentDustySky`/`Tint`, `accentOchre`/`Tint`, `feedbackGentle`). All silhouettes verified at `>= 3.0:1` contrast in both Light and Dark modes. |
| **Reduce Motion Support** | When `accessibilityReduceMotion` is enabled, drag-snaps, mismatch returns, water/harvest/sail action loops, and the 3-of-3 blossom payoff convert to calm `250ms` opacity cross-dissolves directly showing each completed settled state (zero slides, zero particles, zero bounces). |

---

## 6. Offline, Audio & Lifecycle Requirements

- **100% Offline Bundled Package:** Lives in `ios/Packages/Games/VehicleJobMapper` with zero network calls, zero remote URLs, zero third-party SDKs, and zero extra permissions.
- **Warm Acoustic Synthesis & `CalmAudioService` Contract (No Bare Sine Beeps):** Routes all vehicle cues through `context.audio` (`CalmAudioService`, `.ambient` session category, `<= -12 LUFS`, hardware mute switch & Bluetooth headphone compliant). Accepts an optional `resourceBundle: Bundle? = nil` hook on `VehicleJobMapperController` (omitted from `MiniGameDescriptor` and `Package.swift` — no unbacked `Bundle.module` dependency) so custom recorded `.caf` clips can drop in cleanly later.
  - **Acoustic Quality Floor:** Synthesized v1 cues **must** use warm multi-harmonic / triangle-wave woodwind & brass envelopes and bandpass-filtered noise foley (*hiss-splash*, soft *wheat rustle*, low *chug* puff)—**never** sterile bare sine-wave beeps.
  - **Shared-Surface `CalmAcousticCue` Note:** `fireTruckWeeWoo`, `tractorChug`, and `ferryHorn` do not yet exist in `MiniGameKit/CalmAudioService.swift` (which already ships `.tractorRoll`, `.waterSplash`, `.leafRustle`, `.woodblockTap`, `.matchSnap`, `.gentleGlideBack`, `.boardCompleteChime`, `.marimbaC4`–`.marimbaA5`). Extending `CalmAudioService` with those 3 warm synthesized cues (`<= -12 LUFS`) is approved as a small shared-surface enhancement if needed to deliver unmistakable `VJ-2` audio; verify exhaustive switches + `swift test` in both `MiniGameKit` and `VehicleJobMapper`.
- **Clean Lifecycle & Teardown:** `600ms` Back-to-Tiles hold cancels all pending `Task`s and silences all audio immediately (`context.audio.stopAllForCurrentGame()`). `onPause()` / `onExit()` clear mid-drag state (`draggingVehicle = nil`, `dragOffset = .zero`, `selectedVehicle = nil`) and settle any in-flight match cleanly so backgrounding or screen lock never leaves a vehicle stuck mid-air. Re-entering or calling `onReset()` presents a freshly shuffled parking order with zero residual state.
- **Future Extensibility (Out of Scope for v1):** Board data is modeled via a clean `VehicleJobBoard` / `VehicleJobPair` value struct so future v1.1 boards (e.g., Ambulance / Excavator / Mail Van) can plug in seamlessly without altering view/gesture mechanics.

---

## 7. Testable Acceptance Criteria (`VJ-1` – `VJ-7`)

| ID | Criterion | Verification Method |
| :--- | :--- | :--- |
| **`VJ-1`** | **Unmistakable Silhouettes & 3-Scene Layout:** All 3 vehicles (Fire Truck with ladder, Tractor with big/small wheel + smokestack, Ferry with double deck + windows) and all 3 destination scenes (Campfire, Muddy Farm Field, River Dock) render cleanly via organic `Path` art at `>= 3.0:1` contrast in both Light and Dark modes. | Design review + snapshot/preview check + unit state tests |
| **`VJ-2`** | **Tap-to-Hear Vehicle Sounds & Visual Puff:** Tapping each parked vehicle plays its distinct warm toy sound (`<= -12 LUFS`), triggers `.soft` haptic, and displays a calm visual sound-puff cue that settles still within `<= 500ms`. | Unit test (audio cue routing) + manual/UI check |
| **`VJ-3`** | **Dual-Mode Forgiving Match & Shuffled Parking:** Both drag-and-drop (`>= 44pt` snap radius) and tap-vehicle-then-tap-scene match each vehicle to its exact destination. Parking bay order is shuffled on launch and replay. | Unit tests (`VehicleJobMapperViewModel` drag/tap/shuffle logic) |
| **`VJ-4`** | **Zero Fail States:** Dropping or tapping a mismatched scene glides the vehicle back gently (`350ms easeInOut`) with zero buzzers, zero red X, zero shake, and zero penalty counters. | Unit test + manual QA |
| **`VJ-5`** | **3 Distinct Action Loops & Interactive Re-Trigger:** Matching triggers each scene's distinct action loop (water arc → resting coals + steam, tractor harvest → 3 wheat bundles, ferry sail → river crossing + ripples), settling 100% still within `<= 1.15s`. Tapping any matched vehicle playfully re-triggers its mini-action + sound. | Unit tests (state transitions & rest ceiling) + visual QA |
| **`VJ-6`** | **Calm 3-of-3 Horn-Honk Payoff & Wordless Replay:** Completing all 3 matches plays the warm 3-vehicle horn-honk chord, shows 6 slow matte drifting stars/leaves (zero confetti burst, rests within `<= 1.2s`), and reveals a wordless painted wooden Play Again button (`>= 76pt` iPhone / `>= 88pt` iPad) that resets and reshuffles cleanly. | Unit tests + Ellie Design Gate + Critic review |
| **`VJ-7`** | **Hard Offline, Mute Parity, Ergonomics & Module Isolation:** Package builds cleanly with zero network APIs/URLs/telemetry, 1-line `GameRegistry` registration, `>= 64pt` hit targets, `100%` mute parity, Reduce Motion `250ms` cross-dissolve fallback, and immediate audio teardown on exit. | `swift test` / `xcodebuild` + `security-bharat` + `qa-veena` |
