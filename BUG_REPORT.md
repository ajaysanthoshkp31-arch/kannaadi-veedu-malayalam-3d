# Bug Report — കണ്ണാടി വീട് (Kannaadi Veedu)

Every detected bug, severity, root cause, fix, and verification status is recorded transparently below.

| ID | Severity | Subsystem | Description | Cause | Fix | Verified |
|---|---|---|---|---|---|---|
| KV-001 | High | UI (`MainMenu.gd`) | Parse error `Cannot infer the type of "sname"` | Untyped loop variable `slot` inside `for slot in [...]` with `:=` | Explicitly typed `var sname: String = ...` | Fixed & Verified (27/27 compile) |
| KV-002 | High | Core (`ContestantRegistry.gd`) | Parse error shadowing native `Node.get_name()` | Custom `func get_name(cid)` shadowed Godot 4.7 `Node.get_name()` | Renamed to `get_display_name(cid)` across all autoloads, UI & tests | Fixed & Verified (211/211 tests) |
| KV-003 | High | UI (`VirtualJoystick.gd`) | Parse error `Class "VirtualJoystick" hides a native class` | Godot 4.7 ships a built-in `VirtualJoystick` class | Renamed custom class to `TouchJoystick` and updated `GameWorld.gd` | Fixed & Verified (27/27 compile) |
| KV-004 | High | UI (`GameWorld.gd`) | Parse error `Cannot infer the type of "sn"` | Untyped loop variable `slot` in pause panel | Explicitly typed `var sn: String = ...` | Fixed & Verified (27/27 compile) |
| KV-005 | Low | Persistence (`SaveManager.gd`) | Corrupt-save recovery logged `ERROR: Parse JSON failed` | `JSON.parse_string()` emits engine error on malformed input before fallback | Switched to `JSON.new().parse(raw)` for silent graceful `.bak` recovery | Fixed & Verified (0 error logs) |
| KV-006 | **Critical (Visual)** | 3D Characters (`HumanoidBuilder.gd`, `HouseBuilder.gd`) | Character heads, eyes, shoulders, joints, hair, and bushes rendered vertically stretched | Godot 4 `SphereMesh.height` defaults to `1.0` unless set to `radius * 2.0` | Explicitly set `height = radius * 2.0` on all 20 `SphereMesh` instances + `HouseBuilder` plant foliage | Fixed & Visually Verified |
| KV-007 | Medium (Visual) | 3D Cameras (`MainMenu.gd`, `Finale.gd`) | Showcase contestants faced away from camera | `HumanoidBuilder` forward face (`-Z`) required `180°` yaw for `+Z` cameras and `0°` yaw for `-Z` cameras | Rotated `MainMenu` showcase (`165°–207°`) and `Finale` finalists (`0°`), improved camera distances | Fixed & Visually Verified |
| KV-008 | Low (Visual) | 3D Hair (`HumanoidBuilder.gd`) | `short_crop`/`fade` top cap looked slightly boxy | Used `BoxMesh` instead of curved dome | Replaced with flattened `SphereMesh` dome covering cranium smoothly | Fixed & Re-rendering |
| KV-009 | Low (Visual) | Lighting & HUD (`HouseBuilder.gd`, `GameWorld.gd`, `MainMenu.gd`) | Marble floor slightly overexposed; toast overlapped event strip; subtle corner hint contrast | High directional light (`1.25`) + no outline on light labels | Balanced sun (`0.92`), warmed marble albedo, added dark label outlines, repositioned toast | Fixed & Visually Verified |

## Remaining Known Non-Critical Notes
- Godot software OpenGL3 exit reports minor `2–4 resources still in use at exit` from cached static `UITheme` `FontVariation` objects (normal static ref cache behavior; does not leak during gameplay).
- Full physical Android device frame-time benchmarking (30–60 FPS) requires running the generated APK on mid-range Android hardware; software OpenGL3 VM cannot measure real mobile GPU FPS.
