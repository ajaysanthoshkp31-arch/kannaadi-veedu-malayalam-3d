class_name HouseBuilder
extends Node3D
## v2.1 Complete 13-location Kerala reality-show house powered by verified CC0 Poly Haven
## glTF 2.0 3D models, 1K PBR Diffuse+Normal+Roughness materials & real golden-hour HDRI sky.

static var ROOM_RECTS: Dictionary = {
	"bedroom_a": Rect2(-20, -17, 12, 10),
	"bedroom_b": Rect2(-8, -17, 12, 10),
	"bathroom": Rect2(4, -17, 8, 10),
	"confession_room": Rect2(12, -17, 8, 10),
	"kitchen": Rect2(-20, -6, 10, 12),
	"living_room": Rect2(-8, -6, 16, 12),
	"activity_area": Rect2(10, -6, 10, 12),
	"dining": Rect2(-20, 7, 10, 10),
	"garden": Rect2(-8, 7, 8, 10),
	"main_entrance": Rect2(0, 7, 9, 10),
	"pool": Rect2(10, 7, 10, 10),
	"nomination_area": Rect2(-20, 18, 12, 7),
	"elimination_stage": Rect2(-7, 18, 16, 8)
}

static var ROOM_WAYPOINTS: Dictionary = {
	"living_room": [Vector3(-4.6, 0, 2.6), Vector3(0.0, 0, 2.8), Vector3(4.6, 0, 2.6), Vector3(-1.4, 0, -1.4), Vector3(1.4, 0, -1.4)],
	"kitchen": [Vector3(-14.5, 0, 2.2), Vector3(-16.5, 0, 2.8), Vector3(-13.8, 0, -3.2)],
	"dining": [Vector3(-15.0, 0, 9.6), Vector3(-12.2, 0, 12.2), Vector3(-17.8, 0, 12.2)],
	"bedroom_a": [Vector3(-14.0, 0, -10.5), Vector3(-11.0, 0, -12.0), Vector3(-17.0, 0, -12.0)],
	"bedroom_b": [Vector3(-2.0, 0, -10.5), Vector3(1.0, 0, -12.0), Vector3(-5.0, 0, -12.0)],
	"bathroom": [Vector3(8.0, 0, -11.5), Vector3(6.5, 0, -9.5)],
	"confession_room": [Vector3(16.0, 0, -10.8)],
	"activity_area": [Vector3(15.0, 0, -2.5), Vector3(15.2, 0, 3.2), Vector3(12.4, 0, 1.4)],
	"garden": [Vector3(-4.5, 0, 10.5), Vector3(-2.2, 0, 13.5), Vector3(-6.0, 0, 14.0)],
	"main_entrance": [Vector3(4.0, 0, 10.5), Vector3(4.0, 0, 14.2)],
	"pool": [Vector3(14.5, 0, 8.6), Vector3(17.2, 0, 8.6), Vector3(15.2, 0, 15.6)],
	"nomination_area": [Vector3(-14.0, 0, 20.5), Vector3(-11.0, 0, 22.0), Vector3(-17.0, 0, 22.0)],
	"elimination_stage": [Vector3(0.0, 0, 20.0), Vector3(-3.5, 0, 21.5), Vector3(3.5, 0, 21.5)]
}

var interactive_stations: Array[Dictionary] = []
var loaded_cc0_models: int = 0
static var _scene_cache: Dictionary = {}

var _mat_wall: StandardMaterial3D
var _mat_wall_accent: StandardMaterial3D
var _mat_marble: StandardMaterial3D
var _mat_teak: StandardMaterial3D
var _mat_grass: StandardMaterial3D
var _mat_bath: StandardMaterial3D
var _mat_dark: StandardMaterial3D
var _mat_gold: StandardMaterial3D
var _mat_teal_glow: StandardMaterial3D
var _mat_gold_glow: StandardMaterial3D
var _mat_glass: StandardMaterial3D
var _mat_granite: StandardMaterial3D
var _mat_rug: StandardMaterial3D
var _mat_art: StandardMaterial3D

func build_house() -> void:
	interactive_stations.clear()
	loaded_cc0_models = 0
	_init_materials()
	_build_ground_and_floors()
	_build_perimeter_and_walls()
	_build_living_room()
	_build_kitchen()
	_build_dining()
	_build_bedroom_a()
	_build_bedroom_b()
	_build_bathroom()
	_build_confession_room()
	_build_activity_area()
	_build_garden()
	_build_pool()
	_build_main_entrance()
	_build_nomination_area()
	_build_elimination_stage()
	_build_lighting_and_sky()

func _tex(path: String) -> Texture2D:
	return load(path) if ResourceLoader.exists(path) else null

func _pbr_mat(diff: String, nor: String, rough: String, uv_scale: Vector3, tint: Color = Color.WHITE, rough_val: float = 0.85, nor_scale: float = 0.65) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	var dt := _tex(diff)
	if dt: m.albedo_texture = dt
	var nt := _tex(nor)
	if nt:
		m.normal_enabled = true
		m.normal_texture = nt
		m.normal_scale = nor_scale
	var rt := _tex(rough)
	if rt:
		m.roughness_texture = rt
		m.roughness = 1.0
	else:
		m.roughness = rough_val
	m.uv1_scale = uv_scale
	return m

func _place_gltf(res_path: String, pos: Vector3, rot_y_deg: float = 0.0, scl: float = 1.0, add_col_size: Vector3 = Vector3.ZERO) -> Node3D:
	if not ResourceLoader.exists(res_path):
		return null
	if not _scene_cache.has(res_path):
		_scene_cache[res_path] = load(res_path)
	var ps := _scene_cache[res_path] as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	inst.position = pos
	inst.rotation_degrees = Vector3(0, rot_y_deg, 0)
	inst.scale = Vector3.ONE * scl
	add_child(inst)
	loaded_cc0_models += 1
	if add_col_size != Vector3.ZERO:
		var sb := StaticBody3D.new()
		sb.position = pos + Vector3(0, add_col_size.y * 0.5, 0)
		sb.rotation_degrees = Vector3(0, rot_y_deg, 0)
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = add_col_size
		cs.shape = sh
		sb.add_child(cs)
		add_child(sb)
	return inst

func _init_materials() -> void:
	# Real CC0 Poly Haven 1K PBR Texture Sets (Diffuse + Normal + Roughness!)
	_mat_wall = _pbr_mat(
		"res://assets/materials/clay_plaster/clay_plaster_diff_1k.jpg",
		"res://assets/materials/clay_plaster/clay_plaster_nor_gl_1k.jpg",
		"res://assets/materials/clay_plaster/clay_plaster_rough_1k.jpg",
		Vector3(4, 2, 1), Color(0.86, 0.81, 0.75), 0.92, 0.55
	)
	_mat_wall_accent = StandardMaterial3D.new()
	_mat_wall_accent.albedo_color = Color(0.11, 0.17, 0.25)
	_mat_wall_accent.roughness = 0.72

	_mat_marble = _pbr_mat(
		"res://assets/materials/marble_01/marble_01_diff_1k.jpg",
		"res://assets/materials/marble_01/marble_01_nor_gl_1k.jpg",
		"res://assets/materials/marble_01/marble_01_rough_1k.jpg",
		Vector3(9, 8, 1), Color(0.66, 0.63, 0.60), 0.38, 0.42
	)
	_mat_teak = _pbr_mat(
		"res://assets/materials/herringbone_parquet/herringbone_parquet_diff_1k.jpg",
		"res://assets/materials/herringbone_parquet/herringbone_parquet_nor_gl_1k.jpg",
		"res://assets/materials/herringbone_parquet/herringbone_parquet_rough_1k.jpg",
		Vector3(5, 5, 1), Color(0.82, 0.74, 0.66), 0.58, 0.60
	)
	_mat_granite = _pbr_mat(
		"res://assets/materials/granite_tile/granite_tile_diff_1k.jpg",
		"res://assets/materials/granite_tile/granite_tile_nor_gl_1k.jpg",
		"res://assets/materials/granite_tile/granite_tile_rough_1k.jpg",
		Vector3(3, 3, 1), Color(0.76, 0.76, 0.80), 0.26, 0.45
	)
	_mat_bath = _pbr_mat(
		"res://assets/materials/blue_floor_tiles_01/blue_floor_tiles_01_diff_1k.jpg",
		"res://assets/materials/blue_floor_tiles_01/blue_floor_tiles_01_nor_gl_1k.jpg",
		"res://assets/materials/blue_floor_tiles_01/blue_floor_tiles_01_rough_1k.jpg",
		Vector3(4, 4, 1), Color(0.84, 0.90, 0.94), 0.28, 0.55
	)
	_mat_grass = _pbr_mat(
		"res://assets/materials/leafy_grass/leafy_grass_diff_1k.jpg",
		"res://assets/materials/leafy_grass/leafy_grass_nor_gl_1k.jpg",
		"res://assets/materials/leafy_grass/leafy_grass_rough_1k.jpg",
		Vector3(5, 5, 1), Color(0.76, 0.82, 0.72), 0.95, 0.70
	)

	_mat_rug = StandardMaterial3D.new()
	_mat_rug.albedo_color = Color(0.54, 0.49, 0.46)
	_mat_rug.albedo_texture = _tex("res://assets/textures/rug_v2.png")
	_mat_rug.roughness = 0.98

	_mat_art = StandardMaterial3D.new()
	_mat_art.albedo_texture = _tex("res://assets/textures/wall_art_kerala.png")
	_mat_art.roughness = 0.60

	_mat_dark = StandardMaterial3D.new()
	_mat_dark.albedo_color = Color(0.11, 0.12, 0.16); _mat_dark.roughness = 0.62

	_mat_gold = StandardMaterial3D.new()
	_mat_gold.albedo_color = Color(0.88, 0.66, 0.22); _mat_gold.metallic = 0.78; _mat_gold.roughness = 0.26

	_mat_teal_glow = StandardMaterial3D.new()
	_mat_teal_glow.albedo_color = Color(0.17, 0.80, 0.76)
	_mat_teal_glow.emission_enabled = true; _mat_teal_glow.emission = Color(0.17, 0.82, 0.78); _mat_teal_glow.emission_energy_multiplier = 1.4

	_mat_gold_glow = StandardMaterial3D.new()
	_mat_gold_glow.albedo_color = Color(0.98, 0.78, 0.30)
	_mat_gold_glow.emission_enabled = true; _mat_gold_glow.emission = Color(0.98, 0.72, 0.22); _mat_gold_glow.emission_energy_multiplier = 1.4

	_mat_glass = StandardMaterial3D.new()
	_mat_glass.albedo_color = Color(0.60, 0.86, 0.92, 0.32)
	_mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_glass.roughness = 0.08; _mat_glass.metallic = 0.12

var _mat_cache: Dictionary = {}

func _make_mat(col: Color, rough: float = 0.72, metal: float = 0.0) -> StandardMaterial3D:
	var key: String = "%d_%d_%d" % [col.to_rgba32(), int(round(rough * 100.0)), int(round(metal * 100.0))]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.roughness = rough; m.metallic = metal
	_mat_cache[key] = m
	return m

func _box(pos: Vector3, size: Vector3, mat: Material, collide: bool = true, nm: String = "") -> Node3D:
	if collide:
		var sb := StaticBody3D.new()
		if nm != "": sb.name = nm
		sb.position = pos
		var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = size
		mi.mesh = bm; mi.material_override = mat; sb.add_child(mi)
		var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = size
		cs.shape = sh; sb.add_child(cs)
		add_child(sb)
		return sb
	var mi := MeshInstance3D.new()
	if nm != "": mi.name = nm
	var bm := BoxMesh.new(); bm.size = size
	mi.mesh = bm; mi.material_override = mat; mi.position = pos
	add_child(mi)
	return mi

func _add_wall_art(pos: Vector3, rot_y_deg: float = 0.0, scl: float = 1.0) -> void:
	var frame := Node3D.new()
	frame.position = pos; frame.rotation_degrees = Vector3(0, rot_y_deg, 0); frame.scale = Vector3.ONE * scl
	add_child(frame)
	var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(1.9, 1.22, 0.07)
	b.mesh = bm; b.material_override = _mat_gold; frame.add_child(b)
	var cv := MeshInstance3D.new(); var cm := BoxMesh.new(); cm.size = Vector3(1.74, 1.06, 0.08)
	cv.mesh = cm; cv.material_override = _mat_art; frame.add_child(cv)

func _sign_label(pos: Vector3, text_ml: String, rot_y_deg: float = 0.0, col: Color = Color(0.98, 0.84, 0.44), px: float = 0.0085) -> void:
	var lbl := Label3D.new()
	lbl.text = text_ml; lbl.font = UITheme.get_font_bold()
	lbl.font_size = 50; lbl.pixel_size = px
	lbl.modulate = col; lbl.outline_size = 10; lbl.outline_modulate = Color(0.04, 0.05, 0.09)
	lbl.position = pos; lbl.rotation_degrees = Vector3(0, rot_y_deg, 0)
	add_child(lbl)

func _add_station(id: String, pos: Vector3, label_ml: String, action_type: String) -> void:
	interactive_stations.append({"id": id, "pos": pos, "label_ml": label_ml, "action_type": action_type})
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new(); tm.inner_radius = 0.46; tm.outer_radius = 0.54
	mi.mesh = tm; mi.material_override = _mat_teal_glow
	mi.position = Vector3(pos.x, 0.032, pos.z)
	add_child(mi)

func _build_ground_and_floors() -> void:
	_box(Vector3(0, -0.25, 4), Vector3(56, 0.5, 54), _make_mat(Color(0.16, 0.21, 0.16), 0.96), true, "BaseGround")
	_box(Vector3(0, 0.0, 0), Vector3(42, 0.04, 36), _mat_marble, false)
	_box(Vector3(-14, 0.025, -12), Vector3(12, 0.02, 10), _mat_teak, false)
	_box(Vector3(-2, 0.025, -12), Vector3(12, 0.02, 10), _mat_teak, false)
	_box(Vector3(8, 0.025, -12), Vector3(8, 0.02, 10), _mat_bath, false)
	_box(Vector3(16, 0.025, -12), Vector3(8, 0.02, 10), _mat_dark, false)
	_box(Vector3(15, 0.03, 0), Vector3(9.4, 0.03, 11.4), _make_mat(Color(0.15, 0.26, 0.32), 0.86), false)
	_box(Vector3(-4, 0.03, 12), Vector3(8, 0.03, 10), _mat_grass, false)
	_box(Vector3(15, 0.03, 12), Vector3(10, 0.03, 10), _mat_teak, false)
	_box(Vector3(-3, 0.015, 21.5), Vector3(36, 0.03, 9), _make_mat(Color(0.09, 0.11, 0.16), 0.55), false)

func _add_ptz_camera(pos: Vector3, rot_y_deg: float = 0.0) -> void:
	# Compact wall-mounted studio PTZ camera housing with tally light (zero draw-call bloat)
	var holder := Node3D.new()
	holder.position = pos
	holder.rotation_degrees = Vector3(0, rot_y_deg, 0)
	add_child(holder)
	var body := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.24, 0.16, 0.30)
	body.mesh = bm; body.material_override = _mat_dark; holder.add_child(body)
	var lens := MeshInstance3D.new(); var lm := CylinderMesh.new(); lm.top_radius = 0.06; lm.bottom_radius = 0.06; lm.height = 0.12
	lens.mesh = lm; lens.material_override = _mat_glass; lens.rotation_degrees = Vector3(90, 0, 0); lens.position = Vector3(0, 0, 0.18); holder.add_child(lens)
	var tally := MeshInstance3D.new(); var tm := SphereMesh.new(); tm.radius = 0.025; tm.height = 0.05
	var tally_mat := _make_mat(Color(1.0, 0.16, 0.16), 0.25)
	if not tally_mat.emission_enabled:
		tally_mat.emission_enabled = true
		tally_mat.emission = Color(1.0, 0.16, 0.16)
		tally_mat.emission_energy_multiplier = 2.0
	tally.mesh = tm; tally.material_override = tally_mat
	tally.position = Vector3(0.08, 0.07, 0.15); holder.add_child(tally)

func _build_perimeter_and_walls() -> void:
	# v5.0 Tall enclosed reality-TV studio walls (4.15m) with wood slat accents, LED coves & teal/gold trim!
	var wh: float = 4.15; var wy: float = wh * 0.5
	_box(Vector3(0, wy, -17.3), Vector3(41, wh, 0.42), _mat_wall_accent)
	_box(Vector3(-20.3, wy, 0), Vector3(0.42, wh, 35), _mat_wall)
	_box(Vector3(20.3, wy, 0), Vector3(0.42, wh, 35), _mat_wall)
	_box(Vector3(-15, wy, 17.2), Vector3(10.5, wh, 0.36), _mat_wall)
	_box(Vector3(15, wy, 17.2), Vector3(10.5, wh, 0.36), _mat_wall)
	_box(Vector3(-8, wy, -12), Vector3(0.32, wh, 10), _mat_wall)
	_box(Vector3(4, wy, -12), Vector3(0.32, wh, 10), _mat_wall)
	_box(Vector3(12, wy, -12), Vector3(0.32, wh, 10), _mat_wall_accent)
	_box(Vector3(-17.5, wy, -7), Vector3(5, wh, 0.30), _mat_wall)
	_box(Vector3(-5.5, wy, -7), Vector3(5, wh, 0.30), _mat_wall)
	_box(Vector3(1.5, wy, -7), Vector3(4, wh, 0.30), _mat_wall)
	_box(Vector3(13.5, wy, -7), Vector3(2.8, wh, 0.30), _mat_glass)
	_box(Vector3(18.5, wy, -7), Vector3(2.8, wh, 0.30), _mat_glass)
	_box(Vector3(-10, wy * 0.72, -3.5), Vector3(0.26, wh * 0.72, 5), _mat_wall)
	_box(Vector3(10, wy * 0.72, -3.5), Vector3(0.26, wh * 0.72, 5), _mat_wall_accent)
	# Warm wood slat decorative ribs & glowing amber LED cove strips along north studio wall
	for sx in range(-18, 19, 3):
		_box(Vector3(float(sx), wy, -17.02), Vector3(0.28, wh - 0.3, 0.14), _mat_teak, false)
	_box(Vector3(0, 3.92, -17.02), Vector3(40.2, 0.12, 0.14), _mat_gold_glow, false)
	_box(Vector3(0, 0.12, -17.02), Vector3(40.2, 0.24, 0.14), _mat_teak, false)
	# Side crown trim & vertical teal architectural pillars framing living room
	_box(Vector3(-19.98, 3.92, 0), Vector3(0.12, 0.12, 34.0), _mat_gold_glow, false)
	_box(Vector3(19.98, 3.92, 0), Vector3(0.12, 0.12, 34.0), _mat_gold_glow, false)
	for px in [-9.6, 9.6]:
		_box(Vector3(px, wy, -6.95), Vector3(0.45, wh, 0.45), _mat_wall_accent, false)
		_box(Vector3(px, wy, -6.70), Vector3(0.10, wh - 0.4, 0.08), _mat_gold_glow, false)
	# Discreet reality-TV PTZ wall cameras
	_add_ptz_camera(Vector3(-7.6, 3.25, -6.55), 32.0)
	_add_ptz_camera(Vector3(7.6, 3.25, -6.55), -32.0)
	_add_ptz_camera(Vector3(-19.8, 3.15, -3.5), 90.0)
	_add_ptz_camera(Vector3(19.8, 3.15, 2.5), -90.0)

func _build_living_room() -> void:
	# Ornate woven rug centerpiece + teal floor border
	_box(Vector3(0, 0.048, 0.5), Vector3(8.6, 0.025, 6.2), _mat_rug, false)
	_box(Vector3(0, 0.042, 0.5), Vector3(9.4, 0.018, 7.0), _make_mat(Color(0.08, 0.28, 0.32), 0.72), false)

	# REAL CC0 Poly Haven Luxury Sofas (U-shaped reality lounge)
	_place_gltf("res://assets/furniture/sofa_03/sofa_03_1k.gltf", Vector3(0.0, 0.04, -2.55), 0.0, 1.0, Vector3(2.7, 0.9, 0.95))
	_place_gltf("res://assets/furniture/sofa_03/sofa_03_1k.gltf", Vector3(-3.05, 0.04, -0.05), 90.0, 0.92, Vector3(2.5, 0.9, 0.88))
	_place_gltf("res://assets/furniture/sofa_03/sofa_03_1k.gltf", Vector3(3.05, 0.04, -0.05), -90.0, 0.92, Vector3(2.5, 0.9, 0.88))
	# Accent throw poufs matching house_moodboard_generated.png (clear of showcase avatars & walkways)
	for pf in [[Vector3(-2.45, 0.22, 2.25), Color(0.88, 0.66, 0.14)], [Vector3(2.45, 0.22, 2.25), Color(0.10, 0.42, 0.46)]]:
		var pouf := MeshInstance3D.new(); var pm := CylinderMesh.new(); pm.top_radius = 0.36; pm.bottom_radius = 0.38; pm.height = 0.40; pm.radial_segments = 16
		pouf.mesh = pm; pouf.material_override = _make_mat(pf[1], 0.86); pouf.position = pf[0]; add_child(pouf)

	# REAL CC0 Round Coffee Table (top = 0.603m) + Diya Lantern + Vase
	_place_gltf("res://assets/furniture/coffee_table_round_01/coffee_table_round_01_1k.gltf", Vector3(0.0, 0.04, -0.15), 0.0, 1.15, Vector3(1.15, 0.52, 1.15))
	_place_gltf("res://assets/furniture/brass_diya_lantern/brass_diya_lantern_1k.gltf", Vector3(-0.22, 0.603, -0.15), 0.0, 1.0)
	_place_gltf("res://assets/furniture/ceramic_vase_01/ceramic_vase_01_1k.gltf", Vector3(0.28, 0.603, -0.10), 0.0, 0.95)

	# Side nightstands (top = 0.74m) + glowing table lamps
	_place_gltf("res://assets/bedroom/ClassicNightstand_01/ClassicNightstand_01_1k.gltf", Vector3(-2.45, 0.04, -2.5), 0.0, 1.0)
	_place_gltf("res://assets/bedroom/ClassicNightstand_01/ClassicNightstand_01_1k.gltf", Vector3(2.45, 0.04, -2.5), 0.0, 1.0)
	for sx in [-2.45, 2.45]:
		var stem := MeshInstance3D.new(); var stm := CylinderMesh.new(); stm.top_radius = 0.03; stm.bottom_radius = 0.07; stm.height = 0.16
		stem.mesh = stm; stem.material_override = _mat_gold; stem.position = Vector3(sx, 0.82, -2.5); add_child(stem)
		var sh := MeshInstance3D.new(); var sm := CylinderMesh.new(); sm.top_radius = 0.13; sm.bottom_radius = 0.21; sm.height = 0.28
		sh.mesh = sm; sh.material_override = _mat_gold_glow; sh.position = Vector3(sx, 1.00, -2.5); add_child(sh)

	# Overhead broadcast circular cove ring & studio lighting truss (y=4.0m, high & clear of camera!)
	var cove := MeshInstance3D.new(); var cvm := TorusMesh.new(); cvm.inner_radius = 2.65; cvm.outer_radius = 2.82
	cove.mesh = cvm; cove.material_override = _mat_gold_glow; cove.position = Vector3(0.0, 4.02, 0.1); add_child(cove)
	_box(Vector3(0.0, 4.18, 0.1), Vector3(11.5, 0.14, 0.20), _mat_dark, false)
	_box(Vector3(-4.5, 4.18, -3.0), Vector3(0.18, 0.14, 6.4), _mat_dark, false)
	_box(Vector3(4.5, 4.18, -3.0), Vector3(0.18, 0.14, 6.4), _mat_dark, false)
	# REAL CC0 Modern Ceiling Designer Lamp hanging cleanly above lounge
	_place_gltf("res://assets/furniture/modern_ceiling_lamp_01/modern_ceiling_lamp_01_1k.gltf", Vector3(0.0, 3.08, 0.2), 0.0, 1.0)

	# Feature Broadcast TV Wall with warm slatted wood surround + Wall Clock + Paintings
	_box(Vector3(0, 1.85, -5.92), Vector3(10.8, 3.62, 0.18), _mat_wall_accent)
	for wx in [-4.8, -3.6, 3.6, 4.8]:
		_box(Vector3(wx, 1.85, -5.80), Vector3(0.16, 3.4, 0.08), _mat_teak, false)
	_box(Vector3(0, 1.48, -5.78), Vector3(4.5, 2.25, 0.14), _mat_dark)
	_box(Vector3(0, 1.48, -5.69), Vector3(4.18, 1.94, 0.05), _make_mat(Color(0.07, 0.36, 0.40), 0.18), false)
	_sign_label(Vector3(0, 1.50, -5.62), "കണ്ണാടി വീട്", 0.0, Color(1, 0.86, 0.42), 0.0085)
	_place_gltf("res://assets/furniture/wall_clock/wall_clock_1k.gltf", Vector3(0.0, 2.95, -5.68), 0.0, 1.25)
	_add_wall_art(Vector3(-4.2, 1.55, -5.76), 0.0, 0.95)
	_add_wall_art(Vector3(4.2, 1.55, -5.76), 0.0, 0.95)

	# REAL CC0 Indoor Potted Plants
	_place_gltf("res://assets/garden/potted_plant_01/potted_plant_01_1k.gltf", Vector3(-5.8, 0.04, -4.4), 25.0, 1.15)
	_place_gltf("res://assets/garden/potted_plant_01/potted_plant_01_1k.gltf", Vector3(5.8, 0.04, -4.4), -35.0, 1.15)
	_place_gltf("res://assets/garden/potted_plant_02/potted_plant_02_1k.gltf", Vector3(-6.1, 0.04, 4.2), 15.0, 1.10)
	_place_gltf("res://assets/garden/potted_plant_02/potted_plant_02_1k.gltf", Vector3(6.1, 0.04, 4.2), -20.0, 1.10)

	_add_station("clean_living", Vector3(3.8, 0, 2.8), "വീട് വൃത്തിയാക്കൂ (ശുചിത്വം +20)", "clean")
	_sign_label(Vector3(0, 3.28, -5.68), "സ്വീകരണ മുറി", 0.0, Color(0.95, 0.96, 0.98), 0.0052)

func _build_kitchen() -> void:
	var mat_cab := _make_mat(Color(0.20, 0.30, 0.24), 0.52) # Moody sage green cabinets matching moodboard!
	var mat_steel := _make_mat(Color(0.76, 0.79, 0.82), 0.22, 0.86)
	_box(Vector3(-15.5, 0.46, -4.9), Vector3(8.0, 0.92, 1.0), mat_cab)
	_box(Vector3(-15.5, 0.94, -4.9), Vector3(8.2, 0.08, 1.12), _mat_granite)
	_box(Vector3(-19.2, 0.46, 0.0), Vector3(1.0, 0.92, 8.8), mat_cab)
	_box(Vector3(-19.2, 0.94, 0.0), Vector3(1.12, 0.08, 9.0), _mat_granite)
	# Central Modern Kitchen Island + 3 Bar Stools (matching house_moodboard_generated.png!)
	_box(Vector3(-15.0, 0.46, -1.2), Vector3(3.4, 0.92, 1.2), _make_mat(Color(0.26, 0.24, 0.22), 0.62))
	_box(Vector3(-15.0, 0.94, -1.2), Vector3(3.6, 0.08, 1.35), _mat_granite)
	for sx in [-16.0, -15.0, -14.0]:
		_box(Vector3(sx, 0.34, -0.25), Vector3(0.42, 0.68, 0.42), _mat_dark)
		_box(Vector3(sx, 0.70, -0.25), Vector3(0.46, 0.07, 0.46), _make_mat(Color(0.14, 0.42, 0.38), 0.75), false)
		# Warm pendant lights hanging cleanly above island
		_box(Vector3(sx, 3.25, -1.2), Vector3(0.03, 1.2, 0.03), _mat_dark, false)
		var pd := MeshInstance3D.new(); var pm := CylinderMesh.new(); pm.top_radius = 0.08; pm.bottom_radius = 0.24; pm.height = 0.22
		pd.mesh = pm; pd.material_override = _mat_gold_glow; pd.position = Vector3(sx, 2.60, -1.2); add_child(pd)
	# REAL CC0 Kitchen Props on Granite Counter (top = 0.98m)
	_place_gltf("res://assets/kitchen/brass_pot_01/brass_pot_01_1k.gltf", Vector3(-15.0, 0.98, -4.9), 0.0, 1.15)
	_place_gltf("res://assets/kitchen/vintage_electric_kettle/vintage_electric_kettle_1k.gltf", Vector3(-16.4, 0.98, -4.9), 30.0, 1.15)
	_place_gltf("res://assets/kitchen/wooden_bowl_01/wooden_bowl_01_1k.gltf", Vector3(-19.1, 0.98, -1.2), 0.0, 1.15)
	_place_gltf("res://assets/kitchen/wooden_bowl_01/wooden_bowl_01_1k.gltf", Vector3(-15.0, 0.98, -1.2), 18.0, 0.95)
	# Tall Stainless Refrigerator & Upper Cabinets
	_box(Vector3(-11.6, 1.05, -4.9), Vector3(1.15, 2.1, 0.95), mat_steel)
	_box(Vector3(-19.8, 2.15, -0.2), Vector3(0.48, 0.78, 6.2), mat_cab, false)
	_sign_label(Vector3(-15.0, 3.05, -5.6), "അടുക്കള", 0.0, Color(0.98, 0.82, 0.42), 0.0055)
	_add_station("kitchen_eat", Vector3(-14.5, 0, -2.6), "ഭക്ഷണം കഴിക്കൂ (വിശപ്പ് +35)", "eat")
	_add_station("kitchen_drink", Vector3(-17.2, 0, 1.4), "വെള്ളം കുടിക്കൂ (ഊർജ്ജം +15)", "drink")

func _build_dining() -> void:
	# REAL CC0 Solid Wood Dining Table & 6 Chairs facing inward!
	_place_gltf("res://assets/furniture/dining_table/dining_table_1k.gltf", Vector3(-15.0, 0.04, 12.0), 0.0, 1.0, Vector3(2.3, 0.88, 1.4))
	for cx in [-15.8, -15.0, -14.2]:
		_place_gltf("res://assets/furniture/dining_chair_02/dining_chair_02_1k.gltf", Vector3(cx, 0.04, 10.95), 180.0, 1.0)
		_place_gltf("res://assets/furniture/dining_chair_02/dining_chair_02_1k.gltf", Vector3(cx, 0.04, 13.05), 0.0, 1.0)
	_place_gltf("res://assets/kitchen/wooden_bowl_01/wooden_bowl_01_1k.gltf", Vector3(-15.0, 0.913, 12.0), 0.0, 1.15)
	_sign_label(Vector3(-15.0, 2.75, 7.2), "ഭക്ഷണശാല", 0.0, Color(0.98, 0.82, 0.42), 0.0052)

func _add_bed(pos: Vector3, blanket_col: Color) -> void:
	_box(pos + Vector3(0, 0.22, 0), Vector3(1.5, 0.44, 2.4), _mat_teak)
	_box(pos + Vector3(0, 0.50, 0), Vector3(1.42, 0.18, 2.28), _make_mat(Color(0.94, 0.92, 0.88), 0.86), false)
	_box(pos + Vector3(0, 0.54, 0.42), Vector3(1.44, 0.14, 1.38), _make_mat(blanket_col, 0.90), false)
	_box(pos + Vector3(0, 0.64, -0.82), Vector3(0.95, 0.16, 0.46), _make_mat(Color(0.97, 0.96, 0.93), 0.92), false)
	_box(pos + Vector3(0, 0.65, -1.2), Vector3(1.56, 0.95, 0.12), _mat_dark, false)

func _add_colorful_lockers(base_pos: Vector3, rot_y: bool = false) -> void:
	# Iconic reality-show colorful contestant lockers from house_moodboard_generated.png!
	var cols := [Color(0.76, 0.18, 0.20), Color(0.14, 0.36, 0.68), Color(0.88, 0.68, 0.14), Color(0.16, 0.56, 0.32), Color(0.14, 0.54, 0.58)]
	for i in range(cols.size()):
		var off := Vector3(0, 1.15, float(i) * 0.62) if rot_y else Vector3(float(i) * 0.62, 1.15, 0)
		var sz := Vector3(0.62, 2.25, 0.58) if rot_y else Vector3(0.58, 2.25, 0.62)
		_box(base_pos + off, sz, _make_mat(cols[i], 0.48, 0.22))

func _build_bedroom_a() -> void:
	_add_bed(Vector3(-17.8, 0, -14.8), Color(0.18, 0.42, 0.56))
	_add_bed(Vector3(-14.8, 0, -14.8), Color(0.64, 0.25, 0.31))
	_add_bed(Vector3(-11.8, 0, -14.8), Color(0.22, 0.48, 0.34))
	_add_bed(Vector3(-9.6, 0, -14.8), Color(0.72, 0.50, 0.20))
	_add_colorful_lockers(Vector3(-19.55, 0.0, -12.4), true)
	_place_gltf("res://assets/bedroom/ClassicNightstand_01/ClassicNightstand_01_1k.gltf", Vector3(-16.3, 0.04, -15.6), 0.0, 1.0)
	_place_gltf("res://assets/garden/potted_plant_02/potted_plant_02_1k.gltf", Vector3(-19.2, 0.04, -8.5), 0.0, 1.2)
	_add_wall_art(Vector3(-14.0, 1.95, -16.95), 0.0, 0.9)
	_sign_label(Vector3(-14.0, 3.35, -16.8), "കിടപ്പുമുറി A", 0.0, Color(0.98, 0.82, 0.42), 0.0055)
	_add_station("bed_rest_a", Vector3(-14.0, 0, -11.5), "വിശ്രമിക്കൂ (ഊർജ്ജം +40)", "sleep")

func _build_bedroom_b() -> void:
	_add_bed(Vector3(-5.8, 0, -14.8), Color(0.44, 0.26, 0.56))
	_add_bed(Vector3(-2.6, 0, -14.8), Color(0.14, 0.52, 0.48))
	_add_bed(Vector3(0.8, 0, -14.8), Color(0.72, 0.34, 0.22))
	_add_colorful_lockers(Vector3(-0.2, 0.0, -7.55), false)
	_place_gltf("res://assets/bedroom/ClassicNightstand_01/ClassicNightstand_01_1k.gltf", Vector3(-4.2, 0.04, -15.6), 0.0, 1.0)
	_box(Vector3(-2.0, 0.42, -9.5), Vector3(2.2, 0.8, 0.65), _mat_teak)
	_box(Vector3(-2.0, 1.25, -9.2), Vector3(1.6, 0.9, 0.06), _make_mat(Color(0.82, 0.90, 0.95), 0.08, 0.78), false)
	_add_wall_art(Vector3(-2.0, 1.95, -16.95), 0.0, 0.9)
	_sign_label(Vector3(-2.0, 3.35, -16.8), "കിടപ്പുമുറി B", 0.0, Color(0.98, 0.82, 0.42), 0.0055)

func _build_bathroom() -> void:
	_box(Vector3(6.2, 1.1, -14.8), Vector3(0.1, 2.2, 2.2), _mat_glass)
	_box(Vector3(9.8, 1.1, -14.8), Vector3(0.1, 2.2, 2.2), _mat_glass)
	_box(Vector3(8.0, 0.46, -15.8), Vector3(3.4, 0.92, 0.85), _make_mat(Color(0.92, 0.95, 0.96), 0.30))
	_box(Vector3(8.0, 1.45, -16.25), Vector3(3.0, 1.0, 0.06), _make_mat(Color(0.80, 0.90, 0.95), 0.06, 0.86), false)
	_box(Vector3(8.0, 1.45, -16.29), Vector3(3.15, 1.12, 0.04), _mat_gold, false)
	_sign_label(Vector3(8.0, 3.35, -16.8), "കുളിമുറി", 0.0, Color(0.45, 0.92, 0.92), 0.0055)
	_add_station("bathroom_use", Vector3(8.0, 0, -12.2), "ശുചിത്വം നേടൂ (ശുചിത്വം +45)", "shower")

func _build_confession_room() -> void:
	# Dramatic arched golden rim alcove matching house_moodboard_generated.png!
	_box(Vector3(16.0, 2.0, -16.55), Vector3(6.6, 3.9, 0.24), _make_mat(Color(0.08, 0.09, 0.13), 0.86), false)
	for sx in [13.2, 13.8, 18.2, 18.8]:
		_box(Vector3(sx, 2.0, -16.38), Vector3(0.14, 3.8, 0.12), _mat_teak, false)
		_box(Vector3(sx + (0.10 if sx < 16.0 else -0.10), 2.0, -16.36), Vector3(0.05, 3.5, 0.06), _mat_gold_glow, false)
	var torus := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 1.48; tm.outer_radius = 1.62
	torus.mesh = tm; torus.material_override = _mat_gold_glow; torus.position = Vector3(16.0, 1.72, -16.22); torus.rotation_degrees = Vector3(90, 0, 0)
	add_child(torus)
	# Round rug under hero armchair
	var rmesh := MeshInstance3D.new(); var rm := CylinderMesh.new(); rm.top_radius = 1.6; rm.bottom_radius = 1.6; rm.height = 0.025
	rmesh.mesh = rm; rmesh.material_override = _make_mat(Color(0.42, 0.12, 0.16), 0.90); rmesh.position = Vector3(16.0, 0.045, -14.4); add_child(rmesh)
	# REAL CC0 Plush Armchair + Plants + Studio Camera on Tripod!
	_place_gltf("res://assets/furniture/ArmChair_01/ArmChair_01_1k.gltf", Vector3(16.0, 0.04, -14.4), 0.0, 1.05, Vector3(0.95, 1.0, 0.9))
	_place_gltf("res://assets/garden/potted_plant_02/potted_plant_02_1k.gltf", Vector3(13.9, 0.04, -15.4), 20.0, 1.1)
	_place_gltf("res://assets/garden/potted_plant_02/potted_plant_02_1k.gltf", Vector3(18.1, 0.04, -15.4), -20.0, 1.1)
	_box(Vector3(16.0, 0.56, -10.2), Vector3(0.08, 1.12, 0.08), _mat_dark, false)
	_place_gltf("res://assets/cameras/Camera_01/Camera_01_1k.gltf", Vector3(16.0, 1.12, -10.2), 180.0, 2.6)
	_sign_label(Vector3(16.0, 3.55, -16.2), "കൺഫെഷൻ മുറി", 0.0, Color(0.98, 0.82, 0.42), 0.0055)
	_add_station("confession_use", Vector3(16.0, 0, -11.5), "കൺഫെഷൻ മുറിയിൽ സംസാരിക്കൂ", "confess")

func _build_activity_area() -> void:
	# Circular green-turf Task Arena with raised podium & red/blue modular blocks (from moodboard!)
	_box(Vector3(15.0, 0.03, 0.0), Vector3(9.4, 0.03, 11.4), _mat_grass, false)
	var podium := MeshInstance3D.new(); var pm := CylinderMesh.new(); pm.top_radius = 1.65; pm.bottom_radius = 1.80; pm.height = 0.24; pm.radial_segments = 24
	podium.mesh = pm; podium.material_override = _mat_wall_accent; podium.position = Vector3(15.0, 0.12, 0.2); add_child(podium)
	var ptrim := MeshInstance3D.new(); var ptm := TorusMesh.new(); ptm.inner_radius = 1.62; ptm.outer_radius = 1.72
	ptrim.mesh = ptm; ptrim.material_override = _mat_teal_glow; ptrim.position = Vector3(15.0, 0.25, 0.2); add_child(ptrim)
	_box(Vector3(15.0, 0.55, -4.4), Vector3(2.8, 1.1, 0.9), _mat_wall_accent)
	_box(Vector3(15.0, 1.15, -4.4), Vector3(2.9, 0.1, 1.0), _mat_teal_glow, false)
	_box(Vector3(17.8, 0.32, 2.8), Vector3(0.85, 0.55, 2.2), _make_mat(Color(0.14, 0.38, 0.78), 0.58))
	_box(Vector3(12.2, 0.28, 3.6), Vector3(1.6, 0.28, 0.58), _make_mat(Color(0.84, 0.22, 0.18), 0.58))
	_box(Vector3(12.4, 0.24, -1.6), Vector3(1.1, 0.44, 0.9), _make_mat(Color(0.84, 0.22, 0.18), 0.58))
	_box(Vector3(17.6, 0.24, -1.6), Vector3(1.1, 0.44, 0.9), _make_mat(Color(0.14, 0.38, 0.78), 0.58))
	_sign_label(Vector3(15.0, 3.05, -5.6), "പ്രവർത്തന വേദി", 0.0, Color(0.32, 0.95, 0.92), 0.0055)
	_add_station("task_start", Vector3(15.0, 0, -1.5), "ഇന്നത്തെ ചുമതല തുടങ്ങൂ!", "task")
	_add_station("gym_exercise", Vector3(16.2, 0, 2.8), "വ്യായാമം ചെയ്യൂ (ഊർജ്ജം -10, സമ്മർദ്ദം -20)", "exercise")

func _add_palm(pos: Vector3) -> void:
	var trunk := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.15; cm.bottom_radius = 0.26; cm.height = 4.0; cm.radial_segments = 10
	trunk.mesh = cm; trunk.material_override = _make_mat(Color(0.40, 0.28, 0.18), 0.92); trunk.position = pos + Vector3(0, 2.0, 0); add_child(trunk)
	var leaf_mat := _make_mat(Color(0.16, 0.44, 0.18), 0.80)
	for i in range(7):
		var a: float = float(i) * (TAU / 7.0)
		var frond := MeshInstance3D.new(); var fm := BoxMesh.new(); fm.size = Vector3(0.46, 0.07, 2.5)
		frond.mesh = fm; frond.material_override = leaf_mat
		frond.position = pos + Vector3(sin(a) * 1.05, 3.95, cos(a) * 1.05)
		frond.rotation_degrees = Vector3(24, rad_to_deg(a), 0); add_child(frond)

func _build_garden() -> void:
	_add_palm(Vector3(-6.8, 0, 9.2))
	_add_palm(Vector3(-1.4, 0, 15.2))
	_place_gltf("res://assets/garden/potted_plant_01/potted_plant_01_1k.gltf", Vector3(-6.4, 0.04, 14.5), 40.0, 1.15)
	_place_gltf("res://assets/garden/potted_plant_02/potted_plant_02_1k.gltf", Vector3(-1.8, 0.04, 9.5), -15.0, 1.10)
	for z in [9.8, 11.0, 12.2, 13.4, 14.6]:
		_box(Vector3(-2.6, 0.055, z), Vector3(0.65, 0.03, 0.55), _mat_marble, false)
	_box(Vector3(-4.8, 0.26, 12.4), Vector3(2.0, 0.45, 0.58), _mat_teak)
	_box(Vector3(-4.8, 0.62, 12.68), Vector3(2.0, 0.42, 0.12), _mat_teak)
	_sign_label(Vector3(-4.0, 2.5, 8.2), "പൂന്തോട്ടം", 0.0, Color(0.55, 0.96, 0.58), 0.0062)
	_add_station("garden_relax", Vector3(-4.8, 0, 11.0), "പൂന്തോട്ടത്തിൽ വിശ്രമിക്കൂ (സമ്മർദ്ദം -20)", "relax")

func _build_pool() -> void:
	_box(Vector3(15.2, 0.12, 12.2), Vector3(6.6, 0.24, 5.2), _make_mat(Color(0.88, 0.88, 0.86), 0.36), false)
	var water_mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, specular_schlick_ggx;
void fragment() {
	float w = sin(UV.x * 18.0 + TIME * 1.8) * cos(UV.y * 16.0 - TIME * 1.5);
	ALBEDO = mix(vec3(0.05, 0.44, 0.60), vec3(0.20, 0.80, 0.88), w * 0.5 + 0.5);
	ROUGHNESS = 0.08;
	ALPHA = 0.88;
}
"""
	water_mat.shader = sh
	_box(Vector3(15.2, 0.22, 12.2), Vector3(5.8, 0.06, 4.4), water_mat, false)
	# Solid safety barrier preventing player & NPCs from walking onto/through pool water
	var pool_col := StaticBody3D.new(); pool_col.name = "PoolWaterBoundary"
	pool_col.position = Vector3(15.2, 0.7, 12.2)
	var pcs := CollisionShape3D.new(); var psh := BoxShape3D.new(); psh.size = Vector3(5.8, 1.4, 4.4)
	pcs.shape = psh; pool_col.add_child(pcs); add_child(pool_col)
	_box(Vector3(11.4, 1.15, 12.2), Vector3(0.08, 2.2, 0.08), _mat_dark, false)
	var umb := MeshInstance3D.new(); var um := CylinderMesh.new()
	um.bottom_radius = 1.4; um.top_radius = 0.08; um.height = 0.55; um.radial_segments = 14
	umb.mesh = um; umb.material_override = _make_mat(Color(0.92, 0.52, 0.22), 0.78); umb.position = Vector3(11.4, 2.35, 12.2); add_child(umb)
	_box(Vector3(11.4, 0.22, 10.4), Vector3(0.85, 0.34, 1.85), _make_mat(Color(0.94, 0.92, 0.86), 0.72))
	_box(Vector3(11.4, 0.22, 14.0), Vector3(0.85, 0.34, 1.85), _make_mat(Color(0.94, 0.92, 0.86), 0.72))
	_sign_label(Vector3(15.2, 2.5, 8.2), "നീന്തൽക്കുളം", 0.0, Color(0.42, 0.94, 1.0), 0.0062)

func _add_diya_pedestal(pos: Vector3, lantern_scale: float = 1.6) -> void:
	_box(pos + Vector3(0, 0.26, 0), Vector3(0.44, 0.52, 0.44), _mat_wall_accent)
	_box(pos + Vector3(0, 0.54, 0), Vector3(0.50, 0.05, 0.50), _mat_gold, false)
	_place_gltf("res://assets/furniture/brass_diya_lantern/brass_diya_lantern_1k.gltf", pos + Vector3(0, 0.565, 0), 0.0, lantern_scale)
	var fl := MeshInstance3D.new(); var fm := SphereMesh.new(); fm.radius = 0.045; fm.height = 0.11
	fl.mesh = fm; fl.material_override = _mat_gold_glow; fl.position = pos + Vector3(0, 0.565 + 0.16 * lantern_scale, 0); add_child(fl)

func _build_main_entrance() -> void:
	_box(Vector3(1.6, 1.8, 16.8), Vector3(0.6, 3.6, 0.6), _mat_wall_accent)
	_box(Vector3(6.8, 1.8, 16.8), Vector3(0.6, 3.6, 0.6), _mat_wall_accent)
	_box(Vector3(4.2, 3.55, 16.8), Vector3(6.0, 0.65, 0.7), _mat_gold)
	# Authentic Kerala Brass Diya Lanterns on stately pedestals flanking the entrance!
	_add_diya_pedestal(Vector3(2.35, 0.04, 16.8), 1.55)
	_add_diya_pedestal(Vector3(6.05, 0.04, 16.8), 1.55)
	_sign_label(Vector3(4.2, 3.55, 17.22), "കണ്ണാടി വീട്", 0.0, Color(0.08, 0.09, 0.14), 0.008)
	_sign_label(Vector3(4.2, 3.55, 16.38), "പ്രധാന കവാടം", 180.0, Color(0.08, 0.09, 0.14), 0.0062)

func _build_nomination_area() -> void:
	for i in range(3):
		var px: float = -16.8 + float(i) * 2.8
		_box(Vector3(px, 0.62, 23.0), Vector3(0.95, 1.24, 0.95), _mat_wall_accent)
		_box(Vector3(px, 1.26, 23.0), Vector3(1.02, 0.08, 1.02), _mat_gold_glow, false)
	_sign_label(Vector3(-14.0, 2.6, 24.4), "നാമനിർദ്ദേശ വേദി", 180.0, Color(0.98, 0.74, 0.28), 0.0068)
	_add_station("nomination_go", Vector3(-14.0, 0, 20.6), "നാമനിർദ്ദേശം / വോട്ടെടുപ്പ്", "vote")

func _build_elimination_stage() -> void:
	var stage := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 4.2; cm.bottom_radius = 4.5; cm.height = 0.28; cm.radial_segments = 28
	stage.mesh = cm; stage.material_override = _mat_wall_accent; stage.position = Vector3(0.5, 0.14, 21.8); add_child(stage)
	var trim := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 4.15; tm.outer_radius = 4.30
	trim.mesh = tm; trim.material_override = _mat_gold_glow; trim.position = Vector3(0.5, 0.29, 21.8); add_child(trim)
	_box(Vector3(0.5, 0.75, 23.8), Vector3(0.9, 1.2, 0.9), _mat_dark)
	_add_diya_pedestal(Vector3(-2.6, 0.28, 22.8), 1.65)
	_add_diya_pedestal(Vector3(3.6, 0.28, 22.8), 1.65)
	var cup := MeshInstance3D.new(); var cupm := CylinderMesh.new(); cupm.top_radius = 0.26; cupm.bottom_radius = 0.12; cupm.height = 0.56; cupm.radial_segments = 14
	cup.mesh = cupm; cup.material_override = _mat_gold; cup.position = Vector3(0.5, 1.65, 23.8); add_child(cup)
	_sign_label(Vector3(0.5, 2.95, 24.8), "പുറത്താക്കൽ വേദി", 180.0, Color(0.98, 0.78, 0.30), 0.0076)

func _build_lighting_and_sky() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var hdri_tex := _tex("res://assets/hdri/bambanani_sunset_1k.hdr")
	if hdri_tex:
		var pm := PanoramaSkyMaterial.new()
		pm.panorama = hdri_tex
		pm.energy_multiplier = 0.85
		sky.sky_material = pm
		env.sky_rotation = Vector3(0, deg_to_rad(135), 0)
	else:
		var sm := ProceduralSkyMaterial.new()
		sm.sky_top_color = Color(0.16, 0.32, 0.58)
		sm.sky_horizon_color = Color(0.92, 0.70, 0.50)
		sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.28
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new(); we.name = "WorldEnvironment"; we.environment = env; add_child(we)

	var sun := DirectionalLight3D.new(); sun.name = "SunLight"
	sun.rotation_degrees = Vector3(-46, -34, 0)
	sun.light_color = Color(1.0, 0.90, 0.74)
	sun.light_energy = 0.72
	var q: String = String(GameState.settings.get("graphics_quality", "medium"))
	sun.shadow_enabled = (q != "low")
	sun.directional_shadow_max_distance = 52.0
	add_child(sun)

	for ld in [
		[Vector3(0, 3.6, 0), Color(1.0, 0.86, 0.65), 0.95, 16.0],
		[Vector3(16, 3.0, -13), Color(1.0, 0.74, 0.36), 1.5, 9.0],
		[Vector3(-15, 3.2, -1), Color(1.0, 0.90, 0.75), 1.0, 12.0],
		[Vector3(0.5, 4.2, 21.8), Color(0.42, 0.88, 0.96), 1.6, 14.0]
	]:
		var ol := OmniLight3D.new()
		ol.position = ld[0]; ol.light_color = ld[1]; ol.light_energy = ld[2]; ol.omni_range = ld[3]
		ol.shadow_enabled = false; add_child(ol)

static func get_location_at(pos: Vector3) -> String:
	var p2 := Vector2(pos.x, pos.z)
	for rid in ROOM_RECTS.keys():
		if (ROOM_RECTS[rid] as Rect2).has_point(p2):
			return String(rid)
	return "living_room"

static func get_room_waypoint(room_id: String, seed_idx: int = 0) -> Vector3:
	var arr: Array = ROOM_WAYPOINTS.get(room_id, ROOM_WAYPOINTS["living_room"])
	return arr[abs(seed_idx) % arr.size()]
