class_name RealisticSkeletonModifier
extends SkeletonModifier3D
## v3.1 Bulletproof skeleton-space layered modifier for Godot 4.7 + Rocketbox Mixamo rigs
## (handles Godot's `mixamorig_` bone-name sanitization automatically!).
## Applies sit, sleep/lie, eat, cook, wash, clean, read, exercise, hug, listen, sad/cry,
## athletic run lean, emotion posture, real eye-bone contact/saccades, and foot grounding.

var state: String = "idle"
var emotion: String = "calm"
var phase: float = 0.0
var blend_weight: float = 0.0
var walk_style: String = "relaxed"
var look_target: Vector3 = Vector3.ZERO
var has_look_target: bool = false
var saccade: Vector2 = Vector2.ZERO
var lod_level: int = 0

var _idx_hips: int = -1
var _idx_spine: int = -1
var _idx_spine1: int = -1
var _idx_spine2: int = -1
var _idx_neck: int = -1
var _idx_head: int = -1
var _idx_eye_l: int = -1
var _idx_eye_r: int = -1
var _idx_up_leg_l: int = -1
var _idx_up_leg_r: int = -1
var _idx_leg_l: int = -1
var _idx_leg_r: int = -1
var _idx_foot_l: int = -1
var _idx_foot_r: int = -1
var _idx_arm_l: int = -1
var _idx_arm_r: int = -1
var _idx_fore_l: int = -1
var _idx_fore_r: int = -1
var _initialized: bool = false
var _hips_rest_y: float = 0.90

func _find_b(skel: Skeleton3D, base: String) -> int:
	var i: int = skel.find_bone("mixamorig_" + base)
	if i >= 0: return i
	return skel.find_bone("mixamorig:" + base)

func bind_skeleton(skel: Skeleton3D) -> void:
	_idx_hips = _find_b(skel, "Hips")
	_idx_spine = _find_b(skel, "Spine")
	_idx_spine1 = _find_b(skel, "Spine1")
	_idx_spine2 = _find_b(skel, "Spine2")
	_idx_neck = _find_b(skel, "Neck")
	_idx_head = _find_b(skel, "Head")
	_idx_eye_l = _find_b(skel, "LeftEye")
	_idx_eye_r = _find_b(skel, "RightEye")
	_idx_up_leg_l = _find_b(skel, "LeftUpLeg")
	_idx_up_leg_r = _find_b(skel, "RightUpLeg")
	_idx_leg_l = _find_b(skel, "LeftLeg")
	_idx_leg_r = _find_b(skel, "RightLeg")
	_idx_foot_l = _find_b(skel, "LeftFoot")
	_idx_foot_r = _find_b(skel, "RightFoot")
	_idx_arm_l = _find_b(skel, "LeftArm")
	_idx_arm_r = _find_b(skel, "RightArm")
	_idx_fore_l = _find_b(skel, "LeftForeArm")
	_idx_fore_r = _find_b(skel, "RightForeArm")
	if _idx_hips >= 0:
		_hips_rest_y = skel.get_bone_global_rest(_idx_hips).origin.y
	_initialized = true

# Rotate bone around a skeleton-space axis (+X right, +Y up, +Z character forward):
# - For upward segments (Spine/Head): +X tilts FORWARD/DOWN, -X leans BACK/UP.
# - For downward segments (UpLeg/Leg/Arm/ForeArm): -X swings FORWARD (+Z), +X swings BACK (-Z).
func _rot_skel(skel: Skeleton3D, idx: int, axis_skel: Vector3, deg: float, w: float) -> void:
	if idx < 0 or absf(deg) < 0.05 or w <= 0.001:
		return
	var g_rot: Quaternion = skel.get_bone_global_pose(idx).basis.get_rotation_quaternion()
	var local_axis: Vector3 = (g_rot.inverse() * axis_skel.normalized()).normalized()
	var cur: Quaternion = skel.get_bone_pose_rotation(idx)
	var dq := Quaternion(local_axis, deg_to_rad(deg * clampf(w, 0.0, 1.0)))
	skel.set_bone_pose_rotation(idx, (cur * dq).normalized())

func _process_modification() -> void:
	if not _initialized:
		return
	var skel := get_skeleton()
	if skel == null:
		return
	if lod_level >= 2 and not (state in ["sit", "sleep", "lie"]):
		return

	var w: float = clampf(blend_weight, 0.0, 1.0)
	var s1: float = sin(phase)
	var c1: float = cos(phase)

	match state:
		"run":
			_rot_skel(skel, _idx_spine, Vector3.RIGHT, 10.0, w)
			_rot_skel(skel, _idx_spine1, Vector3.RIGHT, 6.0, w)
			_rot_skel(skel, _idx_head, Vector3.RIGHT, -12.0, w)
			_rot_skel(skel, _idx_fore_l, Vector3.RIGHT, -48.0, w * 0.85)
			_rot_skel(skel, _idx_fore_r, Vector3.RIGHT, -48.0, w * 0.85)
		"sit":
			# Lower hips onto sofa/chair cushion while keeping feet on floor!
			if _idx_hips >= 0:
				var hp: Vector3 = skel.get_bone_pose_position(_idx_hips)
				hp.y = lerpf(hp.y, 0.50, w)
				skel.set_bone_pose_position(_idx_hips, hp)
			_rot_skel(skel, _idx_up_leg_l, Vector3.RIGHT, -84.0, w)
			_rot_skel(skel, _idx_up_leg_r, Vector3.RIGHT, -84.0, w)
			_rot_skel(skel, _idx_leg_l, Vector3.RIGHT, 84.0, w)
			_rot_skel(skel, _idx_leg_r, Vector3.RIGHT, 84.0, w)
			_rot_skel(skel, _idx_spine, Vector3.RIGHT, -4.0 + s1 * 1.5, w)
			_rot_skel(skel, _idx_arm_l, Vector3.RIGHT, -22.0, w * 0.85)
			_rot_skel(skel, _idx_arm_r, Vector3.RIGHT, -22.0, w * 0.85)
			_rot_skel(skel, _idx_fore_l, Vector3.RIGHT, -58.0, w * 0.85)
			_rot_skel(skel, _idx_fore_r, Vector3.RIGHT, -58.0, w * 0.85)
		"sleep", "lie":
			if _idx_hips >= 0:
				var hp2: Vector3 = skel.get_bone_pose_position(_idx_hips)
				hp2.y = lerpf(hp2.y, 0.58, w)
				skel.set_bone_pose_position(_idx_hips, hp2)
			_rot_skel(skel, _idx_hips, Vector3.RIGHT, -90.0, w)
			_rot_skel(skel, _idx_spine, Vector3.RIGHT, s1 * 1.5, w)
			_rot_skel(skel, _idx_head, Vector3.RIGHT, 8.0, w)
		"eat":
			# Clearly seated OR standing eating: right hand scoops & brings food right to mouth!
			var lift: float = 0.65 + 0.35 * sin(phase * 0.9)
			_rot_skel(skel, _idx_spine, Vector3.RIGHT, 5.0 * lift, w)
			_rot_skel(skel, _idx_head, Vector3.RIGHT, 11.0 * lift, w)
			_rot_skel(skel, _idx_arm_r, Vector3.RIGHT, -42.0 - lift * 32.0, w)
			_rot_skel(skel, _idx_arm_r, Vector3.UP, 24.0, w)
			_rot_skel(skel, _idx_fore_r, Vector3.RIGHT, -48.0 - lift * 44.0, w)
			_rot_skel(skel, _idx_arm_l, Vector3.RIGHT, -26.0, w * 0.8)
			_rot_skel(skel, _idx_fore_l, Vector3.RIGHT, -42.0, w * 0.8)
		"cook":
			_rot_skel(skel, _idx_spine, Vector3.RIGHT, 8.0, w)
			_rot_skel(skel, _idx_head, Vector3.RIGHT, 14.0, w)
			_rot_skel(skel, _idx_arm_r, Vector3.RIGHT, -45.0 + s1 * 8.0, w)
			_rot_skel(skel, _idx_fore_r, Vector3.RIGHT, -55.0 + c1 * 12.0, w)
			_rot_skel(skel, _idx_arm_l, Vector3.RIGHT, -30.0, w * 0.8)
			_rot_skel(skel, _idx_fore_l, Vector3.RIGHT, -45.0, w * 0.8)
		"wash", "clean":
			_rot_skel(skel, _idx_spine, Vector3.RIGHT, 12.0, w)
			_rot_skel(skel, _idx_spine, Vector3.UP, s1 * 8.0, w)
			_rot_skel(skel, _idx_head, Vector3.RIGHT, 12.0, w)
			_rot_skel(skel, _idx_arm_r, Vector3.RIGHT, -42.0 + s1 * 18.0, w)
			_rot_skel(skel, _idx_fore_r, Vector3.RIGHT, -52.0 + c1 * 14.0, w)
			_rot_skel(skel, _idx_arm_l, Vector3.RIGHT, -32.0 - s1 * 10.0, w * 0.85)
			_rot_skel(skel, _idx_fore_l, Vector3.RIGHT, -46.0, w * 0.85)
		"read":
			_rot_skel(skel, _idx_head, Vector3.RIGHT, 18.0, w)
			_rot_skel(skel, _idx_arm_l, Vector3.RIGHT, -36.0, w)
			_rot_skel(skel, _idx_arm_r, Vector3.RIGHT, -36.0, w)
			_rot_skel(skel, _idx_fore_l, Vector3.RIGHT, -58.0, w)
			_rot_skel(skel, _idx_fore_r, Vector3.RIGHT, -58.0, w)
		"exercise":
			var rep: float = 0.5 + 0.5 * sin(phase * 1.1)
			if _idx_hips >= 0:
				var hp3: Vector3 = skel.get_bone_pose_position(_idx_hips)
				hp3.y = lerpf(hp3.y, _hips_rest_y - rep * 0.22, w)
				skel.set_bone_pose_position(_idx_hips, hp3)
			_rot_skel(skel, _idx_up_leg_l, Vector3.RIGHT, -rep * 34.0, w)
			_rot_skel(skel, _idx_up_leg_r, Vector3.RIGHT, -rep * 34.0, w)
			_rot_skel(skel, _idx_leg_l, Vector3.RIGHT, rep * 52.0, w)
			_rot_skel(skel, _idx_leg_r, Vector3.RIGHT, rep * 52.0, w)
			_rot_skel(skel, _idx_arm_l, Vector3.RIGHT, -45.0 - rep * 80.0, w)
			_rot_skel(skel, _idx_arm_r, Vector3.RIGHT, -45.0 - rep * 80.0, w)
		"hug":
			_rot_skel(skel, _idx_spine, Vector3.RIGHT, 8.0, w)
			_rot_skel(skel, _idx_arm_l, Vector3.RIGHT, -68.0, w)
			_rot_skel(skel, _idx_arm_r, Vector3.RIGHT, -68.0, w)
			_rot_skel(skel, _idx_arm_l, Vector3.UP, -24.0, w)
			_rot_skel(skel, _idx_arm_r, Vector3.UP, 24.0, w)
			_rot_skel(skel, _idx_fore_l, Vector3.RIGHT, -50.0, w)
			_rot_skel(skel, _idx_fore_r, Vector3.RIGHT, -50.0, w)
		"listen":
			_rot_skel(skel, _idx_head, Vector3.RIGHT, sin(phase * 0.7) * 5.0, w)
			_rot_skel(skel, _idx_head, Vector3.UP, sin(phase * 0.35) * 4.0, w)
		"sad", "cry":
			_rot_skel(skel, _idx_spine, Vector3.RIGHT, 11.0, w)
			_rot_skel(skel, _idx_spine2, Vector3.RIGHT, 8.0, w)
			_rot_skel(skel, _idx_head, Vector3.RIGHT, 20.0 + s1 * 2.0, w)
			if state == "cry":
				_rot_skel(skel, _idx_arm_l, Vector3.RIGHT, -65.0, w * 0.9)
				_rot_skel(skel, _idx_arm_r, Vector3.RIGHT, -65.0, w * 0.9)
				_rot_skel(skel, _idx_fore_l, Vector3.RIGHT, -78.0, w * 0.9)
				_rot_skel(skel, _idx_fore_r, Vector3.RIGHT, -78.0, w * 0.9)

	# Emotion posture bias
	if not (state in ["sleep", "lie"]):
		match emotion:
			"angry", "jealous":
				_rot_skel(skel, _idx_spine2, Vector3.RIGHT, 4.5, 0.5)
				_rot_skel(skel, _idx_head, Vector3.RIGHT, -4.0, 0.45)
			"sad", "hurt":
				if not (state in ["sad", "cry"]):
					_rot_skel(skel, _idx_spine1, Vector3.RIGHT, 6.0, 0.45)
					_rot_skel(skel, _idx_head, Vector3.RIGHT, 9.0, 0.45)
			"confident", "happy":
				_rot_skel(skel, _idx_spine2, Vector3.RIGHT, -3.5, 0.4)

	# Real eye-bone contact & micro-saccades!
	if lod_level == 0 and (_idx_eye_l >= 0 or _idx_eye_r >= 0):
		var ex: float = clampf(saccade.y, -6.0, 6.0)
		var ey: float = clampf(saccade.x, -10.0, 10.0)
		if has_look_target and _idx_head >= 0:
			var hpos: Vector3 = (skel.global_transform * skel.get_bone_global_pose(_idx_head)).origin
			var to_t: Vector3 = look_target - hpos
			if to_t.length() > 0.25 and to_t.length() < 6.5:
				var ld: Vector3 = skel.global_transform.basis.inverse() * to_t.normalized()
				if ld.z > 0.2:
					ey += clampf(rad_to_deg(atan2(ld.x, ld.z)) * 0.48, -14.0, 14.0)
					ex += clampf(rad_to_deg(-atan2(ld.y, maxf(0.1, Vector2(ld.x, ld.z).length()))) * 0.42, -8.0, 8.0)
		_rot_skel(skel, _idx_eye_l, Vector3.UP, ey, 0.85)
		_rot_skel(skel, _idx_eye_r, Vector3.UP, ey, 0.85)
		_rot_skel(skel, _idx_eye_l, Vector3.RIGHT, ex, 0.85)
		_rot_skel(skel, _idx_eye_r, Vector3.RIGHT, ex, 0.85)

	# Foot-contact grounding check when standing/walking (prevents floating/sinking ankles)
	if lod_level == 0 and state in ["idle", "walk", "walk_slow", "walk_fast", "talk", "listen", "confident", "wave", "think", "shrug", "clap", "argue", "cheer", "laugh", "drink", "phone"]:
		if _idx_foot_l >= 0 and _idx_foot_r >= 0 and _idx_hips >= 0:
			var fl_y: float = skel.get_bone_global_pose(_idx_foot_l).origin.y
			var fr_y: float = skel.get_bone_global_pose(_idx_foot_r).origin.y
			var min_y: float = minf(fl_y, fr_y)
			if min_y < 0.055:
				var hp_g: Vector3 = skel.get_bone_pose_position(_idx_hips)
				hp_g.y += (0.055 - min_y) * 0.65
				skel.set_bone_pose_position(_idx_hips, hp_g)
