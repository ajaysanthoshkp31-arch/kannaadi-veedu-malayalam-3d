# കണ്ണാടി വീട് (Kannaadi Veedu) v5.0.0 — Beehave + Director Camera & Studio House Edition

A realistic 3D third-person Malayalam reality-show simulation game built in **Godot 4.7.2-stable** (GDScript 2.0) for **Android Landscape (1280×720)**.

## 📥 Download & Install APK — Version 5.0.0 (Recommended!)

- **Modern 64-bit Android (`arm64-v8a`, 91.8 MiB / `96,220,027` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v5.0.0-arm64.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v5.0.0-arm64.apk)**  
  SHA-256: `2d305dfeef09a440a042273f0586efafc3c01fdfae5db17644fabac30ef27f82`
- **Older 32-bit Android (`armeabi-v7a`, 93.1 MiB / `97,653,631` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v5.0.0-armv7.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v5.0.0-armv7.apk)**  
  SHA-256: `85983180078a40e2b7baeeecdbcf6582569f23925eaa5d1462538acb3faf3dbb`

*(Previous `v4.1.0`, `v4.0.0`, `v3.0.0`, `v2.0.0`, and `v1.0.0` APKs remain preserved untouched in `releases/` and their GitHub Releases.)*

- Supports **Android 7.0 – Android 16** (API 24 – API 36), `versionCode=7`, `versionName=5.0.0`
- Renderer: **OpenGL ES 3.0 (`gl_compatibility`)** — 16 KB page aligned (`zipalign -P 16`) & signed Release builds (`CN=Kannaadi Veedu, L=Kochi, ST=Kerala, C=IN`)
- **100% offline** — zero ads, zero logins, zero paid external APIs required!
- `.agents/` dev skills excluded (`0` entries inside APKs); **`45` compiled Beehave `.gdc` plugin scripts** bundled cleanly!

---

## ✨ What's New in Version 5.0.0 (`Kannaadi_Veedu_Upgrade_Pack`)
- **Beehave `v2.9.3` Behavior Tree Plugin (`MIT`, `bitbrain/beehave`)**: Installed pure GDScript 2.0 addon in `addons/beehave/` (`BEEHAVE_MIT.txt`) and wired reactive priority trees (`ContestantBehaviorTree.gd`) on staggered mobile cadence (`TalkToPlayer → OverrideReaction → EmergencyNeed → NormalizedUtilityAI`). Fixed `KV-501` autoloads & headless debugger guard.
- **Enclosed Reality-TV Studio House (`HouseBuilder.gd` v5.0)**: Inspired by the Upgrade Pack moodboard — `4.15 m` enclosed walls, warm wood slats, glowing amber LED cove strips, teal/gold pillars, **wall-mounted discreet PTZ studio cameras** with tally lights, overhead **circular lounge cove ring & lighting truss**, mustard/teal accent poufs, **sage-green kitchen island + 3 stools + 3 warm pendant lamps**, **colorful bedroom lockers**, **circular green-turf task arena podium with red/blue modular blocks**, and **arched glowing Confession Room backdrop**.
- **Reality-TV Director Camera (`ThirdPersonCamera.gd` v5.0)**: 5 intentional TV-style framing modes (never first-person!): `തേർഡ്-പേഴ്സൺ` (Follow), `വൈഡ് ലൗഞ്ച്` (Wide Lounge), `ടു-ഷോട്ട്` (Two-Shot), `ഓവർ-ഷോൾഡർ` (Over-the-Shoulder), and `കൺഫെഷൻ` (Confession Close-Up).
- **Procedural Live `MiniMapRadar.gd` & Today's Tasks Card**: Circular top-right floor-plan radar with rooms, player heading marker, and active NPC dots (`10 Hz`), plus compact top-left daily checklist (`ഇന്നത്തെ ലക്ഷ്യങ്ങൾ`) updating live from gameplay events.
- **Clean Clutter-Free Nameplates**: Shows only the nearest contestant's floating nameplate by default, with a `പേരുകൾ` toggle to show all names.
- **Live Scenarios 1 & 4**:
  - **Scenario 1 (Enter the Lounge)**: 4 distinct contestants staged live (2 talking face-to-face behind coffee table, 1 listening nearby, 1 entering from the kitchen side).
  - **Scenario 4 (Confession Room)**: Switches smoothly to `CONFESSION` medium close-up and displays **real recorded memories** from `MemorySystem.get_recent_ml_summary()`.
- **Full Upgrade Pack Audit**: See [UPGRADE_PACK_AUDIT_V5.md](UPGRADE_PACK_AUDIT_V5.md) for the Track A vs Track B (Unreal-only) matrix and honest compatibility report.

---

## 📸 v5.0.0 Verification Screenshots (OpenGL ES 3.0)

| Main Menu v5.0 | 3D Reality House Gameplay v5.0 (Scenario 1, Radar & Director Cam) |
|---|---|
| ![Main Menu v5](tests/shots/MainMenu_v5.png) | ![GameWorld v5](tests/shots/GameWorld_v5.png) |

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
- Automated Test Suite (`res://tests/TestRunner.tscn`): **`446 passed, 0 failed`** (up from `432/432` in v4.1.0, `407/407` in v4.0.0, `399/399` in v3.0.0).
- Multi-Aspect UI Layout Suite (`res://tests/test_ui_layout.gd`): **`24 visible buttons checked across 3 sizes (1280×720, 1600×720, 1280×960), 0 failed`**.
- Project Hygiene (`check_godot_project.py`): **`0 errors, 0 warnings in 862 files checked`**.
- Frame-Time Audit (`frame_stats.gd`, 120 frames, 33.33 ms budget): **`avg=1.229 ms, p95=1.431 ms, p99=2.022 ms, max=2.190 ms, 0/120 over budget`**.
- APK Verification: Both `arm64-v8a` and `armeabi-v7a` verified with `apksigner verify`, `zipalign -c -P 16 4`, **`45` compiled Beehave `.gdc` files**, **`20` avatars**, **`16` CC0 glTF props**, Malayalam fonts, and **`0` `.agents/` files**.
- Docs: [UPGRADE_PACK_AUDIT_V5.md](UPGRADE_PACK_AUDIT_V5.md) · [AGENTS.md](AGENTS.md) · [CLAUDE.md](CLAUDE.md) · [GEMINI.md](GEMINI.md) · [REALISTIC_HUMAN_RESEARCH_V3.md](REALISTIC_HUMAN_RESEARCH_V3.md) · [BUG_REPORT.md](BUG_REPORT.md) · [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) · [assets/licenses/ASSET_MANIFEST.csv](assets/licenses/ASSET_MANIFEST.csv)
- Third-Party Licenses: `assets/licenses/CC0-1.0.txt`, `assets/licenses/third_party/BEEHAVE_MIT.txt`, `MICROSOFT_ROCKETBOX_MIT.txt`, `AVATAR_STUDIO_MIT.txt`, `GODOT_MOTION_MATCHING_MIT.txt`, `AWESOME_GAMEDEV_SKILLS_APACHE2.txt`.

## Honest Known Limitations
- **Unreal-only Track B repos** (`GASPALS`, `NVIDIA/Audio2Face-3D`, `Context-Aware-Npc-System`, `HAIPro`, `UE5-Interaction-System-CPP`, `Lyra`, `City Sample`, `MetaHuman`) cannot be dropped into Godot and were documented only (per the Upgrade Pack's own rule). `limboai` was intentionally skipped because the pack recommends choosing **one** BT plugin (`beehave` v2.9.3 MIT is pure GDScript and Android-safe).
- Generated concept images inside the Upgrade Pack are AI visual-direction references only — real-time OpenGL ES 3.0 on mid-range Android uses optimized PBR materials, 20 MIT Rocketbox avatars (8F + 12M), and lightweight studio lighting.
- `frame_stats.gd` was profiled on the VM renderer; real mid-range Android GPU FPS (30–60 FPS target) and 30-minute soak testing must be benchmarked on physical hardware.
