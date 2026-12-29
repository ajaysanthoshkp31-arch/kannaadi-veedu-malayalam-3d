# Android Build Guide — കണ്ണാടി വീട് (Kannaadi Veedu)

## Requirements
- Godot Engine **4.7.2-stable** with matching export templates installed at `~/.local/share/godot/export_templates/4.7.2.stable/`.
- OpenJDK 21 (`/usr/lib/jvm/java-21-openjdk-amd64`).
- Android SDK (`/opt/android-sdk`) with `platform-tools`, `build-tools;35.0.0`, and `platforms;android-36` (or `android-35`).
- Debug keystore (`~/.android/debug.keystore`) for debug APK export (auto-generated via `keytool` if missing).

## Build Command (CLI)
```bash
godot --headless --path /home/antigravity/kannaadi-veedu --import
godot --headless --path /home/antigravity/kannaadi-veedu --export-debug "Android" build/android/kannaadi-veedu-debug.apk
```

## Notes
- Target orientation: **Landscape only** (`sensorLandscape`).
- Package ID: `in.kannaadiveedu.realityhouse`.
- Renderer: **Mobile** (`forward_mobile`) with ETC2/ASTC texture compression enabled.
- Permissions: None required for offline gameplay (no internet dependency).
