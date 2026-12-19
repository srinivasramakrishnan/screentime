# Mini-Game Spec: Weather & Dress-Up Closet (`weather-dress-up-closet`)

**Author:** Zack (Toddler Game Designer & Montessori Play Architect)  
**Stage:** Stage 4+ — On-Demand Plug-and-Play Game Expansion (Game #9)  
**Status:** Built & Verified (Stage 4+ — All Pre-Build & Post-Build Gates Passed; Critic 8.8/10)  
**Related Specs:**
- Platform PRD & Onboarding Contract: `docs/specs/platform-requirements.md` (§6)
- Visual, Motion & Touch-Target Guardrails: `docs/design/design-system.md` & `design/tokens/tokens.json`
- Module Isolation & Audio/Lifecycle Contract: `docs/architecture/systems-architecture.md`

---

## 1. Plug-and-Play Package Metadata (PRD §6.1)

| Field | Value |
| :--- | :--- |
| **Unique Stable ID** | `weather-dress-up-closet` |
| **Swift Package / Module** | `ios/Packages/Games/WeatherDressUpCloset` (`WeatherDressUpCloset`, `WeatherDressUpClosetModule: MiniGameModule`) |
| **Tile Title (Child / Accessibility)** | `Weather Closet` (2 words, 14 chars; Parent Panel displays *Weather & Dress-Up Closet*; 100% wordless-playable) |
| **Parent-Facing Description** | *A cozy dress-up room with a big weather window. Toddlers match rain, snow, beach, and windy-day clothes onto a friendly buddy, giggle at silly mismatches, and step outside to play in the weather.* |
| **Developmental Domains (Age 3)** | `.causeAndEffect`, `.spatialAndFineMotor`, `.calmImagination` |
| **Tile Tint (`MiniGameDescriptor.tileTint`)** | `.dustySky` (`accentDustySky` / `accentDustySkyTint`: Dusty Sky / Mist Blue in Light; Twilight Sky / Deep Slate in Dark) |
| **Calm Tile Artwork (`tileArtwork() -> AnyView`)** | Pure SwiftUI `Path` vector art (no `Bundle.module` required): arched storybook window pane (`surfaceTile` frame, `accentDustySkyTint` sky wash, soft cloud + 3 still angled raindrops) beside a cozy folded yellow raincoat (`accentOchre`) and miniature rain boot (`accentTerracotta`) on a wooden shelf, `2.5pt` `inkPrimary` outline, centered on `accentDustySkyTint` wash (zero text, zero idle motion, `>= 20pt` inset, 55%–70% fill ratio, Daylight Calm + Dim Airplane Cabin verified). |
| **Mute Parity Declaration** | **100% Mute-Resilient:** Every weather scene is immediately recognizable through the big window (rain clouds & drops, snow drifts & flakes, sun & beach wave, gusty wind swirls & leaning tree). Every worn item shows clear visual feedback: matching items snap on cleanly with a calm `feedbackGentle` progress dot on the door frame (`3` dots); silly mismatches still go on with expressive character body language (fanning with breeze arcs for `tooHot`, hugging arms with tiny breath puff for `tooCold`, tilted umbrella/hat arc for `sillyWeather`) and a gentle visual reaction icon beside the character—100% understandable with zero sound or reading. |
| **Default Catalog Settings** | Enabled (`visible` by default), Suggested Sort Position: `#9`. |

---

## 2. CalmPlay Guardrail Alignment (Prompt-to-Montessori Translation)

To faithfully deliver every tactile beat of **Weather & Dress-Up Closet** while strictly obeying `AGENTS.md` and Ellie's Design System (`docs/design/design-system.md`), five design choices translate the prompt cleanly for age-3 calm play:

1. **Child-Driven Weather Motion (Zero Idle Loops):** Because `AGENTS.md` §2 and `design/tokens/tokens.json` set `idleMotionAllowed: false`, the indoor room and big window are **100% still at rest**—no continuous looping rain, falling snow, or blowing leaves while the child decides. Tapping the window triggers a gentle, bounded `600ms–800ms` weather moment (raindrops glide downward once, snowflakes drift softly, warm sun rays expand & settle, wind leaves swirl past once) with a soft acoustic weather cue, returning calmly to rest (`<= 1.2s`).
2. **Bounded Calm Outdoor Play Payoff (Always Child-Initiated):** Stepping outside is **always initiated by tapping the glowing Outdoor Door** (never an automatic jump!). Transition runs `<= 450ms easeInOut`, followed by a brief `<= 700ms` arrival settle (puddle ripple, snow puff, wave wash, or leaf swirl), then the scene rests peacefully waiting for **child-driven outdoor taps** (`450ms–700ms` each, returning to rest).
3. **Zero Failure States on Silly Mismatches:** Dragging or tapping a silly item (like snow boots at the sunny beach or a swimsuit in falling snow) **still puts it on the character**! There is **never** a buzzer, red `X`, shake, or rejection bounce. The character giggles playfully (`350ms–550ms` damped wiggle, `dampingFraction: 0.88`), acts out the weather mismatch (`tooHot`, `tooCold`, or `sillyWeather`), displays a tiny visual reaction icon, and keeps the item on until she drags/taps a different item for that slot or taps the worn item to return it to the closet.
4. **Storybook Muted Palette & Anti-Camouflage Contrast:** All colors come strictly from `CoreDesignSystem` (`design/tokens/tokens.json`, `HSB S <= 45%`, `HSL S <= 40%`). Zero raw hex literals in game views.
   - Room walls: `canvasPrimary`; baseboard & wooden floorband (`22%` bottom): `surfaceSubtle`.
   - **Open Closet interior:** calm neutral **`surfaceSubtle`** (not `accentOchreTint`) with subtle **`surfaceTile`** resting peg medallions behind each item so `accentOchre` clothing pops clearly in both Daylight Calm and Dim Airplane Cabin modes.
   - **Big Window sky:** `accentDustySkyTint` framed by `surfaceTile`; the **Umbrella** canopy uses **`accentSoftPlum`** (with `accentOchre` scalloped trim) so it never camouflages against the blue-mist rainy sky.
   - All silhouettes carry uniform **`2.5pt` `inkPrimary`** outlines (`>= 7.0:1` ink / `>= 3.0:1` interactive silhouette contrast).
5. **Warm Acoustic Cues + Optional Offline Voice Hook:** All audio routes through `CalmAudioService` (`ambient` session, `<= -12 LUFS`, zero background music loop, 100% mute parity). The controller accepts `resourceBundle: Bundle? = nil` and `timings: WeatherClosetTimings = .standard` (no `Bundle.module` requirement in `Package.swift` for v1) so optional warm human voice clips (e.g., `too_hot_snow_boots.caf`, `brr_swimsuit.caf`, `silly_umbrella_sun.caf`, `ready_outside.caf`) drop in seamlessly via `CalmAudioService.playLocalSound` with zero external packages or network calls.

---

## 3. Weather Rounds, Clothing Cast & Match Logic

### 3.1 Four Distinct Weather Scenes (Cycling Child-Paced, Rotating Mismatches on Replay)

Every weather round presents **6 clothing items** in the open wooden closet arranged in **3 slot-aligned rows** (`Top / Held`, `Body`, `Feet`): **1 matching item + 1 silly mismatch per row** (3 matching + 3 silly mismatches total).

On **Cycle 1** (first pass through Rounds 1–4), each weather uses the curated default mismatches below. On **Cycle 2+**, each row rotates its silly mismatch from the remaining off-weather items in that slot so repeated loops (`Rain → Snow → Beach → Wind → Rain`) stay fresh!

| Round | Weather Scene | Window Vista (1-Second Read) | 3 Matching Items (1 per slot) | Default 3 Silly Mismatches (1 per slot, varied reactions) | Ambient Tap Cue |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | **Pouring Rain** (`rain`) | Soft storm cloud, angled rain lines, rippling puddle, misty grass hill | **Umbrella** (`topOrHeld`, `accentSoftPlum`), **Raincoat** (`body`, `accentOchre`), **Rain Boots** (`feet`, `accentTerracotta`) | **Sun Hat** (`sillyWeather`), **Swimsuit** (`tooCold`), **Sandals** (`tooCold`) | `.waterSplash` (gentle rain patter + plink) |
| **2** | **Falling Snow** (`snow`) | Rounded snow clouds, soft 6-point snowflakes, pine tree with snow cap, snow bank | **Knit Beanie** (`topOrHeld`, `accentTerracotta`), **Winter Coat** (`body`, `accentDustySky`), **Snow Boots** (`feet`, `accentSoftPlum`) | **Umbrella** (`sillyWeather`), **Swimsuit** (`tooCold`), **Sandals** (`tooCold`) | `.fireflyChime` + quiet breeze |
| **3** | **Sunny Beach** (`beach`) | Warm ochre sun with rounded rays, scalloped sand shore, soft dusty-sky wave, spiral shell | **Sun Hat** (`topOrHeld`, `accentOchre`), **Swimsuit** (`body`, `accentSage`), **Sandals** (`feet`, `accentTerracotta`) | **Umbrella** (`sillyWeather`), **Winter Coat** (`tooHot`), **Snow Boots** (`tooHot`) | `.waterSplash` (soft ocean hush) + `.marimbaC4` |
| **4** | **Gusty Wind** (`wind`) | Curled wind ribbon lines, gently leaning birch tree, tumbling sage & ochre leaves | **Pinwheel** (`topOrHeld`, held in hand, `accentSoftPlum` + `accentOchre`), **Windbreaker** (`body`, `accentSage`), **Trail Sneakers** (`feet`, `accentOchre`) | **Umbrella** (`sillyWeather` — flips in wind!), **Swimsuit** (`tooCold`), **Snow Boots** (`tooHot`) | `.leafRustle` (gentle airy whoosh) |

### 3.2 Slot-Matching & Child-Initiated Door Rule
- Each of the 12 items belongs strictly to one slot (`topOrHeld`, `body`, `feet`) and evaluates deterministically against the current weather as either **`match`** or one of the 3 mismatch reactions: **`tooHot`**, **`tooCold`**, or **`sillyWeather`**.
- **Matching item:** snaps onto the character (`320ms easeInOut`), fills a calm **`feedbackGentle`** dot on the door frame (`3` dots total), plays a rising marimba note (`.marimbaC4` → `.marimbaE4` → `.marimbaG4`) + `.matchSnap` + `.soft` haptic (`0.55`).
- **Silly mismatch:** **still snaps onto the character**, replaces any item currently in that slot, triggers the matching playful reaction & distinct audio cue (§4.2 Loop 2), displays a tiny non-text reaction icon beside Buddy, and stays worn until swapped or tapped off.
- **Unlocking & Stepping Outside (Always Child-Initiated):**
  - At **2 matching items**, the cozy wooden **Outdoor Door** softly brightens with an inviting `feedbackGentle` glow (child may tap the door to step outside early!).
  - At **3 matching items** (full outfit), all 3 dots fill, `.boardCompleteChime` plays, Buddy gives a happy wave (`450ms`), and the wooden door **cracks ajar calmly with a warm `feedbackGentle` glow**—**waiting for the child to tap the Door** so she keeps full agency to admire Buddy or swap in a silly item before going outside.

---

## 4. Play Experience & Multi-Step Physical Loops

### 4.1 Scene Setup (Indoor Dressing Room — 100% Still Until Touched)
- **Weather Window + Door Frame:** Rounded-arch window displaying the current weather scene crisply (`2.5pt` `inkPrimary` frame + wooden sill), quiet **3-dot Match Indicator** (`• • •`, `12pt` circles: `surfaceSubtle` empty → `feedbackGentle` filled), and chunky **Step Outside Door** button (`>= 64pt` iPhone / `>= 80pt` iPad; dimmed when `< 2` matches, glowing `feedbackGentle` tint at `2+` matches).
- **Friendly Character (Buddy):** Warm, gender-neutral toddler buddy standing calmly in soft linen base tee & shorts (`surfaceTile` with `2.5pt` `inkPrimary` outline). While dragging any closet item, the **matching anatomical slot on Buddy** highlights with a soft dashed `borderHairline` guide ring so toddlers immediately see *where* the hat, coat, or boots go.
- **Open Wooden Closet:** Recessed `surfaceSubtle` wardrobe framed with `2.5pt` `inkPrimary` outline and **3 slot-aligned rows** (`Top / Held`, `Body`, `Feet`), each holding 2 items on `surfaceTile` peg medallions (`>= 64pt` iPhone / `>= 80pt` iPad, `>= 16pt` spacing on iPhone / `>= 20pt` spacing on iPad). Currently worn items appear gently ghosted (`25%` opacity outline) on their peg.

### 4.2 Three Multi-Step Physical Cause-and-Effect Loops

#### Loop 1 — Drag (or Tap) Clothing onto the Character (Core Loop)
1. **Pick Up:** Dragging any closet item lifts it smoothly (`scale 1.08`, subtle `<= 6%` contact shadow in Light Mode **only** — suppressed in Dim Airplane Cabin dark mode per `elevation.tileShadowDark.none: true`, `.woodblockTap` + `.soft` haptic `0.5`).
2. **Forgiving Dual-Mode Drop:**
   - **Drag-to-Dress:** Dropping anywhere over Buddy's generous drop zone (`>= 48pt` magnetic snap forgiveness) glides the item into its exact anatomical slot over `300ms easeInOut`.
   - **Tap-to-Dress Fallback (Age-3 Motor Support):** Tapping any closet item arcs it smoothly (`350ms easeInOut`) directly into its matching slot on Buddy.
   - **Missed Drop:** Releasing outside Buddy glides the item gently back to its closet peg (`350ms easeInOut`, `.gentleGlideBack`).
3. **Swap or Return:** Dragging/tapping a new item for an occupied slot gracefully swaps the previous item back to its closet peg (`300ms easeInOut`). Tapping a **worn item** directly on Buddy gently pops it back to its closet peg (`300ms easeInOut`).

#### Loop 2 — Silly Mismatch Giggle & Distinct Reaction (Emotional Cause-and-Effect)
When a mismatched item lands on Buddy (`0ms–600ms`, zero fail state; **under Reduce Motion, all reactions use a `<= 250ms` soft opacity cross-dissolve**):
- **`tooHot`** (*e.g., Winter Coat or Snow Boots at Sunny Beach; Snow Boots in Gusty Wind*): Buddy gently **fans face with right hand** twice, soft `accentTerracottaTint` cheek blush deepens slightly, 2 calm breeze-arc lines fade in/out (`600ms`). **Audio:** soft airy puff (`.woolFluff`) + low warm `.marimbaC4` + optional voice clip (*"Whoa, too hot for snow boots!"*).
- **`tooCold`** (*e.g., Swimsuit or Sandals in Rain/Snow; Swimsuit in Gusty Wind*): Buddy **hugs arms gently** with a single calm `4pt` horizontal wiggle (`dampingFraction: 0.88`), tiny rounded breath-puff cloud drifts `18pt` and fades (`600ms`). **Audio:** soft shiver marimba trill (`.marimbaE4` → `.marimbaC4` → `.marimbaE4`) + optional voice clip (*"Brr, too chilly for a swimsuit!"*).
- **`sillyWeather`** (*e.g., Umbrella at Beach/Snow/Wind; Sun Hat in Rain*): Buddy tilts head `8°` playfully; if holding the **Umbrella in Gusty Wind**, the canopy **briefly flips inside-out (`180ms`) and pops softly back**, with a curved swirl line. **Audio:** playful bouncy interval (`.marimbaG4` → `.marimbaC4`) + optional voice clip (*"Whoa, wind flipped my umbrella!"* / *"Silly umbrella in the sun!"*).

#### Loop 3 — Child-Initiated Outdoor Weather Play (Worn-Item Aware + 2-Step Discoveries)
1. **Door Opens & Transition (`<= 450ms`):** Tapping the glowing Door smoothly opens it into the full-screen **Outdoor Weather Scene** carrying the **exact items Buddy is currently wearing** (including any silly mismatch if entering at `2/3`!).
2. **Arrival Beat (`<= 700ms` settle):** A single calm outdoor greeting runs (rain: boots ripple puddle; snow: soft snow puff; beach: gentle wave wash; wind: 3 leaves swirl past and settle), then rests peacefully.
3. **Child-Driven Outdoor Play (3 Tappable Hotspots, `>= 72pt` each):**
   - **Tapping Buddy (Wear-Aware!):**
     - If wearing a **silly mismatch** (entered at `2/3`), triggers that mismatch's playful outdoor payoff (e.g., umbrella flips in wind; Buddy shivers playfully in swimsuit by the puddle/snow).
     - Otherwise, plays the worn `topOrHeld` / coat celebration: **Umbrella** twirl (only if worn!), **Pinwheel** gentle spin (only if worn!), **Sun Hat** tip & wave (only if worn!), or **cozy happy wave & hop settle** if that slot is empty.
   - **Weather & 2-Step Discovery Hotspots:**
     - **Rain:** **Cloud** (brief rain shower glide) · **Puddle (2-step):** Tap 1 → concentric ripple splash (`.waterSplash`); Tap 2 → tiny friendly rubber duck peeks up happily; Tap 3 → gently dives back under.
     - **Snow:** **Pine Tree** (soft snow dusting slips down) · **Snow Bank (2-step):** Tap 1 → soft snow puff (`.woolFluff`); Tap 2 → tiny mini-snowman peeks up happily; Tap 3 → tucks back down.
     - **Beach:** **Ocean Wave** (soft wave roll + calm hush) · **Shell (2-step):** Tap 1 → gentle sand wiggle; Tap 2 → tiny peeking starfish appears; Tap 3 → tucks gently back in.
     - **Wind:** **Pinwheel Post / Kite** (single calm spin + `.leafRustle`) · **Birch Tree (2-step):** Tap 1 → 3 leaves flutter down into a cozy pile at the roots; Tap 2 → leaves lift & swirl back up gently.
4. **Child-Paced Controls:**
   - **Back to Closet Button** (`>= 68pt` iPhone / `>= 76pt` iPad) returns indoors anytime to swap clothes.
   - **Next Weather Arrow** (`>= 76pt` iPhone / `>= 88pt` iPad) + quiet **4-dot Weather Indicator** advances calmly (`Rain → Snow → Beach → Wind → Rain`, rotating mismatches on Cycle 2+).
   - **Window Peek (Indoors):** Tapping the big indoor window anytime plays a single `600ms–700ms` weather pulse + ambient weather sound cue.

---

## 5. Unmistakable Organic `Path` Silhouette Blueprint (1-Second Recognition Standard)

All artwork uses **matte storybook organic `Path` curves** (`cornerRadius >= 6pt`, uniform **`2.5pt` `inkPrimary`** strokes, `HSB S <= 45%`, `HSL S <= 40%`, `>= 3.0:1` non-text contrast in both Daylight Calm and Dim Airplane Cabin modes):

1. **Friendly Character (Buddy):** Rounded storybook toddler head with soft hair tuft, expressive curved eyes (calm open, happy `◡ ◡` blink, playful tilted), rosy muted cheeks, warm smile/giggle mouth, rounded torso, articulated arms (idle down, fanning face, hugging arms for shiver, raised holding umbrella/pinwheel), legs & feet in soft linen base tee/shorts.
2. **12 Distinct Clothing Silhouettes (Unmistakable at `64pt`):**
   - **Top / Held (Row 1):** **Umbrella** (scalloped `accentSoftPlum` dome canopy with `accentOchre` rim, curved J-handle) · **Knit Beanie** (ribbed folded cuff + round pom-pom) · **Sun Hat** (wide floppy woven brim + ribbon band) · **Pinwheel** (4 rounded alternating `accentSoftPlum`/`accentOchre` vanes on a wooden stick, held cleanly in hand).
   - **Body (Row 2 — 3 Clearly Differentiated Silhouettes):** **Raincoat** (hooded **A-line flared hem** + 3 large round wooden buttons, `accentOchre`) · **Winter Coat** (**puffy horizontal quilted bands** + plush rounded collar, `accentDustySky`) · **Windbreaker** (**sporty cropped jacket** with high collar, diagonal zip flap & cuff bands, `accentSage`) · **Swimsuit** (classic rounded scalloped one-piece with soft horizontal stripe, `accentSage`).
   - **Feet (Row 3):** **Rain Boots** (tall smooth wellies with thick sole band, `accentTerracotta`) · **Snow Boots** (chunky insulated boots with fluffy cuff trim, `accentSoftPlum`) · **Sandals** (open-strap beach sandals with rounded footbed, `accentTerracotta`) · **Trail Sneakers** (low-cut sturdy shoes with twin lace arcs, `accentOchre`).
3. **4 Weather Window / Outdoor Vistas:** Storm cloud + teardrops + puddle (+ peeking duck) · Snow cloud + 6-branch snowflakes + snow-capped pine + snowbank (+ mini-snowman) · Ochre sun + scalloped sand + layered wave + spiral shell (+ peeking starfish) · S-curve breeze ribbons + leaning birch tree + autumn leaves (+ leaf pile).

---

## 6. Responsive Layout & Horizontal Budget (iPhone + iPad Adaptive)

- **iPhone Portrait (`375pt–430pt` wide; verified against `375pt` floor):**
  - Outer safe margins: `16pt` each side → **`343pt` inner width**.
  - Top zone: **Big Weather Window** (leading) + quiet 3-dot indicator & **Step Outside Door** button (`>= 64pt`, trailing).
  - Bottom zone: **Friendly Character** (`171pt` wide generous snap zone, `~124pt` body silhouette with room for outstretched arms/umbrella) + **`16pt` gap** + **Open Closet** (`156pt` wide: 2 columns × `64pt` items + `16pt` gutter + `2 × 6pt` minimal wood frame inset) → `171 + 16 + 156 = 343pt` ✓ zero clipping, full `64pt` targets & `16pt` spacing!
- **iPhone Landscape (`height < 420pt`):**
  - Clean 3-column stage: **Left** = Big Weather Window + 3-dot indicator & Door button (`>= 64pt`); **Center** = Friendly Character (`>= 110pt` wide); **Right** = Open Closet (3-column × 2-row compact grid of `>= 64pt` items, `>= 16pt` spacing).
- **iPad Portrait & Landscape (Tray-Table Posture):**
  - Centered `<= 900pt` stage (inside `iPadMaxContentWidthPt: 960`) matching the 3-column diorama (Window + Door | Character | 2×3 Open Closet), with generous **`>= 80pt–92pt`** closet items and **`>= 20pt` spacing** (`touchTargets.iPad.minSpacingPt`).

---

## 7. Architecture & Lifecycle Contract (Ram's Alignment)

- Local SPM at `ios/Packages/Games/WeatherDressUpCloset` (`swift-tools-version: 5.10`, platforms `[.iOS(.v17), .macOS(.v14)]`, dependencies strictly `CoreDesignSystem` and `MiniGameKit`, zero third-party deps, no `Bundle.module` required for v1).
- Controller: `@MainActor @Observable final class WeatherDressUpClosetController: MiniGameLifecycle` with `init(context: MiniGameContext, resourceBundle: Bundle? = nil, timings: WeatherClosetTimings = .standard)` for deterministic, sleep-free unit tests.
- Store and cancel all bounded transition `Task<Void, Never>?` handles (window peek, mismatch reaction, door transition, outdoor arrival, outdoor hotspot tap) in `onPause()`, `onReset()`, and `onExit()`; clear transient drag state and call `context.audio.stopAllForCurrentGame()`; settle deterministically to indoor or outdoor state if paused mid-transition.
- 1-line `GameRegistry` registration: append `WeatherDressUpClosetModule()` to `GameRegistry.allModules`.

---

## 8. Testable Acceptance Criteria (for `qa-veena`, `security-bharat`, `designer-ellie`, `critic`)

1. **Color & Motion Compliance:** Zero banned hexes (`#FFFFFF`, `#000000`, `#FF0000`, `#0000FF`, `#FFD600`, neon primaries); zero raw hex literals in views (all via `CoreDesignSystem`); all fills `HSB S <= 45%` and `HSL S <= 40%`; zero idle animations at rest (`idleMotionAllowed: false`); indoor window (`<= 800ms`), door (`<= 450ms`), outdoor arrival (`<= 700ms`), and hotspot animations settle completely still within `<= 1.2s`; drag shadow suppressed in Dark Mode; Reduce Motion collapses wiggle, umbrella flip, and translations to `<= 250ms` opacity cross-dissolves.
2. **Closet, Matching, Rotation & Mismatch Logic (Unit Tested):**
   - All 4 weather rounds load exactly **6 distinct closet items** arranged 1 match + 1 mismatch per slot (`topOrHeld`, `body`, `feet`).
   - Every item maps deterministically to `match` or its exact reaction (`tooHot`, `tooCold`, `sillyWeather`) for every weather.
   - Mismatched items **stay worn** until swapped or tapped off; Door unlocks at **`>= 2` matching items** and **never auto-transitions** (waits for child tap even at `3/3`).
   - Outdoor Buddy tap honors actual worn items (never triggers umbrella/pinwheel animation unless worn; plays mismatch payoff if wearing a mismatch).
   - Cycling `Next` past Round 4 (`wind`) wraps calmly back to Round 1 (`rain`) and **rotates mismatches** on Cycle 2+.
3. **Ergonomics & Forgiving Input:** Every interactive target (6 closet items, character worn-item tap-to-remove, big window, Step Outside door, Back to Closet button, Next Weather arrow, 3 outdoor hotspots) is `>= 64pt × 64pt` on iPhone (`>= 16pt` spacing) and `>= 72pt × 72pt` on iPad (`>= 20pt` spacing), with `>= 48pt` magnetic drop snap and tap-to-dress fallback. Verified horizontal fit on `375pt` iPhone Portrait.
4. **100% Mute Parity & Offline Guarantee:** Fully playable with `MasterAudioMode.muted`; zero network APIs, zero remote URLs, zero external dependencies; `MiniGameLifecycle` cleanly cancels tasks, clears drag state, and stops audio.
5. **Playability Bar:** Must score `>= 8.0 / 10` across `critic`'s 6 toddler critique lenses.
