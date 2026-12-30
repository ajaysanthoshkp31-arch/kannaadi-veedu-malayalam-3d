# കണ്ണാടി വീട് (Kannaadi Veedu) v4.0.0 — GameDev Agent Skills Edition

A realistic 3D third-person Malayalam reality-show simulation game built in **Godot 4.7.2-stable** (GDScript 2.0) for **Android Landscape (1280×720)**.

## 📥 Download & Install APK — Version 4.0.0 (Recommended!)

- **Modern 64-bit Android (`arm64-v8a`, 91.6 MiB / `96,024,286` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v4.0.0-arm64.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v4.0.0-arm64.apk)**  
  SHA-256: `0fe60f4b3981e452a171640dec741908e72dadcfbaa9c3631fc44a667e688e92`
- **Older 32-bit Android (`armeabi-v7a`, 92.9 MiB / `97,457,890` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v4.0.0-armv7.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v4.0.0-armv7.apk)**  
  SHA-256: `a44a0158542f3af4a538343c71c251e68e1f6c0a3d3ae761eccbd1bde69d0cdc`

*(Previous `v3.0.0`, `v2.0.0`, and `v1.0.0` APKs remain preserved untouched in `releases/` and their GitHub Releases.)*

- Supports **Android 7.0 – Android 16** (API 24 – API 36), `versionCode=5`, `versionName=4.0.0`
- Renderer: **OpenGL ES 3.0 (`gl_compatibility`)** — 16 KB page aligned (`zipalign -P 16`) & signed Release builds (`CN=Kannaadi Veedu, L=Kochi, ST=Kerala, C=IN`)
- **100% offline** — zero ads, zero logins, zero paid external APIs required!
- `.agents/` dev skills are excluded from both exported APKs (`0` entries inside either APK).

---

## ✨ What's New in Version 4.0.0 (GameDev Agent Skills Edition)
- **48 Official GameDev Agent Skills Installed** (project-local `.agents/skills/`, Apache-2.0 from `gamedev-skills/awesome-gamedev-agent-skills`) + `router` rule merged into [AGENTS.md](AGENTS.md): `router`, 16 Godot skills, 16 discipline skills, 9 genre skills, and 6 workflow skills.
- **Skill-Driven Audits & Fixes**:
  - **KV-401 (Critical Runtime — Fixed!)**: Caught missing `signal speech_started(npc_id, text_ml)` in `DialogueOverlay.gd` using `performance-optimization/assets/frame_stats.gd`, which had caused a `SCRIPT ERROR` in `GameWorld._build_hud_and_overlays()`. Restored signal and added regression test `test_v4_skills_audit_and_live_signals()`.
  - **KV-402 (High UI — Fixed!)**: Caught 7-column Malayalam dialogue button overflow on 1280×720 screens visually; rebuilt as a clean **5-column grid** (`5+5+4` across 3 rows), narrowed left speaker card to `236 px`, and enabled `autowrap_mode` + `clip_text`.
- **Polish & Diagnostics Applied from Skills**:
  - `godot-animation`: Smooth eased `Tween` pop-in animation on `DialogueOverlay` (kills prior tween cleanly before re-animating).
  - `game-feel` / `camera-systems`: Real-time decaying `add_trauma()` camera shake on `ThirdPersonCamera.gd` (triggered on arguments & task completion, respecting `GameState.settings["camera_shake"]`).
  - `godot-export`: Added `config/version="4.0.0"`, `run/flush_stdout_on_print=true`, startup version log in `GameState.gd`, and `.agents/*` exclusion in `export_presets.cfg`.
  - Updated Main Menu badge to **കണ്ണാടി വീട് v4.0 • സ്കിൽസ് എഡിഷൻ • ഓഫ്‌ലൈൻ റെഡി**.
- **Frame-Time Audit (`frame_stats.gd`, 120 frames, 33.33 ms budget)**: `avg=1.176 ms`, `p95=1.459 ms`, `p99=1.697 ms`, `max=2.307 ms`, **`0/120` over budget** (improved from `avg=1.296 ms`, `p95=1.669 ms`).
- **Project Hygiene (`check_godot_project.py`)**: `0 errors, 0 warnings in 715 files checked`.
- **Preserved All v3.0.0 Features**: 20 unique MIT-licensed Microsoft Rocketbox adult human GLBs (8F + 12M, 80 bones, 30 finger bones, eye bones, 52 ARKit blendshapes, 4 swappable outfits), 13M + 13F mocap clips, Malayalam audio-RMS & vowel-aware lip-sync, 23 CC0 Poly Haven house assets, 10-day season, persistent memories/relationships, 3 playable tasks, and deterministic participant-vote eviction.

---

## 📸 v4.0.0 Verification Screenshots (OpenGL ES 3.0)

| Main Menu v4.0 | 3D Reality House Gameplay v4.0 |
|---|---|
| ![Main Menu v4](tests/shots/MainMenu_v4.png) | ![GameWorld v4](tests/shots/GameWorld_v4.png) |

| Malayalam Dialogue Overlay v4.0 (5-Column Fixed Grid — KV-402) |
|---|
| ![Dialogue v4](tests/shots/GameWorld_Dialogue_v4.png) |

## 📸 v3.0.0 Realistic Human Demonstration Gallery (Preserved)

| A. Realistic Male (Stand & Walk) | B. Realistic Female (Stand & Walk) |
|---|---|
| ![Demo A](tests/shots/Demo_A_Male_Stand_Walk.png) | ![Demo B](tests/shots/Demo_B_Female_Stand_Walk.png) |

| C. Natural Malayalam Conversation | D. Two Contestants Sitting on Sofa |
|---|---|
| ![Demo C](tests/shots/Demo_C_Malayalam_Convo.png) | ![Demo D](tests/shots/Demo_D_Sofa_Sitting.png) |

| E. Contestant Eating Food | F. Expressions: Anger & Sadness |
|---|---|
| ![Demo E](tests/shots/Demo_E_Eating_Food.png) | ![Demo F](tests/shots/Demo_F_Anger_Sadness.png) |

| G. All 20 Unique Contestants in House | H. Upgraded Character Creator |
|---|---|
| ![Demo G](tests/shots/Demo_G_All_20_Contestants.png) | ![Demo H](tests/shots/Demo_H_Character_Creator.png) |

---

## 🧪 Verification & Reports
- Automated Test Suite (`res://tests/TestRunner.tscn`): **`407 passed, 0 failed`** (up from `399/399` in v3.0.0).
- Exported PCK Smoke Test (`--export-pack` + `--main-pack --quit-after 30`): **Passed** (`Kannaadi Veedu v4.0.0 starting`, clean boot).
- APK Verification: Both `arm64-v8a` and `armeabi-v7a` verified with `apksigner verify`, `zipalign -c -P 16 4`, `20` avatars, `16` CC0 glTF props, Malayalam fonts, and **`0` `.agents/` files**.
- Docs: [AGENTS.md](AGENTS.md) · [REALISTIC_HUMAN_RESEARCH_V3.md](REALISTIC_HUMAN_RESEARCH_V3.md) · [BUG_REPORT.md](BUG_REPORT.md) · [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) · [assets/licenses/ASSET_MANIFEST.csv](assets/licenses/ASSET_MANIFEST.csv)
- Third-Party Licenses: `assets/licenses/CC0-1.0.txt`, `assets/licenses/third_party/MICROSOFT_ROCKETBOX_MIT.txt`, `AVATAR_STUDIO_MIT.txt`, `GODOT_MOTION_MATCHING_MIT.txt`, `AWESOME_GAMEDEV_SKILLS_APACHE2.txt`.

## Honest Known Limitations
- Skills were installed **project-locally** into `.agents/skills/` (rather than running `npx skills add` globally) to keep the host environment clean and portable.
- The prebuilt MIT Rocketbox GLB roster has 8 unique female + 12 unique male avatars (`c17`/`c19` updated to male profiles so all 20 faces are unique and gender-matched). Traditional Kerala saree/mundu meshes can be added in a future Blender 4.2+ / `MPFB2` pass.
- Daily-life clips not native to Rocketbox (`sit`, `sleep`, `eat`, `cook`, `clean`, `hug`, `sad`, `cry`) are driven by procedural skeleton-space bone poses on top of the real skinned rig.
- Offline Malayalam voice uses `espeak-ng` (`dra/ml`) with warm broadcast EQ; studio voice recordings can be swapped in anytime.
- `frame_stats.gd` was profiled on the VM renderer; real mid-range Android GPU FPS (30–60 FPS target) must be benchmarked on physical hardware.
