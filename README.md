# കണ്ണാടി വീട് (Kannaadi Veedu) v3.0.0 — Realistic 3D Malayalam Reality House

A realistic 3D third-person Malayalam reality-show simulation game built in **Godot 4.7.2-stable** (GDScript 2.0) for **Android Landscape (1280×720)**.

## 📥 Download & Install APK — Version 3.0.0 (Recommended!)

- **Modern 64-bit Android (`arm64-v8a`, 92 MiB)**:  
  **[⬇️ Download `kannaadi-veedu-v3.0.0-arm64.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v3.0.0-arm64.apk)**  
  SHA-256: `3f775765c84407c446aa5f6871b1528c3cc1cac7f5e7e02c25e28f590b15fbac`
- **Older 32-bit Android (`armeabi-v7a`, 93 MiB)**:  
  **[⬇️ Download `kannaadi-veedu-v3.0.0-armv7.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v3.0.0-armv7.apk)**  
  SHA-256: `e2f701779dc2fc2804771d3120ac9fe28e9958fbb0baaa168642d6208f206ad9`

*(Previous `v2.0.0` and `v1.0.0` APKs remain preserved in `releases/` and their GitHub Releases.)*

- Supports **Android 7.0 – Android 16** (API 24 – API 36), `versionCode=4`, `versionName=3.0.0`
- Renderer: **OpenGL ES 3.0 (`gl_compatibility`)** — 16 KB page aligned & signed Release builds
- **100% offline** — zero ads, zero logins, zero paid external APIs required!

---

## ✨ What's New in Version 3.0.0
- **20 Unique Realistic Adult Human Contestants** (replacing all procedural cartoon characters!): Rigged **Microsoft Rocketbox** (`MIT License`, via `memoriesrohit/avatar-studio`) `.glb` characters — **8 unique women + 12 unique men**, 80 Mixamo-named bones, **30 finger bones**, **real eye bones**, **52 Apple ARKit facial blendshapes**, PBR color/normal/roughness maps, and **4 swappable outfits** (`formal`, `original`, `shirt`, `tee`) with fabric-preserving color tints.
- **Natural Motion-Captured Animation & Daily-Life State Machine** (`HumanoidAnimator.gd` v3.0 + `RealisticSkeletonModifier.gd` v3.1): **13 male + 13 female mocap clips** (`Idle`, `Walk`, `Wave`, `Talk`, `Confident`, `Argue`, `Cheer`, `Laugh`, `Drink`, `Clap`, `Think`, `Shrug`, `Phone`) + skeleton-space daily-life poses (`walk_slow`, `walk_fast`, `run`, `sit`, `sleep`, `lie`, `eat`, `cook`, `wash`, `clean`, `read`, `exercise`, `hug`, `listen`, `sad`, `cry`), foot-contact grounding, and distance-based animation LOD.
- **52-ARKit Facial Expressions, Eye Contact & Malayalam Lip-Sync**: Real-time expressions (`angry`, `sad`, `happy`, `laugh`, `excited`, `confident`, `jealous`, `hurt`, `anxious`, `listening`, `wink`), natural blinking, eye-bone contact tracking & micro-saccades, and **Malayalam audio-RMS + vowel-aware lip-sync**.
- **23 Verified CC0 Poly Haven House Assets**: Luxury leather sofas (`sofa_03`), round coffee table, dining table + 6 chairs, Kerala brass diya lanterns on pedestals, ceramic vase, wall clock, modern ceiling lamp, kitchen brass pot/kettle/wooden bowl, potted plants, confession armchair & vintage camera, nightstands, **6 PBR 1K texture sets**, and **sunset HDRI sky** (`bambanani_sunset_1k.hdr`).
- **Realistic 3D Character Creator**: Live turntable studio preview with all 20 unique faces, 4 swappable outfits, trouser colors, 9 fabric tint swatches, height, facial expressions, and mocap pose previews — **100% Malayalam UI**.
- **Android Mobile Optimization**: Deduplicated animations via shared Godot `AnimationLibrary`, stripped redundant non-head sparse morph targets, compressed textures to 512px Lossy WebP (**294 MB → 92 MiB signed APK!**).

---

## 📸 Demonstration Screenshots (v3.0.0 — Rendered in OpenGL ES 3.0)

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

| Main Menu | 3D Reality House Gameplay |
|---|---|
| ![Main Menu](tests/shots/MainMenu_v3.png) | ![GameWorld](tests/shots/GameWorld_v3.png) |

---

## 🧪 Verification & Reports
- Automated Test Suite (`res://tests/TestRunner.tscn`): **`399 passed, 0 failed`**.
- Docs: [REALISTIC_HUMAN_RESEARCH_V3.md](REALISTIC_HUMAN_RESEARCH_V3.md) · [BUG_REPORT.md](BUG_REPORT.md) · [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) · [assets/licenses/ASSET_MANIFEST.csv](assets/licenses/ASSET_MANIFEST.csv)
- Third-Party Licenses: `assets/licenses/CC0-1.0.txt`, `assets/licenses/third_party/MICROSOFT_ROCKETBOX_MIT.txt`, `AVATAR_STUDIO_MIT.txt`, `GODOT_MOTION_MATCHING_MIT.txt`.

## Honest Known Limitations
- The prebuilt MIT Rocketbox GLB roster has 8 unique female + 12 unique male avatars (`c17`/`c19` updated to male profiles so all 20 faces are unique and gender-matched). Traditional Kerala saree/mundu meshes can be added in a future Blender 4.2+ / `MPFB2` pass.
- Daily-life clips not native to Rocketbox (`sit`, `sleep`, `eat`, `cook`, `clean`, `hug`, `sad`, `cry`) are driven by procedural skeleton-space bone poses on top of the real skinned rig.
- Real mid-range Android GPU FPS (30–60 FPS target) must be benchmarked on physical hardware.
