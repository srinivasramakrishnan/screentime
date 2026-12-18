# Mini-Game Spec: Quiet Farm 2.0 — Farm Care & Harvest Toybox (`quiet-farm`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 3.1 — Playability & Craft Redesign (Priority #1 of 3)  
**Status:** Stage 3.1 Wave 1 Spec — Ready for Ellie, Ram, Veena & User Sign-Off  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `quiet-farm` |
| **Tile Title (Child / Accessibility)** | `Quiet Farm` (2 words, 10 chars; 100% wordless-playable) |
| **Parent-Facing Description** | *A tactile wooden-toy farmyard where toddlers feed friendly animals, hatch a speckled egg, gather soft wool, and drive hay to the barn.* |
| **Developmental Domains (Age 3)** | `causeAndEffect`, `empathyAndCaretaking`, `sequencing`, `auditoryRecognition`, `fineMotorDrag` |
| **Tile Accent Token** | `accentTerracotta` / `accentTerracottaTint` (Warm Terracotta / Blush Clay in Light; Muted Clay / Warm Umber in Dark) |
| **Calm Tile Artwork** | Single iconic painted wooden terracotta gambrel barn with warm cream cross-braced doors and soft sage meadow base (centered in safe box, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Every feeding, hatching, wool-gathering, barn-door, and tractor-delivery loop has unmistakable physical animation (cow lowers head to munch & fills milk pail, hen settles & lays speckled egg that cracks into a fuzzy chick on warm cream straw, sheep wiggles ears & grows fluffy wool tuft into basket, tractor hauls hay bale or gives chick/lamb a gentle ride) plus soft concentric touch ripples. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#1`. |

---

## 2. Play Experience & Multi-Step Physical Play Loops

**Design Upgrade (Stage 3.1):** Replaces static tap-to-wobble primitive blobs with a living **Pok Pok / Sago Mini / Montessori wooden toybox** grounded in two interconnected, child-initiated physical stories: **Feed & Wonder** and **Tractor Harvest Delivery**. When untouched, the farmyard is 100% still like painted wooden toys resting on a play mat.

### 2.1 Loop A — Feed & Wonder (Drag-to-Animal OR Tap-Food-Then-Tap-Animal)
A recessed **Tactile Wooden Feed Tray** rests cleanly in the lower-mid meadow foreground holding **3 unmistakable wooden food props**:
- **Hay Bundle** (golden-ochre tied sheaf with diagonal twine band) → feeds the **Cow**
- **Golden Grain Scoop** (warm ochre wooden scoop brimming with plump seed grains) → feeds the **Hen**
- **Clover Tuft** (three-leaf soft sage clover cluster with rounded stem) → feeds the **Sheep**

**Dual-Mode Age-3 Input (Forgiving & Turbulence-Safe):**
1. **Drag-to-Feed:** Child drags any food item directly onto an animal (`>= 36pt` magnetic snap radius from animal center). If dropped on an empty spot or non-matching animal, the food glides calmly back to its wooden tray slot (`350ms easeInOut`) with zero fail sound or shake.
2. **Tap-to-Feed:** Tapping a food item softly lifts/highlights it (`scale 1.06`, soft `2pt` `accentOchre` ring, zero flashing); tapping the matching animal smoothly glides the food in a calm arc (`400ms easeInOut`) to the animal's snout/beak. (Tapping an animal directly without food selected still triggers its friendly greeting: warm vocalization + gentle nod/ear wiggle + soft ripple.)

**Multi-Step Cause-and-Effect Payoffs (3 Living Caretaking Stories):**

| Animal | Step 1: Receive Food | Step 2: Physical Transformation | Step 3: Secondary Discovery / Reset |
| :--- | :--- | :--- | :--- |
| **1. Gentle Cow** | Receives **Hay Bundle** → Cow smoothly lowers head (`350ms`), performs 2 calm chewing nods (`600ms`), eyes curve into happy closed arcs (`◡ ◡`), emits warm cow *moo*. | A **Wooden Milk Pail** seated beside the cow visibly fills with warm oat-cream milk (gentle level rise `400ms`, zero pure `#FFFFFF`). | Tapping the filled **Milk Pail** tips a gentle cream swirl and resets the pail calmly (`350ms`) so the child can feed the cow again endlessly. |
| **2. Little Hen** | Receives **Golden Grain** → Hen lowers beak to peck twice (`500ms`), settles cozily into her **Warm Cream Straw Nest**, emits warm hen *cluck-cluck*. | A **Warm Speckled Egg** (`accentOchreTint` with muted terracotta speckles) appears tucked in the nest (`350ms`). | **Tap the Egg:** The egg gently tilts once and cracks along a clean rounded seam (`400ms`), revealing a **fuzzy yellow-ochre Baby Chick** (`accentOchre` body sitting on `surfaceTile` warm cream straw for `>= 3.2:1` crisp contrast!) with a soft *peep-peep*. Tapping the hatched chick makes it hop softly (or lets it ride the tractor trailer!). After the next grain feeding, the nest calmly resets for another hatch. |
| **3. Wooly Sheep** | Receives **Clover Tuft** → Sheep wiggles its floppy ears (`400ms`), closes eyes happily, emits soft sheep *baa*. | A **Puffy Scalloped Wool Tuft** blooms visibly along the sheep's back (`350ms easeInOut`). | **Tap the Wool Tuft:** The soft wool tuft lifts in a smooth arc (`450ms`) and drops into a **Woven Wooden Basket** beside the sheep (visually stacking `1 → 2 → 3` soft wool puffs). Tapping a full basket (`3` puffs) gives a gentle wooden chime and calmly clears the basket (`350ms`) for fresh gathering. |

### 2.2 Loop B — Purposeful Wooden Tractor & Hitched Trailer + Open Barn
The wooden tractor is no longer a disconnected sliding box—it is a **working harvest vehicle** with a **hitched wooden flatbed trailer** running along the lower meadow lane from the **Field Haystack (right)** to the **Terracotta Gambrel Barn (left)**.

1. **Barn Doors (Peek-a-Boo & Delivery Bay):**
   - Tapping the Barn slides its double cross-braced wooden doors open (`400ms easeInOut`) to reveal a cozy dark-timber interior with a **warm cream straw floor** (never ochre-on-ochre!) and a calm surprise (a shy **resting Lamb** or **peeking Baby Chick** rendered with high-contrast silhouettes).
   - Tapping again smoothly slides the doors closed (`400ms easeInOut`).
2. **Loading & Driving the Tractor + Trailer:**
   - **Carry Hay to the Barn:** A chunky **Hay Bale** rests in the hitched trailer (or can be tapped from the right-side meadow haystack to load onto the trailer with a soft *thump*). Dragging the tractor smoothly along the lane (or tapping the tractor to roll calmly toward the barn, `650ms easeInOut`, wheels rotating proportionally to travel distance) brings the trailer right up to the **open Barn Door**.
   - **Barn Delivery Moment:** When the loaded trailer reaches the open barn doorway (`>= 36pt` snap zone), the hay bale slides smoothly into the barn loft (`400ms`) with a warm wooden latch chime + soft `.soft` haptic, and the barn friend peeks out happily!
   - **Gentle Ride Mode:** If the trailer is empty and the child taps the hatched **Baby Chick** (or barn **Lamb**) toward the trailer—or taps the empty trailer while the chick is hatched—the little chick/lamb hops gently into the wooden trailer (`400ms`) for a calm ride along the meadow lane! Dragging or tapping the tractor rolls them smoothly back and forth with turning wooden wheels and moving-only soft wooden rolling foley.

### 2.3 Explicit Non-Goals & Anti-Pattern Bans
- **Zero idle motion:** When untouched, every animal, eye, cloud, straw blade, and wheel is 100% static.
- **Zero fail states:** No wrong-food buzzers, no timers, no score counters, no confetti bursts, no "Good job!" banners.
- **Zero text required:** 100% wordless play surface.
- **Zero background music loops:** Child-triggered natural acoustic sounds only.

---

## 3. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

Every animal and prop **must** be built with bespoke, organic SwiftUI `Path` / `Shape` curves (smooth Bézier contours, rounded joins, layered matte cut-paper geometry—**zero** stacked circles/rectangles or pill blobs). All fills strictly use `DesignTokens.Color` semantic tokens and muted earthy shades (`HSB Saturation <= 45%`, zero `#FFFFFF` / `#000000`, `>= 3.0:1` non-text contrast in both Light and Dark modes).

| Character / Prop | Mandatory Anatomical Landmarks (`Path` Blueprint) | Palette & Contrast Notes (Light / Dark) | Expressive States (Child-Triggered Only) |
| :--- | :--- | :--- | :--- |
| **Gentle Cow** (`>= 96pt × 80pt` iPhone; `>= 120pt × 100pt` iPad) | Pear-shaped rounded torso with **2–3 organic irregular espresso-brown spots**; distinct broad head with **two small upward-curved ochre horns**, **two outward-drooping leaf-shaped ears**, a **wide rounded terracotta-blush snout** with two gentle nostril ovals; **4 sturdy tapered legs** with dark hooves; a curved slender tail with a soft tufted tip. | Body: `surfaceTile` (`#F7F3EB` Light / warm parchment `#D9D1C3` Dark); Spots & hooves: `inkPrimary` (`#38332E` Light / muted bark `#4A423B` Dark); Snout: `accentTerracottaTint` / `accentTerracotta`; Horns: `accentOchre`. | Resting: calm dot eyes (`3.5pt`) + gentle smile arc. Eating/Happy: head pitches down `14°`, curved closed happy eyes (`◡ ◡`), gentle ear tilt. |
| **Wooly Sheep** (`>= 88pt × 76pt` iPhone; `>= 110pt × 94pt` iPad) | Distinct **8-lobe scalloped cloud fleece `Path`** (overlapping rounded puffs, never a single plain oval); tucked **warm charcoal-espresso oval head** on one side with **two soft drooping teardrop ears** and a tiny crown wool puff on top; **4 short sturdy tapered legs** (not thin chopsticks!) with rounded hooves; tiny scalloped tail puff. | Fleece: `surfaceTile` (`#F7F3EB` Light / warm oat `#DDD5C7` Dark) with `borderHairline` subtle edge; Face & legs: `inkPrimary` (`#38332E` Light / `#524A42` Dark) with calm light-parchment dot eyes so the face reads unmistakably in Dark Mode too. | Resting: serene dot eyes. Eating/Happy: ears wiggle `±10°`, puffy extra wool tuft (`accentOchreTint` / `surfaceTile`) blooms on back. |
| **Little Hen** (`>= 76pt × 72pt` iPhone; `>= 96pt × 90pt` iPad) | Plump teardrop-curve bird body tapering up into **3 fan-shaped scalloped tail feathers**; distinct rounded head with a **3-lobe scalloped terracotta comb** on top, **small rounded wattle** under chin, and **crisp triangular rounded ochre beak**; layered **curved folded wing `Path`** on side; two short footed legs tucked into a **woven curved warm-cream straw nest**. | Body: warm muted terracotta-clay (`accentTerracotta`) with lighter `accentTerracottaTint` wing detail; Comb: deeper muted clay; Beak: `accentOchre`; Nest: `surfaceTile` / `surfaceSubtle` woven straw so the hen and egg pop with `>= 3.2:1` contrast. | Resting: calm dot eye. Pecking: body tilts forward `16°` twice. Laying: settles snugly down `6pt` into nest, reveals speckled egg. |
| **Baby Chick** (`>= 52pt` visual, `>= 64pt` hit) | Fluffy round pear-shaped chick silhouette with **tiny head feather tuft**, **two small raised stubby wing buds**, **warm terracotta tiny beak**, and **two little orange-clay webbed feet**, perched cleanly on **warm cream straw (`surfaceTile`)** or inside the wooden trailer—never ochre-on-ochre. | Body: `accentOchre` (`#B89D68` Light / `#C2A874` Dark) framed against high-contrast `surfaceTile` straw or dark timber barn interior (`#3B3631`). | Hatched: gentle vertical hop (`10pt`, `350ms`), soft wing flutter once, calm dot eyes. |
| **Gambrel Barn** (`>= 136pt × 124pt` iPhone; `>= 180pt × 164pt` iPad) | Classic **5-segment gambrel barn roof** with overhanging eaves, small upper **hayloft arched window**, vertical plank seam lines, and **split sliding double doors** with diagonal `X` cross-bracing; deep shadowed interior (`surfaceSubtle` / dark timber) with warm cream straw bedding. | Walls: `accentTerracotta`; Roof & trim: `inkSecondary` / `surfaceTile`; Interior: dark warm umber (`#3B3631`) so peeking animals stand out crisply. | Closed doors vs. sliding open `400ms` to reveal straw interior + lamb/chick + delivered hay bale. |
| **Wooden Tractor + Hitched Trailer** (`>= 148pt × 72pt` combined iPhone; `>= 196pt × 92pt` iPad) | Iconic tractor profile: **tall rounded cab** with open window cutout, **sloped forward engine hood** with subtle vertical chimney stack, **oversized rear spoked wheel + smaller front wheel** (clear size contrast!), connected via a visible **wooden hitch bar** to a **2-wheeled wooden flatbed trailer** with slatted side rails carrying a tied **Hay Bale** (or baby chick/lamb). | Body: `accentSage` or `accentDustySky` painted wood; Cab roof & hay: `accentOchre`; Wheels: `inkPrimary` tires with `surfaceTile` hubcaps and visible spoke lines that rotate as the tractor moves. | Stationary when untouched; wheels rotate smoothly in sync with drag/roll distance; trailer visibly holds Hay Bale or Chick/Lamb. |

---

## 4. Adaptive Layout & Airplane Cabin Ergonomics

| Posture | Layout & Reach Design |
| :--- | :--- |
| **iPhone Portrait** | Three calm bands: **Upper-Mid Band** = Gambrel Barn (left-of-center, clear of top-leading Back-to-Tiles hold button and top-center 2-min wind-down moon cue) + gentle distant hill. **Middle Meadow Band** = Cow (+ Milk Pail), Sheep (+ Wool Basket), and Hen in Nest arranged cleanly with `>= 20pt` separation and `>= 64pt` hit targets. **Lower-Mid Play Band** = Tactile Wooden Feed Tray (3 food slots: Hay, Grain, Clover) + Meadow Lane with Wooden Tractor & Hitched Trailer inset generously above the bottom home indicator safe area. |
| **iPhone Landscape** | Wide storybook farmyard: Barn on far left, Cow / Sheep / Hen spaced comfortably across upper-middle meadow, Wooden Feed Tray tucked calmly along lower-left/center, and Tractor + Trailer lane spanning the lower foreground with full Dynamic Island / safe-area horizontal insets. |
| **iPad Portrait & iPad Landscape (Primary Tray-Table Posture)** | Centered playroom composition capped at `<= 960pt` interactive width; all animals, feed props, barn doors, and tractor controls `>= 88pt × 88pt` recommended (`>= 72pt` minimum) with `>= 24pt` gutters; lower lane and feed tray raised comfortably above the bottom bezel for resting toddler wrists on an airplane tray table. |
| **Daylight Calm & Dim Airplane Cabin** | All fills strictly obey `tokens.json` (`HSB S <= 45%`, zero `#FFFFFF` / `#000000`, `>= 3.0:1` silhouette contrast). Verified glare-free at low cabin brightness. |
| **Reduce Motion Support** | When `@Environment(\.accessibilityReduceMotion)` is true, feeding glides, egg hatch reveals, wool-to-basket transfers, barn slides, and tractor deliveries convert to calm `250ms` opacity cross-dissolves between clean states without spatial travel. |

---

## 5. Offline, Audio & Lifecycle Requirements

- **100% Offline Bundled Assets:** Zero network calls, zero remote URLs, zero external links. All organic `Path` artwork and acoustic audio assets ship inside `ios/Packages/Games/QuietFarm`.
- **Stage 3.1 Acoustic Upgrade:** Replaces flat sine sweeps with warm, unmistakable **natural animal vocalizations & wooden foley** (expressive cow *moo*, soft sheep *baa*, gentle hen *cluck-cluck*, baby chick *peep*, crisp wooden barn-door slide, soft munch/peck foley, moving-only wooden tractor wheel roll), peak-normalized to `<= -12 LUFS`, routed through `CalmAudioService` (respecting Master Audio Mode, Silent switch, and headphone unplug).
- **Clean Lifecycle & Teardown:** Exiting via the shell's `600ms` calm-hold Back-to-Tiles button immediately stops all audio and animations. Re-entering starts in a clean resting state (barn closed, animals resting, feed tray stocked, tractor parked with hay bale on trailer). System interruptions cancel any active drag cleanly without stuck state.

---

## 6. Testable Acceptance Criteria (`QF-1` – `QF-7`)

| ID | Criterion | Verification Method |
| :--- | :--- | :--- |
| **QF-1** | **Unmistakable Organic `Path` Silhouettes:** Cow (spots, horns, ears, wide snout, 4 sturdy legs), Sheep (scalloped cloud fleece, dark face, floppy ears, 4 sturdy legs), Hen (comb, beak, folded wing, tail feathers, warm cream nest), Chick (high-contrast on cream straw), Gambrel Barn, and Tractor+Trailer (large rear / small front spoked wheels + hitched flatbed) render cleanly via organic `Path` curves with `>= 3.0:1` contrast in Light & Dark modes. | Visual inspection across Daylight Calm & Dim Airplane Cabin on iPhone & iPad. |
| **QF-2** | **Feed & Wonder Multi-Step Loops (Drag + Tap Parity):** Dragging (`>= 36pt` snap) or tapping **Hay → Cow**, **Grain → Hen**, and **Clover → Sheep** triggers each animal's complete physical story: Cow munches & fills Milk Pail (tappable reset); Hen pecks, settles & lays Speckled Egg (tapping egg cracks open fuzzy Chick); Sheep wiggles ears & blooms Wool Tuft (tapping wool stacks `1–3` puffs into Woven Basket). Mismatched drops glide calmly back (`350ms`) with zero fail feedback. | End-to-end interactive test via both drag and tap-to-feed modes. |
| **QF-3** | **Purposeful Tractor + Hitched Trailer & Barn Delivery:** Barn doors slide smoothly (`400ms`) revealing high-contrast interior & peeking friend; dragging or tapping the Tractor+Trailer rolls wheels proportionally along the lane and delivers a Hay Bale into the open Barn (or gives the hatched Chick/Lamb a calm ride along the lane), settling smoothly within safe bounds with moving-only wooden wheel foley. | Gesture & delivery walkthrough on iPhone Portrait/Landscape and iPad Landscape. |
| **QF-4** | **Complete Static Rest & Motion Bounds:** Every animation is 100% child-initiated, damped (`dampingFraction >= 0.85`), and settles to **100% static rest within `<= 1.2s`**. Leaving the screen untouched for 5 minutes shows zero idle motion, blinking, or CPU animation loop. | Functional timing check + 5-minute idle observation. |
| **QF-5** | **100% Mute Parity & Acoustic Realism:** With Master Audio **Muted** (or Silent switch ON), all feeding, hatching, wool-gathering, barn, and tractor stories remain completely clear and rewarding visually with zero sound emitted. When unmuted, animal vocalizations and wooden foley are clearly recognizable, warm, and `<= -12 LUFS`, coalescing cleanly on rapid taps. | Mute-mode walkthrough + acoustic verification across all animals and props. |
| **QF-6** | **Universal Layout, Touch Targets & Reduce Motion:** On iPhone (Portrait/Landscape) and iPad (Portrait/Landscape), all interactive elements meet `>= 64pt` (iPhone) / `>= 72pt` (iPad) hit targets with `>= 16pt–20pt` spacing, never collide with the top-leading Back button or top-center wind-down moon, and respect iOS Reduce Motion (`250ms` opacity cross-dissolves). | Multi-posture layout & Accessibility Reduce Motion check. |
| **QF-7** | **100% Offline, Lifecycle & Zero Anti-Patterns:** Cold launch in Airplane Mode succeeds with zero network activity; `600ms` Back-to-Tiles hold silences audio immediately; re-entry resets cleanly; zero timers, scores, fail states, confetti, text dependencies, or sibling-game edits exist. | Cold Airplane Mode test, teardown/re-entry test, and Bharat's read-only security audit. |
