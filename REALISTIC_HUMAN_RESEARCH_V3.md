# Realistic Human Character & Natural Animation Research Report — v3.0

**Project:** കണ്ണാടി വീട് (*Kannaadi Veedu*)  
**Engine:** Godot `4.7.2-stable` (`gl_compatibility` / OpenGL ES 3.0 for Android ARM64 & ARMv7)  
**Goal:** Replace the procedural v2.x low-poly cartoon humanoid with 20 genuinely unique, rigged, realistic adult human contestants with natural motion-captured animations, 52 ARKit facial blendshapes, eye contact, Malayalam lip-sync, and Android optimization.

---

## 1. Requested GitHub Repositories — Audit & Integration Decision

| Repository | License | Latest Activity | Godot 4.7 Compat | Decision | Reason |
|---|---|---|---|---|---|
| [`memoriesrohit/avatar-studio`](https://github.com/memoriesrohit/avatar-studio) | **MIT License** (code) + **MIT License** (characters via Microsoft Rocketbox) | Active (`2026-11-06`) | **Direct `.glb` import — verified in Godot 4.7.2** | **INTEGRATED (Core Character Library)** | Ships **20 unique rigged realistic adult human GLBs** (8 women, 12 men), 80 Mixamo-named bones including **30 finger bones + eye bones**, **52 Apple ARKit facial blendshapes**, **4 swappable outfits** (`formal`, `original`, `shirt`, `tee`), PBR color/normal/roughness maps, and **13 male + 13 female motion-captured clips**. Optimized via `scripts/tools/optimize_avatar_glbs.py` from `251.89 MB` → `80.74 MB` (`67.9%` smaller, 512px WebP + animation deduplication). |
| [`microsoft/Microsoft-Rocketbox`](https://github.com/microsoft/Microsoft-Rocketbox) | **MIT License** (`© 2020 Microsoft`) | Archived stable (`2022-10-02`) | Raw `.fbx` uses `Bip01` 81-bone Z-up + 175 raw shapes (needs Blender 4.2+ conversion) | **INTEGRATED via Avatar Studio GLBs** | Legal source of all 20 unique characters and motion-capture animations. Direct raw FBX import (`Female_Adult_04_facial.fbx`) was tested in Godot 4.7.2 and confirmed `Bip01` / Z-up / 175-shape mismatch, so pre-converted `mixamorig:` GLBs from `avatar-studio` were used cleanly. |
| [`ItsAshn/godot-motion-matching`](https://github.com/ItsAshn/godot-motion-matching) | **MIT License** (`© 2026 ItsAshn`) | Active (`2026-11-10`) | **Pure GDScript for Godot 4.7** | **INTEGRATED (`mm_ik.gd` + design patterns)** | Adopted its analytic two-bone IK solver (`scripts/characters/mm_ik.gd`) and `SkeletonModifier3D` post-animation evaluation pattern inside `RealisticSkeletonModifier.gd` for foot-contact grounding, layered daily-life bone poses, and smooth transitions without plugin editor bloat. |
| [`makehumancommunity/mpfb2`](https://github.com/makehumancommunity/mpfb2) | Code: **GPL-3.0**; Assets: **CC0 1.0** | Very active (`2026-12-29`) | Requires **Blender 4.2+** addon (not installed; VM apt only offers Blender 4.0.2) | **Evaluated — Deferred** | Excellent CC0 generator for future custom South Asian character sculpting (especially additional female avatars such as a mature Kerala mother figure for `c10`), but requires Blender 4.2+ desktop workflow and asset pack downloads beyond the mobile build scope here. |
| [`s0ck3t/VideoIntoBlenderModel`](https://github.com/s0ck3t/VideoIntoBlenderModel) | **Apache-2.0** | Active (`2026-11-03`) | Outputs `.glb` (61 bones + 52 ARKit); requires Python ML + MediaPipe + Blender 4.2+ | **Evaluated — Deferred** | Legitimately commercial-free monocular video→animation tool for creating future custom Malayalam acting clips (e.g., cooking sadya, traditional gestures), not required for runtime gameplay since Rocketbox provides 13 clean mocap clips. |
| [`SifuInTheShell/GodotAnimGenerator`](https://github.com/SifuInTheShell/GodotAnimGenerator) | **None declared (`null`)** + Meta Llama 3 gated weights | Active (`2026-08-31`) | Editor plugin for Godot 4.7 | **NOT Integrated** | Missing explicit repository license and requires ~16 GB VRAM / gated Hugging Face Meta Llama 3 text-encoder weights — unsuitable for offline Android shipping. |

---

## 2. Why the Previous Characters Looked Low-Poly Cartoon

Inspection of v2.x `scripts/characters/HumanoidBuilder.gd` and `HumanoidAnimator.gd`:
1. Bodies were built procedurally via low-resolution `SurfaceTool` tube lofts + `SphereMesh` / `CylinderMesh` / `BoxMesh` primitives — no human facial topology, no sculpted eyelids/nostrils/lips/ears, no fabric folds, no real hands or individual fingers.
2. Skin was a flat tinted `StandardMaterial3D` with a repeating noise dot normal map, lacking photographic subsurface/pore shading, painted brows/lashes, or cornea gloss.
3. Animations rotated ~12 disconnected pivot `Node3D`s with sine waves instead of skinned motion-captured bone curves.
4. Facial movement relied on shifting a primitive jaw box vertically instead of 52 Apple ARKit facial blendshapes.

---

## 3. What Was Actually Integrated in v3.0

- **20 Unique Realistic Adult Humans** (`assets/characters/avatars/*.glb`, MIT License):
  - **8 unique women** (`priya_casual`, `aisha_formal`, `mia_smart`, `mei_casual`, `sophia_formal`, `olivia_smart`, `emma_casual`, `hannah_casual`)
  - **12 unique men** (`arjun_smart`, `marcus_formal`, `carlos_casual`, `james_formal`, `andre_casual`, `daniel_formal`, `leo_smart`, `luca_smart`, `ryan_smart`, `kenji_formal`, `noah_smart`, `ethan_casual`)
  - Notice: to guarantee **20 genuinely unique faces with zero duplication and 100% gender-accurate voices/rigging**, slots `c17` and `c19` were cast as male contestants (`കാർത്തിക് ഉണ്ണി` and `ഗൗതം ശങ്കർ`) matching the 8 female + 12 male Rocketbox GLB roster. (Path to add 2+ extra female models via Blender 4.2+ + `rb_build.py` or `MPFB2` is documented below.)
- **GLB Optimization Pipeline** (`scripts/tools/optimize_avatar_glbs.py`):
  - Deduplicated animations across 18 of 20 GLBs (kept full 13 mocap clips only in `arjun_smart.glb` [male base] and `sophia_formal.glb` [female base], shared at runtime via Godot `AnimationLibrary` cache).
  - Resized embedded `2048×2048` WebP maps to mobile-optimal **`512×512`** (`head`/`opacity` Q82, `body`/`outfit` Q76, `rough` Q68) — **16× less GPU VRAM** on Android!
  - Rebuilt compact 4-byte-aligned glTF 2.0 binary chunks: **`251.89 MB → 80.74 MB` (`67.9%` smaller)**.
- **Animation State Machine (`HumanoidAnimator.gd` v3.0 + `RealisticSkeletonModifier.gd`)**:
  - 13 real motion-captured clips (`Idle`, `Walk`, `Wave`, `Talk`, `Confident`, `Argue`, `Cheer`, `Laugh`, `Drink`, `Clap`, `Think`, `Shrug`, `Phone`) with female performer mocap for women and male performer mocap for men + smooth cross-fade blending.
  - Layered `SkeletonModifier3D` daily-life & social states (`walk_slow`, `walk_fast`, `run` lean, `sit`, `sleep`/`lie`, `eat`, `cook`, `wash`, `clean`, `read`, `exercise`, `hug`, `listen`, `sad`, `cry`).
  - **Foot-contact grounding check** preventing floating/sinking ankles during standing/walking.
  - **52-ARKit facial expression recipes** (`calm`, `happy`, `smile`, `laugh`, `excited`, `confident`, `serious`, `surprised`, `angry`, `jealous`, `sad`, `hurt`, `anxious`, `listening`, `wink`).
  - **Natural blinking** + **eye-bone contact tracking & micro-saccades** (`mixamorig:LeftEye` / `RightEye`).
  - **Malayalam audio-driven lip-sync** reading live `Voice` bus amplitude (`AudioManager.get_voice_energy()`) + deterministic Malayalam vowel/bilabial viseme shaping (`അ/ആ`, `ഇ/ഈ/എ/ഏ`, `ഉ/ഊ`, `ഒ/ഓ`, `മ/പ/ബ`) — **no random mouth flapping**.
  - **Distance-based animation LOD** (`< 9m` full 60Hz facial+IK+mocap, `9–19m` mid, `> 19m` paused facial updates).
- **Character Creator v3.0 (`CharacterCreator.gd`)**:
  - Live realistic 3D turntable preview with balanced 3-point studio lighting.
  - Pick from all 20 unique realistic faces (gender-filtered), 4 swappable outfits (`formal`, `original`, `shirt`, `tee`), trouser color (`black`/`blue`), 9 fabric-preserving tint swatches, height, live facial expressions, and live mocap poses.

---

## 4. Honest Limitations & Remaining Work

- **Cultural wardrobe & demographics**: Microsoft Rocketbox provides realistic Western/international adult faces and smart/casual/formal outfits — it does **not** include traditional Kerala saree/mundu cloth-simulated meshes or an elderly Kerala grandmother model for `c10` (`ലക്ഷ്മി അമ്മ`). Future updates using `MPFB2` + Blender 4.2+ can replace specific models with custom South Asian sculpts & garments.
- **Sitting/eating/cooking animations**: Rocketbox ships 13 native mocap clips (`Idle`, `Walk`, `Wave`, `Talk`, `Confident`, `Argue`, `Cheer`, `Laugh`, `Drink`, `Clap`, `Think`, `Shrug`, `Phone`). States such as `sit`, `sleep`, `eat`, `cook`, `wash`, `clean`, `read`, `exercise`, `hug`, `sad`, `cry` are layered procedurally via `SkeletonModifier3D` on top of the real skinned skeleton.
- **Physical Android GPU FPS**: Must be benchmarked on target mid-range Android hardware (VM renders via CPU `llvmpipe`).
- **License notices stored in-repo**: `assets/licenses/third_party/AVATAR_STUDIO_MIT.txt`, `MICROSOFT_ROCKETBOX_MIT.txt`, `GODOT_MOTION_MATCHING_MIT.txt`.
