# PROJECT_AUDIT.md — BLACKSITE // ECHO (Phase 0)
Date: 2026-12-05

## What was inspected
- `/home/user` (designated working directory): **empty**. No project.godot, scenes, scripts, models, animations, or assets.
- Not a Git repository (one was initialized for this project at `/home/user/BLACKSITE_ECHO`).
- Toolchain: `git` present. **Godot: not installed. Blender: not installed.**
- Network: Godot 4.3-stable and Blender 4.2 LTS download URLs respond HTTP 200.
- Hardware: cloud Linux container. No GPU in the target sense (software Vulkan only), and no Windows.

## Findings
| Area | Status |
|---|---|
| Existing scenes/scripts/models/animations | None exist, so nothing to preserve or repair |
| Broken resources / import settings | N/A (no project) |
| Engine version | Not set yet. Proposed: Godot 4.3-stable (Forward+) |
| Backups | Nothing to back up. Git history starts here |

## Blockers
1. **Engine tools not installed.** Installing Godot and Blender into the container was refused by the session's permission policy. Without Godot nothing can be imported, run, or tested. Per the directive I will not write untested code in bulk.
2. **No Windows machine.** The Windows .exe export can be built here (export templates), but launching it on Windows has to be done on the user's PC.
3. **Performance measurements** (FPS, VRAM on the RTX 3060) can only be done on the user's PC. Numbers taken in this container would not represent that hardware.
4. **Asset fidelity.** Blender is scriptable headless, so procedural and scripted models, rigs and animations can be produced. Hand-sculpted, film-quality creature sculpts cannot be made by an automated agent. Any such limitation will be documented per asset, never hidden.

## Proposed architecture (to be confirmed in Phase 1)
- Autoloads kept minimal: `GameState` (save/progression), `Settings`, `AudioDirector`. Other systems are scene-local, with explicit references and signals.
- `Interactable` base class (`can_interact()`, `get_prompt()`, `interact(actor)`). The prompt is only shown when `can_interact()` is true.
- AI: `Perception` (vision/hearing components) → `Blackboard`/memory → state machine per creature, with difficulty in `Resource` files.
- Save: versioned JSON, written atomically (temp file + rename), stable string IDs, no node references.
- Tests: GUT-free, built-in headless test runner (`godot --headless -s tests/run_all.gd`), so there are no extra dependencies.

## Scope reality check
The full directive (5 chapters, 4 rigged and animated creatures, PBR environments) is many months of team work. It will be delivered as verified milestones, each tested before moving on. Progress is tracked in `REQUIREMENTS.md`.
