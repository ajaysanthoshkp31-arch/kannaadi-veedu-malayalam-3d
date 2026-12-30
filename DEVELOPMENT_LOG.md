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
- **v4.1.0 — Cross-Agent Skills, Normalized Utility AI & Mobile Safe-Area Edition** (`/home/antigravity/kannaadi-veedu-v4`):
  - Verified all 48 installed Godot/discipline/genre/workflow skills match upstream `gamedev-skills/awesome-gamedev-agent-skills` HEAD (`07bce98`) and added `CLAUDE.md` & `GEMINI.md` alongside `AGENTS.md` for Claude Code, Gemini CLI, and Antigravity/Codex router compatibility.
  - Upgraded `NPCBehaviorEngine.gd` (`ai-behavior-trees-utility-ai`): normalized `0..1` utility response curves (`score_activities`), positive-only inertia hysteresis (`+0.08`, never reviving vetoed `0.0` actions), wired `current_activity` in `NPCController.gd`, and fixed `"cook"` animation mapping (`KV-411`).
  - Added mobile display-cutout / notch safe-area inset wrapper (`UITheme.compute_safe_area_insets` & `UITheme.wrap_with_safe_area`, `game-ui-ux` skill) to `GameWorld.gd` and `MainMenu.gd`.
  - Added multi-aspect headless layout test `tests/test_ui_layout.gd` (`godot-ui-control` Pattern 4): **`24 visible buttons checked across 3 sizes (1280×720, 1600×720, 1280×960), 0 failed`**.
  - Audits: `check_godot_project.py` (**0 errors, 0 warnings in 731 files**), `check_scripts_compile.gd` (**32 checked, 0 broken**), `check_audio_buses.gd` (**Master/Music/Voice/SFX, 0 unknown**), `frame_stats.gd` (**avg `1.077 ms`, p95 `1.249 ms`, p99 `1.590 ms`, max `1.704 ms`, `0/120` over 33.33 ms budget**).
  - Automated tests: **`432 passed, 0 failed`** (`test_v41_utility_ai_hysteresis_and_safe_area` added, including `dialogue_ml.json` empty-line validator).
  - Built & verified signed, 16 KB page-aligned `v4.1.0` APKs (`versionCode=6`, `0` `.agents/` entries inside either APK).
- **v5.0.0 — Upgrade Pack Edition: Beehave v2.9.3, Enclosed Reality-TV Studio, Director Camera & Mini-Map Radar** (backup at `/home/antigravity/kannaadi-veedu-v4.1-backup`):
  - Audited all 16 files in `Kannaadi_Veedu_Upgrade_Pack_No_Current_Game_Images.zip` (`UPGRADE_PACK_AUDIT_V5.md`), confirming Godot 4.7.2 architecture and documenting Track A vs Track B (Unreal-only repos kept out of Godot!).
  - Installed **`bitbrain/beehave` v2.9.3** (MIT, commit `773a5f6`, 45 pure GDScript files) into `addons/beehave/` (`BEEHAVE_MIT.txt`), wired reactive `ContestantBehaviorTree.gd` onto `NPCController.gd`, registered autoloads & fixed headless debugger guard (`KV-501`).
  - Upgraded `HouseBuilder.gd` to match `house_moodboard_generated.png`: 4.15 m enclosed studio walls, warm wood slats, amber LED coves, wall-mounted PTZ studio cameras, overhead lounge cove ring & lighting truss, poufs, kitchen island + 3 stools + 3 hanging pendants, colorful bedroom lockers, circular green-turf task arena with red/blue modular blocks, and arched golden Confession Room backdrop.
  - Upgraded `ThirdPersonCamera.gd` with 5 TV-style **Director Camera** modes (never first-person!), added procedural 2D **`MiniMapRadar.gd`**, compact **Today's Tasks** card, clean nearest-only nameplates + toggle, **Scenario 1** live lounge opening, and **Scenario 4** memory-grounded Confession Room.
  - Polished `KV-502` (pouf placement clear of MainMenu showcase avatars, header sign height, `◉` crisp glyph).
  - Audits & tests: **`446 passed, 0 failed`**, `test_ui_layout.gd` **`24/24` across 3 aspect ratios**, `check_godot_project.py` **`0 errors, 0 warnings in 862 files`**, `frame_stats.gd` **`avg=1.229 ms, p95=1.431 ms, p99=2.022 ms, max=2.190 ms, 0/120 over budget`**.
  - Built & verified signed, 16 KB aligned `v5.0.0` APKs (`versionCode=7`, `45` compiled Beehave `.gdc` files, `0` `.agents/` entries, `20` avatars, `16` CC0 glTF props).

