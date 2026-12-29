class_name HumanoidBuilder
extends RefCounted
## v3.0 Realistic Human Builder backed by 20 unique MIT-licensed Microsoft Rocketbox /
## Avatar Studio rigged GLBs (80 Mixamo bones, 30 finger bones, real eye bones,
## 52 Apple ARKit facial blendshapes, 13 male + 13 female motion-captured clips,
## 4 swappable outfits with fabric-preserving color tints).

const AVATAR_DIR: String = "res://assets/characters/avatars/"
const MALE_ANIM_SRC: String = "res://assets/characters/avatars/arjun_smart.glb"
const FEMALE_ANIM_SRC: String = "res://assets/characters/avatars/sophia_formal.glb"

const FEMALE_AVATARS: Array[String] = [
	"priya_casual", "aisha_formal", "mia_smart", "mei_casual",
	"sophia_formal", "olivia_smart", "emma_casual", "hannah_casual"
]
const MALE_AVATARS: Array[String] = [
	"arjun_smart", "marcus_formal", "carlos_casual", "james_formal",
	"andre_casual", "daniel_formal", "leo_smart", "luca_smart",
	"ryan_smart", "kenji_formal", "noah_smart", "ethan_casual"
]

const ALL_OUTFIT_MESHES: Array[String] = [
	"Outfit_formal", "Outfit_original", "Top_shirt", "Top_tee", "Trousers",
	"Skin_formal", "Skin_original", "Skin_shirt", "Skin_tee"
]
const OUTFIT_SHOW: Dictionary = {
	"formal": ["Outfit_formal", "Skin_formal"],
	"original": ["Outfit_original", "Skin_original"],
	"shirt": ["Top_shirt", "Trousers", "Skin_shirt"],
	"tee": ["Top_tee", "Trousers", "Skin_tee"],
}
const TROUSER_COLORS: Dictionary = {
	"black": Color("#3A3B40"),
	"blue": Color("#2C3E6B")
}
const LOOPING_CLIPS: Array[String] = [
	"Idle", "Walk", "Talk", "Confident", "Argue", "Cheer",
	"Laugh", "Drink", "Clap", "Think", "Shrug", "Phone", "Wave"
]

static var _scene_cache: Dictionary = {}
static var _anim_lib_cache: Dictionary = {}
static var _shadow_tex: Texture2D = null

static func get_available_avatars(gender: String) -> Array[String]:
	return FEMALE_AVATARS if gender == "female" else MALE_AVATARS

static func _get_shadow_texture() -> Texture2D:
	if _shadow_tex != null:
		return _shadow_tex
	var sz: int = 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var dx: float = (float(x) / float(sz - 1)) * 2.0 - 1.0
			var dy: float = (float(y) / float(sz - 1)) * 2.0 - 1.0
			var d: float = sqrt(dx * dx + dy * dy)
			var a: float = clampf((1.0 - d) * 0.45, 0.0, 0.40)
			img.set_pixel(x, y, Color(0.0, 0.0, 0.0, a * a * 2.2))
	_shadow_tex = ImageTexture.create_from_image(img)
	return _shadow_tex

static func _load_scene(avatar_id: String) -> PackedScene:
	var path: String = AVATAR_DIR + avatar_id + ".glb"
	if not ResourceLoader.exists(path):
		path = MALE_ANIM_SRC
	if not _scene_cache.has(path):
		_scene_cache[path] = load(path)
	return _scene_cache[path] as PackedScene

static func _get_shared_anim_library(gender: String) -> AnimationLibrary:
	var key: String = "female" if gender == "female" else "male"
	if _anim_lib_cache.has(key):
		return _anim_lib_cache[key] as AnimationLibrary
	var src_path: String = FEMALE_ANIM_SRC if key == "female" else MALE_ANIM_SRC
	if not ResourceLoader.exists(src_path):
		return null
	var ps := load(src_path) as PackedScene
	if ps == null:
		return null
	var tmp := ps.instantiate()
	var lib := AnimationLibrary.new()
	var aps := tmp.find_children("*", "AnimationPlayer", true, false)
	if aps.size() > 0:
		var ap := aps[0] as AnimationPlayer
		for aname in ap.get_animation_list():
			var anim := ap.get_animation(aname)
			if anim:
				var dup := anim.duplicate(true) as Animation
				if String(aname) in LOOPING_CLIPS:
					dup.loop_mode = Animation.LOOP_LINEAR
				lib.add_animation(StringName(aname), dup)
	tmp.free()
	_anim_lib_cache[key] = lib
	return lib

static func _map_clothing_to_outfit(clothing_style: String, avatar_id: String) -> String:
	if clothing_style in ["formal", "original", "shirt", "tee"]:
		return clothing_style
	match clothing_style:
		"blazer": return "formal"
		"shirt_trouser", "polo_chino", "kurta": return "shirt"
		"casual_tee", "hoodie_jeans", "jacket_cargo": return "tee"
		_:
			# Keep each person's authentic signature look by default
			return "original" if avatar_id != "" else "formal"

static func _resolve_avatar_id(profile: Dictionary) -> String:
	var app: Dictionary = profile.get("appearance", {})
	var explicitly: String = String(app.get("avatar_id", ""))
	if explicitly != "" and ResourceLoader.exists(AVATAR_DIR + explicitly + ".glb"):
		return explicitly
	var gender: String = String(profile.get("gender", "male"))
	var pool: Array[String] = FEMALE_AVATARS if gender == "female" else MALE_AVATARS
	var seed_s: String = String(profile.get("id", String(app.get("face_shape", "default"))))
	return pool[abs(seed_s.hash()) % pool.size()]

static func build(profile: Dictionary, is_player: bool = false) -> Dictionary:
	var gender: String = String(profile.get("gender", "male"))
	var app: Dictionary = profile.get("appearance", {})
	var avatar_id: String = _resolve_avatar_id(profile)

	var root := Node3D.new()
	root.name = "PlayerCharacter" if is_player else "NPCCharacter"

	# Grounded soft contact shadow
	var sh_mi := MeshInstance3D.new()
	var pq := PlaneMesh.new(); pq.size = Vector2(0.86, 0.86)
	sh_mi.mesh = pq
	var sh_mat := StandardMaterial3D.new()
	sh_mat.albedo_texture = _get_shadow_texture()
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sh_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	sh_mi.material_override = sh_mat
	sh_mi.position = Vector3(0, 0.018, 0)
	root.add_child(sh_mi)

	var ps := _load_scene(avatar_id)
	var model := ps.instantiate() as Node3D
	model.name = "AvatarModel"
	# Rocketbox models face +Z natively; rotate 180 deg so root's front is -Z (matches gameplay)
	model.rotation_degrees = Vector3(0, 180, 0)
	var h_scl: float = clampf(float(app.get("height_scale", 1.0)), 0.90, 1.09)
	model.scale = Vector3.ONE * h_scl
	root.add_child(model)

	# Outfit selection + fabric-preserving tinting (never tints skin!)
	var outfit_mode: String = _map_clothing_to_outfit(String(app.get("clothing_style", "original")), avatar_id)
	# Avatars whose native suit IS Outfit_original (aisha, sophia, james, kenji, daniel, marcus)
	# do not contain a separate Outfit_formal mesh node -> fall back cleanly so body is never hidden!
	if outfit_mode == "formal" and model.find_child("Outfit_formal", true, false) == null:
		outfit_mode = "original"
	var keep_list: Array = OUTFIT_SHOW.get(outfit_mode, OUTFIT_SHOW["original"])
	var cloth_tint_hex: String = String(app.get("outfit_tint", ""))
	var has_tint: bool = cloth_tint_hex != "" and cloth_tint_hex.to_lower() != "original"
	var cloth_tint: Color = Color(cloth_tint_hex) if has_tint else Color.WHITE
	var trouser_key: String = String(app.get("trousers_color", "black"))
	var trouser_col: Color = TROUSER_COLORS.get(trouser_key, TROUSER_COLORS["black"])

	var morph_meshes: Array[MeshInstance3D] = []
	var skel: Skeleton3D = null
	for node in model.find_children("*", "", true, false):
		if node is Skeleton3D and skel == null:
			skel = node as Skeleton3D
		elif node is MeshInstance3D:
			var mi := node as MeshInstance3D
			var nm: String = mi.name
			if nm in ALL_OUTFIT_MESHES:
				mi.visible = (nm in keep_list)
			# Ensure skinned meshes are not prematurely culled during animations
			if mi.visible:
				mi.extra_cull_margin = 0.85
			if mi.get_blend_shape_count() > 0:
				morph_meshes.append(mi)
			_tune_material(mi, nm, cloth_tint, has_tint, trouser_col)

	# Attach SkeletonModifier3D for daily-life bone poses, eye saccades & foot grounding
	var modifier: RealisticSkeletonModifier = null
	if skel:
		modifier = RealisticSkeletonModifier.new()
		modifier.name = "RealisticSkeletonModifier"
		modifier.bind_skeleton(skel)
		skel.add_child(modifier)

	# Attach shared AnimationLibrary (male/female performer mocap!)
	var ap: AnimationPlayer = null
	var aps := model.find_children("*", "AnimationPlayer", true, false)
	if aps.size() > 0:
		ap = aps[0] as AnimationPlayer
	else:
		ap = AnimationPlayer.new()
		model.add_child(ap)

	var shared_lib := _get_shared_anim_library(gender)
	if shared_lib:
		# Replace or populate default library safely
		if ap.has_animation_library(""):
			ap.remove_animation_library("")
		ap.add_animation_library("", shared_lib)

	var walk_style: String = String(app.get("walk_style", "relaxed"))
	var joints: Dictionary = {
		"avatar_id": avatar_id,
		"model": model,
		"skeleton": skel,
		"anim_player": ap,
		"modifier": modifier,
		"morph_meshes": morph_meshes,
		"outfit_mode": outfit_mode,
		"hip": model,
		"head": model
	}

	var animator := HumanoidAnimator.new()
	animator.name = "HumanoidAnimator"
	root.add_child(animator)
	animator.setup(joints, walk_style)

	return {"root": root, "animator": animator, "joints": joints}

static func _tune_material(mi: MeshInstance3D, mesh_name: String, cloth_tint: Color, has_tint: bool, trouser_col: Color) -> void:
	if mi.mesh == null:
		return
	var is_trousers: bool = (mesh_name == "Trousers")
	var is_tintable_cloth: bool = (mesh_name in ["Top_shirt", "Top_tee", "Outfit_formal", "Outfit_original"])
	var is_skin_mesh: bool = (mesh_name.begins_with("Skin_") or mesh_name == "Body")
	for s in range(mi.mesh.get_surface_count()):
		var orig := mi.mesh.surface_get_material(s)
		if not (orig is StandardMaterial3D):
			continue
		var m := (orig as StandardMaterial3D).duplicate() as StandardMaterial3D
		if is_skin_mesh:
			# Prevent overly shiny plastic skin under warm lights
			m.roughness = maxf(m.roughness, 0.56)
			m.metallic_specular = 0.28
		elif is_trousers:
			m.albedo_color = trouser_col
			m.roughness = 0.88
		elif is_tintable_cloth:
			m.roughness = maxf(m.roughness, 0.82)
			if has_tint and (mesh_name in ["Top_shirt", "Top_tee"] or not is_skin_mesh):
				m.albedo_color = cloth_tint
		mi.set_surface_override_material(s, m)
