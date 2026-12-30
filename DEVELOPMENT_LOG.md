# Development Log — കണ്ണാടി വീട് (Kannaadi Veedu)

## 2026-12-29 — Completed Releases
- **v1.0.0** (preserved in `/home/antigravity/kannaadi-veedu-v1-backup` & `releases/`): Complete Malayalam 3D reality house simulation in Godot 4.7.2, 20 contestants, 13-location house, third-person camera, touchscreen controls, persistent memory/relationships, 3 playable tasks, deterministic participant-vote eviction, 10-day season, save/load, `211/211` tests, signed `arm64` & `armv7` APKs.
- **v2.0.0** (preserved in `/home/antigravity/kannaadi-veedu-v2` & `releases/`): Lofted anatomical builder, 16 animation states, 58 audio assets + music ducking, 14 dialogue interactions, transparent Malayalam vote reasons, Save v2 migration, `263/263` tests, signed `arm64` & `armv7` APKs.
- **v2.1.0** (preserved in `/home/antigravity/kannaadi-veedu-v2.1-backup`): Integrated 23 verified CC0 1.0 Poly Haven assets (16 glTF 2.0 1K models, 6 PBR 1K texture sets, 1 sunset HDRI sky), AABB-grounded all furniture & kitchen props, added brass diya pedestals, verified `ASSET_MANIFEST.csv` (all 23 rows `yes,yes,yes`), `265/265` tests.
- **v3.0.0 — Realistic Human & Natural Animation Upgrade** (`/home/antigravity/kannaadi-veedu-v3`):
  - Audited all 5 requested GitHub repos (`avatar-studio`, `mpfb2`, `godot-motion-matching`, `VideoIntoBlenderModel`, `GodotAnimGenerator`) + `Microsoft-Rocketbox` (`REALISTIC_HUMAN_RESEARCH_V3.md`).
  - Integrated **20 genuinely unique MIT-licensed Microsoft Rocketbox adult human GLBs** (8 women + 12 men, 80 Mixamo bones, 30 finger bones, real eye bones, 52 Apple ARKit blendshapes, 4 swappable outfits, 13 male + 13 female mocap clips).
  - Built `scripts/tools/optimize_avatar_glbs.py` cutting `251.89 MB → 80.74 MB` (`67.9%` smaller, 512px WebP + animation deduplication + shared Godot `AnimationLibrary`).
  - Built `RealisticSkeletonModifier.gd` (v3.1, skeleton-space axis math + `mixamorig_` sanitization) & upgraded `HumanoidAnimator.gd` (v3.0) with 29 states, 52-ARKit facial expressions, natural blinking, eye contact/saccades, Malayalam audio-RMS + vowel-aware lip-sync, and distance animation LOD.
  - Upgraded `CharacterCreator.gd` (v3.0) to live realistic 3D studio preview with 20 presets, 4 outfits, 9 fabric-preserving tints, trouser colors, facial expression & mocap pose previews.
  - Fixed critical `Outfit_formal` fallback (`KV-301`), `mixamorig_` bone naming (`KV-302`), duplicate `is_voice_playing` (`KV-303`), and CharacterCreator overflow (`KV-304`).
  - Automated tests: **`399 passed, 0 failed`** (`res://tests/TestRunner.tscn`).
  - Visually verified all 8 required demonstration shots (**A–H**) plus `MainMenu`, `GameWorld`, and `Finale` in OpenGL ES 3.0.
- **v4.0.0 — GameDev Agent Skills Edition** (`/home/antigravity/kannaadi-veedu-v4`, backup at `/home/antigravity/kannaadi-veedu-v3-backup`):
  - Installed all **48 official skills** (`router`, 16 Godot, 16 discipline, 9 genre, 6 workflow) from `gamedev-skills/awesome-gamedev-agent-skills` (Apache-2.0) into `.agents/skills/` and merged the router rule into `AGENTS.md`.
  - Audited project using installed skill tools: `check_godot_project.py` (**0 errors, 0 warnings in 715 files**), `check_3d_scene.gd`, live 4-scene boot checks, and `frame_stats.gd` (**avg `1.176 ms`, p95 `1.459 ms`, p99 `1.697 ms`, `0/120` over 33.33 ms budget**).
  - Fixed critical runtime crash `KV-401` (`DialogueOverlay.speech_started` signal missing in `GameWorld`) and UI overflow `KV-402` (7-col → 5-col Malayalam dialogue grid + proper word-wrap).
  - Added `godot-export` release diagnostics (`config/version="4.0.0"`, `run/flush_stdout_on_print=true`, startup log), `godot-animation` smooth Tween pop-in on `DialogueOverlay`, `game-feel` real-time trauma camera shake on `ThirdPersonCamera` (respecting `camera_shake` accessibility setting), and `test_v4_skills_audit_and_live_signals()`.
  - Automated tests: **`407 passed, 0 failed`**.
