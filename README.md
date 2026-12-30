# കണ്ണാടി വീട് (Kannaadi Veedu) v5.1.0 — Deep QA, Collision & Lag Optimization Edition

A realistic 3D third-person Malayalam reality-show simulation game built in **Godot 4.7.2-stable** (GDScript 2.0) for **Android Landscape (1280×720)**.

## 📥 Download & Install APK — Version 5.1.0 (Recommended!)

- **Modern 64-bit Android (`arm64-v8a`, 91.8 MiB / `96,220,027` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v5.1.0-arm64.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v5.1.0-arm64.apk)**  
  SHA-256: `b67e6730aa817b9d10d0a70d1026f92b7713116eced07939e21f7a5adbb3e92d`
- **Older 32-bit Android (`armeabi-v7a`, 93.1 MiB / `97,653,631` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v5.1.0-armv7.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v5.1.0-armv7.apk)**  
  SHA-256: `6c914d300d94d30d7dfadc1a1b20598ff7684e76a25fcf3ef5299e668f2c8417`

*(Previous `v5.0.0`, `v4.1.0`, `v4.0.0`, `v3.0.0`, `v2.0.0`, and `v1.0.0` APKs remain preserved untouched in `releases/` and their GitHub Releases.)*

- Supports **Android 7.0 – Android 16** (API 24 – API 36), `versionCode=8`, `versionName=5.1.0`
- Renderer: **OpenGL ES 3.0 (`gl_compatibility`)** — 16 KB page aligned (`zipalign -P 16`) & signed Release builds (`CN=Kannaadi Veedu, L=Kochi, ST=Kerala, C=IN`)
- **100% offline** — zero ads, zero logins, zero paid external APIs required!
- `.agents/` dev skills excluded (`0` entries inside APKs); **`45` compiled Beehave `.gdc` plugin scripts** bundled cleanly!

---

## ✨ What's New in Version 5.1.0 (Deep QA, Glitch & Lag Fix Pass)
- **Fixed `KV-511` (`addons/beehave/debug/global_debugger.gd`)**: Guarded `EngineDebugger.register_message_capture("beehave", ...)` with `EngineDebugger.is_active()` — eliminated `ERROR: Capture not registered: 'beehave'` on every scene exit.
- **Fixed `KV-512` (Pool Collision & Kitchen/Arena Waypoints)**: Added solid invisible `PoolWaterBoundary` collision box so neither player nor NPCs can walk on/through pool water; shifted `kitchen` waypoints clear of the new kitchen island/stools and cleared `pool`, `activity_area`, and `living_room` waypoints.
- **Fixed `KV-513` (Eliminated NPC Ghost Collisions)**: Added `NPCController.set_eliminated()` disabling `_col_shape`, moving evicted NPCs clear of play, and calling `set_physics_process(false)`.
- **Fixed `KV-514` (Anti-Stuck Navigation Recovery)**: Raised stuck detection threshold (`0.35 * delta`), added alternating left/right `_stuck_count` sidesteps, and safe waypoint recovery after 3 retries.
- **Fixed `KV-515` (Android Lag & Hot-Loop Optimization)**:
  - Cached `_bal_last_in_green` in `TaskOverlay.gd` (eliminates per-frame `add_theme_color_override()` UI dirty rebuilds during Balance task).
  - Throttled nameplate visibility scans to `10 Hz` in `GameWorld.gd` and `RelationshipSystem.get_emotion()` lookups to `2 Hz` in `NPCController.gd`.
  - Cached `StandardMaterial3D` instances in `HouseBuilder._make_mat()` and shared the emissive PTZ camera tally material.
  - Cached `_last_loc_id` in `PlayerController.gd` (only fires `GameState.set_location` on actual room changes) and gated `CharacterCreator` key-light shadow on `graphics_quality != "low"`.
- **Mitigated `KV-516` (`AudioManager.gd`)**: Added `_exit_tree()` stopping players and clearing cached streams cleanly.
- **Preserved All v5.0.0 Features**: Beehave `v2.9.3`, enclosed `4.15 m` studio house, PTZ cameras, overhead lounge ring, kitchen island & pendants, colorful bedroom lockers, green-turf task arena, arched golden Confession Room, 5-mode Director Camera, circular `MiniMapRadar.gd`, Today's Tasks checklist, Scenarios 1 & 4, 20 unique Rocketbox human avatars, 52 ARKit blendshapes & Malayalam lip-sync, 23 CC0 Poly Haven assets, 10-day season, and deterministic participant-vote eviction.

---

## 📸 v5.1.0 & v5.0.0 Room Verification Screenshots (OpenGL ES 3.0)

| Main Menu v5 | 3D Reality House Gameplay v5 |
|---|---|
| ![Main Menu v5](tests/shots/MainMenu_v5.png) | ![GameWorld v5](tests/shots/GameWorld_v5.png) |

| Confession Room Arch (v5.1) | Kitchen Island — Fixed Spawn (v5.1) |
|---|---|
| ![Confession v51](tests/shots/Room_Confession_v51.png) | ![Kitchen v51](tests/shots/Room_Kitchen_v51.png) |

| Pool Deck & Water Boundary (v5.1) | Circular Task Arena (v5.1) |
|---|---|
| ![Pool v51](tests/shots/Room_Pool_v51.png) | ![Arena v51](tests/shots/Room_Arena_v51.png) |

---

## 🧪 Verification & Reports
- Automated Test Suite (`res://tests/TestRunner.tscn`): **`453 passed, 0 failed`** (up from `446/446` in v5.0.0, `432/432` in v4.1.0, `407/407` in v4.0.0, `399/399` in v3.0.0).
- Multi-Aspect UI Layout Suite (`res://tests/test_ui_layout.gd`): **`24 visible buttons checked across 3 sizes (1280×720, 1600×720, 1280×960), 0 failed`**.
- Project Hygiene (`check_godot_project.py`): **`0 errors, 0 warnings in 866 files checked`**.
- Script & Audio Checks: `check_scripts_compile.gd` **`79 checked, 0 broken`** · `check_audio_buses.gd` **`Master/Music/Voice/SFX, 0 unknown`**.
- Frame-Time Audit (`frame_stats.gd`, 120 frames, 33.33 ms budget): **`avg=1.397 ms, p95=2.100 ms, p99=2.389 ms, max=2.912 ms, 0/120 over budget`**.
- APK Verification: Both `arm64-v8a` and `armeabi-v7a` verified with `apksigner verify`, `zipalign -c -P 16 4`, **`45` compiled Beehave `.gdc` files**, **`20` avatars**, **`16` CC0 glTF props**, Malayalam fonts, and **`0` `.agents/` files**.
- Docs: [UPGRADE_PACK_AUDIT_V5.md](UPGRADE_PACK_AUDIT_V5.md) · [AGENTS.md](AGENTS.md) · [CLAUDE.md](CLAUDE.md) · [GEMINI.md](GEMINI.md) · [BUG_REPORT.md](BUG_REPORT.md) · [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) · [assets/licenses/ASSET_MANIFEST.csv](assets/licenses/ASSET_MANIFEST.csv)
- Third-Party Licenses: `assets/licenses/CC0-1.0.txt`, `assets/licenses/third_party/BEEHAVE_MIT.txt`, `MICROSOFT_ROCKETBOX_MIT.txt`, `AVATAR_STUDIO_MIT.txt`, `GODOT_MOTION_MATCHING_MIT.txt`, `AWESOME_GAMEDEV_SKILLS_APACHE2.txt`.

## Honest Known Limitations
- Godot 4.7's dummy headless audio driver logs 2 `.ogg` mixer-thread exit messages (`ambient_house.ogg`, `host_welcome.ogg`) during synchronous `--quit-after` shutdown even with `AudioManager._exit_tree()` stopping/clearing streams.
- **Unreal-only Track B repos** from the Upgrade Pack remain documented only (`GASPALS`, `Audio2Face-3D`, `MetaHuman`, etc.); `limboai` skipped per the pack's rule to pick one BT plugin.
- `frame_stats.gd` was profiled on the VM renderer; real mid-range Android GPU FPS (30–60 FPS target) and a 30-minute soak test should be benchmarked on physical hardware.
