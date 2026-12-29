# കണ്ണാടി വീട് (Kannaadi Veedu) — Malayalam 3D Reality House

An original 3D third-person Malayalam reality-show simulation game built in **Godot 4.7.2-stable** (GDScript 2.0) for **Android Landscape (1280×720)**.

## 📥 Download & Install APK (Android)

- **Recommended (Modern 64-bit Android phones, `arm64-v8a`)**:  
  **[⬇️ Download `kannaadi-veedu-v1.0.0-arm64.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v1.0.0-arm64.apk)**
- **Older 32-bit Android phones (`armeabi-v7a`)**:  
  **[⬇️ Download `kannaadi-veedu-v1.0.0-armv7.apk`](https://github.com/ajaysanthoshkp31-arch/kannaadi-veedu-malayalam-3d/raw/main/releases/kannaadi-veedu-v1.0.0-armv7.apk)**

- Supports **Android 7.0 – Android 16** (API 24 – API 36)
- Renderer: **OpenGL ES 3.0 (`gl_compatibility`)** for smooth 30–60 FPS on mid-range phones
- **100% offline** — no internet, no accounts, no ads, no external APIs required!
- 16 KB memory page aligned & signed Release APKs (`in.kannaadiveedu.realityhouse`)

### Quick Install Steps
1. Tap the download link above on your Android phone.
2. Open `kannaadi-veedu-v1.0.0.apk`.
3. If prompted, enable **Allow from this source / Install unknown apps**.
4. Tap **Install**, then launch **കണ്ണാടി വീട്** in landscape mode!

---

## 📸 Screenshots

| Main Menu | Character Creator |
|---|---|
| ![Main Menu](tests/shots/MainMenu.png) | ![Character Creator](tests/shots/CharacterCreator_final.png) |

| 3D Reality House Gameplay | Day 10 Grand Finale |
|---|---|
| ![Gameplay](tests/shots/GameWorld_final.png) | ![Grand Finale](tests/shots/Finale_final.png) |

---

## ✨ Key Features
- **100% Colloquial Malayalam UI, Subtitles, Dialogue & Voice Synthesis** (Noto Sans Malayalam + offline `espeak-ng` Malayalam clips).
- **20 Unique Adult Contestants** (1 customizable player + 19 autonomous AI housemates), each with distinct face shape, skin tone, hair, build, outfit, walk style, voice pitch, 14-trait personality, and 9 skills.
- **13-Location 3D Reality House**: Living room, Kitchen, Dining, Bedroom A, Bedroom B, Bathroom, Garden, Swimming Pool (animated wave shader), Activity Area, Confession Room, Main Entrance, Nomination Area, Elimination Stage.
- **Persistent 6-Category Memory & 20×20 Relationship Matrix** surviving across all 10 days and save/load.
- **Deterministic Participant-Vote Evictions**: Zero randomness, zero hidden player protection, transparent tie-break vote round, player **can** be eliminated.
- **3 Playable Tasks**: Memory Pattern Grid (`ഓർമ്മ പരീക്ഷ`), Balance Endurance (`തുലന പോരാട്ടം`), and House Observation Quiz (`സൂക്ഷ്മത പരീക്ഷ`).
- **Crash-Safe Atomic Versioned Save/Load** with `.bak` corruption recovery.

## 🧪 Automated Testing
Run the 211-assertion headless suite:
```bash
godot --headless --path . res://tests/TestRunner.tscn
```
Result: **`211 passed, 0 failed`**.

## 📚 Documentation
- [GAME_DESIGN_DOCUMENT.md](GAME_DESIGN_DOCUMENT.md)
- [RESEARCH.md](RESEARCH.md)
- [AGENTS.md](AGENTS.md)
- [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md)
- [BUG_REPORT.md](BUG_REPORT.md)
- [ANDROID_BUILD.md](ANDROID_BUILD.md)
