# 100% Free & Open-Source Design Tool Stack

**Owner:** Ellie (Product Designer & Low-Stimulation Steward)  
**Goal:** Keep the entire visual, audio, and asset pipeline **100% free, open-source, offline-capable, and maintainable on macOS** with zero subscription lock-in (no Adobe Creative Cloud, no paid Figma seats, no paid Lottie/Rive plans).

---

## Recommended Tool Stack

| Design Domain | Recommended FOSS Tool | License | Why It Fits Our Calm Wooden-Toy Aesthetic | Output / Handoff Format |
| :--- | :--- | :--- | :--- | :--- |
| **1. Vector Illustration & Game Tiles** | **Inkscape** (`brew install --cask inkscape`) | GPL-3.0 | Native SVG editor with clean rounded-corner geometry, matte fills, layer grouping for Light/Dark variants, and headless CLI export (`inkscape --export-type=pdf/png`). | Clean `.svg` & Vector `.pdf` for Xcode `Assets.xcassets` |
| **2. Painterly & Storybook Textures** | **Krita** (`brew install --cask krita`) | GPL-3.0 | Best-in-class open-source painting tool for subtle warm paper grain, soft watercolor/gouache washes, and matte wood-grain textures (`<= 5%` opacity overlays). | Lossless `@2x` / `@3x` `.png` texture tiles |
| **3. 2D Calm Animations** | **Native SwiftUI / Core Animation** (Primary)<br>**Glaxnimate** (Optional fallback) | Built-in / GPL-3.0 | Our Low-Stimulation Guardrails ban idle loops and bouncy cartoons—95% of our motion is gentle `300ms–500ms` child-initiated transforms (`scale`, `offset`, `opacity`) on vector layers, which SwiftUI renders crisply at `0 KB` overhead. Use **Glaxnimate** only if a game ever needs a bespoke vector path morph. | SwiftUI animated layers (or lightweight `.json` Lottie if needed) |
| **4. Calm Audio & Foley** | **Audacity** (`brew install --cask audacity`) + **Freesound (CC0)** + **ffmpeg** | GPL-3.0 / CC0 / LGPL | Record or trim gentle wooden blocks (*tok*), soft marimba/kalimba pentatonic notes, and paper rustles. Normalize every clip to `<= -12 LUFS` with `ffmpeg` so nothing ever startles on a plane. | `.caf` / `.m4a` (`<= -12 LUFS`, mono, 44.1kHz) |
| **5. UI Wireframing & Mockups** | **HTML + Inline SVG Mockup Boards** (in `design/mockups/`)<br>**Penpot** (Optional visual canvas) | Open Standards / MPL-2.0 | Self-contained HTML/SVG mockups live right in Git, consume exact hex tokens from `tokens.json`, require zero installs, and preview in any browser. Add **Penpot** (100% FOSS Figma alternative) only if you want a drag-and-drop collaborative canvas. | `design/mockups/*.html` (and optional `.penpot` exports) |
| **6. Automated CLI Asset Optimization** | **SVGO** + **oxipng** + **librsvg (`rsvg-convert`)** + **ffmpeg** | MIT / GPL / LGPL | Keeps our 100% offline iOS app tiny and fast to launch: strips bloat from SVGs, losslessly crushes PNGs, batch-renders `@2x/@3x` or Vector PDFs, and enforces `-12 LUFS` audio caps automatically. | CI / local Makefile script into `Assets.xcassets` |

---

## Lightweight CLI Pipeline Example (All Free via Homebrew / npm)

```bash
# Install core CLI optimizers on macOS
brew install oxipng librsvg ffmpeg
npm install -g svgo

# 1. Optimize SVG tile art (removes editor metadata, keeps clean rounded geometry)
svgo design/assets/games/quiet-farm/quiet-farm-tile-light.svg -o design/assets/games/quiet-farm/quiet-farm-tile-light.min.svg

# 2. Export crisp Vector PDF for Xcode Assets.xcassets
rsvg-convert -f pdf -o design/assets/games/quiet-farm/quiet-farm-tile-light.pdf design/assets/games/quiet-farm/quiet-farm-tile-light.min.svg

# 3. Losslessly compress any raster paper/wood texture PNGs
oxipng -o 4 --strip safe design/assets/games/quiet-farm/*.png

# 4. Normalize calm foley audio to <= -12 LUFS (EBU R128 loudnorm)
ffmpeg -i raw-woodblock.wav -af "loudnorm=I=-14:TP=-2:LRA=7" -c:a aac -b:a 128k quiet-farm-tap-woodblock.m4a
```

---

## Confirmed Tool-Stack Decisions

1. **Vector & Texture Creation:** **Locked — Clean repo-native SVGs** (authored directly in Git, editable anytime in **Inkscape**).
2. **Mockup & Review Surface:** **Locked — Self-contained HTML + Inline SVG Mockup Boards** in `design/mockups/` only (zero external UI canvas tool needed).
3. **Calm Audio Sourcing:** **Locked (for now) — CC0 natural wooden/pentatonic/soft animal sounds normalized via `ffmpeg`** (`<= -12 LUFS`).
4. **CLI Asset Automation:** **Locked — Yes**, build `scripts/optimize-assets.sh` (SVGO + oxipng + `rsvg-convert` + automated HSB saturation/color-gate check) as part of Stage 2.
