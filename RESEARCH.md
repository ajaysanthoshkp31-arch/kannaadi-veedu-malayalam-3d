# Research Report — Kannaadi Veedu (കണ്ണാടി വീട്)

Date: 2026-12-29
Engine Selected: **Godot 4.7.2-stable** (GDScript 2.0)

## 1. Engine Selection Rationale
- **Godot 4.7.2-stable** (`4.7.2.stable.official.ed1daf0bf`) was selected after verifying:
  - Open-source MIT license, zero runtime royalties.
  - Native Android landscape export targeting **API 36** by default (matching `/opt/android-sdk/platforms/android-36`, `build-tools 35.0.0`, OpenJDK 21 preinstalled on VM).
  - 16 KB page-size support built in (since Godot 4.5).
  - Excellent HarfBuzz + ICU complex script shaping for **Malayalam Unicode** ligatures, chillu letters, and vowel signs.
  - Mobile renderer (`forward_mobile`) and Compatibility renderer (`gl_compatibility`) for broad mid-range Android support (30–60 FPS target).
  - Fast CLI headless execution (`--headless`) for automated GDScript test suites and `xvfb-run` + `--write-movie` for visual frame inspection on Linux without a GPU.

## 2. GitHub Skill Repositories Inspected

### A. `gamedev-skills/awesome-gamedev-agent-skills` (Apache-2.0, 19,198 stars)
Inspected directories: `skills/godot/`, `skills/disciplines/`, `skills/genres/`, `skills/workflows/`.
- **Adopted patterns**:
  - `godot/godot-3d-essentials`: Explicit `DirectionalLight3D` + single `WorldEnvironment` (no reliance on editor preview sun), Mobile/Compatibility renderer compatibility (avoiding SDFGI/SSIL/SSR/volumetric fog), `check_3d_scene.gd` validation concepts, and `xvfb-run --rendering-driver opengl3 --write-movie` visual verification.
  - `godot/godot-export`: Exact version-matched export templates under `~/.local/share/godot/export_templates/4.7.2.stable/`, CLI preset export, and `--export-pack` smoke testing.
  - `godot/godot-gdscript-headless-testing`: `SceneTree` test runner pattern returning `true` per test and exiting `quit(1 if failed > 0 else 0)` (never relying on bare `assert()` or Godot's exit code alone), explicit `--import` pass before tests, log scanning for `SCRIPT ERROR` / `ERROR:`.
  - `godot/godot-animation`: Single-owner property animation discipline, gameplay-state-driven locomotion blending, `Tween` for UI transitions.
  - `disciplines/camera-systems`: `SpringArm3D` rig separating look from collision, clamped pitch, frame-rate independent exponential smoothing (`1 - exp(-rate * dt)`).
  - `disciplines/save-systems`: Plain data serialization, integer `version` field, atomic temp-file + `.bak` backup write pattern, defensive load and fallback recovery.
  - `disciplines/dialogue-systems`: Data-driven JSON dialogue graph separated from GDScript logic, graph validation and choice gating.
  - `disciplines/ai-behavior-trees-utility-ai`: Utility scoring combined with personality weights, memory modifiers, and needs curves.
- **Rejected / not used**: C# (`godot-csharp`), 2D tilemaps (`godot-tilemap`), multiplayer (`godot-multiplayer`), Unity/Unreal/Bevy skills — outside scope and would risk the budget.

### B. `themarco/godot-game-skills` (MIT, 6 stars)
Inspected `skills/godot-dev-director`, `godot-game-verification`, `godot-performance-workflows`, `godot-procedural-worlds`.
- **Adopted patterns**:
  - `godot-game-verification`: Strict pass gate — exit code 0 + success marker + zero `SCRIPT ERROR` / parse / `ERROR:` lines + non-empty assertions.
  - `godot-performance-workflows`: Resource caching for repeated meshes/materials, bounded AI update scheduling, separating CPU simulation from rendering cost.
  - `godot-procedural-worlds`: Deterministic seeded placement with semantic IDs (never instance IDs or ephemeral node suffixes).
- **Rejected**: `godot-horror-pacing`, `godot-analog-presentation`, `godot-environment-wear` — genre-mismatched for a bright reality-show simulation.

### C. `setcodes/gamedev-skills` (MIT, 25 stars)
Inspected `skills/godot-gamedev` and `skills/game-designer`.
- **Adopted patterns**:
  - Preserve UID/resource references, define failure/migration behavior for saves, verify real gameplay state transitions rather than parse-only checks.
  - Ground every mechanic in meaningful player decisions, clear risks, and readable consequences (`GAME_DESIGN_DOCUMENT.md`).
- **Rejected**: `blender-game-assets` — Blender is not preinstalled in this environment; procedural `SurfaceTool` / articulated mesh generation + GLB import support is more reliable here.

## 3. Official Documentation Consulted
- **Godot 4.7 Docs** (`docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html`): Confirmed API 35/36, OpenJDK 17/21, ETC2/ASTC texture compression, and Gradle/preset export requirements.
- **Android Developer Docs** (`developer.android.com/games/engines/godot/godot-configure` & `godot-export`): Confirmed Android SDK setup, landscape orientation, and export template verification.
- **Google Fonts — Noto Sans Malayalam** (`github.com/notofonts/malayalam`, `github.com/google/fonts`, SIL OFL 1.1): Downloaded hinted static `NotoSansMalayalam-Regular.ttf`, `NotoSansMalayalam-Bold.ttf`, variable `NotoSansMalayalam.ttf`, and Latin fallback `NotoSans.ttf`.

## 4. Character & Audio Strategy
- **3D Characters**: Since external CC0 repositories do not provide 20 uniquely varied, rigged South Indian adults in matching style with facial expressions and traditional/modern Kerala attire, we build a high-craft **anatomical procedural 3D humanoid generator** (`HumanoidBuilder.gd`) using sculpted contoured geometry (`SphereMesh`/`CylinderMesh`/`CapsuleMesh`/`ArrayMesh` via `SurfaceTool`), realistic South Indian skin materials with subtle roughness variation, detailed eyes (sclera/iris/pupil/eyelids/brows), animated lips for lip-sync, sculpted nose/ears/jaw variants, 10 distinct hairstyles, 5 facial hair styles, 10 layered outfit styles (kurta, saree drape, churidar, shirt+trousers, blazer, hoodie+jeans, jacket, ethnic dress, polo+chinos, tee+jeans), proper articulated hands with fingers, grounded feet at `Y = 0`, and smooth procedural skeletal-hierarchy animation (`HumanoidAnimator.gd`).
- **Audio & Malayalam Voice**: Installing `espeak-ng` + `ffmpeg` for offline Malayalam voice synthesis (plus pure-Python procedural stereo synthesis for warm Kerala-inspired ambient house music, broadcast stingers, footsteps, doors, kitchen sizzle, pool splash, task chimes, nomination tension bed, eviction gong, and finale fanfare). Every spoken line is paired with synchronized Malayalam subtitles and distinct contestant voice pitch/speed profiles. If audio synthesis fails or is unavailable on any target, the game runs cleanly with zero errors.
