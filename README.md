# കണ്ണാടി വീട് (Kannaadi Veedu) v4.1.0 — GameDev Agent Skills & Mobile Safe-Area Edition

A realistic 3D third-person Malayalam reality-show simulation game built in **Godot 4.7.2-stable** (GDScript 2.0) for **Android Landscape (1280×720)**.

## 📥 Download & Install APK — Version 4.1.0 (Recommended!)

- **Modern 64-bit Android (`arm64-v8a`, 91.6 MiB / `96,028,382` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v4.1.0-arm64.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v4.1.0-arm64.apk)**  
  SHA-256: `827816afaed262d26aa15b77de89e9d92df4756f791f85e5134b3cb4a0f8896c`
- **Older 32-bit Android (`armeabi-v7a`, 92.9 MiB / `97,461,986` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v4.1.0-armv7.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v4.1.0-armv7.apk)**  
  SHA-256: `6b9a73aa04cb7f1b0b4c5530312bc690780fb6b2b06b17bf2f9171d59f666019`

*(Previous `v4.0.0`, `v3.0.0`, `v2.0.0`, and `v1.0.0` APKs remain preserved untouched in `releases/` and their GitHub Releases.)*

- Supports **Android 7.0 – Android 16** (API 24 – API 36), `versionCode=6`, `versionName=4.1.0`
- Renderer: **OpenGL ES 3.0 (`gl_compatibility`)** — 16 KB page aligned (`zipalign -P 16`) & signed Release builds (`CN=Kannaadi Veedu, L=Kochi, ST=Kerala, C=IN`)
- **100% offline** — zero ads, zero logins, zero paid external APIs required!
- `.agents/` dev skills are excluded from both exported APKs (`0` entries inside either APK).

---

## ✨ What's New in Version 4.1.0
- **Cross-Agent GameDev Skills Setup (`gamedev-skills/awesome-gamedev-agent-skills` @ `07bce98`, Apache-2.0)**:
  - All **48 Godot-relevant skills** (`router`, 16 Godot, 16 discipline, 9 genre, 6 workflow) installed project-locally in `.agents/skills/` (the remaining 35 skills in the 82+router repo target non-Godot engines such as Unity/Unreal/Web/Roblox).
  - Router activation rule added to all three agent instruction files: [AGENTS.md](AGENTS.md), [CLAUDE.md](CLAUDE.md), and [GEMINI.md](GEMINI.md).
- **Normalized Utility AI + Inertia Hysteresis** (`ai-behavior-trees-utility-ai` skill):
  - Upgraded `NPCBehaviorEngine.gd` to normalized `0..1` utility response curves (`score_activities()`) with positive-only inertia hysteresis (`+0.08`, never reviving vetoed `0.0` actions like `cry`/`argue` when calm) and passed `current_activity` from `NPCController.gd`.
  - Fixed **KV-411**: `"cook"` activity now plays the real `"cook"` animation instead of `"clean"`.
- **Android Safe-Area / Display Cutout Protection** (`game-ui-ux` skill):
  - Added `UITheme.compute_safe_area_insets()` and `UITheme.wrap_with_safe_area()` to `GameWorld.gd` and `MainMenu.gd` so punch-hole cameras, rounded corners, and gesture bars never clip HUD controls.
- **Multi-Aspect Layout & Dialogue Validators** (`godot-ui-control` & `dialogue-systems` skills):
  - Added `tests/test_ui_layout.gd` verifying **24 visible buttons across 3 aspect ratios** (`1280×720`, `1600×720` 20:9 phone, `1280×960` tablet) — **`0` failed**.
  - Added `dialogue_ml.json` validator in `test_v41_utility_ai_hysteresis_and_safe_area()` confirming zero empty Malayalam lines across greetings, responses, and all 10 observation quiz items.
- **Performance & Audits**:
  - `frame_stats.gd` (120 frames, 33.33 ms budget): **`avg=1.077 ms`, `p95=1.249 ms`, `p99=1.590 ms`, `max=1.704 ms`, `0/120` over budget** (down from `1.176 ms` in v4.0.0!).
  - `check_godot_project.py`: **`0 errors, 0 warnings in 731 files checked`**.
  - `check_scripts_compile.gd`: **`32 checked, 0 broken`**.
  - `check_audio_buses.gd`: **`Master, Music, Voice, SFX; 0 unknown bus references`**.
- **Preserved All v4.0.0 & v3.0.0 Features**: `KV-401`/`KV-402` fixes, trauma camera shake, Tween dialogue pop-in, 20 unique MIT-licensed Microsoft Rocketbox human avatars (8F + 12M), 52 ARKit facial blendshapes & Malayalam lip-sync, 13M + 13F mocap clips, 23 CC0 Poly Haven house assets, 10-day season, persistent memory/relationships, 3 playable tasks, and deterministic participant-vote eviction.

---

## 📸 v4.1.0 & v4.0.0 Verification Screenshots (OpenGL ES 3.0)

| Main Menu v4.1 | 3D Reality House Gameplay v4.1 (Safe-Area Ready) |
|---|---|
| ![Main Menu v4.1](tests/shots/MainMenu_v41.png) | ![GameWorld v4.1](tests/shots/GameWorld_v41.png) |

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
- Automated Test Suite (`res://tests/TestRunner.tscn`): **`432 passed, 0 failed`** (up from `407/407` in v4.0.0 and `399/399` in v3.0.0).
- Multi-Aspect UI Layout Suite (`res://tests/test_ui_layout.gd`): **`24 visible buttons checked across 3 sizes (1280×720, 1600×720, 1280×960), 0 failed`**.
- APK Verification: Both `arm64-v8a` and `armeabi-v7a` verified with `apksigner verify`, `zipalign -c -P 16 4`, `20` avatars, `16` CC0 glTF props, Malayalam fonts, and **`0` `.agents/` files**.
- Docs: [AGENTS.md](AGENTS.md) · [CLAUDE.md](CLAUDE.md) · [GEMINI.md](GEMINI.md) · [REALISTIC_HUMAN_RESEARCH_V3.md](REALISTIC_HUMAN_RESEARCH_V3.md) · [BUG_REPORT.md](BUG_REPORT.md) · [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) · [assets/licenses/ASSET_MANIFEST.csv](assets/licenses/ASSET_MANIFEST.csv)
- Third-Party Licenses: `assets/licenses/CC0-1.0.txt`, `assets/licenses/third_party/MICROSOFT_ROCKETBOX_MIT.txt`, `AVATAR_STUDIO_MIT.txt`, `GODOT_MOTION_MATCHING_MIT.txt`, `AWESOME_GAMEDEV_SKILLS_APACHE2.txt`.

## Honest Known Limitations
- All 3 install items (`github.com/gamedev-skills/awesome-gamedev-agent-skills`, `npx skills add ...`, `claude plugin marketplace add ...`) point to the **same** repository. All **48 Godot-relevant skills** are installed project-locally in `.agents/skills/` with `AGENTS.md`, `CLAUDE.md`, and `GEMINI.md` configured; the remaining 35 skills target non-Godot engines. `npx skills add` was not run globally (headless remote host policy) and `claude` CLI is not installed on this VM.
- The prebuilt MIT Rocketbox GLB roster has 8 unique female + 12 unique male avatars (`c17`/`c19` updated to male profiles so all 20 faces are unique and gender-matched). Traditional Kerala saree/mundu meshes can be added in a future Blender 4.2+ / `MPFB2` pass.
- Daily-life clips not native to Rocketbox (`sit`, `sleep`, `eat`, `cook`, `clean`, `hug`, `sad`, `cry`) are driven by procedural skeleton-space bone poses on top of the real skinned rig.
- Offline Malayalam voice uses `espeak-ng` (`dra/ml`) with warm broadcast EQ; studio voice recordings can be swapped in anytime.
- `frame_stats.gd` was profiled on the VM renderer; real mid-range Android GPU FPS (30–60 FPS target) must be benchmarked on physical hardware.
