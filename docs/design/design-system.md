# Design System & Low-Stimulation Guardrails

**Owner:** Ellie (Product Designer & Low-Stimulation Steward)  
**Target Platform:** iOS & iPadOS (iPhone & iPad, 100% Offline, Adaptive Portrait & Airplane Tray-Table Landscape)  
**Target User:** Age 3 toddler (non-reader, developing fine motor control, airplane/travel context)  
**Status:** Stage 1 Specification (Authoritative — Governs Shell & All Plug-and-Play Mini-Games)

---

## 1. Design Philosophy & Anti-Overstimulation Mandate

### Why Low-Stimulation Matters for a 3-Year-Old
At age 3, a child's prefrontal cortex (executive function, impulse regulation, and sustained attention) is actively developing. Conventional "kids' apps" exploit orienting reflexes with neon primaries, rapid scene cuts (<2 seconds), constant idle animations, loud fanfare loops, and variable-ratio reward mechanics (streaks, loot boxes, bouncing stars). In a confined, high-stress environment like an airplane cabin, overstimulating visual and auditory loops trigger sensory dysregulation, frantic tapping, and meltdowns when the phone is put away.

This app is designed as a **calm, wooden-toy digital playroom** inspired by Montessori materials, tactile picture books, and low-stimulation play spaces (e.g., Pok Pok):
- **The child drives the world.** Nothing moves, flashes, or makes a sound unless the child initiates it.
- **No fail states, no urgency.** There are no in-game timers, countdowns, scores, streaks, or "wrong answer" buzzers. (The only time boundary is an optional, parent-configured calm session wind-down with zero ticking clocks; see Section 3.4.)
- **Bounded, predictable calm.** Every transition is slow, soft, and legible so putting the device away feels natural rather than abrupt.

### Ellie's Formal Design Veto
**Ellie holds binding Design Veto power** over the iOS shell and every future plug-and-play mini-game. No screen, tile, asset, sound, animation, or mini-game module may merge into the app if it fails **Section 8 (Ellie's Pre-Merge Design Gate Checklist)**. A veto cannot be overridden by schedule pressure or "the child likes bright colors"—the entire purpose of this app is to protect the child's nervous system.

---

## 2. Color System (Daylight Calm + Dim Airplane Cabin Mode)

The app supports two first-class appearance modes automatically bound to iOS `ColorScheme` (with an optional Parent Gate override to lock **Dim Airplane Cabin Mode** during flights):
1. **Daylight Calm (Light Mode):** Warm oat paper and linen surfaces inspired by unbleached cardstock and painted wood.
2. **Dim Airplane Cabin (Dark Mode):** Warm charcoal-taupe surfaces calibrated for dark airplane cabins to prevent screen glare, OLED halation, and eye fatigue.

### 2.1 Semantic Color Token Table

| Semantic Token (`DesignTokens.Color`) | Role & Usage | Daylight Calm (Light) | Dim Cabin (Dark) | Max HSB Sat. |
| :--- | :--- | :--- | :--- | :--- |
| `canvasPrimary` | App background, launch screen canvas | `#EFE9DD` (Warm Oat) | `#24211E` (Charcoal-Taupe) | 16.7% |
| `surfaceTile` | Game tile cards, sheets, modal containers | `#F7F3EB` (Warm Linen) | `#302C28` (Muted Umber) | 16.7% |
| `surfaceSubtle` | Pressed tile state, recessed wells, secondary controls | `#E4DCCE` (Warm Putty) | `#3B3631` (Warm Cocoa) | 16.9% |
| `borderHairline` | `1pt` subtle tactile tile border / divider | `#D8CFC0` (Soft Stone) | `#47413B` (Quiet Ridge) | 16.9% |
| `inkPrimary` | Tile titles, primary icons, in-game headings | `#38332E` (Warm Espresso) | `#E6DFD3` (Warm Parchment) | 17.9% |
| `inkSecondary` | Parent gate copy, quiet labels, secondary icons | `#635B52` (Taupe Slate) | `#B0A79B` (Muted Sand) | 17.2% |
| `inkMuted` | Ultra-subtle launch mark, inactive chrome | `#8C8377` (Driftwood) | `#7D756B` (Quiet Ash) | 15.0% |
| `accentSage` | Nature, calm confirmation, botanical elements | `#76947D` (Soft Sage) | `#82A189` (Moonlit Sage) | 20.3% |
| `accentSageTint` | Tile wash / soft backdrop for Sage-themed games | `#DDE6DF` (Pale Sage) | `#2C362E` (Deep Moss) | 18.5% |
| `accentDustySky` | Water, sky, quiet focus elements | `#7393A8` (Dusty Sky) | `#81A0B5` (Twilight Sky) | 31.5% |
| `accentDustySkyTint` | Tile wash / soft backdrop for Sky-themed games | `#DCE5EB` (Mist Blue) | `#2A343B` (Deep Slate) | 28.8% |
| `accentTerracotta` | Clay, warmth, gentle focal highlights | `#B8806E` (Warm Terracotta) | `#C28B79` (Muted Clay) | 40.2% |
| `accentTerracottaTint` | Tile wash / soft backdrop for Terracotta-themed games | `#EEDCD5` (Blush Clay) | `#3D2E29` (Warm Umber) | 32.8% |
| `accentOchre` | Sun, wooden blocks, gentle tactile accents | `#B89D68` (Muted Ochre) | `#C2A874` (Soft Honey) | 43.5% |
| `accentOchreTint` | Tile wash / soft backdrop for Ochre-themed games | `#EFE7D4` (Cream Ochre) | `#3B3427` (Dark Ochre) | 33.9% |
| `accentSoftPlum` | Storytelling, twilight, gentle contrast | `#8F7894` (Soft Plum) | `#9E87A3` (Dusk Plum) | 18.9% |
| `accentSoftPlumTint` | Tile wash / soft backdrop for Plum-themed games | `#E5DEE7` (Pale Lavender) | `#352E37` (Deep Plum) | 16.4% |
| `feedbackGentle` | Soft positive acknowledgement (never neon green) | `#76947D` (Calm Moss) | `#82A189` (Soft Moss) | 20.3% |
| `feedbackCaution` | Parent-gate destructive/warning actions only (never for child) | `#B07C6A` (Soft Clay) | `#BF8C7A` (Muted Rust) | 39.8% |

### 2.2 Quantitative Color Guardrails & WCAG Contrast Targets

- **Maximum Saturation Ceiling:**
  - All UI surfaces and neutral tokens: **HSB Saturation `<= 18%`**.
  - All accent tokens and mini-game illustration fills: **HSB Saturation `<= 45%`** (and HSL Saturation `<= 40%`). Zero exceptions.
- **Luminance Floor & Ceiling (Anti-Glare Band):**
  - **Light Mode Ceiling:** Relative luminance `L_rel <= 0.90` (`#F7F3EB` is `0.899`). Pure white (`#FFFFFF`, `L_rel = 1.000`) is **prohibited** on any surface, tile, or illustration background.
  - **Dark Mode Floor:** Relative luminance `L_rel >= 0.015` (`#24211E` is `0.016`). Pure black (`#000000`, `L_rel = 0.000`) is **prohibited** to avoid harsh OLED contrast and white-on-black halation.
  - **Dark Mode Ink Ceiling:** Primary text/icons in Dark Mode must stay `L_rel <= 0.75` (`#E6DFD3` is `0.743`) so text never feels blinding in a dark airplane cabin.
- **WCAG Contrast Targets (Verified):**
  - `inkPrimary` on `canvasPrimary` / `surfaceTile` / any `*Tint`: **Target `>= 7.0:1` (WCAG AAA), ceiling `<= 14.0:1`** (verified range: **9.29:1 – 12.10:1**).
  - `inkSecondary` on `canvasPrimary` / `surfaceTile`: **Target `>= 4.5:1` (WCAG AA)** (verified range: **5.52:1 – 6.75:1**).
  - Interactive illustration silhouettes against tile backgrounds: **Target `>= 3.0:1` (WCAG AA Non-Text)**.

### 2.3 Allowed vs. Banned Colors

| Category | Allowed | Strictly Banned (Automatic Veto) |
| :--- | :--- | :--- |
| **Neutrals** | Warm oat (`#EFE9DD`), warm linen (`#F7F3EB`), charcoal-taupe (`#24211E`), warm espresso (`#38332E`) | Pure white (`#FFFFFF`), pure black (`#000000`), cold blue-tinted grays (`#F0F4F8`, `#0A0F1A`) |
| **Chromatic Accents** | Muted sage, dusty sky, warm terracotta, muted ochre, soft plum (HSB S `<= 45%`) | Neon/electric hues (`#FF00FF`, `#00FF00`, `#00FFFF`, `#FFFF00`), pure primary red/blue/yellow (`#FF0000`, `#0000FF`, `#FFD600`), hot pink, lime |
| **Gradients & Effects** | Flat matte fills or imperceptible `<= 4%` luminance paper-grain tint shifts | Rainbow gradients, glossy specular highlights, metallic sheens, neon glows, color-cycling fills |

---

## 3. Instant Launch Screen & Shell Tile Grid Spec

### 3.1 Instant, Zero-Flash Launch Screen
The launch screen exists solely to bridge iOS cold-start to the tile grid with **zero visual jolt**, especially when a parent opens the app in a darkened airplane cabin.

- **Launch Surface:** Full-bleed flat `canvasPrimary` (`#EFE9DD` in Light Mode via LaunchScreen storyboard/Info.plist asset catalog color; `#24211E` in Dark Mode). **Never** a white or black default storyboard background.
- **Optional Mark:** At most one centered, ultra-subtle geometric mark (e.g., a calm wooden-block or pebble silhouette, `64pt × 64pt`) rendered in `inkMuted` at `35%` opacity (`#8C8377` / `#7D756B`). Zero text, zero taglines, zero brand fanfare.
- **Prohibited Launch Elements:** Zero spinners, zero progress bars, zero "Loading..." text, zero sound effects, zero animated logos, zero splash-screen hold timers.
- **Transition to Tile Grid:** Immediate cross-dissolve (`250ms`, linear or `easeInOut`) from `canvasPrimary` into the tile grid as soon as the first frame is ready (target cold-start to interactive grid `< 400ms`). Because both screens share the exact same `canvasPrimary` background, the tiles simply appear softly in place with zero flash.

### 3.2 Shell Tile Grid Layout (iPhone & iPad Adaptive Breakpoints)

| Layout Metric | iPhone Portrait (Primary) | iPhone Landscape | iPad Portrait | iPad Landscape (Primary Tray-Table Posture) | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Columns** | `2` equal-width columns | `3` equal-width columns (or `4` on Pro Max if tile width `>= 150pt`) | `3` equal-width columns | `4` equal-width columns (or centered `3`-column shelf when `<= 6` tiles) | Never `3+` columns in iPhone portrait; centered 3-column shelf on iPad prevents sparse, stretched rows. |
| **Max Content Width** | Full width | Full width | Full width | `960pt` centered | Keeps tiles within comfortable age-3 two-hand tray-table reach on 11"–13" iPads. |
| **Outer Horizontal Margin** | `20pt` (`24pt` on `>= 414pt` width) | `24pt` + safe-area horizontal insets | `32pt` | `40pt` + safe-area horizontal insets | Respects Dynamic Island / home indicator safe areas and resting palms. |
| **Inter-Tile Gutter** | `16pt` horizontal, `16pt` vertical | `16pt` horizontal, `16pt` vertical | `20pt` horizontal, `20pt` vertical | `24pt` horizontal, `24pt` vertical | Prevents fat-finger mis-taps between adjacent games. |
| **Top Header Height** | `48pt` (below safe area) | `44pt` (below safe area) | `56pt` (below safe area) | `56pt` (below safe area) | Houses quiet parent-gate button (and wind-down moon cue when active); no busy title banner. |
| **Tile Aspect Ratio** | `1 : 1.08` (near-square, slightly tall) | `1 : 1` (square) | `1 : 1.05` (near-square) | `1 : 1` (square) | Typical iPhone 15 portrait (`393pt` wide): tile is `168.5pt × 182pt`. |
| **Minimum Tile Dimension** | `>= 140pt × 140pt` | `>= 140pt × 140pt` | `>= 180pt × 180pt` | `>= 180pt × 180pt` | Guarantees effortless age-3 targeting from iPhone SE through iPad Pro. |
| **Tile Corner Radius** | `24pt` (`continuous` squircle) | `24pt` (`continuous` squircle) | `28pt` (`continuous` squircle) | `28pt` (`continuous` squircle) | Soft, pebble-like geometry matching wooden-toy ethos. |
| **Tile Border** | `1pt` `borderHairline` (`#D8CFC0` / `#47413B`) | `1pt` `borderHairline` | `1pt` `borderHairline` | `1pt` `borderHairline` | Gives quiet tactile definition without heavy shadows. |
| **Tile Elevation (Shadow)** | Light: `color: #38332E @ 6%`, `radius: 8pt`, `y: 3pt`<br>Dark: `none` (rely on `surfaceTile` + `borderHairline`) | Same | Same | Same | Never harsh black drop shadows (`opacity > 10%` banned). |
| **Tile Press Feedback** | Scale to `0.97` + tint shift to `surfaceSubtle`, `150ms easeOut` | Same | Same | Same | Soft physical "wooden block press" feel; no bounce overshoot. |

#### iPad Tray-Table Ergonomics
When an iPad rests upright or angled on an airplane tray table in **Landscape**, a 3-year-old leans forward and taps with an outstretched hand while often resting a wrist or forearm near the bottom bezel:
- **Centered Reach Envelope:** Cap the tile grid at **`960pt` max width** centered horizontally so outer tiles never force awkward cross-body reaches on 12.9"/13" iPads.
- **Shelf Density Rule:** When `<= 6` mini-games are installed, render a **centered 3-column shelf** (`3 × 2` or `3 × 1`) rather than an unbalanced 4-column partial row, preserving calm visual symmetry.
- **Generous iPad Touch Targets:** All interactive controls on iPad must be **`>= 72pt × 72pt` minimum** (**`88pt × 88pt` recommended** for primary/secondary controls) with `>= 20pt` spacing.

### 3.3 Quiet Parent-Gate Placement
- **Location:** Top-trailing corner of the shell header, inset `16pt` from trailing edge (`24pt` on iPad) and inside the top safe area — intentionally placed **outside a 3-year-old's natural lower-screen thumb reach**.
- **Visual Treatment:** Low-contrast `inkMuted` icon (`20pt` SF Symbol `slider.horizontal.3` or `lock` inside a `44pt × 44pt` invisible hit area, visually quiet so it never draws the child's eye away from game tiles).
- **Activation:** Requires a **2.0-second continuous press-and-hold** (with a subtle circular progress ring in `inkSecondary`) OR a simple adult prompt (e.g., "Hold for 2 seconds" / "Tap the two-digit number"). Never opens on a single stray toddler tap.

### 3.4 Global Session Boundary, Wind-Down Cue & Calm Blocker ("Animals Are Resting")

#### Explicit Distinction: Banned In-Game Timers vs. Parent-Set Calm Session Boundary
| Dimension | Banned Stressful In-Game Timers (Automatic Veto) | Allowed Parent-Set Calm Session Boundary |
| :--- | :--- | :--- |
| **Purpose** | Create urgency, speed pressure, or fail states inside a mini-game. | Help parents gently end screen time (e.g., before landing or meals) without a sudden snatch-away meltdown. |
| **Visibility to Child** | Visible ticking clocks, shrinking bars, red warning flashes, or countdown numbers (`00:15`). | **Zero ticking numeric countdown** on any child-facing screen. Only a single still sleepy moon cue during the final 2 minutes. |
| **Audio / Motion** | Ticking sounds, accelerating tempo, warning beeps, pulsing bars. | Completely silent (`0 dB` alarm), zero pulsing, zero flashing. |
| **End State** | "TIME'S UP!" fail popup, buzzer, lost stars/points. | Gentle `600ms` cross-dissolve into a peaceful sleeping-animal screen ("Animals Are Resting"). |

#### Hard Rule: Zero Ticking Numeric Countdown
- No child-facing screen (shell grid or any mini-game) may ever display digits, `MM:SS` clocks, shrinking progress bars, or "2 minutes left!" text.
- Exact remaining minutes are visible **only** inside the locked Parent Gate sheet.

#### 2-Minute Gentle Wind-Down Cue
When `<= 120 seconds` (2 minutes) remain in a parent-set session:
- **Visual Mark:** A single quiet, low-contrast **sleepy crescent moon** (`24pt × 24pt`, SF Symbol `moon.zzz` or matching matte wooden-toy vector) rendered in **`inkMuted` at `40%` opacity** (`#8C8377` Light / `#7D756B` Dark).
- **Placement:** Top-center or top-trailing safe zone (`16pt` inset below top safe area, never overlapping the top-leading Home button or top-trailing Parent Gate trigger).
- **Entry Motion:** Single gentle **`500ms easeInOut` opacity fade-in** (`0% -> 40%`), then **100% static** until the session ends.
- **Strict Prohibitions:** Zero flashing, zero pulsing, zero breathing animation, zero color shift to red/orange, and **zero alarm or chime sound**.

#### Calm Blocker Screen ("Animals Are Resting")
When the parent-set session reaches `0:00`:
- **Transition:** Gently **cross-dissolves (`600ms easeInOut`; `250ms` when Reduce Motion is enabled)** over the current screen (shell or active mini-game), silencing any active game audio smoothly over the same `600ms` fade.
- **Surface:** Full-bleed dim, peaceful surface using **Dim Airplane Cabin `canvasPrimary` (`#24211E`)** or a warm dusk tint (`#292522`, HSB Saturation `17.1%`, `L_rel = 0.019`) regardless of Light/Dark system mode so the screen naturally signals rest.
- **Focal Illustration:** Exactly **one centered sleeping wooden-toy animal illustration** (e.g., a curled-up wooden fox or resting sheep, `180pt–220pt` visual width, matte storybook style, closed eyes, zero animation).
- **Calm Short Copy (`SF Pro Rounded`):**
  - Primary line: **`"All done for now"`** (`24pt`, `.medium`, line height `30pt`, color `#E6DFD3` Warm Parchment, `12.0:1` contrast).
  - Secondary line: **`"The animals are resting"`** (`17pt`, `.regular`, line height `24pt`, color `#B0A79B` Muted Sand, `6.7:1` contrast).
- **Zero Interactive Toys:** Tapping anywhere on the illustration or background produces **zero response** (no sounds, no animations, no haptics, no "tap to wake").
- **Parent-Only Exit:** Only the quiet top-trailing corner **Parent Gate trigger** (`20pt` icon in `inkMuted`, `44pt × 44pt` hit target, **`2.0s` continuous hold**) is active, allowing a parent to unlock, extend the session, or close the boundary.

---

## 4. Typography & Font-Size Standards

### 4.1 Typeface Standard
- **Primary & Only Typeface:** **`SF Pro Rounded`** (`Font.system(..., design: .rounded)` in SwiftUI).
  - **Why:** Ships natively on iOS (`0 KB` bundle overhead, instant cold-start), features soft rounded terminals that match our tactile wooden-toy aesthetic, and provides open counters with clear, friendly letterforms for pre-readers beginning to recognize letters.
- **No Custom Web/Display Fonts:** Decorative, comic, handwritten, or all-caps display fonts are banned.

### 4.2 Complete Type Scale Table

| Text Style Token | Usage | Size (`pt`) | Weight | Line Height (`pt`) | Tracking (`pt`) | Case | Max Word Count |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `typeTileTitle` | Game name beneath tile artwork | `17pt` | `.semibold` | `22pt` | `+0.1pt` | Title Case | **1–2 words** (max 14 chars, 1 line) |
| `typeSectionHeader` | Optional shell header or category divider | `20pt` | `.semibold` | `26pt` | `+0.0pt` | Title Case | **1–3 words** |
| `typeInGamePrompt` | Rare, optional calm spoken-companion label inside a mini-game | `24pt` | `.medium` | `30pt` | `+0.2pt` | Sentence case | **1–3 words** (icon/visual must stand alone without text) |
| `typeParentTitle` | Parent Gate sheet title | `22pt` | `.semibold` | `28pt` | `+0.0pt` | Title Case | **2–4 words** |
| `typeParentBody` | Parent Gate instructions, toggles, about text | `16pt` | `.regular` | `23pt` | `+0.0pt` | Sentence case | Keep concise (<= 2 lines per setting) |
| `typeParentCaption` | Version / offline badge inside Parent Gate only | `13pt` | `.medium` | `18pt` | `+0.2pt` | Sentence case | **1–6 words** |

### 4.3 Non-Reader & Dynamic Type Rules
- **Non-Reader First:** A 3-year-old cannot read. Every child-facing screen and mini-game **must be 100% playable if all text is hidden**. Text on child-facing screens exists only as gentle parent reference and early print exposure.
- **No All-Caps:** Never use `ALL CAPS` on any child-facing screen (harder for early learners to recognize word shapes and visually shouty).
- **Dynamic Type Clamping:**
  - Parent Gate UI supports full iOS Dynamic Type (`xSmall` through `accessibilityExtraExtraLarge`).
  - Child-facing tile titles and in-game labels clamp Dynamic Type to `.large ... .xxLarge` (`17pt–22pt` for tile titles) to preserve tile symmetry and prevent truncation (`...`) or multi-line wrapping inside game tiles.

---

## 5. Product Imagery & Illustration Standards

### 5.1 Unified Visual World: "Painted Wooden Toy & Tactile Picture Book"
Every plug-and-play mini-game must feel like it belongs to the **same physical toy shelf**—not a chaotic app store of clashing art styles.

- **Form Language:** Simple, friendly geometric shapes with generous rounded corners (`cornerRadius >= 6pt` on illustrated elements; zero sharp spikes or jagged polygons).
- **Surface & Texture:** Flat matte fills or subtle warm paper/wood-grain texture (`<= 5%` opacity noise overlay). Zero plastic gloss, zero 3D ray-traced reflections, zero photorealistic stock cutouts.
- **Linework (Optional):** Either clean **lineless cut-paper shapes** OR uniform **calm rounded strokes** (`2.5pt–3.5pt` at `1×`, round caps and joins) in `inkPrimary` (`#38332E` light / `#E6DFD3` dark) or a darkened tone of the fill. Never mix thin hairlines with thick cartoon outlines.
- **Characters & Faces:** Minimalist, gentle expressions (simple dot eyes, small calm curved smile). No exaggerated wide-eyed shock, no frantic open-mouth grins, no anthropomorphic UI chrome screaming for attention.
- **Backgrounds Inside Mini-Games:** Maximum **2–3 calm background layers** (e.g., soft sky wash + rolling hill + ground). Never busy patterns, polka-dot wallpapers, or dense visual clutter.

### 5.2 Tile Artwork Framing Specification
Every mini-game provides one tile illustration rendered inside the shell's `surfaceTile` (or a soft `*Tint` wash):

| Rule | Standard |
| :--- | :--- |
| **Focal Subject** | **Exactly 1 clear, recognizable focal object or pair** (e.g., a wooden train, a sleepy bear, three stacked rings, a watering can). Never a miniature screenshot of gameplay. |
| **Safe Padding** | Artwork sits inside a centered safe box with **`>= 20pt` inset** from left/right/top tile edges and **`12pt` clearance** above `typeTileTitle`. |
| **Visual Fill Ratio** | Focal subject occupies **55%–70%** of the artwork safe box—large enough to read at a glance, with generous breathing room. |
| **Asset Format** | **Single-scale Vector PDF or SVG** (with `Preserves Vector Representation` enabled in Xcode `Assets.xcassets`) preferred. If rasterized texture is required, provide `@2x` (`240×240px`) and `@3x` (`360×360px`) lossless PNGs. |
| **Dark Mode Adaptation** | Every tile asset must either provide an explicit **Dark Appearance** variant in `Assets.xcassets` or be verified against both `surfaceTile` (`#302C28`) and its dark `*Tint` so no bright white halos or low-contrast dark silhouettes appear in Dim Cabin Mode. |

### 5.3 Allowed vs. Banned Imagery

| Category | Allowed | Strictly Banned (Automatic Veto) |
| :--- | :--- | :--- |
| **Illustration Style** | Flat matte cut-paper, painted wooden toy, soft storybook vector | Glossy 3D renders, AI-generated uncanny/over-detailed art, cluttered vector clip-art, harsh comic outlines |
| **Tile Subject** | Single iconic object on a quiet tinted or neutral card | Busy collages, text-heavy badges ("NEW!", "PLAY!"), star ratings, lock icons on child tiles |
| **Visual Effects** | Soft matte overlapping shapes, subtle `<= 6%` contact shadow | Lens flares, sparkles, starbursts, metallic bevels, glowing auras, animated GIF/Lottie thumbnails |

---

## 6. Touch Targets & Age-3 Motor Ergonomics

Three-year-olds tap with full finger pads (and sometimes whole palms), apply uneven pressure, drift slightly between touch-down and touch-up, and frequently rest a stabilizing thumb along the screen edge.

### 6.1 Sizing & Spacing Standards

| Element Type | iPhone Min (`pt`) | iPhone Recommended (`pt`) | iPad Min (`pt`) | iPad Recommended (`pt`) | Minimum Spacing (`pt`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Shell Game Tile** | `140pt × 140pt` | `160pt × 172pt` | `180pt × 180pt` | `200pt × 200pt` | `16pt` iPhone / `20pt–24pt` iPad |
| **In-Game Primary Interactive Object** | `64pt × 64pt` | `72pt – 96pt` | `72pt × 72pt` | `88pt – 112pt` | `16pt` (preferred `20pt`) |
| **In-Game Secondary Control (e.g., Undo / Reset)** | `64pt × 64pt` | `72pt × 72pt` | `72pt × 72pt` | `88pt × 88pt` | `20pt` from primary objects |
| **Calm Corner Home / Back Button** | `56pt` visual (`64pt` hit) | `64pt × 64pt` | `64pt` visual (`72pt` hit) | `88pt × 88pt` | `16pt` iPhone / `24pt` iPad from safe edges |
| **Parent Gate Trigger (Shell & Blocker)** | `44pt × 44pt` hit (`20pt` icon) | `44pt × 44pt` | `44pt × 44pt` hit (`20pt` icon) | `44pt × 44pt` | Isolated in top-trailing corner |

### 6.2 Forgiveness Zones & Accidental-Exit Protection
- **Hit-Target Padding:** If a visual object in a mini-game is smaller than `64pt` (e.g., a `48pt` wooden peg), its interactive hit region **must be padded** to at least `64pt × 64pt` (via `.contentShape(Rectangle())` / expanded frame).
- **Drag & Drop Forgiveness:** Any drag-and-drop mini-game must use a **generous magnetic snap radius (`>= 36pt` from target center)** and never punish a missed drop—if released outside a target, the object gently glides back (`350ms easeInOut`) or settles softly where dropped.
- **Multi-Touch & Resting-Thumb Resilience:** A resting finger on the bezel/safe-area edge must not freeze or block taps in the main play area. Avoid requiring pinch-to-zoom, two-finger gestures, or rapid double-taps (use single-tap and simple single-finger drag only).
- **Accidental-Exit Protection (Inside Mini-Games):**
  - Place the **Home / Back to Grid** button in the **top-leading safe corner** (`16pt` inset), rendered calmly in `inkSecondary` on `surfaceSubtle` (`opacity 0.85`).
  - To prevent accidental exits mid-play while remaining frustration-free, require either a **short `600ms` calm hold** (with a soft filling ring) OR a **calm two-step tap** (tap once to highlight, tap again within `3s` to return). Never place a single-tap exit button along the bottom edge where a toddler's palms rest.

---

## 7. Motion, Animation & Sensory Budget

### 7.1 Core Motion Rules
1. **100% Child-Initiated:** Nothing moves on its own. When the child is not touching the screen, the screen is **completely still** (like an open picture book or wooden toys resting on a rug).
2. **Timing Bounds:**
   - Tactile press/release feedback: **`150ms – 220ms`** (`easeOut`).
   - Object movement, placement, or screen transitions: **`300ms – 500ms`** (`easeInOut` or gentle damped spring `response: 0.45, dampingFraction: 0.88` — zero bouncy oscillation).
   - Ambient/settling motion triggered by a child's action (e.g., a boat gliding after a tap, leaves settling): **`500ms – 800ms`**, always coming to a complete rest within `<= 1.2s`.
3. **iOS Reduce Motion Compliance:** Always read `@Environment(\.accessibilityReduceMotion)`. When enabled, replace all spatial translations/scales with simple **`250ms` cross-dissolves** (`opacity` only).

### 7.2 Allowed vs. Banned Motion & Feedback Loops

| Category | Allowed | Strictly Banned (Automatic Veto) |
| :--- | :--- | :--- |
| **Idle State** | Completely static screen; zero motion without touch | Idle bouncing, pulsing, wiggling tiles, floating clouds/bubbles on loops, "tap me!" arrows |
| **Transitions** | `300ms–450ms` gentle cross-dissolve or soft slide (`easeInOut`) | Rapid cuts (`< 200ms`), zoom-bursts, spinning transitions, wipe flashes |
| **Touch Feedback** | Subtle `0.97` scale press, soft tint shift, gentle object glide (`300ms–500ms`) | Springy rubber-band overshoot (`dampingFraction < 0.80`), screen shake, squash-and-stretch mania |
| **Celebration / Completion** | Warm gentle glow (`<= 15%` opacity pulse once), calm object smile/nod, soft marimba chime | Confetti explosions, fireworks, flashing stars, full-screen "GREAT JOB!!" popups, balloon avalanches |
| **Mistakes / No-Match** | Object gently settles back (`350ms easeInOut`), soft wooden *tok* or silence | Red X overlays, shaking/vibrating objects, buzzer sounds, sad/crying faces, "Try Again!" modals |
| **Engagement Loops** | Open-ended play, calm completion that rests quietly, or parent-set calm session boundary (`500ms` moon fade-in + `600ms` resting blocker, zero ticking clocks) | In-game countdown timers, visible ticking clocks, daily streaks, star/coin counters, unlockable loot, auto-advancing next-level loops |

### 7.3 Calm Audio & Haptics Rules
- **Acoustic Palette:** Only warm, natural, short acoustic samples—**wooden blocks (*tok*), soft marimba/kalimba notes (pentatonic scale so any combination sounds harmonious), gentle paper rustle, soft rain/water drops, muted chimes**.
- **Audio Constraints:**
  - **Zero background music loops** by default (silence is calming; airplane cabins already have ambient cabin noise).
  - Peak normalized loudness capped gently (`<= -12 LUFS` / conservative gain) so sudden taps never startle the child or nearby passengers.
  - Respect the iPhone **hardware Silent switch** (`AVAudioSession.Category.ambient`) and provide a **Mute toggle** inside the Parent Gate.
  - **Banned Audio:** Airhorns, harsh buzzers, cartoon boings/slides, loud cheering crowds, repetitive synth jingles, or voiceovers that nag ("Can you find the red circle?!").
- **Haptics Rules:**
  - Use **only** `UIImpactFeedbackGenerator(style: .soft)` (intensity `0.5–0.7`) on meaningful physical moments (e.g., snapping a wooden piece into place, pressing a game tile).
  - **Banned Haptics:** `.heavy`, `.rigid`, `UINotificationFeedbackGenerator(.error)` buzzes, or continuous vibration patterns.

---

## 8. Ellie's Pre-Merge Design Gate Checklist

Every new plug-and-play mini-game (and any change to the shell) **must pass 100% of the items below** before merging. Any single `FAIL` triggers an automatic **Design Veto**.

### A. Color & Glare Compliance
- [ ] **No banned colors:** Zero pure `#FFFFFF` surfaces, zero pure `#000000` backgrounds, zero neon or high-saturation hues.
- [ ] **Saturation ceiling met:** Every UI and illustration color has **HSB Saturation `<= 45%`** (neutrals `<= 18%`).
- [ ] **Dual-mode verified:** Screen and tile artwork are visually verified in both **Daylight Calm (Light)** and **Dim Airplane Cabin (Dark)** modes with zero bright flashes or dark-mode halos.
- [ ] **Contrast verified:** All text meets `>= 4.5:1` (primary `>= 7.0:1`), and interactive silhouettes meet `>= 3.0:1` against their backgrounds.

### B. Imagery, Layout & Typography
- [ ] **Cohesive storybook/wooden-toy art:** Matches matte texture, rounded geometry, and calm facial expressions; no glossy 3D, stock photos, or cluttered backgrounds.
- [ ] **Anti-slop craft check:** Clean visual hierarchy, zero redundant card chrome or decorative filler, strict adherence to `tokens.json` spacing/radii/colors with zero ungrounded palette drift, and zero external font/image/CDN URLs.
- [ ] **Tile framing compliant:** Single clear focal subject, `>= 20pt` safe padding, vector PDF/SVG (or `@2x/@3x` PNG), and `1–2 word` Title Case `SF Pro Rounded` label.
- [ ] **100% playable without reading:** A 3-year-old can understand and enjoy the entire mini-game with zero text comprehension.
- [ ] **Safe-area & orientation check:** No clipping under Dynamic Island or home indicator in portrait or landscape.

### C. Age-3 Ergonomics
- [ ] **Touch targets sized for age 3:** All child interactive hit targets are **`>= 64pt × 64pt`** on iPhone (**`>= 72pt × 72pt`** min / `88pt` recommended on iPad), and shell tiles are **`>= 140pt × 140pt`** on iPhone / **`>= 180pt × 180pt`** on iPad with **`>= 16pt`** (`20pt–24pt` iPad) spacing.
- [ ] **iPad tray-table layout verified:** iPad Portrait uses 3 columns (`32pt` margins, `20pt` gutters, `28pt` radius); iPad Landscape uses 4 columns (or centered 3-column shelf when `<= 6` tiles, `40pt` margins, `24pt` gutters, `960pt` max centered width).
- [ ] **Single-finger forgiving controls:** No pinch, double-tap, or precision dragging required; drag targets snap within `>= 36pt`.
- [ ] **Accidental-exit protected:** Return-to-shell control sits in the top-leading safe corner and requires a calm hold (`600ms`) or two-step tap.

### D. Motion, Audio & Anti-Dark-Pattern Audit
- [ ] **Zero idle motion:** When untouched, the screen is 100% still (no bouncing, pulsing, or looping animations).
- [ ] **Calm timing bounds:** All animations are child-initiated, `150ms–500ms` (`<= 800ms` settling; `600ms` calm session blocker cross-dissolve), gentle easing (`dampingFraction >= 0.85`), and respect iOS Reduce Motion.
- [ ] **Zero overstimulating effects:** No flashing, strobing, screen shake, confetti/particle bursts, or rapid scene cuts.
- [ ] **Zero fail states, reward traps, or ticking clocks:** No in-game timers, no child-facing numeric countdowns, no scores, streaks, buzzers, red X's, or nag prompts. Any parent-set session boundary strictly uses the silent `24pt` (`40%` opacity `inkMuted`) moon wind-down cue and the "Animals Are Resting" calm blocker.
- [ ] **Calm audio & haptics:** Soft acoustic/wooden/pentatonic sounds only, respects hardware Silent switch, and uses only `.soft` haptics (or none).
