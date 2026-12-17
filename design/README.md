# Ellie's Design Studio (`design/`)

**Owner:** Ellie (Product Designer & Low-Stimulation Steward)  
**Authoritative Spec:** [`docs/design/design-system.md`](../docs/design/design-system.md)

This directory is the working design studio for the offline toddler mini-game iOS & iPadOS shell and all plug-and-play mini-games. Every mockup, token export, illustration source file, and audio clip lives here before being approved through **Ellie's Pre-Merge Design Gate** and handed off to the app bundle.

---

## Studio Folder Structure

```text
design/
├── README.md                    # Studio conventions & asset handoff workflow (this file)
├── tooling.md                   # 100% Free & Open-Source design tool stack & CLI pipeline
├── tokens/
│   └── tokens.json              # Machine-readable design tokens (source of truth for SwiftUI)
├── mockups/
│   └── shell-mockups.html       # Zero-dependency HTML + SVG mockups (iPhone, iPad Landscape, Calm Blocker)
└── assets/                      # Working & export-ready art/audio assets per module
    ├── shell/                   # Launch mark, shared wooden-toy UI icons, resting-animal illustration
    └── games/
        ├── quiet-farm/          # Tile art, scene layers, calm foley clips
        ├── forest-friends/
        ├── meadow-sorter/
        └── sleepy-owls/
```

---

## Asset Handoff Conventions

Every asset moving from `design/assets/` into the Xcode app bundle (`Assets.xcassets` / `Resources/`) must follow these rules:

### 1. Naming Convention
- **Kebab-case** for all source files in `design/assets/`: `<module>-<subject>-<appearance>.<ext>`
  - Example: `quiet-farm-tile-light.svg`, `quiet-farm-tile-dark.svg`, `quiet-farm-sheep.svg`
- **Audio clips:** `<module>-<action>-<material>.m4a` (or `.caf`)
  - Example: `quiet-farm-tap-woodblock.caf`, `quiet-farm-sheep-chime.caf`

### 2. Vector & Raster Specifications
- **Preferred Format:** Single-scale **Vector SVG** (cleaned with `svgo`) or **Vector PDF** with `Preserves Vector Representation` enabled in Xcode `Assets.xcassets`.
- **Raster Fallback (when painterly paper/wood texture is required):** Lossless PNG at `@2x` (`240×240px` for tiles) and `@3x` (`360×360px` for tiles), optimized with `oxipng`.
- **Dual-Mode Requirement:** Every tile and interactive asset must either:
  1. Ship explicit **Light (Daylight Calm)** and **Dark (Dim Airplane Cabin)** variants, OR
  2. Be visually verified against both `#F7F3EB` / `*Tint` (Light) and `#302C28` / dark `*Tint` (Dark) with zero white halos and `>= 3.0:1` silhouette contrast.

### 3. Color & Saturation Gate
- Neutrals: **HSB Saturation `<= 18%`**
- Accents & illustrations: **HSB Saturation `<= 45%`** (HSL `<= 40%`)
- No pure `#FFFFFF` fills (`L_rel <= 0.90`) and no pure `#000000` backgrounds (`L_rel >= 0.015`).
- All token values must match [`design/tokens/tokens.json`](tokens/tokens.json) and [`docs/design/design-system.md`](../docs/design/design-system.md).

### 4. Audio Normalization Gate
- Peak integrated loudness capped at **`<= -12 LUFS`** (gentle, startle-free for airplane cabins).
- Warm acoustic/wooden/pentatonic sounds only; zero loops, zero harsh buzzers.

### 5. Pre-Merge Sign-Off
Before Ram (Architect), Jessica (iOS), Pavi (Android), or any game developer imports an asset into the app bundle, it must pass **Section 8 (Ellie's Pre-Merge Design Gate Checklist)** in [`docs/design/design-system.md`](../docs/design/design-system.md).
