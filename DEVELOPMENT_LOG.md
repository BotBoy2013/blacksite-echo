# Development Log
## 2026-12-05 — Phase 0
- Inspected workspace: empty, no existing project.
- Initialized Git repo, wrote PROJECT_AUDIT.md, REQUIREMENTS.md.
- Attempted to install Godot 4.3 + Blender 4.2 to /opt/tools: **denied by session permissions**. Awaiting user decision.
- Tests run: none (no engine available).
- Second install attempt (project-local .tools/) also denied. User added a cloud environment setup script instead; reference copy at tools/build/setup_cloud_env.sh (untested until next session).
- GitHub remote: https://github.com/BotBoy2013/blacksite-echo (push pending GitHub App access).

## 2026-12-05 — Session 2: toolchain verified
- Setup script worked: `godot --headless --version` → 4.3.stable.official.77dcf97d8; `blender -b --version` → Blender 4.2.3 LTS.
- Repo now lives at /home/user/blacksite-echo (GitHub remote, push working).
- Starting Phase 1.

### Milestone 1.1 — project, input map, test runner
- project.godot: Godot 4.3, Forward+. Input map generated via ProjectSettings.save() (tools/build/gen_input_map.gd), device=-1 so any controller works.
- tests/run_all.gd + tests/test_case.gd: no-addon runner, supports async tests, `--filter=`.
- Tests: 4 passed. Verified that an intentionally failing test returns exit code 1.
