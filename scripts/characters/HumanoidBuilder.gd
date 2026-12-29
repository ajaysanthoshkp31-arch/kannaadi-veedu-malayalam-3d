class_name HumanoidBuilder
extends RefCounted
## Builds anatomical, articulated, grounded 3D human figures with unique faces, hair,
## proportions, South Indian skin tones, layered Kerala/modern clothing & facial animation joints.

static var _fabric_tex: Texture2D = null

static func _get_fabric_tex() -> Texture2D:
	if _fabric_tex == null and ResourceLoader.exists("res://assets/textures/fabric_weave.png"):
		_fabric_tex = load("res://assets/textures/fabric_weave.png")
	return _fabric_tex

static func _skin_mat(hex: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.html(hex)
	m.roughness = 0.62
	m.metallic = 0.0
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	m.rim_enabled = true
	m.rim = 0.12
	m.rim_tint = 0.65
	return m

static func _fabric_mat(hex: String, rough: float = 0.82) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.html(hex)
	var ft := _get_fabric_tex()
	if ft:
		m.albedo_texture = ft
		m.uv1_scale = Vector3(3, 3, 3)
	m.roughness = rough
	m.metallic = 0.0
	return m

static func _hair_mat(hex: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.html(hex)
	m.roughness = 0.48
	m.metallic = 0.05
	return m

static func _simple_mat(col: Color, rough: float = 0.4, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

static func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, nm: String = "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if nm != "":
		mi.name = nm
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi

static func build(profile: Dictionary, is_player: bool = false) -> Dictionary:
	## Returns {"root": Node3D, "joints": Dictionary, "animator": HumanoidAnimator}
	var root := Node3D.new()
	root.name = "HumanoidVisual"

	var app: Dictionary = profile.get("appearance", {})
	var gender: String = String(profile.get("gender", "male"))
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
	var mat_hair := _hair_mat(hair_hex)
	var mat_pri := _fabric_mat(pri_hex, 0.80)
	var mat_sec := _fabric_mat(sec_hex, 0.84)
	var mat_acc := _fabric_mat(acc_hex, 0.58)
	var mat_shoe := _simple_mat(Color(0.14, 0.11, 0.10), 0.45, 0.1)
	var mat_lip := _simple_mat(Color.html(skin_hex).lerp(Color(0.55, 0.22, 0.24), 0.48), 0.52)

	# Build width factors
	var shoulder_w: float = 0.215 if not is_fem else 0.185
	var hip_w: float = 0.125 if not is_fem else 0.145
	var torso_d: float = 0.125
	match build_type:
		"slim":
			shoulder_w *= 0.90; hip_w *= 0.90; torso_d *= 0.88
		"athletic":
			shoulder_w *= 1.08; hip_w *= 0.96; torso_d *= 1.05
		"broad":
			shoulder_w *= 1.16; hip_w *= 1.08; torso_d *= 1.16
		"curvy":
			shoulder_w *= 0.96; hip_w *= 1.18; torso_d *= 1.10

	root.scale = Vector3(h_scale, h_scale, h_scale)

	# Root hip pivot planted precisely so shoe soles rest at Y = 0.0
	var hip := Node3D.new()
	hip.name = "Hip"
	hip.position = Vector3(0, 0.90, 0)
	root.add_child(hip)

	# Pelvis / waist
	var pelvis_m := CylinderMesh.new()
	pelvis_m.top_radius = hip_w * 0.92
	pelvis_m.bottom_radius = hip_w * 1.02
	pelvis_m.height = 0.18
	pelvis_m.radial_segments = 16
	_add_mesh(hip, pelvis_m, mat_sec, Vector3(0, 0.02, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.78), "Pelvis")

	# Legs (grounded at Y = 0)
	var leg_x: float = hip_w * 0.56
	var leg_r_top: float = 0.068 if build_type != "slim" else 0.058
	if build_type == "curvy" or build_type == "broad":
		leg_r_top = 0.076

	var joints: Dictionary = {"hip": hip}
	for side in [-1, 1]:
		var sname: String = "l" if side < 0 else "r"
		var leg_piv := Node3D.new()
		leg_piv.name = "Leg_" + sname
		leg_piv.position = Vector3(leg_x * side, -0.02, 0)
		hip.add_child(leg_piv)

		var thigh_mat := mat_pri if (clothing == "saree_drape" or clothing == "ethnic_dress") else mat_sec
		var thigh_m := CylinderMesh.new()
		thigh_m.top_radius = leg_r_top
		thigh_m.bottom_radius = leg_r_top * 0.76
		thigh_m.height = 0.43
		thigh_m.radial_segments = 12
		_add_mesh(leg_piv, thigh_m, thigh_mat, Vector3(0, -0.215, 0))

		var knee_m := SphereMesh.new()
		knee_m.radius = leg_r_top * 0.74; knee_m.height = (leg_r_top * 0.74) * 2.0
		knee_m.radial_segments = 10; knee_m.rings = 6
		_add_mesh(leg_piv, knee_m, thigh_mat, Vector3(0, -0.43, 0))

		var shin_piv := Node3D.new()
		shin_piv.name = "Shin_" + sname
		shin_piv.position = Vector3(0, -0.43, 0)
		leg_piv.add_child(shin_piv)

		var shin_m := CylinderMesh.new()
		shin_m.top_radius = leg_r_top * 0.73
		shin_m.bottom_radius = leg_r_top * 0.56
		shin_m.height = 0.37
		shin_m.radial_segments = 12
		_add_mesh(shin_piv, shin_m, thigh_mat if clothing != "ethnic_dress" else mat_skin, Vector3(0, -0.185, 0))

		# Shoe / foot strictly touching Y=0 (hip 0.90 - 0.02 - 0.43 - 0.37 - 0.08 = 0.0)
		var foot_m := BoxMesh.new()
		foot_m.size = Vector3(0.095, 0.075, 0.21)
		_add_mesh(shin_piv, foot_m, mat_shoe, Vector3(0, -0.412, -0.045))
		var toe_m := SphereMesh.new()
		toe_m.radius = 0.048; toe_m.height = (0.048) * 2.0
		toe_m.radial_segments = 10; toe_m.rings = 6
		_add_mesh(shin_piv, toe_m, mat_shoe, Vector3(0, -0.415, -0.145), Vector3.ZERO, Vector3(0.95, 0.72, 1.0))

		joints["leg_" + sname] = leg_piv
		joints["shin_" + sname] = shin_piv

	# Torso pivot
	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0, 0.10, 0)
	hip.add_child(torso)
	joints["torso"] = torso

	var chest_m := CylinderMesh.new()
	chest_m.top_radius = shoulder_w * 0.88
	chest_m.bottom_radius = hip_w * 0.94
	chest_m.height = 0.44
	chest_m.radial_segments = 16
	_add_mesh(torso, chest_m, mat_pri, Vector3(0, 0.22, 0), Vector3.ZERO, Vector3(1.0, 1.0, torso_d / (shoulder_w * 0.88) + 0.06), "Chest")

	# Clothing layer accents for realistic variety (zero identical silhouettes!)
	match clothing:
		"kurta":
			var hem := CylinderMesh.new()
			hem.top_radius = hip_w * 0.96; hem.bottom_radius = hip_w * 1.18; hem.height = 0.34; hem.radial_segments = 16
			_add_mesh(torso, hem, mat_pri, Vector3(0, -0.12, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.82))
			var placket := BoxMesh.new()
			placket.size = Vector3(0.045, 0.22, 0.02)
			_add_mesh(torso, placket, mat_acc, Vector3(0, 0.32, -torso_d * 0.95))
		"saree_drape":
			var skirt := CylinderMesh.new()
			skirt.top_radius = hip_w * 0.98; skirt.bottom_radius = hip_w * 1.38; skirt.height = 0.82; skirt.radial_segments = 18
			_add_mesh(hip, skirt, mat_pri, Vector3(0, -0.34, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.86))
			var border := CylinderMesh.new()
			border.top_radius = hip_w * 1.36; border.bottom_radius = hip_w * 1.40; border.height = 0.08; border.radial_segments = 18
			_add_mesh(hip, border, mat_sec, Vector3(0, -0.71, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.86))
			var pallu := BoxMesh.new()
			pallu.size = Vector3(0.11, 0.48, 0.24)
			_add_mesh(torso, pallu, mat_acc, Vector3(-shoulder_w * 0.55, 0.23, 0.01), Vector3(0, 0, -24))
		"churidar":
			var tunic := CylinderMesh.new()
			tunic.top_radius = hip_w * 0.92; tunic.bottom_radius = hip_w * 1.26; tunic.height = 0.38; tunic.radial_segments = 16
			_add_mesh(torso, tunic, mat_pri, Vector3(0, -0.14, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.84))
			var dup := BoxMesh.new()
			dup.size = Vector3(0.28, 0.06, 0.24)
			_add_mesh(torso, dup, mat_sec, Vector3(0, 0.41, 0.0), Vector3(6, 0, 0))
		"ethnic_dress":
			var flare := CylinderMesh.new()
			flare.top_radius = hip_w * 0.94; flare.bottom_radius = hip_w * 1.46; flare.height = 0.56; flare.radial_segments = 18
			_add_mesh(hip, flare, mat_pri, Vector3(0, -0.22, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.88))
			var belt := CylinderMesh.new()
			belt.top_radius = hip_w * 0.98; belt.bottom_radius = hip_w * 0.98; belt.height = 0.05; belt.radial_segments = 16
			_add_mesh(torso, belt, mat_acc, Vector3(0, 0.05, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.84))
		"blazer":
			var inner := BoxMesh.new()
			inner.size = Vector3(0.11, 0.34, 0.03)
			_add_mesh(torso, inner, mat_sec, Vector3(0, 0.28, -torso_d * 0.92))
			var tie := BoxMesh.new()
			tie.size = Vector3(0.035, 0.26, 0.035)
			_add_mesh(torso, tie, mat_acc, Vector3(0, 0.26, -torso_d * 0.96))
		"hoodie_jeans":
			var hood := TorusMesh.new()
			hood.inner_radius = 0.075; hood.outer_radius = 0.125
			_add_mesh(torso, hood, mat_pri, Vector3(0, 0.44, 0.02), Vector3(16, 0, 0))
		"shirt_trouser", "polo_chino":
			var collar := TorusMesh.new()
			collar.inner_radius = 0.055; collar.outer_radius = 0.095
			_add_mesh(torso, collar, mat_pri, Vector3(0, 0.43, 0.0), Vector3(8, 0, 0))
			var pocket := BoxMesh.new()
			pocket.size = Vector3(0.06, 0.055, 0.015)
			_add_mesh(torso, pocket, mat_acc, Vector3(0.08, 0.30, -torso_d * 0.96))
		"jacket_cargo":
			var zip := BoxMesh.new()
			zip.size = Vector3(0.02, 0.40, 0.025)
			_add_mesh(torso, zip, mat_acc, Vector3(0, 0.22, -torso_d * 0.98))

	# Shoulders & articulated Arms + Hands with fingers
	var long_sleeve: bool = clothing in ["shirt_trouser", "kurta", "blazer", "hoodie_jeans", "jacket_cargo", "churidar"]
	for side in [-1, 1]:
		var sname: String = "l" if side < 0 else "r"
		var sh_m := SphereMesh.new()
		sh_m.radius = 0.058; sh_m.height = (0.058) * 2.0
		sh_m.radial_segments = 10; sh_m.rings = 6
		_add_mesh(torso, sh_m, mat_pri, Vector3(shoulder_w * side, 0.38, 0))

		var arm_piv := Node3D.new()
		arm_piv.name = "Arm_" + sname
		arm_piv.position = Vector3(shoulder_w * side, 0.38, 0)
		torso.add_child(arm_piv)

		var uarm_m := CylinderMesh.new()
		uarm_m.top_radius = 0.048; uarm_m.bottom_radius = 0.040; uarm_m.height = 0.28; uarm_m.radial_segments = 10
		_add_mesh(arm_piv, uarm_m, mat_pri if long_sleeve else mat_skin, Vector3(0, -0.14, 0))

		var fore_piv := Node3D.new()
		fore_piv.name = "Forearm_" + sname
		fore_piv.position = Vector3(0, -0.28, 0)
		arm_piv.add_child(fore_piv)

		var elbow_m := SphereMesh.new()
		elbow_m.radius = 0.039; elbow_m.height = (0.039) * 2.0
		elbow_m.radial_segments = 8; elbow_m.rings = 6
		_add_mesh(fore_piv, elbow_m, mat_pri if long_sleeve else mat_skin, Vector3.ZERO)

		var farm_m := CylinderMesh.new()
		farm_m.top_radius = 0.039; farm_m.bottom_radius = 0.030; farm_m.height = 0.25; farm_m.radial_segments = 10
		_add_mesh(fore_piv, farm_m, mat_pri if clothing in ["blazer", "hoodie_jeans", "jacket_cargo"] else mat_skin, Vector3(0, -0.125, 0))

		# Hand palm + thumb + articulated finger cluster (believable hand silhouette!)
		var hand := Node3D.new()
		hand.position = Vector3(0, -0.275, 0)
		fore_piv.add_child(hand)
		var palm_m := BoxMesh.new()
		palm_m.size = Vector3(0.056, 0.068, 0.028)
		_add_mesh(hand, palm_m, mat_skin, Vector3(0, -0.015, 0))
		var finger_m := CylinderMesh.new()
		finger_m.top_radius = 0.008; finger_m.bottom_radius = 0.006; finger_m.height = 0.050; finger_m.radial_segments = 6
		for fi in range(4):
			var fx: float = (-0.019 + float(fi) * 0.0125)
			_add_mesh(hand, finger_m, mat_skin, Vector3(fx, -0.065, 0))
		var thumb_m := CylinderMesh.new()
		thumb_m.top_radius = 0.009; thumb_m.bottom_radius = 0.007; thumb_m.height = 0.042; thumb_m.radial_segments = 6
		_add_mesh(hand, thumb_m, mat_skin, Vector3(-0.033 * side, -0.022, -0.012), Vector3(0, 0, 32 * side))

		joints["arm_" + sname] = arm_piv
		joints["forearm_" + sname] = fore_piv

	# Neck
	var neck_m := CylinderMesh.new()
	neck_m.top_radius = 0.048; neck_m.bottom_radius = 0.056; neck_m.height = 0.10; neck_m.radial_segments = 12
	_add_mesh(torso, neck_m, mat_skin, Vector3(0, 0.48, 0))

	# Head pivot & anatomical face
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 0.61, 0)
	torso.add_child(head)
	joints["head"] = head

	var head_scl := Vector3(1.0, 1.12, 1.04)
	match face_shape:
		"round": head_scl = Vector3(1.06, 1.05, 1.04)
		"square": head_scl = Vector3(1.05, 1.09, 1.03)
		"heart": head_scl = Vector3(0.98, 1.14, 1.02)
		"angular": head_scl = Vector3(0.95, 1.16, 1.06)
		"broad": head_scl = Vector3(1.09, 1.08, 1.06)

	var cranium_m := SphereMesh.new()
	cranium_m.radius = 0.118; cranium_m.height = (0.118) * 2.0
	cranium_m.radial_segments = 20; cranium_m.rings = 14
	_add_mesh(head, cranium_m, mat_skin, Vector3(0, 0.01, 0), Vector3.ZERO, head_scl, "Cranium")

	# Sculpted jaw/chin for distinct facial structure
	var jaw_m := SphereMesh.new()
	jaw_m.radius = 0.078; jaw_m.height = (0.078) * 2.0
	jaw_m.radial_segments = 14; jaw_m.rings = 10
	_add_mesh(head, jaw_m, mat_skin, Vector3(0, -0.058, -0.022), Vector3.ZERO, Vector3(jaw_w * 0.96, 0.78, 0.88))

	# Ears
	var ear_m := SphereMesh.new()
	ear_m.radius = 0.024; ear_m.height = (0.024) * 2.0
	ear_m.radial_segments = 8; ear_m.rings = 6
	_add_mesh(head, ear_m, mat_skin, Vector3(-0.118 * head_scl.x, 0.004, 0.006), Vector3.ZERO, Vector3(0.45, 1.15, 0.85))
	_add_mesh(head, ear_m, mat_skin, Vector3(0.118 * head_scl.x, 0.004, 0.006), Vector3.ZERO, Vector3(0.45, 1.15, 0.85))

	# Nose bridge & tip
	var nose_m := BoxMesh.new()
	nose_m.size = Vector3(0.024 * nose_s, 0.046 * nose_s, 0.032 * nose_s)
	_add_mesh(head, nose_m, mat_skin, Vector3(0, -0.006, -0.118 * head_scl.z), Vector3(12, 0, 0))
	var tip_m := SphereMesh.new()
	tip_m.radius = 0.016 * nose_s; tip_m.height = (0.016 * nose_s) * 2.0
	tip_m.radial_segments = 8; tip_m.rings = 6
	_add_mesh(head, tip_m, mat_skin, Vector3(0, -0.024, -0.128 * head_scl.z))

	# Detailed Eyes (sclera + dark iris + pupil + specular catchlight + animated eyelid!)
	var mat_sclera := _simple_mat(Color(0.95, 0.94, 0.92), 0.18)
	var mat_iris := _simple_mat(Color(0.22, 0.12, 0.06), 0.12)
	var mat_pupil := _simple_mat(Color(0.04, 0.03, 0.03), 0.08)
	var mat_glint := _simple_mat(Color(1.0, 1.0, 1.0), 0.05)
	mat_glint.emission_enabled = true
	mat_glint.emission = Color(1, 1, 1)
	mat_glint.emission_energy_multiplier = 0.8

	for side in [-1, 1]:
		var sname: String = "l" if side < 0 else "r"
		var ex: float = 0.044 * side
		var ey: float = 0.022
		var ez: float = -0.104 * head_scl.z
		var sc_m := SphereMesh.new()
		sc_m.radius = 0.0175 * eye_s; sc_m.height = (0.0175 * eye_s) * 2.0; sc_m.radial_segments = 10; sc_m.rings = 8
		_add_mesh(head, sc_m, mat_sclera, Vector3(ex, ey, ez), Vector3.ZERO, Vector3(1.15, 0.88, 0.72))
		var ir_m := SphereMesh.new()
		ir_m.radius = 0.0105 * eye_s; ir_m.height = (0.0105 * eye_s) * 2.0; ir_m.radial_segments = 8; ir_m.rings = 6
		_add_mesh(head, ir_m, mat_iris, Vector3(ex, ey, ez - 0.011 * eye_s), Vector3.ZERO, Vector3(1.0, 1.0, 0.45))
		var pu_m := SphereMesh.new()
		pu_m.radius = 0.0055 * eye_s; pu_m.height = (0.0055 * eye_s) * 2.0; pu_m.radial_segments = 8; pu_m.rings = 6
		_add_mesh(head, pu_m, mat_pupil, Vector3(ex, ey, ez - 0.0145 * eye_s), Vector3.ZERO, Vector3(1.0, 1.0, 0.35))
		var gl_m := SphereMesh.new()
		gl_m.radius = 0.0028 * eye_s; gl_m.height = (0.0028 * eye_s) * 2.0; gl_m.radial_segments = 6; gl_m.rings = 4
		_add_mesh(head, gl_m, mat_glint, Vector3(ex + 0.0035, ey + 0.004, ez - 0.016 * eye_s))

		# Animated eyelid cover
		var lid := MeshInstance3D.new()
		var lm := SphereMesh.new()
		lm.radius = 0.0185 * eye_s; lm.height = (0.0185 * eye_s) * 2.0; lm.radial_segments = 10; lm.rings = 6
		lid.mesh = lm
		lid.material_override = mat_skin
		lid.position = Vector3(ex, ey + 0.012 * eye_s, ez - 0.002)
		lid.scale = Vector3(1.2, 0.2, 0.82)
		head.add_child(lid)
		joints["eyelid_" + sname] = lid

		# Expressive Eyebrow
		var brow := Node3D.new()
		brow.position = Vector3(ex, ey + 0.032, ez - 0.005)
		head.add_child(brow)
		var bm := BoxMesh.new()
		bm.size = Vector3(0.038 * eye_s, 0.009 * brow_t, 0.012)
		_add_mesh(brow, bm, mat_hair, Vector3.ZERO)
		joints["brow_" + sname] = brow

	# Mouth + lip-sync jaw node
	var upper_lip_m := BoxMesh.new()
	upper_lip_m.size = Vector3(0.044, 0.009, 0.016)
	_add_mesh(head, upper_lip_m, mat_lip, Vector3(0, -0.056, -0.104 * head_scl.z))
	var jaw_node := Node3D.new()
	jaw_node.name = "MouthJaw"
	jaw_node.position = Vector3(0, -0.066, -0.102 * head_scl.z)
	head.add_child(jaw_node)
	var lower_lip_m := BoxMesh.new()
	lower_lip_m.size = Vector3(0.040, 0.010, 0.016)
	_add_mesh(jaw_node, lower_lip_m, mat_lip, Vector3.ZERO)
	joints["jaw"] = jaw_node

	# Facial hair variants
	match facial_hair:
		"stubble":
			var st_m := _simple_mat(Color.html(hair_hex).lerp(Color.html(skin_hex), 0.55), 0.85)
			var sb := SphereMesh.new()
			sb.radius = 0.080; sb.height = (0.080) * 2.0; sb.radial_segments = 14; sb.rings = 8
			_add_mesh(head, sb, st_m, Vector3(0, -0.064, -0.025), Vector3.ZERO, Vector3(jaw_w * 0.98, 0.65, 0.88))
		"mustache":
			var mst := BoxMesh.new()
			mst.size = Vector3(0.054, 0.013, 0.018)
			_add_mesh(head, mst, mat_hair, Vector3(0, -0.044, -0.112 * head_scl.z))
		"beard":
			var mst2 := BoxMesh.new()
			mst2.size = Vector3(0.056, 0.014, 0.018)
			_add_mesh(head, mst2, mat_hair, Vector3(0, -0.044, -0.112 * head_scl.z))
			var bd := SphereMesh.new()
			bd.radius = 0.086; bd.height = (0.086) * 2.0; bd.radial_segments = 14; bd.rings = 8
			_add_mesh(head, bd, mat_hair, Vector3(0, -0.078, -0.024), Vector3.ZERO, Vector3(jaw_w * 1.0, 0.86, 0.92))
		"goatee":
			var gt := BoxMesh.new()
			gt.size = Vector3(0.036, 0.032, 0.020)
			_add_mesh(head, gt, mat_hair, Vector3(0, -0.084, -0.095 * head_scl.z))

	# Distinct Hairstyles (10 sculpted variants!)
	_build_hair(head, hair_style, mat_hair, head_scl)

	# Small golden floor indicator ring under the Player so third-person framing always reads cleanly
	if is_player:
		var ring_m := TorusMesh.new()
		ring_m.inner_radius = 0.30; ring_m.outer_radius = 0.34
		var rmat := _simple_mat(Color(0.96, 0.72, 0.26, 0.75), 0.3)
		rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rmat.emission_enabled = true
		rmat.emission = Color(0.96, 0.72, 0.26)
		rmat.emission_energy_multiplier = 0.9
		_add_mesh(root, ring_m, rmat, Vector3(0, 0.015, 0), Vector3.ZERO, Vector3.ONE, "PlayerRing")

	var animator := HumanoidAnimator.new()
	animator.name = "HumanoidAnimator"
	animator.setup(joints, String(app.get("walk_style", "relaxed")))
	root.add_child(animator)

	return {"root": root, "joints": joints, "animator": animator}

static func _build_hair(head: Node3D, style: String, mat_hair: Material, head_scl: Vector3) -> void:
	var cap_m := SphereMesh.new()
	cap_m.radius = 0.126; cap_m.height = (0.126) * 2.0; cap_m.radial_segments = 18; cap_m.rings = 10
	_add_mesh(head, cap_m, mat_hair, Vector3(0, 0.038, 0.014), Vector3.ZERO, head_scl * Vector3(1.01, 0.88, 1.01))

	match style:
		"short_crop", "fade":
			var top := SphereMesh.new()
			top.radius = 0.124; top.height = 0.248; top.radial_segments = 16; top.rings = 10
			_add_mesh(head, top, mat_hair, Vector3(0, 0.068, 0.004), Vector3.ZERO, Vector3(1.02, 0.62, 1.04))
		"parted":
			var crest := SphereMesh.new()
			crest.radius = 0.085; crest.height = (0.085) * 2.0; crest.radial_segments = 12; crest.rings = 8
			_add_mesh(head, crest, mat_hair, Vector3(0.035, 0.118, -0.035), Vector3(0, 0, -16), Vector3(1.15, 0.55, 1.1))
		"slick":
			var sl := SphereMesh.new()
			sl.radius = 0.105; sl.height = (0.105) * 2.0; sl.radial_segments = 14; sl.rings = 8
			_add_mesh(head, sl, mat_hair, Vector3(0, 0.105, 0.015), Vector3(-12, 0, 0), Vector3(1.0, 0.55, 1.25))
		"curly_vol":
			var c_m := SphereMesh.new()
			c_m.radius = 0.068; c_m.height = (0.068) * 2.0; c_m.radial_segments = 10; c_m.rings = 6
			for ox in [-0.075, -0.025, 0.025, 0.075]:
				_add_mesh(head, c_m, mat_hair, Vector3(ox, 0.125, -0.02))
			for ox in [-0.095, 0.095]:
				_add_mesh(head, c_m, mat_hair, Vector3(ox, 0.065, 0.02))
		"bun":
			var bun := SphereMesh.new()
			bun.radius = 0.068; bun.height = (0.068) * 2.0; bun.radial_segments = 12; bun.rings = 8
			_add_mesh(head, bun, mat_hair, Vector3(0, 0.06, 0.145))
		"ponytail":
			var tail := CylinderMesh.new()
			tail.top_radius = 0.044; tail.bottom_radius = 0.024; tail.height = 0.24; tail.radial_segments = 10
			_add_mesh(head, tail, mat_hair, Vector3(0, -0.03, 0.155), Vector3(26, 0, 0))
		"long_wave":
			var drape := CylinderMesh.new()
			drape.top_radius = 0.125; drape.bottom_radius = 0.148; drape.height = 0.34; drape.radial_segments = 14
			_add_mesh(head, drape, mat_hair, Vector3(0, -0.07, 0.055), Vector3(6, 0, 0), Vector3(1.06, 1.0, 0.72))
		"bob":
			var bob := CylinderMesh.new()
			bob.top_radius = 0.128; bob.bottom_radius = 0.136; bob.height = 0.19; bob.radial_segments = 14
			_add_mesh(head, bob, mat_hair, Vector3(0, -0.01, 0.025), Vector3.ZERO, Vector3(1.08, 1.0, 0.90))
		"braid":
			var br := CylinderMesh.new()
			br.top_radius = 0.034; br.bottom_radius = 0.022; br.height = 0.38; br.radial_segments = 8
			_add_mesh(head, br, mat_hair, Vector3(0.035, -0.11, 0.125), Vector3(14, 0, -6))
