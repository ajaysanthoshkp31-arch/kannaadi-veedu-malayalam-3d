class_name HumanoidBuilder
extends RefCounted
## v2.0 Anatomical 3D Human Generator using lofted SurfaceTool ArrayMeshes, PBR skin/normal maps,
## textured iris eyes, sculpted ears/nose/lips, layered hairstyles, age cues & contact shadows.

static var _skin_detail: Texture2D = null
static var _skin_normal: Texture2D = null
static var _fabric_tex: Texture2D = null
static var _iris_tex: Texture2D = null
static var _shadow_tex: Texture2D = null
static var _mesh_cache: Dictionary = {}

static func _load_tex(path: String) -> Texture2D:
	return load(path) if ResourceLoader.exists(path) else null

static func _ensure_textures() -> void:
	if _skin_detail == null: _skin_detail = _load_tex("res://assets/textures/skin_detail.png")
	if _skin_normal == null: _skin_normal = _load_tex("res://assets/textures/skin_normal.png")
	if _fabric_tex == null: _fabric_tex = _load_tex("res://assets/textures/fabric_weave.png")
	if _iris_tex == null: _iris_tex = _load_tex("res://assets/textures/eye_iris.png")
	if _shadow_tex == null: _shadow_tex = _load_tex("res://assets/textures/contact_shadow.png")

static func _skin_mat(hex: String) -> StandardMaterial3D:
	_ensure_textures()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.html(hex)
	if _skin_detail:
		m.albedo_texture = _skin_detail
		m.uv1_scale = Vector3(2.0, 2.0, 2.0)
	if _skin_normal:
		m.normal_enabled = true
		m.normal_texture = _skin_normal
		m.normal_scale = 0.24
	m.roughness = 0.65
	m.metallic = 0.0
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	m.rim_enabled = true
	m.rim = 0.16
	m.rim_tint = 0.72
	return m

static func _fabric_mat(hex: String, rough: float = 0.84, sheen: float = 0.0) -> StandardMaterial3D:
	_ensure_textures()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.html(hex)
	if _fabric_tex:
		m.albedo_texture = _fabric_tex
		m.uv1_scale = Vector3(3.5, 3.5, 3.5)
	m.roughness = rough
	m.metallic = sheen
	return m

static func _hair_mat(hex: String, age: int) -> StandardMaterial3D:
	var c := Color.html(hex)
	if age >= 44:
		c = c.lerp(Color(0.58, 0.56, 0.55), 0.34)
	elif age >= 38:
		c = c.lerp(Color(0.42, 0.40, 0.39), 0.14)
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.52
	m.metallic = 0.04
	m.rim_enabled = true
	m.rim = 0.14
	return m

static func _simple_mat(col: Color, rough: float = 0.45, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

## Generates a smooth lofted organic tube from profile rings: Array of [y, rx, rz, z_offset]
static func _loft_mesh(cache_key: String, rings: Array, segs: int = 18, cap_top: bool = true, cap_bot: bool = true) -> ArrayMesh:
	if _mesh_cache.has(cache_key):
		return _mesh_cache[cache_key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var num_r: int = rings.size()
	for ri in range(num_r - 1):
		var r0: Array = rings[ri]
		var r1: Array = rings[ri + 1]
		var y0: float = float(r0[0]); var rx0: float = float(r0[1]); var rz0: float = float(r0[2]); var zo0: float = float(r0[3])
		var y1: float = float(r1[0]); var rx1: float = float(r1[1]); var rz1: float = float(r1[2]); var zo1: float = float(r1[3])
		var v0: float = float(ri) / float(num_r - 1)
		var v1: float = float(ri + 1) / float(num_r - 1)
		for si in range(segs):
			var a0: float = TAU * float(si) / float(segs)
			var a1: float = TAU * float(si + 1) / float(segs)
			var u0: float = float(si) / float(segs)
			var u1: float = float(si + 1) / float(segs)
			var p00 := Vector3(cos(a0) * rx0, y0, sin(a0) * rz0 + zo0)
			var p10 := Vector3(cos(a1) * rx0, y0, sin(a1) * rz0 + zo0)
			var p01 := Vector3(cos(a0) * rx1, y1, sin(a0) * rz1 + zo1)
			var p11 := Vector3(cos(a1) * rx1, y1, sin(a1) * rz1 + zo1)
			st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
			st.set_uv(Vector2(u1, v0)); st.add_vertex(p10)
			st.set_uv(Vector2(u0, v1)); st.add_vertex(p01)
			st.set_uv(Vector2(u1, v0)); st.add_vertex(p10)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
			st.set_uv(Vector2(u0, v1)); st.add_vertex(p01)
	if cap_bot:
		var rb: Array = rings[0]
		var cb := Vector3(0, float(rb[0]), float(rb[3]))
		for si in range(segs):
			var a0: float = TAU * float(si) / float(segs)
			var a1: float = TAU * float(si + 1) / float(segs)
			st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(cb)
			st.set_uv(Vector2(1, 0)); st.add_vertex(Vector3(cos(a1) * float(rb[1]), float(rb[0]), sin(a1) * float(rb[2]) + float(rb[3])))
			st.set_uv(Vector2(0, 0)); st.add_vertex(Vector3(cos(a0) * float(rb[1]), float(rb[0]), sin(a0) * float(rb[2]) + float(rb[3])))
	if cap_top:
		var rt: Array = rings[num_r - 1]
		var ct := Vector3(0, float(rt[0]), float(rt[3]))
		for si in range(segs):
			var a0: float = TAU * float(si) / float(segs)
			var a1: float = TAU * float(si + 1) / float(segs)
			st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(ct)
			st.set_uv(Vector2(0, 1)); st.add_vertex(Vector3(cos(a0) * float(rt[1]), float(rt[0]), sin(a0) * float(rt[2]) + float(rt[3])))
			st.set_uv(Vector2(1, 1)); st.add_vertex(Vector3(cos(a1) * float(rt[1]), float(rt[0]), sin(a1) * float(rt[2]) + float(rt[3])))
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	_mesh_cache[cache_key] = mesh
	return mesh

static func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, nm: String = "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if nm != "": mi.name = nm
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi

static func build(profile: Dictionary, is_player: bool = false) -> Dictionary:
	_ensure_textures()
	var root := Node3D.new()
	root.name = "HumanoidVisual"

	var app: Dictionary = profile.get("appearance", {})
	var gender: String = String(profile.get("gender", "male"))
	var age: int = int(profile.get("age", 28))
	var is_fem: bool = (gender == "female")
	var skin_hex: String = String(app.get("skin_tone", "#C48B62"))
	var hair_hex: String = String(app.get("hair_color", "#1A1512"))
	var pri_hex: String = String(app.get("primary_color", "#23486E"))
	var sec_hex: String = String(app.get("secondary_color", "#22262E"))
	var acc_hex: String = String(app.get("accent_color", "#E8B84E"))
	var hair_style: String = String(app.get("hair_style", "short_crop"))
	var facial_hair: String = String(app.get("facial_hair", "none"))
	var clothing: String = String(app.get("clothing_style", "shirt_trouser"))
	var face_shape: String = String(app.get("face_shape", "oval"))
	var build_type: String = String(app.get("build_type", "average"))
	var h_scale: float = clampf(float(app.get("height_scale", 1.0)), 0.89, 1.13)
	var jaw_w: float = clampf(float(app.get("jaw_width", 1.0)), 0.86, 1.16)
	var nose_s: float = clampf(float(app.get("nose_scale", 1.0)), 0.86, 1.15)
	var eye_s: float = clampf(float(app.get("eye_size", 1.0)), 0.88, 1.18)
	var brow_t: float = clampf(float(app.get("brow_thickness", 1.0)), 0.78, 1.40)

	var mat_skin := _skin_mat(skin_hex)
	var mat_blush := _skin_mat(Color.html(skin_hex).lerp(Color(0.76, 0.34, 0.32), 0.22).to_html(false))
	var mat_hair := _hair_mat(hair_hex, age)
	var mat_pri := _fabric_mat(pri_hex, 0.82, 0.05 if clothing in ["saree_drape", "blazer"] else 0.0)
	var mat_sec := _fabric_mat(sec_hex, 0.86)
	var mat_acc := _fabric_mat(acc_hex, 0.48, 0.25 if clothing == "saree_drape" else 0.05)
	var mat_shoe := _simple_mat(Color(0.14, 0.11, 0.10), 0.42, 0.12)
	var mat_lip := _simple_mat(Color.html(skin_hex).lerp(Color(0.62, 0.22, 0.25) if is_fem else Color(0.50, 0.22, 0.22), 0.56), 0.42)

	var sh_w: float = 0.215 if not is_fem else 0.184
	var ch_d: float = 0.126 if not is_fem else 0.122
	var wa_w: float = 0.146 if not is_fem else 0.118
	var hip_w: float = 0.138 if not is_fem else 0.162
	match build_type:
		"slim": sh_w *= 0.91; wa_w *= 0.86; hip_w *= 0.91; ch_d *= 0.90
		"athletic": sh_w *= 1.09; wa_w *= 0.95; hip_w *= 0.98; ch_d *= 1.06
		"broad": sh_w *= 1.15; wa_w *= 1.12; hip_w *= 1.08; ch_d *= 1.16
		"curvy": sh_w *= 0.97; wa_w *= 1.02; hip_w *= 1.16; ch_d *= 1.09

	root.scale = Vector3(h_scale, h_scale, h_scale)

	# Grounded soft contact shadow decal right at Y = 0.009
	if _shadow_tex:
		var sh_mi := MeshInstance3D.new()
		var qm := QuadMesh.new(); qm.size = Vector2(0.84, 0.84)
		sh_mi.mesh = qm
		var sm := StandardMaterial3D.new()
		sm.albedo_texture = _shadow_tex
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sh_mi.material_override = sm
		sh_mi.position = Vector3(0, 0.009, 0)
		sh_mi.rotation_degrees = Vector3(-90, 0, 0)
		sh_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(sh_mi)

	var hip := Node3D.new()
	hip.name = "Hip"
	hip.position = Vector3(0, 0.90, 0)
	root.add_child(hip)
	var joints: Dictionary = {"hip": hip}

	# Smooth sculpted pelvis loft
	var pelv_m := _loft_mesh("pelvis_%s_%s" % [gender, build_type], [
		[-0.08, hip_w * 0.96, 0.105, 0.004],
		[0.00, hip_w * 1.02, 0.115, 0.0],
		[0.10, wa_w * 0.98, 0.100, 0.0]
	], 18)
	_add_mesh(hip, pelv_m, mat_sec, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "Pelvis")

	# Smooth sculpted anatomical Legs & Grounded Shoes (soles at Y = 0.0!)
	var leg_x: float = hip_w * 0.54
	var lt: float = 0.070 if build_type != "slim" else 0.060
	if build_type in ["curvy", "broad"]: lt = 0.079
	var thigh_m := _loft_mesh("thigh_%.3f" % lt, [
		[-0.43, lt * 0.72, lt * 0.72, 0.0],
		[-0.28, lt * 0.86, lt * 0.88, -0.006],
		[-0.12, lt * 0.98, lt * 1.02, -0.004],
		[0.0, lt * 1.02, lt * 1.02, 0.0]
	], 14)
	var calf_m := _loft_mesh("calf_%.3f" % lt, [
		[-0.37, lt * 0.48, lt * 0.52, 0.005],
		[-0.24, lt * 0.62, lt * 0.68, 0.009],
		[-0.11, lt * 0.74, lt * 0.78, 0.008],
		[0.0, lt * 0.71, lt * 0.71, 0.0]
	], 14)

	for side in [-1, 1]:
		var sname: String = "l" if side < 0 else "r"
		var leg_piv := Node3D.new()
		leg_piv.name = "Leg_" + sname
		leg_piv.position = Vector3(leg_x * side, -0.02, 0)
		hip.add_child(leg_piv)

		var l_mat := mat_pri if clothing in ["saree_drape", "ethnic_dress"] else mat_sec
		_add_mesh(leg_piv, thigh_m, l_mat, Vector3.ZERO)

		var shin_piv := Node3D.new()
		shin_piv.name = "Shin_" + sname
		shin_piv.position = Vector3(0, -0.43, 0)
		leg_piv.add_child(shin_piv)
		_add_mesh(shin_piv, calf_m, l_mat if clothing != "ethnic_dress" else mat_skin, Vector3.ZERO)

		# Sculpted rounded shoe / sandal resting cleanly at Y=0.0
		var shoe_m := _loft_mesh("shoe", [
			[-0.45, 0.046, 0.098, -0.036],
			[-0.405, 0.049, 0.104, -0.038],
			[-0.375, 0.042, 0.068, -0.008]
		], 12)
		_add_mesh(shin_piv, shoe_m, mat_shoe, Vector3.ZERO)

		joints["leg_" + sname] = leg_piv
		joints["shin_" + sname] = shin_piv

	# Smooth contoured Torso (waist -> ribs -> chest -> trapezius neck base)
	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0, 0.09, 0)
	hip.add_child(torso)
	joints["torso"] = torso

	var chest_bump: float = -0.020 if is_fem else -0.008
	var torso_m := _loft_mesh("torso_%s_%s" % [gender, build_type], [
		[0.00, wa_w * 0.96, 0.096, 0.0],
		[0.14, wa_w * 1.04, 0.108, -0.005],
		[0.27, sh_w * 0.78, ch_d, chest_bump],
		[0.39, sh_w * 0.94, ch_d * 0.90, -0.004],
		[0.45, sh_w * 0.62, 0.072, 0.004],
		[0.49, 0.056, 0.056, 0.0]
	], 20)
	_add_mesh(torso, torso_m, mat_pri, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "Chest")

	# Layered authentic Kerala & modern garments
	match clothing:
		"kurta":
			var hem := _loft_mesh("kurta_hem_%s" % build_type, [
				[-0.30, hip_w * 1.24, 0.135, 0.0],
				[-0.12, hip_w * 1.12, 0.124, 0.0],
				[0.02, wa_w * 1.00, 0.104, 0.0]
			], 18)
			_add_mesh(torso, hem, mat_pri, Vector3.ZERO)
			var placket := BoxMesh.new(); placket.size = Vector3(0.036, 0.22, 0.018)
			_add_mesh(torso, placket, mat_acc, Vector3(0, 0.30, -ch_d - 0.002))
		"saree_drape":
			var sk := _loft_mesh("saree_skirt_%s" % build_type, [
				[-0.84, hip_w * 1.48, 0.175, 0.0],
				[-0.45, hip_w * 1.24, 0.145, 0.0],
				[0.02, hip_w * 1.02, 0.116, 0.0]
			], 20)
			_add_mesh(hip, sk, mat_pri, Vector3.ZERO)
			var kasavu := _loft_mesh("saree_border_%s" % build_type, [
				[-0.84, hip_w * 1.50, 0.177, 0.0],
				[-0.73, hip_w * 1.44, 0.168, 0.0]
			], 20, false, false)
			_add_mesh(hip, kasavu, mat_acc, Vector3.ZERO)
			var pallu := BoxMesh.new(); pallu.size = Vector3(0.10, 0.48, 0.22)
			_add_mesh(torso, pallu, mat_sec, Vector3(-sh_w * 0.48, 0.22, 0.0), Vector3(0, 0, -25))
		"churidar":
			var tunic := _loft_mesh("churidar_%s" % build_type, [
				[-0.34, hip_w * 1.32, 0.148, 0.0],
				[-0.14, hip_w * 1.16, 0.128, 0.0],
				[0.02, wa_w * 1.00, 0.104, 0.0]
			], 18)
			_add_mesh(torso, tunic, mat_pri, Vector3.ZERO)
			var dup := TorusMesh.new(); dup.inner_radius = 0.09; dup.outer_radius = 0.135
			_add_mesh(torso, dup, mat_sec, Vector3(0, 0.36, -0.02), Vector3(28, 0, 0), Vector3(1.15, 0.55, 1.0))
		"ethnic_dress":
			var flare := _loft_mesh("ethnic_%s" % build_type, [
				[-0.56, hip_w * 1.62, 0.195, 0.0],
				[-0.25, hip_w * 1.28, 0.155, 0.0],
				[0.04, wa_w * 1.00, 0.106, 0.0]
			], 20)
			_add_mesh(hip, flare, mat_pri, Vector3.ZERO)
			var belt := CylinderMesh.new(); belt.top_radius = wa_w * 1.04; belt.bottom_radius = wa_w * 1.06; belt.height = 0.042; belt.radial_segments = 18
			_add_mesh(torso, belt, mat_acc, Vector3(0, 0.06, 0), Vector3.ZERO, Vector3(1, 1, 0.78))
		"blazer":
			var inner := BoxMesh.new(); inner.size = Vector3(0.095, 0.33, 0.028)
			_add_mesh(torso, inner, mat_sec, Vector3(0, 0.28, -ch_d - 0.004))
			var tie := BoxMesh.new(); tie.size = Vector3(0.028, 0.25, 0.030)
			_add_mesh(torso, tie, mat_acc, Vector3(0, 0.26, -ch_d - 0.010))
		"hoodie_jeans":
			var hood := TorusMesh.new(); hood.inner_radius = 0.070; hood.outer_radius = 0.118
			_add_mesh(torso, hood, mat_pri, Vector3(0, 0.44, 0.018), Vector3(18, 0, 0))
		"shirt_trouser", "polo_chino":
			var collar := TorusMesh.new(); collar.inner_radius = 0.056; collar.outer_radius = 0.088
			_add_mesh(torso, collar, mat_pri, Vector3(0, 0.44, 0.002), Vector3(10, 0, 0))
			var pkt := BoxMesh.new(); pkt.size = Vector3(0.052, 0.052, 0.016)
			_add_mesh(torso, pkt, mat_acc, Vector3(0.075, 0.30, -ch_d - 0.004))
		"jacket_cargo":
			var zip := BoxMesh.new(); zip.size = Vector3(0.018, 0.42, 0.026)
			_add_mesh(torso, zip, mat_acc, Vector3(0, 0.22, -ch_d - 0.008))

	# Smooth sculpted Arms + Hands + Fingers
	var uarm_m := _loft_mesh("uarm", [
		[-0.27, 0.036, 0.036, 0.0],
		[-0.14, 0.044, 0.046, 0.0],
		[0.0, 0.049, 0.049, 0.0]
	], 12)
	var farm_m := _loft_mesh("farm", [
		[-0.24, 0.026, 0.028, 0.0],
		[-0.12, 0.034, 0.036, 0.0],
		[0.0, 0.036, 0.036, 0.0]
	], 12)
	var long_sleeve: bool = clothing in ["shirt_trouser", "kurta", "blazer", "hoodie_jeans", "jacket_cargo", "churidar"]
	for side in [-1, 1]:
		var sname: String = "l" if side < 0 else "r"
		var sh_m := SphereMesh.new(); sh_m.radius = 0.054; sh_m.height = 0.108; sh_m.radial_segments = 12; sh_m.rings = 8
		_add_mesh(torso, sh_m, mat_pri, Vector3(sh_w * side, 0.38, 0))

		var arm_piv := Node3D.new()
		arm_piv.name = "Arm_" + sname
		arm_piv.position = Vector3(sh_w * side, 0.38, 0)
		torso.add_child(arm_piv)
		_add_mesh(arm_piv, uarm_m, mat_pri if long_sleeve else mat_skin, Vector3.ZERO)

		var fore_piv := Node3D.new()
		fore_piv.name = "Forearm_" + sname
		fore_piv.position = Vector3(0, -0.27, 0)
		arm_piv.add_child(fore_piv)
		var elbow_m := SphereMesh.new(); elbow_m.radius = 0.036; elbow_m.height = 0.072; elbow_m.radial_segments = 10; elbow_m.rings = 6
		_add_mesh(fore_piv, elbow_m, mat_pri if long_sleeve else mat_skin, Vector3.ZERO)
		_add_mesh(fore_piv, farm_m, mat_pri if clothing in ["blazer", "hoodie_jeans", "jacket_cargo"] else mat_skin, Vector3.ZERO)

		var hand := Node3D.new(); hand.position = Vector3(0, -0.26, 0); fore_piv.add_child(hand)
		var palm_m := SphereMesh.new(); palm_m.radius = 0.032; palm_m.height = 0.064; palm_m.radial_segments = 10; palm_m.rings = 6
		_add_mesh(hand, palm_m, mat_skin, Vector3(0, -0.012, 0), Vector3.ZERO, Vector3(0.88, 1.15, 0.52))
		var fm := CylinderMesh.new(); fm.top_radius = 0.0075; fm.bottom_radius = 0.0055; fm.height = 0.048; fm.radial_segments = 6
		for fi in range(4):
			var fx: float = -0.017 + float(fi) * 0.0113
			_add_mesh(hand, fm, mat_skin, Vector3(fx, -0.056, 0))
		var tm := CylinderMesh.new(); tm.top_radius = 0.0085; tm.bottom_radius = 0.0065; tm.height = 0.038; tm.radial_segments = 6
		_add_mesh(hand, tm, mat_skin, Vector3(-0.028 * side, -0.018, -0.012), Vector3(0, 0, 34 * side))

		joints["arm_" + sname] = arm_piv
		joints["forearm_" + sname] = fore_piv

	# Graceful tapered neck
	var neck_m := _loft_mesh("neck", [
		[0.44, 0.058, 0.058, 0.002],
		[0.54, 0.047, 0.050, -0.004]
	], 14)
	_add_mesh(torso, neck_m, mat_skin, Vector3.ZERO)

	# Sculpted Anatomical Head & Face
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 0.625, 0)
	torso.add_child(head)
	joints["head"] = head

	var hs := Vector3(1.0, 1.12, 1.04)
	match face_shape:
		"round": hs = Vector3(1.06, 1.06, 1.03)
		"square": hs = Vector3(1.05, 1.09, 1.03)
		"heart": hs = Vector3(0.98, 1.14, 1.02)
		"angular": hs = Vector3(0.95, 1.15, 1.06)
		"broad": hs = Vector3(1.08, 1.08, 1.05)

	var cranium_m := SphereMesh.new(); cranium_m.radius = 0.114; cranium_m.height = 0.228; cranium_m.radial_segments = 22; cranium_m.rings = 14
	_add_mesh(head, cranium_m, mat_skin, Vector3(0, 0.014, 0), Vector3.ZERO, hs, "Cranium")

	var jaw_m := SphereMesh.new(); jaw_m.radius = 0.078; jaw_m.height = 0.156; jaw_m.radial_segments = 16; jaw_m.rings = 10
	_add_mesh(head, jaw_m, mat_skin, Vector3(0, -0.052, -0.022), Vector3.ZERO, Vector3(jaw_w * 0.94, 0.80, 0.88))

	# Subtle warm cheek fullness
	var chk_m := SphereMesh.new(); chk_m.radius = 0.030; chk_m.height = 0.060; chk_m.radial_segments = 8; chk_m.rings = 6
	for side in [-1, 1]:
		_add_mesh(head, chk_m, mat_blush, Vector3(0.058 * side, -0.012, -0.088 * hs.z), Vector3.ZERO, Vector3(1.05, 0.72, 0.50))

	# Curved Ears
	var ear_m := SphereMesh.new(); ear_m.radius = 0.025; ear_m.height = 0.050; ear_m.radial_segments = 10; ear_m.rings = 6
	_add_mesh(head, ear_m, mat_skin, Vector3(-0.114 * hs.x, 0.004, 0.008), Vector3(0, -10, 0), Vector3(0.42, 1.15, 0.82))
	_add_mesh(head, ear_m, mat_skin, Vector3(0.114 * hs.x, 0.004, 0.008), Vector3(0, 10, 0), Vector3(0.42, 1.15, 0.82))

	# Smooth sculpted nose bridge + tip + subtle nostrils (NO boxy cube nose!)
	var bridge_m := _loft_mesh("nose_%.2f" % nose_s, [
		[-0.022, 0.015 * nose_s, 0.018 * nose_s, -0.008],
		[0.016, 0.010 * nose_s, 0.011 * nose_s, 0.0]
	], 10)
	_add_mesh(head, bridge_m, mat_skin, Vector3(0, -0.004, -0.116 * hs.z), Vector3(14, 0, 0))
	var tip_m := SphereMesh.new(); tip_m.radius = 0.015 * nose_s; tip_m.height = 0.030 * nose_s; tip_m.radial_segments = 10; tip_m.rings = 6
	_add_mesh(head, tip_m, mat_skin, Vector3(0, -0.025, -0.128 * hs.z), Vector3.ZERO, Vector3(1.15, 0.82, 0.92))

	# Textured realistic Eyes (iris_brown PNG + glossy cornea sheen + eyelid + arched eyebrow!)
	var mat_eye := StandardMaterial3D.new()
	if _iris_tex:
		mat_eye.albedo_texture = _iris_tex
	mat_eye.roughness = 0.12
	mat_eye.metallic = 0.04
	for side in [-1, 1]:
		var sname: String = "l" if side < 0 else "r"
		var ex: float = 0.041 * side
		var ey: float = 0.022
		var ez: float = -0.101 * hs.z
		var eye_m := SphereMesh.new(); eye_m.radius = 0.017 * eye_s; eye_m.height = 0.034 * eye_s; eye_m.radial_segments = 12; eye_m.rings = 8
		var emi := _add_mesh(head, eye_m, mat_eye, Vector3(ex, ey, ez), Vector3(0, -90, 0), Vector3(0.75, 0.92, 1.12))
		emi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		var lid := MeshInstance3D.new()
		var lm := SphereMesh.new(); lm.radius = 0.0185 * eye_s; lm.height = 0.037 * eye_s; lm.radial_segments = 10; lm.rings = 6
		lid.mesh = lm; lid.material_override = mat_skin
		lid.position = Vector3(ex, ey + 0.011 * eye_s, ez - 0.002)
		lid.scale = Vector3(1.18, 0.22, 0.82)
		head.add_child(lid)
		joints["eyelid_" + sname] = lid

		var brow := Node3D.new()
		brow.position = Vector3(ex, ey + 0.030, ez - 0.006)
		head.add_child(brow)
		var bm := SphereMesh.new(); bm.radius = 0.009; bm.height = 0.018; bm.radial_segments = 8; bm.rings = 4
		_add_mesh(brow, bm, mat_hair, Vector3.ZERO, Vector3(0, 0, -6 * side), Vector3(2.3 * eye_s, 0.45 * brow_t, 0.65))
		joints["brow_" + sname] = brow

	# Smooth curved Lips + animated lip-sync jaw
	var ulip_m := SphereMesh.new(); ulip_m.radius = 0.012; ulip_m.height = 0.024; ulip_m.radial_segments = 10; ulip_m.rings = 6
	_add_mesh(head, ulip_m, mat_lip, Vector3(0, -0.056, -0.104 * hs.z), Vector3.ZERO, Vector3(1.9, 0.42, 0.65))
	var jaw_node := Node3D.new(); jaw_node.name = "MouthJaw"
	jaw_node.position = Vector3(0, -0.065, -0.102 * hs.z)
	head.add_child(jaw_node)
	_add_mesh(jaw_node, ulip_m, mat_lip, Vector3.ZERO, Vector3.ZERO, Vector3(1.75, 0.46, 0.62))
	joints["jaw"] = jaw_node

	# Facial hair
	match facial_hair:
		"stubble":
			var st_m := _simple_mat(Color.html(hair_hex).lerp(Color.html(skin_hex), 0.56), 0.86)
			var sb := SphereMesh.new(); sb.radius = 0.079; sb.height = 0.158; sb.radial_segments = 14; sb.rings = 8
			_add_mesh(head, sb, st_m, Vector3(0, -0.060, -0.024), Vector3.ZERO, Vector3(jaw_w * 0.96, 0.68, 0.89))
		"mustache":
			var mst := SphereMesh.new(); mst.radius = 0.012; mst.height = 0.024; mst.radial_segments = 10; mst.rings = 6
			_add_mesh(head, mst, mat_hair, Vector3(0, -0.044, -0.112 * hs.z), Vector3.ZERO, Vector3(2.4, 0.52, 0.72))
		"beard":
			var mst2 := SphereMesh.new(); mst2.radius = 0.013; mst2.height = 0.026; mst2.radial_segments = 10; mst2.rings = 6
			_add_mesh(head, mst2, mat_hair, Vector3(0, -0.044, -0.112 * hs.z), Vector3.ZERO, Vector3(2.5, 0.55, 0.72))
			var bd := SphereMesh.new(); bd.radius = 0.084; bd.height = 0.168; bd.radial_segments = 16; bd.rings = 10
			_add_mesh(head, bd, mat_hair, Vector3(0, -0.072, -0.022), Vector3.ZERO, Vector3(jaw_w * 0.99, 0.88, 0.92))
		"goatee":
			var gt := SphereMesh.new(); gt.radius = 0.020; gt.height = 0.040; gt.radial_segments = 10; gt.rings = 6
			_add_mesh(head, gt, mat_hair, Vector3(0, -0.080, -0.095 * hs.z), Vector3.ZERO, Vector3(1.0, 1.1, 0.65))

	_build_hair(head, hair_style, mat_hair, hs)

	if is_player:
		var ring_m := TorusMesh.new(); ring_m.inner_radius = 0.30; ring_m.outer_radius = 0.34
		var rmat := _simple_mat(Color(0.96, 0.72, 0.26, 0.78), 0.28)
		rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rmat.emission_enabled = true; rmat.emission = Color(0.96, 0.72, 0.26); rmat.emission_energy_multiplier = 0.9
		_add_mesh(root, ring_m, rmat, Vector3(0, 0.016, 0), Vector3.ZERO, Vector3.ONE, "PlayerRing")

	var animator := HumanoidAnimator.new()
	animator.name = "HumanoidAnimator"
	animator.setup(joints, String(app.get("walk_style", "relaxed")))
	root.add_child(animator)

	return {"root": root, "joints": joints, "animator": animator}

static func _build_hair(head: Node3D, style: String, mat_hair: Material, hs: Vector3) -> void:
	var cap_m := SphereMesh.new(); cap_m.radius = 0.122; cap_m.height = 0.244; cap_m.radial_segments = 20; cap_m.rings = 12
	_add_mesh(head, cap_m, mat_hair, Vector3(0, 0.042, 0.014), Vector3.ZERO, hs * Vector3(1.01, 0.88, 1.01))
	match style:
		"short_crop", "fade":
			var top := SphereMesh.new(); top.radius = 0.121; top.height = 0.242; top.radial_segments = 16; top.rings = 10
			_add_mesh(head, top, mat_hair, Vector3(0, 0.068, 0.004), Vector3.ZERO, Vector3(1.02, 0.64, 1.04))
		"parted":
			var crest := SphereMesh.new(); crest.radius = 0.088; crest.height = 0.176; crest.radial_segments = 14; crest.rings = 8
			_add_mesh(head, crest, mat_hair, Vector3(0.032, 0.112, -0.028), Vector3(0, 0, -14), Vector3(1.16, 0.56, 1.12))
		"slick":
			var sl := SphereMesh.new(); sl.radius = 0.104; sl.height = 0.208; sl.radial_segments = 14; sl.rings = 8
			_add_mesh(head, sl, mat_hair, Vector3(0, 0.104, 0.015), Vector3(-12, 0, 0), Vector3(1.02, 0.56, 1.24))
		"curly_vol":
			var cm := SphereMesh.new(); cm.radius = 0.062; cm.height = 0.124; cm.radial_segments = 10; cm.rings = 6
			for p in [Vector3(-0.072, 0.118, -0.015), Vector3(-0.024, 0.128, -0.024), Vector3(0.026, 0.126, -0.020), Vector3(0.072, 0.115, -0.015), Vector3(-0.092, 0.065, 0.022), Vector3(0.092, 0.065, 0.022)]:
				_add_mesh(head, cm, mat_hair, p)
		"bun":
			var bun := SphereMesh.new(); bun.radius = 0.068; bun.height = 0.136; bun.radial_segments = 12; bun.rings = 8
			_add_mesh(head, bun, mat_hair, Vector3(0, 0.055, 0.145))
		"ponytail":
			var tail := _loft_mesh("ponytail", [[-0.18, 0.022, 0.022, 0.04], [-0.08, 0.036, 0.038, 0.02], [0.0, 0.044, 0.044, 0.0]], 12)
			_add_mesh(head, tail, mat_hair, Vector3(0, 0.06, 0.14), Vector3(18, 0, 0))
		"long_wave":
			var dr := _loft_mesh("long_wave", [[-0.24, 0.148, 0.092, 0.03], [-0.10, 0.132, 0.086, 0.015], [0.06, 0.126, 0.092, 0.0]], 16)
			_add_mesh(head, dr, mat_hair, Vector3(0, 0.04, 0.048))
		"bob":
			var bob := _loft_mesh("bob", [[-0.10, 0.134, 0.105, 0.01], [0.06, 0.126, 0.102, 0.0]], 16)
			_add_mesh(head, bob, mat_hair, Vector3(0, 0.02, 0.026))
		"braid":
			var br := _loft_mesh("braid", [[-0.30, 0.020, 0.020, 0.02], [-0.16, 0.030, 0.028, 0.01], [0.0, 0.036, 0.034, 0.0]], 10)
			_add_mesh(head, br, mat_hair, Vector3(0.03, 0.02, 0.13), Vector3(12, 0, -5))
