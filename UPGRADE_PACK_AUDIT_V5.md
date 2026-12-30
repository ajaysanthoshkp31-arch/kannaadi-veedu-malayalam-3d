# Kannaadi Veedu v5.0.0 — Upgrade Pack Audit & Integration Report

Source inspected: `Kannaadi_Veedu_Upgrade_Pack_No_Current_Game_Images.zip` (16 files, including 3 AI-generated target design reference images, roadmaps, repository lists, scenario specs, and nested `GameDev-Agent-Skills-Installer.zip`).

> **Note on generated images**: `house_moodboard_generated.png`, `target_gameplay_visual_generated.png`, and `target_lounge_visual_generated.png` are **target design direction references only** — not screenshots of the existing game and not ready-made 3D assets.

## 1. Engine Decision (`ENGINE_DECISION.md`)
- Confirmed engine: **Godot 4.7.2-stable (GDScript 2.0)**, Renderer: **OpenGL ES 3.0 (`gl_compatibility`)**, Android Landscape (`1280×720`, `arm64-v8a` + `armeabi-v7a`).
- Decision: **Keep and upgrade Godot 4.7.2.** Do **NOT** mix Unreal Engine plugins into Godot. A separate UE5 prototype is documented as a future option only if approved.

## 2. Repository & Plugin Matrix (`Repository_Collection.md`)

### Track A — Godot & Cross-Engine (Evaluated & Integrated)
| Repository / Tool | Status in v5.0.0 | License | Notes |
|---|---|---|---|
| `bitbrain/beehave` (`v2.9.3`) | **INSTALLED** (`addons/beehave/`) | MIT | Pure GDScript 2.0 (Android-safe, zero C++/GDExtension risks). Wired via `scripts/ai/ContestantBehaviorTree.gd` alongside normalized `NPCBehaviorEngine.gd` utility AI. |
| `gamedev-skills/awesome-gamedev-agent-skills` (`07bce98`) | **INSTALLED** (`.agents/skills/`, 48 Godot-relevant skills) | Apache-2.0 | Nested `GameDev-Agent-Skills-Installer.zip` matches our v4.0/v4.1 install (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`). Excluded from exported APKs (`0` entries). |
| `limbonaut/limboai` | Skipped intentionally | MIT | Pack explicitly instructs: *"Alternative to Beehave; do not install both initially."* Also requires native C++ GDExtension builds per Android ABI. |
| `godot-jolt/godot-jolt` | Not needed | MIT | Godot 4.7.2 uses built-in physics cleanly; external Jolt extension not required for our lightweight capsule/box house collisions. |
| `godotengine/godot-demo-projects` | Reference only | MIT | Used for architectural patterns (`SpringArm3D`, mobile touch input, `Control` anchors). |
| `polyhaven.com` | **INTEGRATED** (23 CC0 assets in `assets/`) | CC0-1.0 | Verified in `assets/licenses/ASSET_MANIFEST.csv` (`yes,yes,yes`). |

### Track B — Unreal Engine 5 Only (NOT Compatible with Godot — Documented Only)
| Repository / Tool | Reason Not Imported |
|---|---|
| `PolygonHive/GASPALS` | UE 5.4–5.8 Blueprint/C++ motion matching project — incompatible with Godot. |
| `NVIDIA/Audio2Face-3D` | Unreal ACE plugin requiring desktop NVIDIA GPU runtime — incompatible with Godot Android. We use offline Malayalam audio-RMS + vowel-aware 52-ARKit blendshape lip-sync. |
| `Dongmyung378/Context-Aware-Npc-System` | UE 5.4.4 example — architecture concepts already implemented in `MemorySystem`, `RelationshipSystem`, `DialogueEngine`, and `NPCBehaviorEngine`. |
| `haktan313/HAIPro` | UE AI plugin — incompatible with Godot. |
| `ztrxwzy/UE5-Interaction-System-CPP` | UE C++ plugin — incompatible with Godot; equivalent prompt/station system implemented in `GameWorld.gd` + `HouseBuilder.gd`. |
| `Epic Lyra Starter Game` / `City Sample` | Unreal sample projects — incompatible with Godot mobile. |
| `MetaHuman` / `MetaHuman Animator` | Unreal Windows offline workflow — incompatible with direct Godot Android runtime. We use 20 unique MIT Microsoft Rocketbox adult humans with 52 ARKit blendshapes. |

### External Production Tools (Not Runtime Plugins)
- **Blender**, **Mixamo**, **Sketchfab**, **Fab**: Documented workflow tools; no unverified/non-commercial marketplace assets copied into this public repo.

## 3. Upgrades Implemented in v5.0.0 from the Pack
1. **Enclosed Architectural Reality-TV House** (`HOUSE_REFERENCE_AND_LAYOUT.md`, `ROOM_ASSET_CHECKLIST.md`, `house_moodboard_generated.png`):
   - Raised perimeter & studio walls (`4.15 m`) with **warm wood slat panels**, **recessed amber LED cove strips**, **deep teal/gold pillars**, **wall-mounted discreet studio cameras**, **overhead lighting truss & lounge cove ring**.
   - **Kitchen island + 3 stools + 3 hanging pendant lamps**, **colorful bedroom storage lockers**, **pool coping & wooden sun loungers**, **circular task arena podium with green turf & red/blue modular challenge blocks**, and **arched glowing Confession Room backdrop**.
   - Repositioned room signs onto wall headers so nothing floats awkwardly in open sky.
2. **Reality-TV Director Camera Mode** (`Gameplay_Audit.md`, `Implementation_Roadmap.md` Phase 6, `SCENARIO_DESIGN.md`):
   - Added 5 intentional TV-style camera modes in `ThirdPersonCamera.gd` (never first-person!): Follow (`തേർഡ്-പേഴ്സൺ`), Wide Lounge (`വൈഡ്`), Two-Shot (`ടു-ഷോട്ട്`), Over-the-Shoulder (`ഓവർ-ഷോൾഡർ`), and Confession Close-Up (`കൺഫെഷൻ`).
3. **Uncluttered HUD, Live Mini-Map Radar & Today's Tasks Card** (`target_gameplay_visual_generated.png`, `Gameplay_Audit.md`):
   - Added procedural 2D **`MiniMapRadar.gd`** (top-right circular/rounded house floor-plan radar with live room highlights, player arrow, and active contestant dots).
   - Added compact **Today's Tasks Checklist** card (`ഇന്നത്തെ ലക്ഷ്യങ്ങൾ`) updating live from real gameplay events.
   - Reduced floating nameplate clutter: only the nearest contestant shows a nameplate during normal play, with a `പേരുകൾ` toggle button for showing all names.
4. **Live Scenarios 1 & 4** (`SCENARIO_DESIGN.md`):
   - **Scenario 1 (Enter the Lounge)**: Four distinct contestants start in natural living-lounge beats (two talking face-to-face near the sofa, one listening nearby, one entering from the kitchen side).
   - **Scenario 4 (Confession Room)**: Clicking the Confession Room station (or `കൺഫെഷൻ` camera) frames the arched room & hero armchair in medium close-up and delivers a **memory-grounded Malayalam confession** derived strictly from real recorded events.
5. **Beehave Behavior Tree Integration** (`bitbrain/beehave` v2.9.3, MIT):
   - Installed `addons/beehave/` (pure GDScript 2.0) and added `scripts/ai/ContestantBehaviorTree.gd` demonstrating a reactive priority tree (`TalkToPlayer` → `OverrideReaction` → `EmergencyNeed` → `FollowUtilityActivity`) wired cleanly for NPC autonomy.

## 4. Honest Limitations & Hardware Notes
- The generated concept images in the pack are photorealistic AI renders; real-time OpenGL ES 3.0 on mid-range Android uses optimized PBR textures, 20 MIT Rocketbox avatars (8F + 12M), and lightweight studio lighting.
- Physical Android GPU FPS (30–60 FPS target) and 30-minute soak testing must be verified on real target hardware.
- Traditional Kerala outfits (saree/mundu) and custom high-poly studio prop packs remain future Blender 4.2+ / `MPFB2` upgrades.
