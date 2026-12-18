# Mini-Game Spec: Forest Friends 2.0 — Living Woodland & Day/Twilight Story (`forest-friends`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 3.1 — Playability & Craft Redesign (Priority #2 of 3)  
**Status:** Stage 3.1 Wave 1 Spec — Ready for Ellie, Ram, Veena & User Sign-Off  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `forest-friends` |
| **Tile Title (Child / Accessibility)** | `Forest Friends` (2 words, 14 chars; 100% wordless-playable) |
| **Parent-Facing Description** | *A living storybook woodland clearing where toddlers spot peeking forest clues, feed chunky acorns to a squirrel, and gently turn day into cozy twilight.* |
| **Developmental Domains (Age 3)** | `objectPermanence`, `causeAndEffect`, `countingOneToThree`, `dayNightAwareness`, `fineMotorDrag` |
| **Tile Accent Token** | `accentSage` / `accentSageTint` (Soft Sage / Pale Sage in Light; Moonlit Sage / Deep Moss in Dark) |
| **Calm Tile Artwork** | Single iconic painted wooden fox with pointed dark-tipped ears and bushy white-tipped tail nestled beside a soft sage fern (centered in safe box, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Every peek-a-boo clue and reveal (tail, ears, antlers), draggable acorn feeding into the squirrel's paws and 1-2-3 woven basket, Sun ↔ Moon twilight cross-dissolve (owl opening wide eyes & spreading wings, daytime friends curling up asleep, tap-to-glow calm fireflies) tells a complete visual story with audio muted. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#2`. |

---

## 2. Play Experience & Multi-Step Physical Play Loops

**Design Upgrade (Stage 3.1):** Eliminates dead opaque hiding boxes, teleporting yellow dots, and lifeless tap-to-wobble buttons. Every habitat now gives a **real storybook peek-a-boo visual clue BEFORE tapping**, the squirrel features a **chunky tactile drag-to-feed foraging loop**, and tapping the **Sun ↔ Moon** transforms the entire clearing between **Morning Meadow** and **Cozy Dim-Cabin Twilight**.

### 2.1 Loop A — Peek-a-Boo Visual Clues BEFORE Tapping (Object Permanence)
No habitat is ever a blank box. Before the child taps, each hiding spot displays an unmistakable anatomical clue inviting curiosity:

| Woodland Friend | Visible Clue BEFORE Tapping | Tap Response (Daytime) | Tap Again (Toggle) |
| :--- | :--- | :--- | :--- |
| **1. Woodland Fox** | A **bushy terracotta-rust tail with a warm oat-cream tip** curves unmistakably out from behind **layered scalloped sage fern fronds**. | Fern fronds part smoothly left/right (`400ms easeInOut`) as the full **Fox** trots calmly out (`450ms`), gives a friendly ear twitch and tail swish (`<= 1.0s`), and emits a soft playful fox *yip/chirp* + leaf rustle. | Fox tucks peacefully back behind the ferns (`400ms`), leaving its bushy white-tipped tail peeking out again. |
| **2. Cozy Bear** | Two **fuzzy rounded bear ears and two stubby paws** rest visibly along the rim of an **organic knotted oak tree hollow**. | Bear rises calmly out of the hollow (`450ms easeInOut`) with a warm head nod and gentle friendly paw wave (`<= 1.1s`), paired with a soft hollow wood knock + warm friendly bear *hum/grunt*. | Bear settles calmly back down inside the oak hollow (`400ms`), ears and paws still peeking over the rim. |
| **3. Gentle Deer** | Two **small branching rounded antlers and one leaf-shaped ear** peek cleanly above a **curved mossy woodland boulder**. | Deer steps smoothly out beside the boulder (`450ms easeInOut`), bows its head gently and twitches its ears (`<= 1.1s`), paired with a soft mossy twig rustle + warm wooden marimba chime. | Deer steps quietly back behind the mossy boulder (`400ms`), antlers and ear visibly peeking above the stone. |
| **4. Sleepy Owl** | Nestled visibly inside a **layered scalloped sage pine bough**, eyes peacefully closed in daytime (`︶ ︶`) with distinct ear tufts and scalloped chest feathers. | **In Daytime:** Owl opens one calm eye or gives a slow sleepy blink and gentle head tilt (`550ms`) with a very soft *hoo* before settling back to rest.<br>**In Twilight (Moon Mode):** Owl wakes calmly—opening **wide warm eyes**, gently **spreading its layered wings** (`500ms`), and giving a rich warm *hoo-hoo*! | Always settles smoothly back to 100% static rest within `<= 1.2s`. |

### 2.2 Loop B — Chunky Draggable Acorn Foraging (1-2-3 Tactile Counting)
Resting along a **low gnarled oak branch / mossy clearing floor** are **3 chunky, unmistakable wooden acorns** (`>= 56–64pt` visual height, padded to `>= 64pt × 64pt` iPhone / `>= 72pt × 72pt` iPad hit targets), each rendered with a **cross-hatched textured cupule cap**, tiny stem, and plump glossy-matte oak nut body—never tiny yellow dots!

- **Drag-to-Feed OR Tap-to-Feed:**
  1. Child **drags** any chunky acorn directly to the **Squirrel** or its **Woven Wooden Basket** (`>= 36pt` magnetic snap radius). Dropping an acorn elsewhere lets it glide gently back to its resting spot (`350ms easeInOut`, zero fail feedback).
  2. Alternatively, **tapping** an acorn smoothly arcs it (`450ms easeInOut`) straight into the squirrel's paws.
- **Physical Feeding Story (Spatial Continuity — Zero Teleportation):**
  - When an acorn reaches the squirrel, the squirrel **holds the acorn in both front paws**, performs 2 quick calm nibble nods (`500ms`) with a soft wooden *crunch/nib-nib* foley, and then **tucks a real miniature acorn shape visibly into its Woven Basket**.
  - The basket clearly displays **`1`, then `2`, then `3` distinct tucked acorns** (gentle physical age-3 counting without numbers or score UI).
- **Clear Wooden Reset Affordance (Zero Hidden Tricks):**
  - Once all `3` acorns are tucked in the basket, the **oak branch above** displays a subtle, calm **wooden acorn-bud silhouette** (or tapping the **full woven basket / oak branch** gently drops `3` fresh chunky acorns back onto the clearing floor in a soft `400ms` staggered fall with warm wooden *tok-tok-tok* sounds) so the child can forage endlessly.

### 2.3 Loop C — Calm Sun ↔ Moon Day-to-Twilight Story Toggle
Anchored in the upper-right sky (clear of the top-leading Back button and top-center 2-min wind-down moon cue) is a large, tactile **Sky Toggle (`>= 68pt` iPhone / `>= 84pt` iPad hit target)** displaying a warm painted wooden **Muted Ochre Sun** (`accentOchre` with 8 soft rounded rays).

- **Tap Sun → Gentle Cross-Dissolve to Cozy Twilight (`500ms easeInOut`):**
  - The sky and clearing softly cross-dissolve from warm daylight oat/sage into **Dim-Cabin Twilight** (using Ellie's dark palette tokens: `#24211E` Charcoal-Taupe / `#2A343B` Deep Slate sky, `#2C362E` Deep Moss hills, soft crescent Moon in `accentOchre` `#C2A874`).
  - **Living World Reaction:**
    - **Sleepy Owl wakes up:** Opens wide, gentle eyes, spreads its scalloped wings once (`500ms`), and gives a warm, calm *hoo-hoo*.
    - **Daytime Friends Curl Up Asleep:** Fox, Bear, Deer, and Squirrel smoothly transition into **peaceful curled-up sleeping poses** with closed resting eyes (`︶ ︶`)—teaching age-3 diurnal vs. nocturnal rhythm! (Tapping a sleeping daytime animal produces a tiny, cozy snuggle-shift and ultra-soft sigh/breath, never waking them harshly.)
    - **Tap-to-Glow Calm Fireflies (Zero Idle Flashing!):** `3–4` resting warm-ochre firefly dots sit quietly in the twilight clearing (100% still until touched!). Tapping a firefly makes it **glow softly once** (`accentOchre` warm halo `<= 35%` opacity, `600ms` gentle swell and settle back to calm dim rest—**zero strobing, zero looping pulse**) paired with a soft pentatonic kalimba chime.
- **Tap Crescent Moon → Gentle Cross-Dissolve Back to Morning (`500ms easeInOut`):**
  - The clearing warms calmly back to morning daylight; the Owl closes its eyes peacefully in the pine tree, and Fox, Bear, Deer, and Squirrel return cleanly to their daytime peek-a-boo & foraging positions.

### 2.4 Explicit Non-Goals & Anti-Pattern Bans
- **Zero idle motion:** No swaying pine trees, no automatic blinking owl, no autonomously floating or pulsing fireflies, no falling leaves without touch.
- **Zero fail states:** No timers, no hidden-object scores, no confetti, no text required.
- **Zero looping ambient audio:** Touch-triggered natural foley and vocalizations only.

---

## 3. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

Every animal and woodland prop is constructed with bespoke organic SwiftUI `Path` curves—zero stacked rectangles/ovals or ambiguous blobs—with `>= 3.0:1` non-text contrast in both Morning (Light/Dark) and Twilight modes.

| Character / Prop | Mandatory Anatomical Landmarks (`Path` Blueprint) | Palette & Contrast Notes | Expressive States (Child-Triggered Only) |
| :--- | :--- | :--- | :--- |
| **Woodland Fox** (`>= 88pt × 76pt` iPhone; `>= 110pt × 94pt` iPad) | Distinct **triangular fox head with pointed dark-tipped ears**, **warm oat-cream cheek mask** curving under the eyes to a **tapered dark nose tip**; sleek curved body with **4 slender paws**; iconic **large curved bushy tail with a scalloped oat-cream tip**. | Coat: `accentTerracotta`; Cheek mask & tail tip: `surfaceTile` / warm oat (`#EFE9DD` / `#D9D1C3`); Ear tips, nose & paws: `inkPrimary` (`#38332E` / `#4A423B`). | Hidden: bushy cream-tipped tail peeks out of ferns. Revealed: full seated fox, ear twitch. Twilight: curled into a cozy fox ball with tail wrapped over nose, closed eyes. |
| **Cozy Bear** (`>= 90pt × 84pt` iPhone; `>= 112pt × 104pt` iPad) | Broad rounded bear silhouette with **two round high-set fuzzy ears** (lighter inner ear ovals), **distinct rounded lighter muzzle** with wide dark oval nose, **chunky rounded forepaws** with soft pad arcs. | Coat: warm muted umber-bark (`#6B5749` Light / `#7D6859` Dark, HSB S `<= 32%`—high contrast against `#2C362E` Deep Moss); Muzzle & inner ears: `accentOchreTint` / `surfaceSubtle`. | Hidden: round ears & paws peeking over oak hollow rim. Revealed: rises calmly & nods. Twilight: chin resting on paws inside hollow, closed eyes. |
| **Gentle Deer** (`>= 92pt × 96pt` iPhone; `>= 116pt × 120pt` iPad) | Graceful curved neck and rounded fawn torso with **3–4 soft cream dorsal spots**; slender head with **two leaf-shaped outward ears**, **two small branching rounded antlers** (`2–3` smooth tines each), dark nose tip, **4 slender tapered legs** with tiny dark hooves, and short upturned cream-tipped tail. | Coat: warm fawn-ochre (`#A88862` Light / `#B59670` Dark, HSB S `<= 42%`); Spots, belly & tail underside: `surfaceTile`; Antlers & hooves: `inkSecondary` / `inkPrimary`. | Hidden: branching antlers & one ear peeking above mossy boulder. Revealed: full deer beside boulder, gentle head bow. Twilight: legs tucked calmly on moss, closed eyes. |
| **Sleepy Owl** (`>= 74pt × 80pt` iPhone; `>= 92pt × 100pt` iPad) | Plump rounded owl body perched on pine bough with **two feathered ear tufts**, **distinct twin circular facial discs**, **small curved ochre beak**, **scalloped feather arcs across chest**, and **two layered folded wings** (that smoothly unfold outward in Twilight!). | Body: `accentSoftPlum` / warm taupe-brown (`#7A686E` / `#8F7894`); Facial discs & chest: `surfaceTile` / `surfaceSubtle`; Beak & feet: `accentOchre`. | Daytime: peaceful closed eyes (`︶ ︶`), slow blink on tap. Twilight: wide calm amber-ochre eyes open, wings spread gently on tap. |
| **Foraging Squirrel** (`>= 80pt × 78pt` iPhone; `>= 100pt × 96pt` iPad) | Iconic **large S-curved fluffy tail** rising behind a plump upright sitting body; rounded head with **small upright rounded ears**, **curved cheek**, dark nose, and **two front paws held forward** ready to clutch an acorn; seated beside a **woven cross-hatched wooden basket** (`>= 56pt` wide). | Coat: warm chestnut-terracotta (`#A6725B` Light / `#B8836B` Dark); Belly & inner tail highlight: `accentOchreTint`; Basket: `accentOchre` with `inkSecondary` weave lines. | Resting: paws open near basket. Eating: holds chunky acorn in paws, nibbles calmly, stacks acorn into basket (`1, 2, 3`). Twilight: curled up beside basket with bushy tail blanket, closed eyes. |
| **Chunky Wooden Acorn** (`>= 56pt × 64pt` visual; `>= 64pt` / `72pt` hit) | Plump pointed-bottom oak nut body topped by a **dome-shaped overhanging textured cap** (visible diagonal cross-hatch lines) and a **short curved wooden stem** on top. | Nut: `accentOchre` (`#B89D68`); Cap & stem: warm bark brown (`#635347` Light / `#7A6859` Dark) so the cap-to-nut seam reads instantaneously at a glance. | Resting on floor/branch; lifts slightly (`scale 1.08`) during drag; arcs smoothly to squirrel paws on tap. |
| **Habitats (Ferns, Oak Hollow, Mossy Boulder, Pine Tree)** | **Ferns:** 4–5 curved radiating serrated-rounded sage fronds (`accentSage`). **Oak Hollow:** gnarled tapering trunk with organic dark knot opening and bark grain lines. **Mossy Boulder:** asymmetric smooth rounded stone (`surfaceSubtle`) draped with a scalloped `accentSage` moss cap. **Pine Tree:** 3 layered scalloped bough tiers (`accentSage`) over a sturdy bark trunk. | Strictly earthy tokens (`accentSage`, `surfaceSubtle`, muted bark) with `>= 3.0:1` figure-ground separation from sky and ground layers. | Ferns part left/right on tap; oak branch drops 3 fresh acorns when basket is full. |

---

## 4. Adaptive Layout & Airplane Cabin Ergonomics

| Posture | Layout & Reach Design |
| :--- | :--- |
| **iPhone Portrait** | **Upper Band:** Layered Sage Pine Tree with Sleepy Owl (upper-left/center, clear of top-leading Back button & top-center 2-min wind-down moon) + Sun/Moon Sky Toggle (upper-right). **Mid-Ground Band:** Knotted Oak Hollow (Bear ears/paws peeking, left) + Layered Ferns (Fox tail peeking, center-right) + Mossy Boulder (Deer antlers peeking, mid-right). **Lower Clearing Band:** Foraging Squirrel + Woven Basket (lower-left) and `3` Chunky Draggable Acorns spaced `>= 20pt` apart across lower-center/right, generously above the home indicator safe area. |
| **iPhone Landscape** | Wide woodland panorama: Oak Hollow (far-left), Pine Tree + Owl (upper-center-left), Sun/Moon Toggle (upper-right), Ferns + Fox (center), Mossy Boulder + Deer (mid-right), and Squirrel + Basket + 3 Chunky Acorns along the lower clearing with full safe-area insets. |
| **iPad Portrait & iPad Landscape (Primary Tray-Table Posture)** | Centered woodland clearing capped at `<= 960pt` interactive span; all habitats, animals, Sky Toggle, and chunky acorns padded to `>= 72pt` minimum (`>= 88pt` recommended) with `>= 24pt` spacing so small hands never mis-tap during light airplane turbulence. |
| **Daylight Calm, Dim Cabin & Twilight** | Both Morning and Twilight palettes strictly comply with `tokens.json` (`HSB S <= 45%`, zero `#FFFFFF`/`#000000`, `L_rel >= 0.015`). Twilight mode is especially soothing for dark overnight flights. |
| **Reduce Motion Support** | When Reduce Motion is enabled, fern parting, bear/deer reveals, acorn arcs, owl wing spreads, and Sun ↔ Moon transitions use calm `250ms` opacity cross-dissolves without spatial travel. |

---

## 5. Offline, Audio & Lifecycle Requirements

- **100% Offline Bundled Assets:** Zero network calls, zero remote URLs. All `Path` geometry and audio assets live inside `ios/Packages/Games/ForestFriends`.
- **Stage 3.1 Acoustic Upgrade:** Natural, warm woodland vocalizations & foley—rich low owl *hoo-hoo*, soft fox *yip* + leaf rustle, warm friendly bear *hum* + hollow wood knock, gentle deer twig-step + soft chime, crisp squirrel nibble + wooden acorn *tok* into basket, soft twilight wind-chime swell on Sun ↔ Moon toggle, and soft pentatonic kalimba note on firefly tap (`<= -12 LUFS`, routed through `CalmAudioService`).
- **Clean Lifecycle & Teardown:** `600ms` Back-to-Tiles hold silences all audio immediately. Re-entering starts cleanly in Morning Daylight with all peek-a-boo clues visible and 3 acorns ready. Interruptions cancel active acorn drags cleanly.

---

## 6. Testable Acceptance Criteria (`FF-1` – `FF-7`)

| ID | Criterion | Verification Method |
| :--- | :--- | :--- |
| **FF-1** | **Unmistakable Peek-a-Boo Clues BEFORE Tapping:** Before any tap, the scene visibly shows the Fox's bushy cream-tipped tail behind layered ferns, the Bear's round ears & paws inside the knotted oak hollow, the Deer's branching antlers & ear above the mossy boulder, and the Sleepy Owl in the scalloped pine bough—zero dead opaque boxes. Tapping each reveals the full organic `Path` animal smoothly (`300ms–500ms`) and toggles calmly back. | Visual & interactive check of all 4 habitats before and after tapping. |
| **FF-2** | **Unmistakable Organic `Path` Silhouettes:** Fox, Bear, Deer, Owl, Squirrel, and Chunky Acorns (textured cross-hatched cap + stem + plump nut) are immediately recognizable in 1 second via bespoke organic `Path` anatomy with `>= 3.0:1` non-text contrast in Morning Light, Morning Dark, and Twilight modes. | Visual & contrast inspection across all appearance modes on iPhone & iPad. |
| **FF-3** | **Chunky Draggable Acorn Foraging & 1-2-3 Basket:** All `3` chunky acorns (`>= 56–64pt` visual, `>= 64pt` iPhone / `>= 72pt` iPad hit) support both **drag-to-squirrel/basket** (`>= 36pt` snap) and **tap-to-feed**. Each acorn moves smoothly into the squirrel's paws (zero teleportation), triggers calm nibbling, and visibly stacks `1, 2, 3` real acorn shapes in the woven basket; tapping the full basket or oak branch cleanly drops `3` fresh acorns. | Full drag and tap foraging + reset loop test. |
| **FF-4** | **Sun ↔ Moon Day-to-Twilight Story Toggle:** Tapping the Sun cross-dissolves (`500ms`) into Dim-Cabin Twilight with a crescent Moon: the Owl opens wide calm eyes and spreads its wings with a soft *hoo-hoo*; Fox, Bear, Deer, and Squirrel curl up in peaceful sleeping poses with closed eyes; `3–4` static fireflies glow gently once on tap (zero idle flashing/strobing). Tapping the Moon cleanly restores Morning. | Full Day → Twilight → Firefly Tap → Morning walkthrough. |
| **FF-5** | **100% Static Rest & Motion Bounds:** Zero idle animations in both Morning and Twilight (no swaying trees, blinking eyes, or pulsing fireflies when untouched); all child-triggered motions settle completely within `<= 1.2s`. | 5-minute idle observation in both Morning and Twilight states. |
| **FF-6** | **100% Mute Parity, Universal Layout & Reduce Motion:** With audio **Muted** (or Silent switch ON), all peek-a-boo reveals, acorn foraging, and Day/Twilight storytelling remain 100% clear visually with zero audio emitted. All touch targets meet `>= 64pt` (iPhone) / `>= 72pt` (iPad) with `>= 16pt–20pt` spacing, avoid the Back button & wind-down moon, and honor Reduce Motion. | Mute walkthrough + multi-posture layout & Reduce Motion audit. |
| **FF-7** | **100% Offline, Lifecycle & Zero Anti-Patterns:** Cold launch in Airplane Mode succeeds with zero network calls; `600ms` Back-to-Tiles hold silences audio immediately; mid-drag interruption restores the acorn safely; zero timers, scores, fail states, confetti, text dependencies, or sibling-game edits exist. | Cold Airplane Mode test, interruption/teardown test, and Bharat's read-only security audit. |
