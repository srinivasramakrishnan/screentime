# Stage 3 Brutal Playability Critique — Archive (`critic`)

- **Reviewer**: Critic (`critic`, Brutal Toddler Playability & UX Critic)
- **Archived By**: Srini (`pm-srini`, Product Manager)
- **Scope**: Stage 3 Animal-First Mini-Games (`Quiet Farm`, `Forest Friends`, `Meadow Animal Sorter`)
- **Overall Stage 3 Verdict**: **2.5 / 10 — DO NOT SHIP AS FINAL TOYBOX**
- **Routing**: Actioned into **Stage 3.1 (Playability & Delight Overhaul)** via `gamedesigner-zack`, `designer-ellie`, and `ios-jessica`.

---

## 1. Executive Verdict (`2.5 / 10`)

Stage 3 passed engineering, offline-security, and low-stimulation technical checks, yet **fails the real 3-year-old airplane test**. While the shell and packages are clean and calm, the three mini-games play like **developer prototypes** rather than crafted Montessori wooden toys: a real 3-year-old sitting at an airplane tray table will lose interest in under 45 seconds because the animals are hard to recognize at a glance, tapping them produces lifeless micro-wobbles with sterile beeps, and nothing in the scene physically interacts with anything else.

Calm and low-stimulation **must never** be used as an excuse for visually vague, mechanically empty tap-boxes.

---

## 2. Three Cross-Cutting Failures

| # | Cross-Cutting Failure | Critique Lens Violated | Evidence & Impact on a 3-Year-Old |
| :--- | :--- | :--- | :--- |
| **1** | **Programmer Primitive Blobs** | Lens 1: Instant Visual Recognizability (*"What Is That?"*) | Animals and props are built from generic stacked circles, ovals, and rounded rectangles. A 3-year-old glancing for 1 second cannot reliably shout *"COW!"*, *"SHEEP!"*, *"FOX!"*, or *"OWL!"* without a parent narrating what the shapes are supposed to be. |
| **2** | **Sterile Sine-Wave Beeps** | Lens 6: Audio & Tactile Believability | Interactions trigger thin, generic 1990s-style sine-wave tones that sound identical in character across animals and props instead of warm, distinct, recognizable acoustic cues that evoke the real world (while still remaining 100% playable on mute). |
| **3** | **Zero Object-to-Object Interaction** | Lens 2: Meaningful Cause-and-Effect & Lens 5: 5-Minute Replayability | Scenes behave like isolated button grids (tap → slight nod/bounce → reset). There is no feeding, carrying, opening/revealing, nesting, or transforming between objects—no tiny physical story to explore for 5–10 calm minutes. |

---

## 3. Per-Game Scores & Non-Negotiable Stage 3.1 Mandates

### 3.1 Quiet Farm — `2.5 / 10`
- **What Fails the 3-Year-Old Test**:
  - Farm animals and props read as abstract geometric blobs rather than unmistakable silhouettes (missing distinct cow spots/horns/snout, scalloped sheep fleece, hen comb/beak/nest, tactile wooden tractor/barn details).
  - Tapping an animal only yields a tiny static animation and a sterile sine-wave tone—no caretaking, feeding, or farm story.
  - No physical cause-and-effect connecting props to animals (hay, barn doors, eggs, tractor).
- **Non-Negotiable Mandate for Srini & Zack**:
  1. **Unmistakable Anatomy**: Redesign every animal and prop with crisp, storybook-clear silhouettes (cow, sheep, hen, barn, hay, tractor) that pass the 1-second recognition test.
  2. **Multi-Step Toybox Stories (≥ 2 loops)**: Introduce physical object-to-object play—e.g., dragging hay to feed the cow/sheep (calm chewing + warm chime), opening barn doors to discover rotating calm farm surprises, tapping/collecting 1–3 eggs in the hen's nest, and driving a wooden tractor with tangible cargo/path cause-and-effect.
  3. **Warm Acoustic Identity**: Replace generic sine beeps with distinct, warm, recognizable per-animal/prop acoustic cues (with 100% visual mute parity).

### 3.2 Forest Friends — `2.0 / 10` *(Lowest Score)*
- **What Fails the 3-Year-Old Test**:
  - Weakest play loop in Stage 3: visually muddy woodland blobs paired with flat, repetitive tap-to-peek reactions and almost zero payoff.
  - Interactive hiding spots do not visually stand apart clearly enough from static background scenery, hurting zero-word affordance.
  - Offers almost no developmental depth or multi-step discovery to sustain calm curiosity beyond a few taps.
- **Non-Negotiable Mandate for Srini & Zack**:
  1. **Unmistakable Woodland Cast**: Craft immediately recognizable woodland silhouettes (e.g., fox with pointed dark-tipped ears and white-tipped bushy tail, owl with round facial disc and ear tufts, bunny/squirrel/frog with clear landmarks).
  2. **Clear Zero-Word Affordances**: Visually separate tactile, touchable hiding spots and props (layered bushes, hollow tree, berries/acorns, lily pad) from static background scenery.
  3. **Layered Peek-a-Boo & Foraging Loops (≥ 2 loops)**: Turn flat taps into multi-step woodland stories—rustling bushes to invite an animal out, dragging acorns/berries to feed or tuck into a tree hollow (gentle 1–3 counting), and calm habitat cause-and-effect with rotating discoveries.
  4. **Distinct Woodland Audio**: Replace sterile sine waves with warm, distinct acoustic cues per creature/prop.

### 3.3 Meadow Animal Sorter — `3.5 / 10` *(Strongest Foundation, Still Unfinished)*
- **What Fails the 3-Year-Old Test**:
  - Has the only genuine mental model in Stage 3 (matching animals to their homes/habitats), which earns it the highest score—but primitive animal shapes, sterile sine tones, and thin single-pattern replayability drag it down.
  - Placement reactions feel mechanical rather than joyful and concrete; after one quick pass, there is little reason for a 3-year-old to stay absorbed for 5 minutes.
- **Non-Negotiable Mandate for Srini & Zack**:
  1. **Unmistakable Animals & Homes**: Upgrade every draggable animal piece and destination habitat into unmistakable, tactile wooden-puzzle silhouettes with clear recessed inset wells and subtle color/shape pairing cues.
  2. **Joyful, Calm Placement Storytelling**: When an animal settles into its home, show a warm, concrete micro-story reaction (tucking in, gentle habitat response, warm distinct acoustic cue) with smooth spatial continuity—no teleporting, no fail buzzers, no confetti.
  3. **Multi-Round Calm Replayability**: Support fresh rotating animal/habitat sets across rounds (without scores, timers, or streaks) so a 3-year-old can calmly sort and discover for 5–10 minutes on a flight.

---

## 4. Stage 3.1 Gate Requirement

No Stage 3.1 mini-game is considered complete until it passes **all four gates**:
1. **Critic's Playability Gate (`critic`)**: Scores **`>= 8 / 10`** across the 6 ruthless toddler critique lenses.
2. **Ellie's Low-Stimulation Design Gate (`designer-ellie`)**: 100% compliant with muted palette, typography, touch-target, and zero-idle-motion guardrails.
3. **Veena's QA Gate (`qa-veena`)**: Builds cleanly, passes unit/UI checks, cold-start, mute parity, and Universal iPhone/iPad layout verification.
4. **Bharat's Security & Offline Gate (`security-bharat`)**: 100% offline, zero network calls, zero remote assets, zero telemetry.
