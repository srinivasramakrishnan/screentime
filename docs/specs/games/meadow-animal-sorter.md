# Mini-Game Spec: Meadow Animal Sorter 2.0 — 3 Rotating Montessori Boards & Living Matches (`meadow-animal-sorter`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 3.1 — Playability & Craft Redesign (Priority #3 of 3)  
**Status:** Stage 3.1 Wave 1 Spec — Ready for Ellie, Ram, Veena & User Sign-Off  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `meadow-animal-sorter` |
| **Tile Title (Child / Accessibility)** | `Animal Sorter` (2 words, 13 chars; parent panel may show *Meadow Animal Sorter*; 100% wordless-playable) |
| **Parent-Facing Description** | *Three rotating Montessori wooden-inset boards where toddlers match animals to their real homes, favorite foods, and loving parents.* |
| **Developmental Domains (Age 3)** | `matchingAndSorting`, `earlyNatureLogic`, `spatialAndFineMotor`, `empathyAndFamilies`, `causeAndEffect` |
| **Tile Accent Token** | `accentOchre` / `accentOchreTint` (Muted Ochre / Cream Ochre in Light; Soft Honey / Dark Ochre in Dark) |
| **Calm Tile Artwork** | Single iconic warm painted wooden duck puzzle piece resting gently over a recessed pond inset cutout (centered in safe box, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Rich illustrated habitat/food/parent scenes with soft recessed matching cutouts, calm piece selection highlight, smooth magnetic snap, **living animated match celebration** per piece (duck bobs with pond ripples, owl blinks & spreads wings, rabbit hops & nibbles, babies snuggle beside parents), soft board completion glow, and a friendly painted wooden forward-arrow Next Board button work 100% without sound. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#3`. |

---

## 2. Play Experience & 3 Rotating Montessori Boards

**Design Upgrade (Stage 3.1):** Fixes every critical flaw from Stage 3—eliminates the educationally inaccurate Fox → Pine Tree pairing, replaces the single hardcoded board with **3 rotating, 100% educationally accurate Montessori boards** with **shuffled tray order every round**, upgrades flat dashed wireframe target boxes into **rich miniature painted-wood scenes**, adds **concrete living match celebrations + animal-specific sounds**, and replaces the sterile `arrow.counterclockwise` software glyph with a **chunky toddler-readable painted wooden forward-arrow toy button**.

### 2.1 Three Educationally Accurate Montessori Boards (Shuffled Tray Every Round)
Each board presents **4 illustrated wooden target scenes** (upper board) and **4 matching tactile wooden puzzle pieces** (lower tray, **shuffled** on every board load so pieces never sit trivially underneath their targets):

#### Board 1 — Animal Homes *(Fixes Fox → Pine Tree!)*
| Puzzle Piece (Tray) | Target Scene (Upper Board) | Living Match Celebration (`<= 1.1s`) + Animal Sound |
| :--- | :--- | :--- |
| **1. Gentle Cow** | **Gabled Terracotta Barn** (gambrel roof, open doorway with warm cream straw & recessed cow silhouette) | Cow settles warmly into doorway, gives a happy nod + closed smiling eyes (`◡ ◡`), emits warm cow *moo*. |
| **2. Sleepy Owl** | **Leafy Tree Hollow** (knotted oak/woodland bough with sage leaves & recessed owl silhouette) | Owl tucks into the hollow, blinks calmly and **spreads its scalloped wings** once, emits warm owl *hoo-hoo*. |
| **3. Meadow Duck** | **Lily-Pad Pond** (dusty-sky calm water oval with two notched sage lily pads & recessed duck silhouette) | Duck splashes gently into the pond, **bobs softly once** as two calm concentric water ripples expand & settle, emits soft duck *quack-quack*. |
| **4. Woodland Rabbit** | **Grassy Hillside Burrow** (warm earth mound topped with soft sage grass tufts & arched cozy burrow opening) | Rabbit **hops gently into the burrow entrance** (`2` soft mini-hops) and wiggles its long ears happily, emits soft earthy *thump-nibble*. |

#### Board 2 — Favorite Foods *(Age-3 Caretaking & Diet Logic)*
| Puzzle Piece (Tray) | Target Scene (Upper Board) | Living Match Celebration (`<= 1.1s`) + Animal Sound |
| :--- | :--- | :--- |
| **1. Woodland Rabbit** | **Crisp Terracotta Carrot** (tapered organic carrot with leafy sage top on a wooden garden patch) | Rabbit hops beside the carrot and **nibbles twice** happily with ear wiggle + soft *crunch-nibble*. |
| **2. Cozy Bear** | **Woodland Berries** (soft plum & terracotta berry cluster nestled on sage bramble leaves) | Bear leans down calmly, closes eyes in contentment (`◡ ◡`), and gives a warm happy bear *hum*. |
| **3. Gentle Cow** | **Tied Golden Hay Bale** (warm ochre bundled hay sheaf with twine band on meadow grass) | Cow lowers head calmly to munch the hay twice + warm cow *moo*. |
| **4. Foraging Squirrel** | **Chunky Wooden Acorn** (plump ochre nut with cross-hatched bark cap on mossy wood) | Squirrel clutches the acorn in its paws and nibbles happily with a tail flick + soft wooden *nib-nib*. |

#### Board 3 — Baby to Parent *(Age-3 Family & Size Recognition)*
| Puzzle Piece (Tray) | Target Scene (Upper Board) | Living Match Celebration (`<= 1.1s`) + Animal Sound |
| :--- | :--- | :--- |
| **1. Baby Chick** | **Mother Hen** (plump terracotta hen in warm cream straw nest with recessed chick space beside her wing) | Chick hops snugly under Mother Hen's wing, both close eyes happily (`◡ ◡`) + soft *peep-peep* answered by warm *cluck*. |
| **2. Little Calf** | **Mother Cow** (gentle spotted cow on meadow patch with recessed calf space beside her) | Calf trots snugly against Mother Cow's side, Mother Cow bows head lovingly + gentle *moo*. |
| **3. Fuzzy Duckling** | **Mother Duck** (calm duck floating on dusty-sky lily-pad pond with recessed duckling spot behind her) | Duckling paddles smoothly behind Mother Duck with a calm twin pond ripple + soft *peep-quack*. |
| **4. Tiny Lamb** | **Mother Sheep** (scalloped-fleece sheep on sage meadow with recessed lamb spot beside her) | Lamb snuggles up beside Mother Sheep, both wiggle ears calmly + soft *baa*. |

### 2.2 Dual-Mode Age-3 Input (Forgiving Drag + Tap-to-Match)
1. **Forgiving Drag-and-Drop:**
   - Touching a tray piece lifts it gently (`scale 1.05`, soft `<= 6%` contact shadow) with a soft wooden *tok*.
   - Releasing within **`>= 36pt` magnetic snap radius** of its matching target scene smoothly glides and snaps the piece home (`300ms easeInOut`, damped `dampingFraction: 0.88`, zero rubber-band overshoot).
2. **Tap-Piece-Then-Tap-Target:**
   - Tapping an unplaced tray piece selects it calmly (soft `2.5pt` `accentOchre` halo & slight `4pt` lift, zero flashing).
   - Tapping its matching target scene glides the piece smoothly home (`350ms–450ms easeInOut`).
   - Tapping a different unplaced piece switches selection calmly.

### 2.3 Zero Fail States (Gentle Self-Correction)
- Dropping a piece on a non-matching target (or empty canvas) or tapping a non-matching target while a piece is selected simply glides the piece gently back to its tray slot (`350ms easeInOut`).
- **Strictly prohibited:** Zero error buzzers, zero red X overlays, zero screen shake, zero sad faces, zero penalty counters.

### 2.4 Calm Completion & Friendly Wooden "Next Board" Toy Button
- When each matching piece snaps home: soft wooden *clack* + **that animal's specific recognizable sound** + `.soft` haptic + its **living match animation** (`<= 1.1s`, settling cleanly to rest).
- When all **4 pieces** on the current board are matched:
  - A warm **pentatonic wooden marimba chord** plays (if unmuted) paired with a quiet warm board glow (`<= 15%` opacity pulse once, resting within `<= 1.2s`).
  - **Zero confetti, zero fireworks, zero "GREAT JOB!!" banners, zero auto-advancing timer.**
  - **Friendly Toddler-Readable "Next Board" Button:** Replaces the bare `arrow.counterclockwise` software glyph with a chunky, tactile **painted wooden forward-arrow toy button** (`>= 76pt × 76pt` iPhone / `>= 88pt × 88pt` iPad, warm `accentOchre` / `surfaceTile` rounded wooden pill or pebble with a bold, rounded friendly **forward-pointing arrow `→`** crafted as a clean organic wooden shape + subtle `3`-dot board indicator `• ○ ○` showing Board `1 / 2 / 3` purely visually with zero text).
  - Tapping the **Next Board** button calmly cross-dissolves (`350ms easeInOut`) to the next board in sequence (**Board 1 → Board 2 → Board 3 → Board 1**), with the lower tray freshly **shuffled** every time.

---

## 3. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

All target scenes are **rich miniature painted-wood illustrations** (layered sky/ground/habitat shapes with a soft recessed cutout well using `surfaceSubtle` + subtle inset shadow—**never** bare dashed wireframe rectangles!). All animals, babies, and foods share the Stage 3.1 organic `Path` craft standard (`>= 3.0:1` contrast in both Light and Dark modes).

| Category | Subject | Mandatory Anatomical Landmarks (`Path` Blueprint) |
| :--- | :--- | :--- |
| **Shared Animals** | **Cow, Sheep, Hen, Chick, Owl, Bear, Squirrel** | Exact same unmistakable organic `Path` silhouettes defined in `quiet-farm.md` and `forest-friends.md` so the app feels like one cohesive wooden toy shelf! |
| **New Sorter Animals** | **Meadow Duck** | Smooth rounded floating waterfowl body with upturned curved tail; graceful S-curve neck & round head; unmistakable **wide flat rounded ochre bill**; layered teardrop folded wing; calm dot eye. Palette: warm cream-oat (`surfaceTile`) or soft sage-mallard head accent + `accentOchre` bill. |
| **New Sorter Animals** | **Woodland Rabbit** | Plump hunched bunny body with **two tall rounded upright ears** (one slightly tilted for charm, blush-terracotta inner ear), **fluffy round cotton tail**, tiny terracotta nose, tucked front paws & rounded hind haunch. Palette: warm putty-taupe (`surfaceSubtle` / `#C4B8A8`) with `surfaceTile` tail. |
| **Baby Animals (Board 3)** | **Calf, Duckling, Lamb, Chick** | Scaled to `~62%` of parent size with **proportionally larger rounded heads, shorter legs, and softer baby proportions** so a 3-year-old immediately recognizes "baby + mommy/daddy": **Calf** (mini spotted cow, tiny ear buds, no horns), **Duckling** (fluffy `accentOchre` baby duck with tiny bill & stubby wing), **Lamb** (mini 6-lobe scalloped fleece + floppy ears), **Chick** (fuzzy `accentOchre` chick with head tuft & tiny beak). |
| **Favorite Foods (Board 2)** | **Carrot, Woodland Berries, Hay Bale, Acorn** | **Carrot:** tapered rounded `accentTerracotta` root with subtle horizontal ridges + 3-frond `accentSage` leafy crown. **Berries:** cluster of `5–6` plump `accentSoftPlum` & `accentTerracotta` berries on scalloped `accentSage` leaves. **Hay Bale:** rounded rectangular `accentOchre` bundle with wispy end notches and two `inkSecondary` twine bands. **Acorn:** plump `accentOchre` nut with cross-hatched bark cap & curved stem. |
| **Rich Habitat Scenes (Board 1)** | **Gabled Barn, Leafy Tree Hollow, Lily-Pad Pond, Grassy Burrow** | Each card (`surfaceTile` rounded wooden plaque, `20pt` radius) paints a full mini-landscape: **Barn** (terracotta gambrel facade + straw floor), **Tree Hollow** (bark bough + dark hollow + sage leaves), **Pond** (dusty-sky water oval + 2 notched sage lily pads + subtle water-line curves), **Burrow** (warm earth hillside mound + curved dark tunnel arch + sage grass tufts). Each scene embeds a soft recessed animal silhouette cutout (`surfaceSubtle` @ `55%` with `1.5pt` soft `borderHairline` rim) that clearly signals "place matching piece here." |

---

## 4. Adaptive Layout & Airplane Cabin Ergonomics

| Posture | Layout & Reach Design |
| :--- | :--- |
| **iPhone Portrait** | **Upper-Mid Zone:** `2 × 2` grid of 4 Rich Target Scene Plaques (clear of top-leading Back-to-Tiles hold button and top-center 2-min wind-down moon cue, `>= 16pt` gutters). **Lower-Mid Zone:** Tactile Recessed Wooden Tray holding the `4` shuffled Wooden Puzzle Pieces (`>= 68pt × 68pt` hit targets, `>= 16pt` spacing), inset generously above the bottom home indicator safe area. When complete, the friendly wooden **Next Board** button (`>= 76pt × 76pt`) fades into the lower tray area (`350ms`). |
| **iPhone Landscape** | Balanced side-by-side or stacked wide board: `2 × 2` (or `4`-across) Target Scenes on top/left and `4` shuffled Wooden Pieces in the wooden tray on bottom/right, keeping single-finger drag distances short and comfortable with full horizontal safe-area insets. |
| **iPad Portrait & iPad Landscape (Primary Tray-Table Posture)** | Centered Montessori wooden board capped at `<= 960pt` max width: `4` spacious Target Scene Plaques (`>= 180pt × 150pt` each, `24pt` gutters) above a tactile lower wooden tray (`>= 88pt × 88pt` piece targets, `>= 24pt` spacing) raised cleanly above the lower bezel for resting wrists. Next Board wooden button `>= 88pt × 88pt`. |
| **Daylight Calm & Dim Airplane Cabin** | Warm linen/ochre wooden board in Light Mode and muted umber/dark ochre in Dark Mode; recessed silhouette cutouts and painted habitats verified at `>= 3.0:1` non-text contrast in both modes. Zero `#FFFFFF`, zero `#000000`, `HSB S <= 45%`. |
| **Reduce Motion Support** | When Reduce Motion is enabled, tap-to-match glides, gentle mismatch returns, living match celebrations, and Next Board transitions convert to calm `250ms` opacity cross-dissolves (showing the happy settled state directly without spatial bounces or slides). |

---

## 5. Offline, Audio & Lifecycle Requirements

- **100% Offline Bundled Assets:** Zero network calls, zero remote URLs. All 3 boards' `Path` artwork and acoustic clips ship locally inside `ios/Packages/Games/MeadowAnimalSorter`.
- **Stage 3.1 Acoustic Upgrade:** Snapping a piece home plays a crisp wooden *clack* followed by **that specific animal's recognizable natural sound** (cow *moo*, owl *hoo-hoo*, duck *quack*, rabbit *nibble/thump*, bear *hum*, squirrel *nib*, chick *peep*, lamb *baa*, hen *cluck*) + warm pentatonic marimba completion chord (`<= -12 LUFS`, routed through `CalmAudioService`).
- **Clean Lifecycle & Teardown:** `600ms` Back-to-Tiles hold silences all audio immediately. Re-entering presents a clean, shuffled Board 1 with zero residual drag state. Backgrounding or system interruptions mid-drag safely return the held piece to its tray slot.

---

## 6. Testable Acceptance Criteria (`MS-1` – `MS-7`)

| ID | Criterion | Verification Method |
| :--- | :--- | :--- |
| **MS-1** | **3 Rotating Educationally Accurate Boards + Shuffled Tray:** Game includes **Board 1 (Animal Homes: Cow→Barn, Owl→Tree Hollow, Duck→Pond, Rabbit→Burrow)**, **Board 2 (Favorite Foods: Rabbit→Carrot, Bear→Berries, Cow→Hay, Squirrel→Acorn)**, and **Board 3 (Baby to Parent: Chick→Hen, Calf→Cow, Duckling→Duck, Lamb→Sheep)**. Tray piece order is shuffled on every board load. *(Zero inaccurate Fox→Pine Tree pairing.)* | Walkthrough across all 3 consecutive boards verifying pairs & shuffled tray order. |
| **MS-2** | **Unmistakable Organic `Path` Art & Rich Target Scenes:** Every animal, baby animal, food item, and habitat scene renders via bespoke organic `Path` curves (not stacked primitives or bare dashed wireframe boxes) with `>= 3.0:1` non-text contrast in both Daylight Calm (Light) and Dim Airplane Cabin (Dark) modes. | Visual & contrast inspection of all 3 boards in Light and Dark modes. |
| **MS-3** | **Dual-Mode Forgiving Input & Zero Fail States:** Every piece supports both **drag-and-drop** (`>= 36pt` magnetic snap radius, `300ms` damped settle) and **tap-piece-then-tap-target** (`350ms–450ms` smooth glide). Mismatched drops/taps gently return (`350ms`) with **zero buzzer, zero red X, zero shake, and zero penalty feedback**. | Positive + negative path testing via drag and tap modes on iPhone & iPad. |
| **MS-4** | **Living Match Celebrations & Animal-Specific Sounds:** Matching each piece triggers **that specific animal's recognizable sound** (when unmuted) AND a concrete **living animation** (duck bobs with pond ripples, owl blinks & spreads wings, rabbit hops & nibbles, babies snuggle beside parents) that settles to **100% static rest within `<= 1.2s`**. | Functional & visual verification of every match across Boards 1, 2, and 3. |
| **MS-5** | **Calm Completion & Friendly Wooden "Next Board" Button:** Completing all 4 pieces triggers a single warm marimba chord + quiet board glow (`<= 15%` opacity pulse once) and reveals a large, toddler-readable **painted wooden forward-arrow button (`>= 76pt` iPhone / `>= 88pt` iPad)** with visual 3-dot board cue (replacing `arrow.counterclockwise`). Zero confetti, zero auto-restart; tapping advances cleanly `Board 1 → 2 → 3 → 1`. | End-to-end completion & cycling verification (plus confirming static rest if untouched). |
| **MS-6** | **100% Mute Parity, Universal Layout & Reduce Motion:** With audio **Muted** (or Silent switch ON), all 3 boards, living match animations, and Next Board cycling remain 100% clear and satisfying with zero audio emitted. Layouts satisfy `>= 64pt` (iPhone) / `>= 72pt` (iPad) hit targets, avoid Back button & wind-down moon, and honor Reduce Motion. | Mute walkthrough + multi-posture Light/Dark/Reduce Motion check. |
| **MS-7** | **100% Offline, Interruption Resilience & Zero Anti-Patterns:** Cold launch in Airplane Mode succeeds with zero network activity; mid-drag interruption cleanly restores the held piece; `600ms` hold silences audio immediately; zero timers, scores, text dependencies, or sibling-game edits exist. | Cold Airplane Mode test, mid-drag interruption test, teardown test, and Bharat's read-only audit. |
