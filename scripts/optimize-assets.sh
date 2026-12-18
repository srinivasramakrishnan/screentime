#!/usr/bin/env bash
# Developer pre-commit asset optimization & Ellie Low-Stimulation Color-Gate script.
# Never runs during Xcode builds (100% offline local CLI tool).

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ASSETS_DIR="${REPO_ROOT}/design/assets"
TOKENS_FILE="${REPO_ROOT}/design/tokens/tokens.json"

echo "=== CalmPlay Offline Asset Optimizer & Color Gate ==="
echo "Repo root: ${REPO_ROOT}"

# 1. Optimize SVG masters if svgo is available
if [[ -d "${ASSETS_DIR}" ]]; then
    if command -v svgo >/dev/null 2>&1; then
        echo "[1/5] Optimizing SVGs with svgo..."
        find "${ASSETS_DIR}" -type f -name "*.svg" -print0 | while IFS= read -r -d '' svg; do
            svgo --quiet "${svg}" -o "${svg}"
        done
    else
        echo "[1/5] svgo not installed; skipping SVG optimization."
    fi

    # 2. Export single-scale Vector PDFs from SVG masters if rsvg-convert is available
    if command -v rsvg-convert >/dev/null 2>&1; then
        echo "[2/5] Exporting Vector PDFs with rsvg-convert..."
        find "${ASSETS_DIR}" -type f -name "*.svg" -print0 | while IFS= read -r -d '' svg; do
            pdf_out="${svg%.svg}.pdf"
            rsvg-convert -f pdf -o "${pdf_out}" "${svg}"
        done
    else
        echo "[2/5] rsvg-convert not installed; skipping Vector PDF export."
    fi

    # 3. Optimize raster PNGs if oxipng is available
    if command -v oxipng >/dev/null 2>&1; then
        echo "[3/5] Optimizing PNGs with oxipng..."
        find "${ASSETS_DIR}" -type f -name "*.png" -print0 | while IFS= read -r -d '' png; do
            oxipng --quiet -o 4 --strip safe "${png}"
        done
    else
        echo "[3/5] oxipng not installed; skipping PNG optimization."
    fi

    # 4. Normalize audio masters (.wav/.m4a/.caf) to <= -12 LUFS if ffmpeg is available
    if command -v ffmpeg >/dev/null 2>&1; then
        echo "[4/5] Checking/normalizing audio masters to <= -12 LUFS with ffmpeg..."
        find "${ASSETS_DIR}" -type f \( -name "*.wav" -o -name "*.m4a" \) -print0 | while IFS= read -r -d '' audio; do
            tmp_out="${audio}.norm.tmp.${audio##*.}"
            ffmpeg -nostdin -y -v error -i "${audio}" -af "loudnorm=I=-14:TP=-2.0:LRA=7" "${tmp_out}"
            mv "${tmp_out}" "${audio}"
        done
    else
        echo "[4/5] ffmpeg not installed; skipping audio LUFS normalization."
    fi
else
    echo "[1-4/5] No design/assets directory found yet; skipping media optimization."
fi

# 5. Automated Python HSB Saturation & Banned-Hex Color Gate against design/tokens/tokens.json
echo "[5/5] Running Ellie Color-Gate verification against ${TOKENS_FILE}..."
python3 - "${TOKENS_FILE}" "${ASSETS_DIR}" <<'PY'
import json
import os
import re
import sys

tokens_path = sys.argv[1]
assets_dir = sys.argv[2]

with open(tokens_path, "r", encoding="utf-8") as f:
    tokens = json.load(f)

guardrails = tokens["guardrails"]
max_neutral_hsb = float(guardrails["maxNeutralSaturationHSB"])
max_accent_hsb = float(guardrails["maxAccentSaturationHSB"])
banned = {h.upper() for h in guardrails["bannedHexColors"]}

def hsb_sat_percent(hex_str: str) -> float:
    h = hex_str.lstrip("#")
    r, g, b = int(h[0:2], 16) / 255.0, int(h[2:4], 16) / 255.0, int(h[4:6], 16) / 255.0
    mx, mn = max(r, g, b), min(r, g, b)
    if mx == 0:
        return 0.0
    return ((mx - mn) / mx) * 100.0

errors = []

# Validate canonical tokens.json entries
for name, entry in tokens["color"].items():
    is_neutral = not (name.startswith("accent") or name.startswith("feedback"))
    limit = max_neutral_hsb if is_neutral else max_accent_hsb
    for mode in ("light", "dark"):
        hx = entry[mode].upper()
        if hx in banned:
            errors.append(f"tokens.json {name}.{mode} uses banned hex {hx}")
        sat = hsb_sat_percent(hx)
        if sat > limit:
            errors.append(f"tokens.json {name}.{mode} ({hx}) HSB saturation {sat:.1f}% > {limit}%")

# Validate any SVG files under design/assets
hex_pattern = re.compile(r"#[0-9A-Fa-f]{6}\b")
if os.path.isdir(assets_dir):
    for root, _, files in os.walk(assets_dir):
        for fname in files:
            if fname.lower().endswith(".svg"):
                fpath = os.path.join(root, fname)
                with open(fpath, "r", encoding="utf-8", errors="ignore") as f:
                    content = f.read()
                for match in set(hex_pattern.findall(content)):
                    hx = match.upper()
                    if hx in banned:
                        errors.append(f"{fpath}: banned hex {hx}")
                    sat = hsb_sat_percent(hx)
                    if sat > max_accent_hsb:
                        errors.append(f"{fpath}: {hx} HSB saturation {sat:.1f}% > {max_accent_hsb}%")

if errors:
    print("COLOR GATE FAILED:")
    for err in errors:
        print(f"  - {err}")
    sys.exit(1)

print("COLOR GATE PASSED: All tokens and SVG assets satisfy Ellie's HSB & banned-hex guardrails.")
PY
