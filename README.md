# കണ്ണാടി വീട് (Kannaadi Veedu) v2.0.0 — Malayalam 3D Reality House

An upgraded 3D third-person Malayalam reality-show simulation game built in **Godot 4.7.2-stable** (GDScript 2.0) for **Android Landscape (1280×720)**.

## 📥 Download & Install APK — Version 2.0.0 (Recommended!)

- **Modern 64-bit Android (`arm64-v8a`, 29 MB)**:  
  **[⬇️ Download `kannaadi-veedu-v2.0.0-arm64.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v2.0.0-arm64.apk)**
- **Older 32-bit Android (`armeabi-v7a`, 31 MB)**:  
  **[⬇️ Download `kannaadi-veedu-v2.0.0-armv7.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v2.0.0-armv7.apk)**

*(Previous v1.0.0 APKs remain preserved in `releases/` and the `v1.0.0` GitHub Release.)*

- Supports **Android 7.0 – Android 16** (API 24 – API 36), `versionCode=2`, `versionName=2.0.0`
- Renderer: **OpenGL ES 3.0 (`gl_compatibility`)** — 16 KB page aligned & signed Release builds
- **100% offline** — zero ads, zero logins, zero paid external APIs required!

### Quick Install Steps
1. Tap the download link above on your Android phone (choose **arm64** for modern phones, **armv7** for older 32-bit phones).
2. Open the downloaded `.apk` file.
3. Enable **Allow from this source / Install unknown apps** if prompted.
4. Tap **Install** and launch **കണ്ണാടി വീട്** in landscape mode!

---

## ✨ What's New in Version 2.0.0
- **Character Realism Overhaul**: Lofted anatomical `SurfaceTool` meshes (contoured torso/waist/chest/limbs), PBR skin detail & normal maps, textured iris eyes, sculpted nose/lips/ears, age-aware hair silvering, grounded contact shadows, facial hair selector, and live pose previews (`നിൽക്കുക` / `സംസാരിക്കുക` / `ചിരി` / `സന്തോഷം`).
- **16 Expressive Animations**: `idle`, `walk`, `run`, `sit`, `sleep`, `eat`, `drink`, `talk`, `laugh`, `cry`, `argue`, `hug`, `wave`, `celebrate`, `sad`, `exercise`, `clean` + emotion-linked brows & lip-sync.
- **Upgraded 13-Location 3D House**: PBR normal-mapped marble & Kerala teak floors, granite counter, ornate lounge rug, framed Kerala backwater paintings, glowing side lamps & chandelier, 4-leg dining chairs, garden flowers/pavers, pool umbrella, and **10 interactive stations** (added Drink, Clean, Exercise).
- **Enhanced Android Controls**: Added dedicated **ഓടൂ** (`Run`) and **ഇരിക്കൂ/എഴുന്നേൽക്കൂ** (`Sit/Stand`) touch buttons + smooth FOV run boost + live Malayalam house feed ticker.
- **Deeper AI, Emotions & Memory**: Dynamic contestant emotion states, loyal ally defense reactions (`attacked_ally` memories), 14 autonomous activities, and **transparent Malayalam vote reasons** (`കാരണം: ...`) tied directly to memories & relationships.
- **Richer Malayalam Dialogue & Audio**: **14 interactions** (added `support`, `hug`, `secret`, `confront`), anti-repetition buffer, location remarks, **10-question** observation quiz, **58 offline audio files** (added 8 SFX + 14 warm-EQ Malayalam voice clips), and **automatic smooth Music Ducking** under voice playback.
- **Save System v2 & Day 9 Flow**: `SAVE_VERSION = 2` with automatic `v1 → v2` migration + Day 9 combined final competition & nomination.

---

## 📸 Screenshots (v2.0.0)

| Main Menu | Character Creator |
|---|---|
| ![Main Menu](tests/shots/MainMenu_v2b.png) | ![Character Creator](tests/shots/CharacterCreator_v2b.png) |

| 3D Reality House Gameplay | Day 10 Grand Finale |
|---|---|
| ![Gameplay](tests/shots/GameWorld_v2b.png) | ![Grand Finale](tests/shots/Finale_v2b.png) |

---

## 🧪 Verification
- Automated Test Suite (`res://tests/TestRunner.tscn`): **`263 passed, 0 failed`**.
- Docs: [EXISTING_GAME_AUDIT.md](EXISTING_GAME_AUDIT.md) · [UPGRADE_RESEARCH.md](UPGRADE_RESEARCH.md) · [BUG_REPORT.md](BUG_REPORT.md) · [GAME_DESIGN_DOCUMENT.md](GAME_DESIGN_DOCUMENT.md)
