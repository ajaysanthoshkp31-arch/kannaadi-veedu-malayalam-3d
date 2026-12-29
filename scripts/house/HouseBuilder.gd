class_name HouseBuilder
extends Node3D
## Constructs the complete 13-location, lived-in 3D Kerala reality-show house (Kannaadi Veedu).
## Optimized for Android Mobile renderer: shared PBR materials, low real-time lights, clean doorways.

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
	"living_room": [Vector3(-4.0, 0, 2.0), Vector3(0.0, 0, 2.5), Vector3(4.0, 0, 2.0), Vector3(-2.0, 0, -2.0), Vector3(2.5, 0, -2.0)],
	"kitchen": [Vector3(-15.0, 0, 0.5), Vector3(-13.2, 0, -1.5), Vector3(-15.5, 0, 3.0)],
	"dining": [Vector3(-15.0, 0, 10.0), Vector3(-12.2, 0, 12.2), Vector3(-17.8, 0, 12.2)],
	"bedroom_a": [Vector3(-14.0, 0, -10.5), Vector3(-11.0, 0, -12.0), Vector3(-17.0, 0, -12.0)],
	"bedroom_b": [Vector3(-2.0, 0, -10.5), Vector3(1.0, 0, -12.0), Vector3(-5.0, 0, -12.0)],
	"bathroom": [Vector3(8.0, 0, -11.5), Vector3(6.5, 0, -9.5)],
	"confession_room": [Vector3(16.0, 0, -10.8)],
	"activity_area": [Vector3(14.5, 0, -2.0), Vector3(15.5, 0, 2.5), Vector3(12.2, 0, 0.5)],
	"garden": [Vector3(-4.5, 0, 10.5), Vector3(-2.2, 0, 13.5), Vector3(-6.0, 0, 14.0)],
	"main_entrance": [Vector3(4.0, 0, 10.5), Vector3(4.0, 0, 14.2)],
	"pool": [Vector3(11.8, 0, 9.0), Vector3(11.8, 0, 14.5), Vector3(15.0, 0, 8.6)],
	"nomination_area": [Vector3(-14.0, 0, 20.5), Vector3(-11.0, 0, 22.0), Vector3(-17.0, 0, 22.0)],
	"elimination_stage": [Vector3(0.0, 0, 20.0), Vector3(-3.5, 0, 21.5), Vector3(3.5, 0, 21.5)]
}

var interactive_stations: Array[Dictionary] = []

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

func build_house() -> void:
	interactive_stations.clear()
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
	if ResourceLoader.exists(path):
		return load(path)
	return null

func _init_materials() -> void:
	_mat_wall = StandardMaterial3D.new()
	_mat_wall.albedo_color = Color(0.91, 0.88, 0.82)
	_mat_wall.roughness = 0.88

	_mat_wall_accent = StandardMaterial3D.new()
	_mat_wall_accent.albedo_color = Color(0.14, 0.22, 0.30)
	_mat_wall_accent.roughness = 0.72

	_mat_marble = StandardMaterial3D.new()
	_mat_marble.albedo_color = Color(0.76, 0.72, 0.66)
	_mat_marble.albedo_texture = _tex("res://assets/textures/marble_floor.png")
	_mat_marble.uv1_scale = Vector3(12, 12, 1)
	_mat_marble.roughness = 0.28

	_mat_teak = StandardMaterial3D.new()
	_mat_teak.albedo_texture = _tex("res://assets/textures/teak_floor.png")
	_mat_teak.uv1_scale = Vector3(6, 6, 1)
	_mat_teak.roughness = 0.56

	_mat_grass = StandardMaterial3D.new()
	_mat_grass.albedo_texture = _tex("res://assets/textures/grass_turf.png")
	_mat_grass.uv1_scale = Vector3(10, 10, 1)
	_mat_grass.roughness = 0.94

	_mat_bath = StandardMaterial3D.new()
	_mat_bath.albedo_texture = _tex("res://assets/textures/bath_tile.png")
	_mat_bath.uv1_scale = Vector3(4, 4, 1)
	_mat_bath.roughness = 0.24

	_mat_dark = StandardMaterial3D.new()
	_mat_dark.albedo_color = Color(0.12, 0.13, 0.17)
	_mat_dark.roughness = 0.65

	_mat_gold = StandardMaterial3D.new()
	_mat_gold.albedo_color = Color(0.88, 0.66, 0.22)
	_mat_gold.metallic = 0.72
	_mat_gold.roughness = 0.28

	_mat_teal_glow = StandardMaterial3D.new()
	_mat_teal_glow.albedo_color = Color(0.17, 0.80, 0.76)
	_mat_teal_glow.emission_enabled = true
	_mat_teal_glow.emission = Color(0.17, 0.82, 0.78)
	_mat_teal_glow.emission_energy_multiplier = 1.6

	_mat_gold_glow = StandardMaterial3D.new()
	_mat_gold_glow.albedo_color = Color(0.98, 0.78, 0.30)
	_mat_gold_glow.emission_enabled = true
	_mat_gold_glow.emission = Color(0.98, 0.72, 0.22)
	_mat_gold_glow.emission_energy_multiplier = 1.5

	_mat_glass = StandardMaterial3D.new()
	_mat_glass.albedo_color = Color(0.65, 0.88, 0.92, 0.35)
	_mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_glass.roughness = 0.08
	_mat_glass.metallic = 0.1

func _make_mat(col: Color, rough: float = 0.72, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

func _box(pos: Vector3, size: Vector3, mat: Material, collide: bool = true, nm: String = "") -> Node3D:
	if collide:
		var sb := StaticBody3D.new()
		if nm != "": sb.name = nm
		sb.position = pos
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.material_override = mat
		sb.add_child(mi)
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		sb.add_child(cs)
		add_child(sb)
		return sb
	else:
		var mi := MeshInstance3D.new()
		if nm != "": mi.name = nm
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.material_override = mat
		mi.position = pos
		add_child(mi)
		return mi

func _sign_label(pos: Vector3, text_ml: String, rot_y_deg: float = 0.0, col: Color = Color(0.98, 0.82, 0.42), px: float = 0.01) -> void:
	var lbl := Label3D.new()
	lbl.text = text_ml
	lbl.font = UITheme.get_font_bold()
	lbl.font_size = 54
	lbl.pixel_size = px
	lbl.modulate = col
	lbl.outline_size = 10
	lbl.outline_modulate = Color(0.05, 0.06, 0.10)
	lbl.position = pos
	lbl.rotation_degrees = Vector3(0, rot_y_deg, 0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	add_child(lbl)

func _add_station(id: String, pos: Vector3, label_ml: String, action_type: String) -> void:
	interactive_stations.append({
		"id": id,
		"pos": pos,
		"label_ml": label_ml,
		"action_type": action_type
	})
	# Subtle glowing ground beacon ring so players spot interactive stations immediately
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.52; tm.outer_radius = 0.62
	mi.mesh = tm
	mi.material_override = _mat_teal_glow
	mi.position = Vector3(pos.x, 0.03, pos.z)
	add_child(mi)

func _build_ground_and_floors() -> void:
	# Main solid compound base
	_box(Vector3(0, -0.25, 4), Vector3(54, 0.5, 52), _make_mat(Color(0.20, 0.24, 0.20), 0.95), true, "BaseGround")
	# Marble main floor (living, entrance, nomination, stage walkway)
	_box(Vector3(0, 0.0, 0), Vector3(42, 0.04, 36), _mat_marble, false)
	# Warm teak bedroom floors
	_box(Vector3(-14, 0.025, -12), Vector3(12, 0.02, 10), _mat_teak, false)
	_box(Vector3(-2, 0.025, -12), Vector3(12, 0.02, 10), _mat_teak, false)
	# Bathroom ceramic tile
	_box(Vector3(8, 0.025, -12), Vector3(8, 0.02, 10), _mat_bath, false)
	# Confession room dark plush floor
	_box(Vector3(16, 0.025, -12), Vector3(8, 0.02, 10), _mat_dark, false)
	# Activity area rubberized sport mat
	_box(Vector3(15, 0.03, 0), Vector3(9.4, 0.03, 11.4), _make_mat(Color(0.18, 0.30, 0.36), 0.85), false)
	# Garden lush turf
	_box(Vector3(-4, 0.03, 12), Vector3(8, 0.03, 10), _mat_grass, false)
	# Pool wood deck
	_box(Vector3(15, 0.03, 12), Vector3(10, 0.03, 10), _mat_teak, false)
	# Broadcast plaza slab (south)
	_box(Vector3(-3, 0.015, 21.5), Vector3(36, 0.03, 9), _make_mat(Color(0.11, 0.13, 0.19), 0.55), false)

func _build_perimeter_and_walls() -> void:
	# Low-to-mid height architectural walls (2.8m) so third-person camera stays unobstructed and airy!
	var wh: float = 2.9
	var wy: float = wh * 0.5
	# Outer compound walls
	_box(Vector3(0, wy, -17.3), Vector3(41, wh, 0.4), _mat_wall_accent) # North
	_box(Vector3(-20.3, wy, 0), Vector3(0.4, wh, 35), _mat_wall) # West
	_box(Vector3(20.3, wy, 0), Vector3(0.4, wh, 35), _mat_wall)  # East
	# South perimeter walls with wide entrance & stage opening
	_box(Vector3(-15, wy, 17.2), Vector3(10.5, wh, 0.35), _mat_wall)
	_box(Vector3(15, wy, 17.2), Vector3(10.5, wh, 0.35), _mat_wall)

	# North row divider walls (leaving open 3.2m front doorways into corridor Z = -6..-7!)
	_box(Vector3(-8, wy, -12), Vector3(0.3, wh, 10), _mat_wall)
	_box(Vector3(4, wy, -12), Vector3(0.3, wh, 10), _mat_wall)
	_box(Vector3(12, wy, -12), Vector3(0.3, wh, 10), _mat_wall_accent)
	# Partial front walls with wide doorways
	_box(Vector3(-17.5, wy, -7), Vector3(5, wh, 0.28), _mat_wall)
	_box(Vector3(-5.5, wy, -7), Vector3(5, wh, 0.28), _mat_wall)
	_box(Vector3(1.5, wy, -7), Vector3(4, wh, 0.28), _mat_wall)
	_box(Vector3(13.5, wy, -7), Vector3(2.8, wh, 0.28), _mat_glass)
	_box(Vector3(18.5, wy, -7), Vector3(2.8, wh, 0.28), _mat_glass)

	# Kitchen / Living / Activity partial dividers (wide open arches)
	_box(Vector3(-10, wy * 0.85, -3.5), Vector3(0.25, wh * 0.85, 5), _mat_wall)
	_box(Vector3(10, wy * 0.85, -3.5), Vector3(0.25, wh * 0.85, 5), _mat_wall_accent)

	# Gold architectural trim strip along north wall
	_box(Vector3(0, 2.75, -17.05), Vector3(40.2, 0.14, 0.14), _mat_gold, false)

func _build_living_room() -> void:
	# Centerpiece rug
	_box(Vector3(0, 0.05, 0.5), Vector3(8.5, 0.03, 6.2), _make_mat(Color(0.36, 0.14, 0.16), 0.94), false)
	# U-shaped plush sectional sofa
	var mat_sofa := _make_mat(Color(0.16, 0.27, 0.36), 0.86)
	var mat_cush := _make_mat(Color(0.92, 0.68, 0.28), 0.82)
	_box(Vector3(0, 0.28, -2.2), Vector3(5.6, 0.52, 1.05), mat_sofa) # North base
	_box(Vector3(0, 0.72, -2.62), Vector3(5.6, 0.58, 0.28), mat_sofa) # Backrest
	_box(Vector3(-2.6, 0.28, -0.4), Vector3(1.0, 0.52, 3.0), mat_sofa) # West arm sofa
	_box(Vector3(2.6, 0.28, -0.4), Vector3(1.0, 0.52, 3.0), mat_sofa)  # East arm sofa
	for cx in [-1.8, -0.6, 0.6, 1.8]:
		_box(Vector3(cx, 0.68, -2.3), Vector3(0.48, 0.36, 0.18), mat_cush, false)
	# Coffee table + decorative bowl
	_box(Vector3(0, 0.25, -0.1), Vector3(2.2, 0.44, 1.1), _mat_teak)
	_box(Vector3(0, 0.52, -0.1), Vector3(0.45, 0.12, 0.45), _mat_gold, false)
	# Large broadcast TV Wall (South edge)
	_box(Vector3(0, 1.35, -5.85), Vector3(4.2, 2.1, 0.16), _mat_dark)
	_box(Vector3(0, 1.35, -5.74), Vector3(3.9, 1.82, 0.06), _make_mat(Color(0.10, 0.46, 0.48), 0.2), false)
	_sign_label(Vector3(0, 1.4, -5.66), "കണ്ണാടി വീട്", 0.0, Color(1, 0.85, 0.42), 0.0085)
	# Indoor plants
	_add_plant(Vector3(-5.8, 0, -4.5))
	_add_plant(Vector3(5.8, 0, -4.5))
	_add_plant(Vector3(-6.2, 0, 4.5))
	_add_plant(Vector3(6.2, 0, 4.5))
	_sign_label(Vector3(0, 3.05, -5.6), "സ്വീകരണ മുറി", 0.0, Color(0.95, 0.96, 0.98), 0.006)

func _build_kitchen() -> void:
	var mat_granite := _make_mat(Color(0.16, 0.17, 0.20), 0.26, 0.15)
	var mat_cab := _make_mat(Color(0.86, 0.80, 0.70), 0.55)
	var mat_steel := _make_mat(Color(0.76, 0.79, 0.82), 0.22, 0.85)
	# L-shaped counter
	_box(Vector3(-15.5, 0.46, -4.9), Vector3(8.0, 0.92, 1.0), mat_cab)
	_box(Vector3(-15.5, 0.94, -4.9), Vector3(8.2, 0.08, 1.12), mat_granite)
	_box(Vector3(-19.2, 0.46, 0.0), Vector3(1.0, 0.92, 8.8), mat_cab)
	_box(Vector3(-19.2, 0.94, 0.0), Vector3(1.12, 0.08, 9.0), mat_granite)
	# Stove burners & kettle
	_box(Vector3(-15.2, 1.01, -4.9), Vector3(1.1, 0.06, 0.72), _mat_dark, false)
	_box(Vector3(-14.9, 1.12, -4.9), Vector3(0.28, 0.22, 0.28), mat_steel, false)
	# Tall Refrigerator
	_box(Vector3(-11.6, 1.05, -4.9), Vector3(1.15, 2.1, 0.95), mat_steel)
	# Upper cabinets
	_box(Vector3(-15.8, 2.05, -5.2), Vector3(6.6, 0.75, 0.48), mat_cab, false)
	_sign_label(Vector3(-15.0, 2.55, -5.5), "അടുക്കള", 0.0, Color(0.98, 0.82, 0.42), 0.0065)
	_add_station("kitchen_eat", Vector3(-14.5, 0, -2.5), "ഭക്ഷണം കഴിക്കൂ (വിശപ്പ് +35)", "eat")

func _build_dining() -> void:
	# Long teak dining table
	_box(Vector3(-15.0, 0.42, 12.0), Vector3(5.6, 0.09, 1.8), _mat_teak)
	for lx in [-17.4, -12.6]:
		for lz in [11.3, 12.7]:
			_box(Vector3(lx, 0.21, lz), Vector3(0.14, 0.42, 0.14), _mat_dark, false)
	# 8 Dining chairs
	var mat_ch := _make_mat(Color(0.32, 0.22, 0.15), 0.65)
	for cx in [-16.9, -15.6, -14.4, -13.1]:
		_box(Vector3(cx, 0.24, 10.6), Vector3(0.5, 0.48, 0.48), mat_ch)
		_box(Vector3(cx, 0.24, 13.4), Vector3(0.5, 0.48, 0.48), mat_ch)
	# Plates & centerpiece
	for px in [-16.6, -15.0, -13.4]:
		_box(Vector3(px, 0.49, 12.0), Vector3(0.36, 0.03, 0.36), _make_mat(Color(0.96, 0.94, 0.90), 0.25), false)
	_sign_label(Vector3(-15.0, 2.4, 7.6), "ഭക്ഷണശാല", 0.0, Color(0.98, 0.82, 0.42), 0.006)

func _add_bed(pos: Vector3, blanket_col: Color) -> void:
	_box(pos + Vector3(0, 0.22, 0), Vector3(1.5, 0.44, 2.4), _mat_teak)
	_box(pos + Vector3(0, 0.50, 0), Vector3(1.42, 0.18, 2.28), _make_mat(Color(0.95, 0.93, 0.90), 0.85), false)
	_box(pos + Vector3(0, 0.54, 0.42), Vector3(1.44, 0.14, 1.38), _make_mat(blanket_col, 0.9), false)
	_box(pos + Vector3(0, 0.64, -0.82), Vector3(0.95, 0.16, 0.46), _make_mat(Color(0.98, 0.97, 0.94), 0.92), false)
	_box(pos + Vector3(0, 0.65, -1.2), Vector3(1.56, 0.95, 0.12), _mat_dark, false)

func _build_bedroom_a() -> void:
	_add_bed(Vector3(-17.8, 0, -14.8), Color(0.18, 0.44, 0.58))
	_add_bed(Vector3(-14.8, 0, -14.8), Color(0.68, 0.28, 0.34))
	_add_bed(Vector3(-11.8, 0, -14.8), Color(0.24, 0.52, 0.36))
	_add_bed(Vector3(-9.6, 0, -14.8), Color(0.76, 0.54, 0.22))
	# Wardrobe
	_box(Vector3(-19.4, 1.1, -9.8), Vector3(0.9, 2.2, 2.6), _make_mat(Color(0.38, 0.25, 0.16), 0.55))
	_sign_label(Vector3(-14.0, 2.55, -16.8), "കിടപ്പുമുറി A", 0.0, Color(0.98, 0.82, 0.42), 0.0065)
	_add_station("bed_rest_a", Vector3(-14.0, 0, -11.5), "വിശ്രമിക്കൂ (ഊർജ്ജം +40)", "sleep")

func _build_bedroom_b() -> void:
	_add_bed(Vector3(-5.8, 0, -14.8), Color(0.46, 0.28, 0.58))
	_add_bed(Vector3(-2.6, 0, -14.8), Color(0.16, 0.56, 0.52))
	_add_bed(Vector3(0.8, 0, -14.8), Color(0.76, 0.38, 0.24))
	# Vanity desk
	_box(Vector3(-2.0, 0.42, -9.5), Vector3(2.2, 0.8, 0.65), _mat_teak)
	_box(Vector3(-2.0, 1.25, -9.2), Vector3(1.6, 0.9, 0.06), _make_mat(Color(0.82, 0.90, 0.95), 0.08, 0.75), false)
	_sign_label(Vector3(-2.0, 2.55, -16.8), "കിടപ്പുമുറി B", 0.0, Color(0.98, 0.82, 0.42), 0.0065)

func _build_bathroom() -> void:
	# Shower partition walls (glass)
	_box(Vector3(6.2, 1.1, -14.8), Vector3(0.1, 2.2, 2.2), _mat_glass)
	_box(Vector3(9.8, 1.1, -14.8), Vector3(0.1, 2.2, 2.2), _mat_glass)
	# Double vanity counter
	_box(Vector3(8.0, 0.46, -15.8), Vector3(3.4, 0.92, 0.85), _make_mat(Color(0.92, 0.95, 0.96), 0.3))
	_box(Vector3(8.0, 1.45, -16.25), Vector3(3.0, 1.0, 0.06), _make_mat(Color(0.82, 0.92, 0.96), 0.06, 0.85), false)
	_sign_label(Vector3(8.0, 2.55, -16.8), "കുളിമുറി", 0.0, Color(0.45, 0.92, 0.92), 0.0065)
	_add_station("bathroom_use", Vector3(8.0, 0, -12.2), "ശുചിത്വം നേടൂ (ശുചിത്വം +45)", "shower")

func _build_confession_room() -> void:
	# Iconic glowing LED arch ring & plush chair!
	var torus := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.15; tm.outer_radius = 1.32
	torus.mesh = tm
	torus.material_override = _mat_gold_glow
	torus.position = Vector3(16.0, 1.45, -15.6)
	torus.rotation_degrees = Vector3(90, 0, 0)
	add_child(torus)
	# Plush velvet chair
	_box(Vector3(16.0, 0.36, -14.6), Vector3(1.5, 0.65, 1.1), _make_mat(Color(0.58, 0.12, 0.22), 0.78))
	_box(Vector3(16.0, 1.0, -15.1), Vector3(1.5, 0.95, 0.28), _make_mat(Color(0.58, 0.12, 0.22), 0.78))
	_sign_label(Vector3(16.0, 2.55, -16.6), "കൺഫെഷൻ മുറി", 0.0, Color(0.98, 0.82, 0.42), 0.006)
	_add_station("confession_use", Vector3(16.0, 0, -11.5), "കൺഫെഷൻ മുറിയിൽ സംസാരിക്കൂ", "confess")

func _build_activity_area() -> void:
	# Task podiums & gym equipment
	_box(Vector3(15.0, 0.55, -4.4), Vector3(2.8, 1.1, 0.9), _mat_wall_accent)
	_box(Vector3(15.0, 1.15, -4.4), Vector3(2.9, 0.1, 1.0), _mat_teal_glow, false)
	# Exercise bench
	_box(Vector3(17.8, 0.32, 2.8), Vector3(0.75, 0.55, 2.0), _mat_dark)
	_box(Vector3(12.2, 0.28, 3.6), Vector3(1.4, 0.22, 0.45), _make_mat(Color(0.85, 0.35, 0.22), 0.6))
	_sign_label(Vector3(15.0, 2.55, -5.5), "പ്രവർത്തന വേദി", 0.0, Color(0.32, 0.95, 0.92), 0.0065)
	_add_station("task_start", Vector3(15.0, 0, -1.5), "ഇന്നത്തെ ചുമതല തുടങ്ങൂ!", "task")

func _add_palm(pos: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.16; cm.bottom_radius = 0.28; cm.height = 3.8; cm.radial_segments = 8
	trunk.mesh = cm
	trunk.material_override = _make_mat(Color(0.42, 0.30, 0.20), 0.9)
	trunk.position = pos + Vector3(0, 1.9, 0)
	add_child(trunk)
	var leaf_mat := _make_mat(Color(0.18, 0.48, 0.20), 0.78)
	for i in range(6):
		var a: float = float(i) * (TAU / 6.0)
		var frond := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(0.48, 0.08, 2.4)
		frond.mesh = fm
		frond.material_override = leaf_mat
		frond.position = pos + Vector3(sin(a) * 1.0, 3.8, cos(a) * 1.0)
		frond.rotation_degrees = Vector3(22, rad_to_deg(a), 0)
		add_child(frond)

func _add_plant(pos: Vector3) -> void:
	var pot := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.28; pm.bottom_radius = 0.20; pm.height = 0.48; pm.radial_segments = 10
	pot.mesh = pm
	pot.material_override = _make_mat(Color(0.68, 0.38, 0.24), 0.75)
	pot.position = pos + Vector3(0, 0.24, 0)
	add_child(pot)
	var bush := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.46; bm.height = 0.92; bm.radial_segments = 10; bm.rings = 6
	bush.mesh = bm
	bush.material_override = _make_mat(Color(0.20, 0.50, 0.24), 0.8)
	bush.position = pos + Vector3(0, 0.74, 0)
	add_child(bush)

func _build_garden() -> void:
	_add_palm(Vector3(-6.8, 0, 9.2))
	_add_palm(Vector3(-1.4, 0, 15.2))
	_add_plant(Vector3(-6.6, 0, 14.5))
	_add_plant(Vector3(-1.6, 0, 9.5))
	# Garden bench
	_box(Vector3(-4.2, 0.26, 12.6), Vector3(2.0, 0.45, 0.6), _mat_teak)
	_box(Vector3(-4.2, 0.62, 12.88), Vector3(2.0, 0.42, 0.12), _mat_teak)
	_sign_label(Vector3(-4.0, 2.35, 8.2), "പൂന്തോട്ടം", 0.0, Color(0.55, 0.96, 0.58), 0.0065)
	_add_station("garden_relax", Vector3(-4.2, 0, 11.2), "പൂന്തോട്ടത്തിൽ വിശ്രമിക്കൂ (സമ്മർദ്ദം -20)", "relax")

func _build_pool() -> void:
	# White pool coping border
	_box(Vector3(15.2, 0.12, 12.2), Vector3(6.6, 0.24, 5.2), _make_mat(Color(0.92, 0.92, 0.90), 0.35), false)
	# Animated shimmering turquoise water shader
	var water_mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, specular_schlick_ggx;
void fragment() {
	float w = sin(UV.x * 18.0 + TIME * 1.8) * cos(UV.y * 16.0 - TIME * 1.5);
	ALBEDO = mix(vec3(0.06, 0.46, 0.62), vec3(0.22, 0.80, 0.88), w * 0.5 + 0.5);
	ROUGHNESS = 0.09;
	METALLIC = 0.05;
	ALPHA = 0.88;
}
"""
	water_mat.shader = sh
	_box(Vector3(15.2, 0.22, 12.2), Vector3(5.8, 0.06, 4.4), water_mat, false)
	# 2 Loungers
	_box(Vector3(11.4, 0.22, 10.6), Vector3(0.85, 0.36, 1.9), _make_mat(Color(0.95, 0.93, 0.88), 0.7))
	_box(Vector3(11.4, 0.22, 13.8), Vector3(0.85, 0.36, 1.9), _make_mat(Color(0.95, 0.93, 0.88), 0.7))
	_sign_label(Vector3(15.2, 2.35, 8.2), "നീന്തൽക്കുളം", 0.0, Color(0.42, 0.94, 1.0), 0.0065)

func _build_main_entrance() -> void:
	# Grand entrance arch pillars & backlit title sign
	_box(Vector3(1.6, 1.8, 16.8), Vector3(0.6, 3.6, 0.6), _mat_wall_accent)
	_box(Vector3(6.8, 1.8, 16.8), Vector3(0.6, 3.6, 0.6), _mat_wall_accent)
	_box(Vector3(4.2, 3.55, 16.8), Vector3(6.0, 0.65, 0.7), _mat_gold)
	_sign_label(Vector3(4.2, 3.55, 17.22), "കണ്ണാടി വീട്", 0.0, Color(0.08, 0.09, 0.14), 0.008)
	_sign_label(Vector3(4.2, 3.55, 16.38), "പ്രധാന കവാടം", 180.0, Color(0.08, 0.09, 0.14), 0.0065)

func _build_nomination_area() -> void:
	# 3 Dramatic Nomination Podiums
	for i in range(3):
		var px: float = -16.8 + float(i) * 2.8
		_box(Vector3(px, 0.62, 23.0), Vector3(0.95, 1.24, 0.95), _mat_wall_accent)
		_box(Vector3(px, 1.26, 23.0), Vector3(1.02, 0.08, 1.02), _mat_gold_glow, false)
	_sign_label(Vector3(-14.0, 2.55, 24.4), "നാമനിർദ്ദേശ വേദി", 180.0, Color(0.98, 0.74, 0.28), 0.007)
	_add_station("nomination_go", Vector3(-14.0, 0, 20.6), "നാമനിർദ്ദേശം / വോട്ടെടുപ്പ്", "vote")

func _build_elimination_stage() -> void:
	# Elevated circular stage + gold trim + trophy pedestal
	var stage := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 4.2; cm.bottom_radius = 4.5; cm.height = 0.28; cm.radial_segments = 24
	stage.mesh = cm
	stage.material_override = _mat_wall_accent
	stage.position = Vector3(0.5, 0.14, 21.8)
	add_child(stage)
	var trim := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 4.15; tm.outer_radius = 4.30
	trim.mesh = tm
	trim.material_override = _mat_gold_glow
	trim.position = Vector3(0.5, 0.29, 21.8)
	add_child(trim)
	# Finale Trophy Pedestal
	_box(Vector3(0.5, 0.75, 23.8), Vector3(0.9, 1.2, 0.9), _mat_dark)
	var cup := MeshInstance3D.new()
	var cupm := CylinderMesh.new()
	cupm.top_radius = 0.26; cupm.bottom_radius = 0.12; cupm.height = 0.56; cupm.radial_segments = 12
	cup.mesh = cupm
	cup.material_override = _mat_gold
	cup.position = Vector3(0.5, 1.65, 23.8)
	add_child(cup)
	_sign_label(Vector3(0.5, 2.9, 24.8), "പുറത്താക്കൽ വേദി", 180.0, Color(0.98, 0.78, 0.30), 0.008)

func _build_lighting_and_sky() -> void:
	# Warm golden-hour Kerala sky + single directional sun (shadow quality scaled by settings)
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.34, 0.62)
	sky_mat.sky_horizon_color = Color(0.94, 0.74, 0.54)
	sky_mat.ground_bottom_color = Color(0.10, 0.12, 0.16)
	sky_mat.ground_horizon_color = Color(0.55, 0.48, 0.40)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.name = "SunLight"
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.light_energy = 0.92
	var q: String = String(GameState.settings.get("graphics_quality", "medium"))
	sun.shadow_enabled = (q != "low")
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)

	# 4 optimized hero OmniLights (kept low for steady Android FPS!)
	var hero_lights := [
		[Vector3(0, 3.8, 0), Color(1.0, 0.90, 0.72), 1.6, 16.0],
		[Vector3(16, 3.0, -13), Color(1.0, 0.76, 0.40), 1.8, 9.0],
		[Vector3(-15, 3.2, -1), Color(1.0, 0.94, 0.82), 1.3, 12.0],
		[Vector3(0.5, 4.2, 21.8), Color(0.45, 0.90, 0.96), 2.0, 14.0]
	]
	for ld in hero_lights:
		var ol := OmniLight3D.new()
		ol.position = ld[0]
		ol.light_color = ld[1]
		ol.light_energy = ld[2]
		ol.omni_range = ld[3]
		ol.shadow_enabled = false
		add_child(ol)

static func get_location_at(pos: Vector3) -> String:
	var p2 := Vector2(pos.x, pos.z)
	for rid in ROOM_RECTS.keys():
		var r: Rect2 = ROOM_RECTS[rid]
		if r.has_point(p2):
			return String(rid)
	return "living_room"

static func get_room_waypoint(room_id: String, seed_idx: int = 0) -> Vector3:
	var arr: Array = ROOM_WAYPOINTS.get(room_id, ROOM_WAYPOINTS["living_room"])
	return arr[abs(seed_idx) % arr.size()]
