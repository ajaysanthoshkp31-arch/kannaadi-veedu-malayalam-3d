# Bug Report — കണ്ണാടി വീട് v5.0.0

| ID | Severity | Subsystem | Description | Cause | Fix | Verified |
|---|---|---|---|---|---|---|
| KV-001..009 | Low–Crit | v1.0.0 | Parse errors, `SphereMesh.height`, camera facing, boxy hair, toast overlap | See v1.0 audit | Fixed in v1.0.0 | Fixed & Verified |
| KV-201..204 | Low–Crit | v2.0.0 | `_loft_mesh` winding, MainMenu badge width, rug tint, quiz test count | See v2.0 log | Fixed in v2.0.0 | Fixed & Verified |
| KV-210 | Medium (Visual) | `HouseBuilder.gd` v2.1 | Coffee table props sunk, oversized sofas, floating lamp/cabinet, dining chairs flipped | Estimated heights vs glTF AABBs | Grounded using exact measured AABBs; flipped chairs; mounted cabinet | Fixed & Verified |
| KV-301..305 | Low–Crit | v3.0.0 | `Outfit_formal` fallback, `mixamorig_` bone names, duplicate `is_voice_playing`, Creator clip, 8F/12M roster | See v3.0 log | Fixed in v3.0.0 | Fixed & Verified |
| KV-401 | **Critical (Runtime)** | `DialogueOverlay.gd` / `GameWorld.gd` | `SCRIPT ERROR: Invalid access to property or key 'speech_started'` broke `GameWorld._build_hud_and_overlays()` (caught by `performance-optimization/assets/frame_stats.gd`!) | Missing `signal speech_started` after parallel edit in v3.0 | Restored `signal speech_started(npc_id, text_ml)` + added live regression check in `test_v4_skills_audit_and_live_signals()` | Fixed & Verified (`GameWorld CLEAN!`, `407/407`) |
| KV-402 | **High (UI)** | `DialogueOverlay.gd` | 7-column 14-button Malayalam grid overflowed right edge of 1280×720 screen and prevented dialogue text wrap (caught visually in `GameWorld_Dialogue_v4.png`!) | `columns = 7` + `left` column `300 px` | Switched to `columns = 5`, narrowed `left` to `236 px`, enabled `autowrap_mode` + `clip_text` | Fixed & Visually Verified (`GameWorld_Dialogue_v4b.png`) |
| KV-411 | Low (AI/Anim) | `NPCBehaviorEngine.gd` | `"cook"` activity mapped to `"clean"` animation even though `HumanoidAnimator` supports `"cook"` | Hardcoded fallback in `match best_act` | Mapped `"cook"` → `anim = "cook"` + normalized 0..1 utility scoring & positive-only inertia hysteresis | Fixed & Verified (`432/432`) |
| KV-501 | **High (Plugin)** | `addons/beehave` / `project.godot` | `register_tree` null-instance error + `No active debugger` headless log error when running Beehave trees | Autoloads missing in `project.godot` + missing `EngineDebugger.is_active()` guard | Registered `BeehaveGlobalMetrics` & `BeehaveGlobalDebugger` + enabled plugin + guarded `can_send_message()` | Fixed & Verified (`446/446`, zero errors) |
| KV-502 | Medium (Visual/UI) | `HouseBuilder.gd` / `GameWorld.gd` | MainMenu showcase avatars stood inside new accent poufs; `🎥` emoji showed tofu box on `NotoSansMalayalam` | Pouf positions overlapped MainMenu spawn; emoji missing from font subset | Moved poufs to `±2.45, 2.25`, adjusted header sign height, replaced `🎥` with `◉` | Fixed & Visually Verified (`MainMenu_v5b.png`, `GameWorld_v5b.png`) |

## Known Non-Critical Notes
- Physical mid-range Android GPU FPS (30–60 FPS target) must be measured on real Android hardware; VM uses software `llvmpipe` OpenGL3.
- Godot dummy renderer emits harmless `material_get_instance_shader_parameters` warnings during headless `--headless` unit tests on duplicated GLB materials (zero warnings in OpenGL3 rendering!).
- Offline Malayalam voice uses `espeak-ng` (`dra/ml`) with warm broadcast EQ; studio voice recordings can be swapped in anytime.
- Traditional Kerala clothing meshes (saree/mundu) and an older South Asian grandmother model are future enhancements via `MPFB2` + Blender 4.2+.
