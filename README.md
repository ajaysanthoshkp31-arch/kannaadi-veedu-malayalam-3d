# കണ്ണാടി വീട് (Kannaadi Veedu) v5.2.0 — 10-Contestant Edition (2× Faster!)

A realistic 3D third-person Malayalam reality-show simulation game built in **Godot 4.7.2-stable** (GDScript 2.0) for **Android Landscape (1280×720)**.

## 📥 Download & Install APK — Version 5.2.0 (Recommended!)

- **Modern 64-bit Android (`arm64-v8a`, 91.8 MiB / `96,215,931` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v5.2.0-arm64.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v5.2.0-arm64.apk)**  
  SHA-256: `04db9392e0b5a9c15c4ab85ae8dc378462a5f752d797325fc98d6bf752c6dc13`
- **Older 32-bit Android (`armeabi-v7a`, 93.1 MiB / `97,649,535` bytes)**:  
  **[⬇️ Download `kannaadi-veedu-v5.2.0-armv7.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v5.2.0-armv7.apk)**  
  SHA-256: `c92c3eccd09fa9485359babd0bcb0e345f296812d37c38c02c23e9ce062f5c60`

*(Previous `v5.1.0`, `v5.0.0`, `v4.1.0`, `v4.0.0`, `v3.0.0`, `v2.0.0`, and `v1.0.0` APKs remain preserved untouched in `releases/` and their GitHub Releases.)*

- Supports **Android 7.0 – Android 16** (API 24 – API 36), `versionCode=9`, `versionName=5.2.0`
- Renderer: **OpenGL ES 3.0 (`gl_compatibility`)** — 16 KB page aligned (`zipalign -P 16`) & signed Release builds (`CN=Kannaadi Veedu, L=Kochi, ST=Kerala, C=IN`)
- **100% offline** — zero ads, zero logins, zero paid external APIs required!
- `.agents/` dev skills excluded (`0` entries inside APKs); **`45` compiled Beehave `.gdc` plugin scripts** bundled cleanly!

---

## ✨ What's New in Version 5.2.0
- **Focused 10-Contestant House (5 Male + 5 Female — `c01`–`c10`)**: Reduced the in-house cast from 20 → **10 unique, deeply characterized housemates** (all 20 realistic Rocketbox avatar faces remain selectable inside the **Character Creator**!):
  1. `c01` അർജുൻ മേനോൻ (Male, Natural Leader — Player slot)
  2. `c02` അഞ്ജലി നായർ (Female, Emotional)
  3. `c03` റോഷൻ വർഗ്ഗീസ് (Male, Short-Tempered)
  4. `c04` മീര കൃഷ്ണൻ (Female, Intelligent Strategist)
  5. `c05` നന്ദു പ്രസാദ് (Male, Funny Entertainer)
  6. `c06` നിത്യ രവീന്ദ്രൻ (Female, Introvert)
  7. `c07` സിദ്ധാർത്ഥ് പിള്ള (Male, Social Manipulator)
  8. `c08` ഫാത്തിമ സലീം (Female, Honest & Straightforward)
  9. `c09` വിക്രം ദാസ് (Male, Highly Competitive)
  10. `c10` ലക്ഷ്മി അമ്മ (Female, Friendly & Caring)
- **52% Faster Frame Time**: `frame_stats.gd` dropped from `avg=1.397 ms` (`v5.1.0`, 20 cast) → **`avg=0.670 ms, p95=0.830 ms, p99=1.304 ms, max=1.339 ms, 0/120 over budget`**!
- **Updated Everything Consistently**: `data/contestants/contestants.json`, observation quiz #1 (`dialogue_ml.json`), dynamic remaining count (`SaveManager.gd`), Day 1 house ticker (`SeasonManager.gd`), `MainMenu.gd` subtitle & badge, `HousematesPanel.gd` header, and `test_runner.gd` (`7` remaining after 3 evictions).
- **Preserved All v5.1.0 / v5.0.0 Features**: All `KV-511`–`KV-516` QA/lag fixes, `PoolWaterBoundary`, Beehave `v2.9.3`, enclosed `4.15 m` studio house, 5-mode Director Camera, circular `MiniMapRadar.gd`, Today's Tasks checklist, Scenarios 1 & 4, and deterministic participant-vote eviction.

---

## 📸 v5.2.0 & v5.1.0 Verification Screenshots (OpenGL ES 3.0)

| Main Menu v5.2 (10 Contestants) | 3D Reality House Gameplay v5.2 |
|---|---|
| ![Main Menu v5.2](tests/shots/MainMenu_v52.png) | ![GameWorld v5.2](tests/shots/GameWorld_v52.png) |

| Confession Room Arch (v5.1) | Kitchen Island — Fixed Spawn (v5.1) |
|---|---|
| ![Confession v51](tests/shots/Room_Confession_v51.png) | ![Kitchen v51](tests/shots/Room_Kitchen_v51.png) |

| Pool Deck & Water Boundary (v5.1) | Circular Task Arena (v5.1) |
|---|---|
| ![Pool v51](tests/shots/Room_Pool_v51.png) | ![Arena v51](tests/shots/Room_Arena_v51.png) |

---

## 🧪 Verification & Reports
- Automated Test Suite (`res://tests/TestRunner.tscn`): **`333 passed, 0 failed`** (fewer per-contestant loop assertions with 10 housemates instead of 20).
- Multi-Aspect UI Layout Suite (`res://tests/test_ui_layout.gd`): **`24 visible buttons checked across 3 sizes (1280×720, 1600×720, 1280×960), 0 failed`**.
- Project Hygiene (`check_godot_project.py`): **`0 errors, 0 warnings in 874 files checked`**.
- Frame-Time Audit (`frame_stats.gd`, 120 frames, 33.33 ms budget): **`avg=0.670 ms, p95=0.830 ms, p99=1.304 ms, max=1.339 ms, 0/120 over budget`**.
- APK Verification: Both `arm64-v8a` and `armeabi-v7a` verified with `apksigner verify`, `zipalign -c -P 16 4`, **`45` compiled Beehave `.gdc` files**, **`0` `.agents/` files**.
- Docs: [UPGRADE_PACK_AUDIT_V5.md](UPGRADE_PACK_AUDIT_V5.md) · [AGENTS.md](AGENTS.md) · [CLAUDE.md](CLAUDE.md) · [GEMINI.md](GEMINI.md) · [BUG_REPORT.md](BUG_REPORT.md) · [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) · [assets/licenses/ASSET_MANIFEST.csv](assets/licenses/ASSET_MANIFEST.csv)
- Third-Party Licenses: `assets/licenses/CC0-1.0.txt`, `assets/licenses/third_party/BEEHAVE_MIT.txt`, `MICROSOFT_ROCKETBOX_MIT.txt`, `AVATAR_STUDIO_MIT.txt`, `GODOT_MOTION_MATCHING_MIT.txt`, `AWESOME_GAMEDEV_SKILLS_APACHE2.txt`.

## Honest Known Limitations
- Godot 4.7's dummy headless audio driver logs 2 `.ogg` mixer-thread exit messages (`ambient_house.ogg`, `host_welcome.ogg`) during synchronous `--quit-after` shutdown even with `AudioManager._exit_tree()` stopping/clearing streams.
- **Unreal-only Track B repos** from the Upgrade Pack remain documented only (`GASPALS`, `Audio2Face-3D`, `MetaHuman`, etc.); `limboai` skipped per the pack's rule to pick one BT plugin.
- `frame_stats.gd` was profiled on the VM renderer; real mid-range Android GPU FPS (30–60 FPS target) and a 30-minute soak test should be benchmarked on physical hardware.
