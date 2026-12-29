# Upgrade Research — കണ്ണാടി വീട് v2.0.0

Date: 2026-12-29

## 1. Official Documentation Reviewed
- **Godot 4.7 `StandardMaterial3D` & `BaseMaterial3D`**: https://docs.godotengine.org/en/4.7/tutorials/3d/standard_material_3d.html
  - Confirmed PBR albedo + normal + roughness map pipeline works smoothly under `gl_compatibility` (OpenGL ES 3.0). Avoided forward-plus-only subsurface scattering shaders that stall on mid-range Android GPUs; simulated warm natural skin scattering using subtle `rim` + soft roughness (`0.60–0.66`) + procedural skin-blush/pore albedo & normal maps.
- **Godot 4.7 GPU Optimization Guide**: https://docs.godotengine.org/en/4.7/tutorials/performance/gpu_optimization.html
  - Confirmed OpenGL ES 3.0 benefits massively from **shared materials/textures**, low real-time light counts (`≤4 OmniLight3D`), simple blob/contact shadows for NPCs, and avoiding expensive screen-space passes.
- **Android OpenGL ES Documentation**: https://developer.android.com/develop/ui/views/graphics/opengl/about-opengl
  - Confirmed `gl_compatibility` (OpenGL ES 3.0) maximizes compatibility across both `armeabi-v7a` and `arm64-v8a` Android 7.0–16 devices.
- **Godot 4.7 Inverse Kinematics & Animation**: https://docs.godotengine.org/en/4.7/classes/class_basematerial3d.html and Godot 4.6/4.7 animation notes (`SkeletonIK3D` / FABRIK notes). Because our character rig uses lightweight hierarchical `Node3D` limb pivots for 20 simultaneous NPCs on mobile GLES3, procedural analytic joint posing with foot-plant compensation gives **zero skeletal-skinning CPU bottlenecks** while preserving grounded feet and smooth 16-state blending.

## 2. GitHub Repositories & Skills Reviewed
- **`gamedev-skills/awesome-gamedev-agent-skills`** (Apache-2.0, 19.2k★)
  - **`disciplines/audio-design`**: Adopted bus architecture + **automatic Music Ducking** under Malayalam voice lines (smooth `-10 dB` dip during speech/announcements).
  - **`disciplines/game-visuals`**: Applied warm key / cool sky fill contrast, contact shadow discs grounding all characters, balanced exposure, and varied material roughness (glossy marble vs matte rug vs satin skin vs metallic brass).
  - **`disciplines/game-feel`**: Added subtle camera FOV boost when running, soft UI transitions, toast slide-ins, and task hit/miss feedback.
  - **`disciplines/performance-optimization`**: Applied shared texture/material caching, bounded AI tick rates by distance to player, and clean particle-free mobile shader design.
- **`themarco/godot-game-skills`** (MIT)
  - Retained `godot-game-verification` strict pass gates (exit 0 + zero `SCRIPT ERROR` / `ERROR:` + non-empty assertions).
- **`setcodes/gamedev-skills`** (MIT)
  - Maintained modular data-driven upgrades and verified gameplay state transitions.
- **Additional Repos Inspected (Not Adopted)**:
  - `Khyretos/godot-4-character-creator` (MIT, last updated 2024-09): Basic editor prototype, no South Indian garments or Malayalam UI.
  - `vikram3/Godot4CharacterCreator` (MIT, 2023-10): Relies on external MakeHuman bundles; incompatible with offline lean mobile APK constraints.
  - `storyflow-editor/storyflow-millhaven-godot` (NOASSERTION license, 2026-08): Visual novel plugin; unnecessary dependency since our `DialogueEngine` already ties tightly into memory, relationships, and voice playback.

## 3. Asset & Texture Strategy (100% Offline, Legal & Lightweight)
- **Procedural High-Craft PBR Texture Suite** (generated via Python `PIL` at `256–512 px` with matching **normal & roughness maps**):
  - Skin micro-pore/warm blush albedo + subtle skin normal map (removes plastic flat shading!)
  - Kasavu cotton-gold border fabric, woven linen, denim twill, silk sheen, and rug medallion textures
  - Rich warm veined marble + normal map, Kerala teakwood planks + normal map, granite kitchen counter, aqua bathroom mosaic + grout normal, lush garden lawn, decorative wall plaster
  - Painted Kerala landscape art canvas texture for bedroom/living wall frames!
- **Sculpted Lofted `ArrayMesh` Human Anatomy (`SurfaceTool`)**:
  - Replaced plain cylinders on torso/limbs/head with smoothly tapered, anatomically proportioned cross-sections (trapezius, chest, waist, hips, sculpted thighs/calves, rounded forearms, sculpted nose bridge, jawline, ears, curved hair volume) + grounded contact shadow disc!
- **Enhanced Offline Malayalam Voice & SFX Suite (`ffmpeg` warm broadcast EQ)**:
  - Reuses all 3 music tracks & 10 core SFX from v1.0.0; adds **8 new SFX** + **14 new Malayalam emotion/host voice clips** (40+ total!) processed with gentle `ffmpeg` warm low-mid EQ + high-shelf softening so voices sound significantly smoother and less harsh than raw `espeak-ng`.
