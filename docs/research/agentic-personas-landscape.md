# Agentic Coding Personas & GSD Ecosystem Research

> Side-task deliverable researching highly rated GitHub repositories for GSD ("Get Shit Done") and agentic coding personas, and documenting which patterns were brought into this project's `.agents/skills/` setup.

## 1. Top-Rated Frameworks & Repositories

| Repository | Focus & Stars / Adoption | Core Concepts Worth Adopting |
| :--- | :--- | :--- |
| **`gsd-build/get-shit-done`** (evolved into **`open-gsd/gsd-core`**) | **64,000+ stars** — Context-engineering & spec-driven development framework | Fights **context rot** by persisting project state in durable markdown files (`PROJECT.md`, `ROADMAP.md`, `STATE.md`), enforces a **Discuss → Plan → Execute → Verify → Ship** loop, and runs **wave-based parallel subagents** with fresh context windows. |
| **`bmad-code-org/BMAD-METHOD`** | **54,000+ stars** — Agile AI-Driven Development with named personas | Uses specialized named personas (Analyst, PM, UI/UX Designer, System Architect, Developer) that produce durable PRDs, design specs, and architecture blueprints *before* any code is written. Supports both a "Full Depth Track" (greenfield specs) and a "Fast Lane" (small iterations). |
| **`Owl-Listener/designer-skills`** | Multi-plugin design persona suite (111+ skills) | Breaks design work into structured research, UX strategy, UI design systems, interaction states, and formal design critiques. |
| **`pbakaus/impeccable`** | Heavily adopted design-review skill | Audits screens and specs against generic "AI slop" habits (weak visual hierarchy, redundant card chrome, inconsistent spacing, excessive ornamentation). |
| **`DietrichGebert/ponytail`** | Engineering discipline persona | Enforces strict **YAGNI** ("You Aren't Gonna Need It") and radical simplicity—preventing coding agents from over-engineering personal apps with unnecessary layers or dependencies. |
| **`VoltAgent/awesome-agent-skills`** & **`anthropics/skills`** | Official & community skill hubs | Establishes the portable `SKILL.md` frontmatter standard (`name`, `description`, progressive disclosure via `references/`) compatible across Antigravity, Claude Code, Cursor, and Gemini CLI. |

## 2. Patterns Adopted Into This Project

Rather than bloating the workspace by cloning hundreds of unrelated generic prompts, we distilled the highest-leverage patterns directly into this repository:

1. **Durable Project Charter (`docs/PROJECT.md`)** *(from GSD)*: Keeps the vision, non-negotiable constraints, and stage gates outside chat history so future sessions never suffer context rot.
2. **Named Specialist Personas as Native Workspace Skills (`.agents/skills/`)** *(from BMAD + `anthropics/skills`)*:
   - `.agents/skills/pm-srini/SKILL.md` — **Srini (PM)**: Evidence-first benchmarking, testable PRDs, and plug-and-play game onboarding specs.
   - `.agents/skills/architect-ram/SKILL.md` — **Ram (Systems Architect)**: YAGNI-first *(from Ponytail)* native iOS modular architecture, hard offline guarantees, and realistic personal device signing/install paths.
   - `.agents/skills/designer-ellie/SKILL.md` — **Ellie (Designer)**: Measurable design tokens, anti-overstimulation veto power, and an "Impeccable"-style pre-merge design gate checklist.
3. **Wave-Based Parallel Execution** *(from GSD)*: Stage 1 launches Srini, Ram, and Ellie concurrently in isolated subagent contexts so each produces deep, focused artifacts without polluting the others' context windows.

## 3. Optional Next Steps (If You Want to Pull External Packs Later)

If you later want to install full upstream toolkits into this repo or globally:
- **GSD**: `open-gsd/gsd-core` (for full milestone/wave automation when we enter Stage 2+ coding).
- **BMAD**: `npx bmad-method install` (if you want additional roles like QA/Scrum Master later).
- **Impeccable**: `pbakaus/impeccable` (helpful as an automated SwiftUI visual critique pass once we build UI screens in Stage 2).
