# Mini-Game Spec: Reusable Sticker Sandbox (`reusable-sticker-sandbox`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 4+ — On-Demand Plug-and-Play Game Expansion  
**Status:** Built & Verified (Stage 4+ — All Pre-Build & Post-Build Gates Passed)  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `reusable-sticker-sandbox` |
| **Swift Package / Module** | `ios/Packages/Games/ReusableStickerSandbox` (`ReusableStickerSandboxModule`) |
| **Tile Title (Child / Accessibility)** | `Sticker Box` (2 words, 11 chars; Parent Panel displays *Reusable Sticker Sandbox*; 100% wordless-playable) |
| **Parent-Facing Description** | *A calm, open-ended storybook sticker book with four switchable scenes (Farm, Forest, Beach, Kitchen), chunky stickers inspired by every CalmPlay world, playful tap animations, and a gentle snapshot camera with an in-app gallery.* |
| **Developmental Domains (Age 3)** | `calmImagination`, `spatialAndFineMotor`, `causeAndEffect` |
| **Tile Accent Token** | `accentOchre` / `accentOchreTint` (Muted Ochre / Cream Ochre in Light; Soft Honey / Dark Ochre in Dark) |
| **Calm Tile Artwork** | Open matte wooden sticker sheet (`surfaceTile`, `2.5pt` `inkPrimary` outline, gentle corner peel fold) resting on `accentOchreTint`, displaying **1 hero sticker (Cow)** with **1 small peeling companion (Strawberry)** (aligning with `design-system.md` §5.2 for instant 1-second clarity at `140pt` iPhone tile size; zero text, zero idle motion, `>= 20pt` safe inset, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Every interaction gives clear visual feedback—stickers bounce softly on drop, perform distinct hop/wiggle/spin/nod animations on tap, emit 4 matte cream poof puffs when dragged off the bottom edge, flash a gentle warm shutter veil on capture, and show saved thumbnails immediately inside the in-app gallery. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#9`. |

---

## 2. CalmPlay Guardrail Alignment (Prompt-to-Montessori Translation)

To faithfully deliver every tactile beat of **Reusable Sticker Sandbox** while strictly obeying `AGENTS.md` and Ellie's Design System (`docs/design/design-system.md`), five prompt details are deliberately tuned for age-3 nervous-system calm and zero-permission privacy:

1. **Gentle Warm Shutter Veil + Cooldown (Replaces Bright Flash Strobe):** Pure `#FFFFFF` strobing flashes are banned by `AGENTS.md` §2 and Ellie's Design Gate. Tapping the **Camera** button triggers a soft, warm parchment shutter veil (`surfaceTile` fading smoothly up to `0.55` opacity over `100ms` and back down to `0.0` over `280ms easeOut`, total `380ms`—zero blinding flash, zero strobe), paired with a gentle `woodblockTap` click and `.soft` haptic (`0.55`). A one-shot **`>= 400ms` cooldown** debounces rapid toddler mashing so the veil can never strobe. Under **Reduce Motion**, it performs a single `250ms` opacity cross-dissolve.
2. **Zero-Permission In-App Local Gallery (Resilient Codable Scene Snapshots):** Rather than writing binary PNGs to the iOS Photo Library (which would trigger an `NSPhotoLibraryAddUsageDescription` permission prompt and break child autonomy), each snapshot is persisted **100% offline inside `MiniGameStorage`** (`game.reusable-sticker-sandbox.gallery`) as a lightweight `Codable` `StickerSnapshot` (`schemaVersion: Int = 1`, `backdropID: String`, placed stickers with `stickerID: String`, clamped normalized `x, y` in `0.0...1.0`, timestamp). Decoding uses raw `String` IDs and silently skips unknown IDs so future edits never wipe a child's gallery.
   - **Benefits:** Zero iOS permissions (`Info.plist` untouched), instant save/load, tiny storage footprint (~20–30 KB total, capped calmly at the **12 most recent snapshots**), crisp vector rendering at any size, and automatic **Daylight Calm / Dim Airplane Cabin** adaptation when viewed later!
   - **Gallery Interactions:** A quiet **Gallery** icon button (`>= 64pt` iPhone / `>= 72pt` iPad) beside the Camera displays a **live miniature thumbnail of the most recently saved snapshot** (or an `inkMuted` empty frame outline when empty — zero numeric counters on child chrome). Tapping it opens a calm in-app drawer/sheet (`Close/Back >= 64pt` iPhone / `>= 72pt` iPad) showing saved snapshot cards. Tapping a card opens a full-frame preview with **Load onto Canvas** (`>= 68pt`) and a **`feedbackCaution` hold-to-delete** button (`600ms` hold with calm progress ring; zero pure red).
3. **100% Isolated Module (Sprite Reuse Without Cross-Game Coupling):** Per CalmPlay's plug-and-play module isolation (`docs/architecture/systems-architecture.md`), `ReusableStickerSandbox` does **not** import sibling game packages (`QuietFarm`, `ForestFriends`, `BerryBasketTenFrame`, etc.). Instead, it renders faithful, self-contained vector `Path` sticker artwork mirroring the unmistakable silhouettes of existing CalmPlay worlds inside `ReusableStickerSandboxIllustrations.swift` (zero edits to existing 8 packages, 1-line `GameRegistry` registration). *(Alternative for Ram's review: extract a shared read-only `CalmSpriteKit` package if preferred later.)*
4. **Zero Idle Motion & Child-Driven Physics:** All 4 scenic backdrops and all stickers (in the tray and on the canvas) are **100% static** when untouched—no swaying trees, no rippling water loops, no pulsing buttons, no floating bobbing stickers. Every bounce, wiggle, hop, spin, and poof is strictly triggered by the child's touch and settles completely still within `<= 600ms` (`dampingFraction >= 0.85`).
5. **Storybook Token Palette & Forgiving Limits:** All colors consume `CoreDesignSystem` (`design/tokens/tokens.json` — zero raw hex literals, zero banned `#FFFFFF`/`#000000`/neon primaries, `HSB S <= 45%`, `HSL S <= 40%`). Up to **24 stickers** can be placed on a scene at once so the canvas stays calm, legible, and fast; placing a 25th calmly poofs the oldest sticker away so the child never hits a frustrating refusal modal.

---

## 3. Play Experience & Multi-Step Physical Loops

### 3.1 Scene Layout (100% Still Until Touched)
- **Top Safe-Area Control Strip (Clean & Wordless):**
  - Leading: Shell's standard **Calm Home Button** (`>= 64pt` hit target, managed by `MiniGameStageContainer`).
  - Center: **4 Switchable Backdrop Icon Buttons** (`>= 64pt` iPhone / `>= 72pt` iPad, `>= 12pt–16pt` spacing), each framed in a tactile wooden medallion (`surfaceTile`, `2pt` `inkPrimary` border when selected with `accentOchreTint` active fill; subtle `borderHairline` when inactive):
    1. **Farm** — Tiny red-terracotta barn gable silhouette (`accentTerracotta`)
    2. **Forest** — Twin layered pine tree silhouette (`accentSage`)
    3. **Beach** — Curved calm wave + sun disc silhouette (`accentDustySky` / `accentOchre`)
    4. **Kitchen** — Cozy striped teapot / mixing bowl silhouette (`accentSoftPlum` / `accentTerracotta`)
  - Trailing:
    - **Big Camera Button** (`>= 64pt` on narrow iPhones, `68pt` where space allows, `72pt–80pt` on iPad; warm `accentOchre` rim, crisp storybook camera icon)
    - **Gallery Button** (`>= 64pt` iPhone / `>= 72pt` iPad; renders a **live miniature thumbnail of the latest saved snapshot**, or a quiet `inkMuted` empty frame outline when 0 snapshots exist — no numeric counter badge on child chrome)
- **Center Wide Scenic Backdrop Canvas (Fills ~65%–70% of Screen Height):**
  - **Farm Backdrop:** Soft `accentDustySkyTint` sky, gently rolling `accentSageTint` hills, simple matte wooden split-rail fence, distant `accentTerracotta` barn outline, warm cream path.
  - **Forest Backdrop:** Soft `accentSageTint` canopy wash, layered quiet pine silhouettes (static!), soft mossy clearing (`accentSage`), smooth stepping stones (`surfaceSubtle`), fallen log bench.
  - **Beach Backdrop:** Calm `accentDustySkyTint` sky and flat horizon ocean band (`accentDustySky @ 45%`), smooth curved shoreline (`surfaceTile`), warm sandy beach (`accentOchreTint`), 2 static tuft clusters of dune grass and a quiet scallop shell.
  - **Kitchen Backdrop:** Warm linen upper wall (`surfaceTile`), soft checkerboard/grid backsplash band (`accentTerracottaTint` + `surfaceSubtle`), quiet window showing muted sky, generous wooden countertop stage (`accentOchreTint` / `surfaceSubtle`) across the lower third.
  - *(All 4 backdrops keep subtle, low-contrast values so chunky foreground stickers always pop at `>= 3.0:1` contrast.)*
- **Bottom Scrollable Sticker Tray (Wooden Sticker-Book Shelf):**
  - Compact optional **4 category jump-pills** (Animals / Food / Vehicles / Shapes icons, `>= 44pt` quiet tabs or clearly half-peeking scroll frame) so stickers #13–20 are effortlessly discoverable on narrow iPhones.
  - Horizontal `ScrollView` tray (`height >= 104pt` iPhone / `>= 124pt` iPad) styled as a recessed matte wooden shelf (`surfaceSubtle` with `1pt` `borderHairline` top edge).
  - Contains **20 chunky, unmistakable stickers** (`>= 72pt × 72pt` iPhone / `>= 84pt × 84pt` iPad, `>= 16pt` iPhone / `>= 20pt` iPad spacing) grouped in a natural storybook order: **Animals → Berries & Food → Vehicles → Shapes & Nature**, rendered at natural **relative visual scales** (`cow`/`tractor`/`bear` ~`1.15×`, `sheep`/`owl`/`sailboat` ~`1.0×`, `chick`/`strawberry`/`blueberry`/`acorn` ~`0.78×` inside uniform `>= 64pt` hit targets).
  - When a placed sticker is dragged **well into** the tray zone (center past tray top edge + `20pt`, preventing accidental dismissal when placing foreground props), the tray subtly washes with `accentTerracottaTint` (`0.65` opacity) and displays a quiet matte dashed outline / soft cloud icon—wordlessly signaling *"drop here to gently put away."*

### 3.2 Three Multi-Step Physical Cause-and-Effect Loops

#### Loop 1 — Drag & Stamp Sticker onto Scene (Creation Loop)
1. **Pick Up from Tray:** Child drags any sticker upward out of the bottom tray. The sticker lifts (`scale 1.08`, soft `<= 6%` contact shadow) and plays a gentle `.woodblockTap` + `.soft` haptic (`0.5`).
   - *Tap-to-Stamp Fallback (Age-3 Motor Support):* Tapping a sticker in the tray without dragging smoothly stamps a copy into a slightly jittered open spot near center canvas (`350ms easeInOut`), ensuring full playability even for early drag skills.
2. **Landing Bounce & Signature Sound:** Releasing inside the scenic canvas snaps the sticker cleanly to the drop point with a soft damped bounce (`scale 0.90 → 1.04 → 1.00`, `dampingFraction: 0.88`, settling 100% still within `<= 450ms`), brings it to the front z-layer, and plays its **signature acoustic cue** (e.g., `cowLow`, `sheepSoft`, `henCluck`, `chickPeep`, `owlHoot`, `foxYip`, `bearHum`, `tractorRoll`, `waterSplash`, `munchCrunch`, `acornDrop`, `milkPour`, `marimbaC4`–`C5`).

#### Loop 2 — Reposition, Tap-to-Animate & Off-Bottom Poof Dismiss
1. **Tap a Placed Sticker (Signature Play Reaction):** Tapping any sticker on the scene triggers its **assigned calm animation** (each settling completely still within `<= 550ms`, zero loops) + signature sound + `.soft` haptic (`0.5`):
   - **Jump / Hop:** Soft vertical lift (`16pt–22pt` and back with damped landing settle) — Frog, Chick, Cow, Fox, Rabbit/Butterfly.
   - **Wiggle:** Gentle rocking tilt (`-10° → +10° → -4° → 0°`, `450ms easeInOut`) — Sheep, Bear, Hen, Tractor, Pumpkin, Strawberry.
   - **Spin:** One slow, calm `360°` turn (`550ms easeInOut`) — Wooden Star, Acorn, Blueberry Cluster.
   - **Gentle Bob / Sway:** Soft tilt-nod (`-6° → +6° → 0°`, `420ms easeInOut`) — Owl, Sailboat, Caterpillar Engine, Milk Pail, Flower Blossom, Little Ferry.
2. **Reposition Freely:** Dragging a placed sticker anywhere within the scenic canvas glides it smoothly under the child's finger and lifts it to the top z-layer.
3. **Drag Off Bottom Edge (Gentle Poof Away):** Dragging a placed sticker downward **well into the bottom tray region** (center past tray top edge + `20pt`) illuminates the tray's quiet dismiss tint. Releasing there triggers a calm **Poof Dismiss**: the sticker scales smoothly down (`1.0 → 0.2`, `220ms`), releases **4 tiny matte cream dust puffs** (`surfaceTile`, `10pt–14pt`, drifting gently outward `18pt–24pt` and fading over `380ms`), and plays `.leafRustle` + `.soft` haptic (`0.5`). Under Reduce Motion, the sticker simply fades out over `250ms` (zero scale/translation).

#### Loop 3 — Cross-World Storytelling, Camera Snap & In-App Gallery Loop
1. **Switch Scenic Backdrops Anytime:** Tapping Farm / Forest / Beach / Kitchen smoothly cross-dissolves the background (`350ms easeInOut`) and plays a gentle page-turn `.leafRustle` (or `.woodblockTap`) cue. **All placed stickers remain in place**, encouraging giggles and imaginative storytelling (*e.g., putting a tractor in the Kitchen or a cow at the Beach!*).
2. **Camera Snapshot Payoff:** Tapping the big **Camera** button (with `>= 400ms` debounce cooldown):
   - Plays the calm **warm shutter veil** (`surfaceTile @ 0.55`, `380ms` total; zero `#FFFFFF` strobe) + `.woodblockTap` + `.soft` haptic (`0.6`).
   - Saves a `StickerSnapshot` immediately into `MiniGameStorage` (capped at 12 snapshots; oldest silently trimmed when saving #13).
   - Updates the **Gallery button's live mini thumbnail** to the newly captured scene and gives it a gentle settle pulse (`1.0 → 1.08 → 1.0`, `300ms easeInOut`, or `250ms` opacity cross-dissolve under Reduce Motion) so the child sees *where* their picture went without reading a word.
3. **In-App Gallery & Reload:** Tapping the **Gallery** button opens a calm modal sheet (`Close/Back >= 64pt` iPhone / `>= 72pt` iPad) displaying saved snapshots rendered as live miniature vector scenes on `surfaceTile` cards (`>= 120pt` wide).
   - Tap any snapshot to open a clean **Preview** view.
   - Tap **Load onto Canvas** (playful paintbrush/sticker icon button, `>= 68pt`) to restore that exact backdrop + stickers so the child can keep decorating!
   - Optional **Delete** button (`feedbackCaution`, never pure red) requires a calm **600ms press-and-hold** (with subtle progress ring; static opacity fill under Reduce Motion) so toddlers never accidentally erase their favorite scene.
   - Empty gallery state shows a quiet matte camera-frame silhouette (`inkMuted`) — zero scolding text.

---

## 4. Reusable Sticker Cast Blueprint (20 Stickers, 1-Second Recognition)

Every sticker uses matte storybook organic `Path` curves (`cornerRadius >= 6pt`, uniform `2.5pt` `inkPrimary` outline, subtle `surfaceTile @ 35%` highlight where appropriate, zero neon/banned hexes, `>= 3.0:1` contrast in both Daylight and Dim Airplane Cabin modes), mirroring CalmPlay's sibling worlds:

| # | Sticker ID | Category | Inspired By | Silhouette Landmarks | Tap Animation | Acoustic Cue |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `cow` | Animal | `QuietFarm` | Rounded muzzle, curved horns, drooping ears, spotted plump body, hooves | Jump / Hop | `cowLow` |
| 2 | `sheep` | Animal | `QuietFarm` | Scalloped wool cloud body, tucked dark espresso face, floppy ears, 4 peg legs | Wiggle | `sheepSoft` |
| 3 | `hen` | Animal | `QuietFarm` | Scalloped terracotta comb, curved beak, plump oval body, folded wing, toes | Wiggle | `henCluck` |
| 4 | `chick` | Animal | `QuietFarm` | Round ochre tuft body, tiny beak, rosy cheek dot, delicate wing curve | Jump / Hop | `chickPeep` |
| 5 | `fox` | Animal | `ForestFriends` | Pointed triangular ears, cheek tufts, seated terracotta body, cream-tipped bushy tail | Jump / Hop | `foxYip` |
| 6 | `owl` | Animal | `ForestFriends` | Heart facial disc, twin ear tufts, curved beak, folded scalloped wings | Gentle Bob | `owlHoot` |
| 7 | `bear` | Animal | `ForestFriends` | Rounded ear discs, broad muzzle patch, sturdy seated torso, soft paws | Wiggle | `bearHum` |
| 8 | `frog` | Animal | `ColorMixingCauldron` | Raised brow-eye domes, wide smile, tucked plump sage body, bent hind legs | Jump / Hop | `rabbitHop` |
| 9 | `strawberry` | Berry | `BerryBasketTenFrame` | Plump heart berry (`accentTerracotta`), 5-point sage calyx crown, 6 tiny ochre seeds | Wiggle | `munchCrunch` |
| 10 | `blueberry` | Berry | Original CalmPlay | Trio of overlapping dusty-sky berries with tiny star crowns & twin sage leaves | Spin | `marimbaG4` |
| 11 | `acorn` | Berry | `ForestFriends` | Cross-hatched ochre cap with curved stem + plump smooth nut body | Spin | `acornDrop` |
| 12 | `milk-pail` | Food | `QuietFarm` | Flared wooden stave bucket, curved handle bail, calm cream milk rim | Gentle Bob | `milkPour` |
| 13 | `tractor` | Vehicle | `QuietFarm` | High cab with rounded window, big treaded rear wheel, smaller front wheel, exhaust puff tip | Wiggle | `tractorRoll` |
| 14 | `sailboat` | Vehicle | Original (Beach) | Curved wooden hull, mast, twin triangular linen/sky sails | Gentle Bob | `waterSplash` |
| 15 | `caterpillar` | Vehicle | `CaterpillarPatternTrain` | Cheerful rounded train engine head, curved antennae, chunky wooden wheels | Gentle Bob | `marimbaE4` |
| 16 | `ferry` | Vehicle | Original CalmPlay | Rounded wooden river-ferry hull, cozy twin-window cabin, gentle smokestack | Gentle Bob | `marimbaD4` |
| 17 | `butterfly` | Shape/Nature | `CaterpillarPatternTrain` | Symmetrical scalloped upper/lower wings (`accentSoftPlum` + ochre spots), knobbed antennae | Jump / Hop | `marimbaA4` |
| 18 | `pumpkin` | Shape/Nature | `ColorMixingCauldron` | 3-lobed ribbed terracotta gourd, curly stem, single sage leaf | Wiggle | `marimbaC4` |
| 19 | `star-block` | Shape/Nature | `SizeLineup` | Rounded-corner wooden 5-point star (`accentOchre`), carved inset bevel line | Spin | `marimbaC5` |
| 20 | `blossom` | Shape/Nature | `BerryBasketTenFrame` | 5 plump rounded `surfaceTile` petals around a calm `accentOchre` center dot | Gentle Bob | `deerChime` |

---

## 5. Responsive Layout (iPhone + iPad Adaptive)

- **iPhone Portrait (`375pt–430pt` wide):**
  - Top bar: Home (`64pt`) | 4 backdrop buttons (`52pt` visual inside `>= 64pt` tap zone, compactly spaced) OR stacked cleanly on narrow widths | Camera (`64pt`) + Gallery (`64pt`). On `375pt` widths, put the 4 backdrop icon pills in a **dedicated slim centered row right beneath the Home / Camera / Gallery top header** so every single button effortlessly keeps `>= 64pt × 64pt` hit targets with zero crowding!
  - Middle: Scenic canvas fills all remaining vertical space.
  - Bottom: Scrollable horizontal sticker tray (`104pt` height, `>= 72pt` stickers).
- **iPhone Landscape (`height < 420pt`):**
  - Single slim top strip (`height 64pt`): Home | 4 Backdrop buttons (`>= 64pt`) | Camera (`>= 64pt`) | Gallery (`>= 64pt`).
  - Full-width scenic canvas.
  - Compact bottom horizontal sticker tray (`92pt` height, `>= 68pt` stickers).
- **iPad Portrait & Landscape (Tray-Table Posture):**
  - Spacious single top bar with generous `>= 72pt–80pt` controls.
  - Expansive wide scenic canvas (maximum creative space for little hands!).
  - Bottom sticker tray (`124pt` height, `>= 84pt` chunky stickers, `>= 20pt` spacing per `tokens.json`).

---

## 6. Testable Acceptance Criteria (for `qa-veena`, `security-bharat`, `designer-ellie`, `critic`)

1. **Color, Flash & Motion Compliance:** Zero banned hexes (`#FFFFFF`, `#000000`, neon primaries); all fills `HSB S <= 45%`, `HSL S <= 40%`; mandatory `2.5pt` `inkPrimary` outline on all 20 stickers and backdrop medallions; **no blinding white camera flash** (uses `surfaceTile @ <= 0.55` calm shutter veil with `>= 400ms` debounce cooldown); zero idle motion when untouched; every drop/tap/poof settles still within `<= 600ms`; `spin` is strictly one non-looping `360°` turn; **Reduce Motion** collapses *all* animations (shutter veil, drop bounce, tap-to-animate, tap-to-stamp, Gallery pulse, poof dismiss, hold-to-delete ring) to `<= 250ms` opacity cross-dissolves or static state.
2. **State & Persistence Logic (Unit Tested):** Placing stickers (including tap-to-stamp fallback), enforcing the 24-sticker cap (oldest calmly removed), switching backdrops without losing placed stickers, dismissing off-bottom, saving snapshots to `MiniGameStorage` (including 12-snapshot cap rotation), loading a snapshot back onto the canvas, deleting a snapshot, and clean `MiniGameLifecycle` reset/pause/resume.
3. **Ergonomics & Layout:** Every interactive control (4 backdrop buttons, Camera button, Gallery button, 20 tray stickers, Gallery load/close/hold-delete buttons) is `>= 64pt × 64pt` on iPhone and `>= 72pt × 72pt` on iPad with zero crowding on `375pt` width and `height < 420pt` landscape.
4. **Zero-Permission Offline & Privacy Guarantee:** Zero Photo Library permissions (`NSPhotoLibrary*`), zero Camera hardware permissions (`NSCameraUsageDescription`), zero network APIs, zero remote URLs, zero external dependencies, zero cross-game package imports.
5. **100% Mute Parity:** Full joyful playability with `MasterAudioMode.muted`.
6. **Playability Bar:** Must score `>= 8.0 / 10` across `critic`'s 6 toddler critique lenses.
