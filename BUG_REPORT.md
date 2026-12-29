# Bug Report — കണ്ണാടി വീട് v2.0.0

| ID | Severity | Subsystem | Description | Cause | Fix | Verified |
|---|---|---|---|---|---|---|
| KV-001..009 | Low–Crit | v1.0.0 | Parse errors, `SphereMesh.height`, camera facing, boxy hair, toast overlap | See v1.0 audit | Fixed in v1.0.0 | Fixed & Verified |
| KV-201 | **Critical (Visual)** | `HumanoidBuilder.gd` v2.0 | Lofted `SurfaceTool` torsos/limbs rendered inside-out (dark chests, lit inner walls) | Clockwise triangle winding on side walls and caps | Reversed triangle winding order in `_loft_mesh()` | Fixed & Visually Verified (`*_v2b.png`) |
| KV-202 | Low (Visual) | `MainMenu.gd` v2.0 | Bottom-right `v2.0` version label slightly clipped on right edge | `offset_left = -360` too narrow for new text | Widened to `offset_left = -520` | Fixed & Visually Verified (`MainMenu_v2b.png`) |
| KV-203 | Low (Visual) | `HouseBuilder.gd` v2.0 | Ornate rug appeared slightly bright under warm key light | High albedo brightness + roughness 0.96 | Adjusted `_mat_rug.albedo_color = Color(0.82, 0.78, 0.74)`, `roughness = 0.98` | Fixed & Visually Verified (`GameWorld_v2b.png`) |
| KV-204 | Low (Test) | `tests/test_runner.gd` | Assertion failed expecting `5` observation quiz questions | v2.0 expanded quiz bank to `10` questions | Updated assertion to `== 10` | Fixed & Verified (`263/263 passed`) |

## Known Non-Critical Notes
- Godot software OpenGL3 exit emits `2–4 resources still in use` from cached static `UITheme` font variations (normal static cache behavior; zero gameplay leak).
- Real mid-range Android GPU FPS benchmarking (30–60 FPS target) must be measured on physical hardware; VM software OpenGL3 cannot represent mobile GPU timing.
- Offline Malayalam voice uses `espeak-ng` (`dra/ml`) with `ffmpeg` warm broadcast EQ; studio recordings or neural TTS can replace clips later for higher naturalness.
