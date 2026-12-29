class_name HumanoidAnimator
extends Node
## v3.0 Realistic Human Animation State Machine, 52-ARKit Facial Expression Controller,
## Eye Contact / Saccade Tracker, Malayalam Audio-Synchronized Lip-Sync & Animation LOD.

const ARKIT_EXPRESSIONS: Dictionary = {
	"calm": {},
	"neutral": {},
	"happy": {
		"mouthSmileLeft": 0.68, "mouthSmileRight": 0.68,
		"cheekSquintLeft": 0.30, "cheekSquintRight": 0.30,
		"eyeSquintLeft": 0.16, "eyeSquintRight": 0.16
	},
	"smile": {
		"mouthSmileLeft": 0.72, "mouthSmileRight": 0.72,
		"cheekSquintLeft": 0.32, "cheekSquintRight": 0.32,
		"eyeSquintLeft": 0.18, "eyeSquintRight": 0.18
	},
	"laugh": {
		"mouthSmileLeft": 0.92, "mouthSmileRight": 0.92, "jawOpen": 0.38,
		"cheekSquintLeft": 0.58, "cheekSquintRight": 0.58,
		"eyeSquintLeft": 0.42, "eyeSquintRight": 0.42,
		"browInnerUp": 0.20, "mouthUpperUpLeft": 0.25, "mouthUpperUpRight": 0.25
	},
	"excited": {
		"mouthSmileLeft": 0.80, "mouthSmileRight": 0.80, "jawOpen": 0.30,
		"browInnerUp": 0.50, "browOuterUpLeft": 0.55, "browOuterUpRight": 0.55,
		"eyeWideLeft": 0.38, "eyeWideRight": 0.38
	},
	"confident": {
		"mouthSmileLeft": 0.28, "mouthSmileRight": 0.28, "browOuterUpRight": 0.32,
		"eyeSquintLeft": 0.18, "eyeSquintRight": 0.18, "mouthPressLeft": 0.22, "mouthPressRight": 0.22
	},
	"serious": {
		"browDownLeft": 0.52, "browDownRight": 0.52,
		"mouthPressLeft": 0.45, "mouthPressRight": 0.45, "eyeSquintLeft": 0.18, "eyeSquintRight": 0.18
	},
	"surprised": {
		"browInnerUp": 0.90, "browOuterUpLeft": 0.90, "browOuterUpRight": 0.90,
		"eyeWideLeft": 0.85, "eyeWideRight": 0.85, "jawOpen": 0.45
	},
	"angry": {
		"browDownLeft": 0.95, "browDownRight": 0.95,
		"eyeSquintLeft": 0.42, "eyeSquintRight": 0.42,
		"noseSneerLeft": 0.55, "noseSneerRight": 0.55,
		"mouthFrownLeft": 0.38, "mouthFrownRight": 0.38,
		"mouthPressLeft": 0.45, "mouthPressRight": 0.45
	},
	"jealous": {
		"browDownLeft": 0.65, "browDownRight": 0.50,
		"eyeSquintLeft": 0.45, "eyeSquintRight": 0.40,
		"mouthFrownLeft": 0.32, "mouthFrownRight": 0.20, "mouthPucker": 0.18
	},
	"sad": {
		"browInnerUp": 0.92, "browDownLeft": 0.20, "browDownRight": 0.20,
		"mouthFrownLeft": 0.72, "mouthFrownRight": 0.72,
		"eyeSquintLeft": 0.22, "eyeSquintRight": 0.22
	},
	"hurt": {
		"browInnerUp": 0.85, "mouthFrownLeft": 0.62, "mouthFrownRight": 0.62,
		"mouthLowerDownLeft": 0.25, "mouthLowerDownRight": 0.25
	},
	"anxious": {
		"browInnerUp": 0.70, "eyeWideLeft": 0.30, "eyeWideRight": 0.30,
		"mouthStretchLeft": 0.28, "mouthStretchRight": 0.28
	},
	"listening": {
		"browInnerUp": 0.18, "mouthSmileLeft": 0.16, "mouthSmileRight": 0.16
	},
	"wink": {
		"eyeBlinkLeft": 1.0, "mouthSmileLeft": 0.58, "mouthSmileRight": 0.28, "browDownLeft": 0.28
	}
}

# All 52 ARKit names driven by our facial blend layer
const FACIAL_KEYS: Array[String] = [
	"browDownLeft", "browDownRight", "browInnerUp", "browOuterUpLeft", "browOuterUpRight",
	"cheekSquintLeft", "cheekSquintRight", "eyeBlinkLeft", "eyeBlinkRight",
	"eyeSquintLeft", "eyeSquintRight", "eyeWideLeft", "eyeWideRight",
	"jawOpen", "mouthClose", "mouthFrownLeft", "mouthFrownRight", "mouthFunnel",
	"mouthLowerDownLeft", "mouthLowerDownRight", "mouthPressLeft", "mouthPressRight",
	"mouthPucker", "mouthSmileLeft", "mouthSmileRight", "mouthStretchLeft", "mouthStretchRight",
	"mouthUpperUpLeft", "mouthUpperUpRight", "noseSneerLeft", "noseSneerRight"
]

var _joints: Dictionary = {}
var _anim_player: AnimationPlayer
var _modifier: RealisticSkeletonModifier
var _morph_meshes: Array[MeshInstance3D] = []
var _morph_idx_cache: Array[Dictionary] = []
var _cur_bs: Dictionary = {}

var _walk_style: String = "relaxed"
var _state: String = "idle"
var _current_clip: String = ""
var _phase: float = 0.0
var _speed_ratio: float = 1.0
var _emotion: String = "calm"
var _expression_override: String = ""
var _mod_weight: float = 0.0

var _blink_timer: float = 2.6
var _blink_dur: float = 0.0
var _saccade_timer: float = 1.8
var _saccade_target: Vector2 = Vector2.ZERO
var _saccade_cur: Vector2 = Vector2.ZERO

# Malayalam syllable-aware lip-sync state
var _speech_text: String = ""
var _speech_cursor: float = 0.0
var _is_speaking_flag: bool = false
var _lip_open: float = 0.0
var _lip_funnel: float = 0.0
var _lip_pucker: float = 0.0
var _lip_stretch: float = 0.0

var _lod_level: int = 0
var _lod_acc: float = 0.0

func setup(joints: Dictionary, walk_style: String) -> void:
	_joints = joints
	_walk_style = walk_style
	_phase = fmod(float(abs(walk_style.hash())), 6.28)
	_blink_timer = 1.8 + fmod(float(abs(walk_style.hash() * 7)), 3.0)
	_anim_player = joints.get("anim_player") as AnimationPlayer
	_modifier = joints.get("modifier") as RealisticSkeletonModifier
	if _modifier:
		_modifier.walk_style = walk_style

	_morph_meshes.clear()
	_morph_idx_cache.clear()
	var mms = joints.get("morph_meshes", [])
	for mi in mms:
		if mi is MeshInstance3D and (mi as MeshInstance3D).get_blend_shape_count() > 0:
			var m := mi as MeshInstance3D
			var idx_map: Dictionary = {}
			for k in FACIAL_KEYS:
				var idx := m.find_blend_shape_by_name(k)
				if idx >= 0:
					idx_map[k] = idx
			_morph_meshes.append(m)
			_morph_idx_cache.append(idx_map)

	for k in FACIAL_KEYS:
		_cur_bs[k] = 0.0

	_apply_mocap_state(_state, 0.0)

func set_state(new_state: String, speed_ratio: float = 0.0) -> void:
	var changed: bool = (new_state != _state)
	_state = new_state
	_speed_ratio = clampf(speed_ratio, 0.0, 1.8)
	if changed:
		_apply_mocap_state(new_state, 0.24)
	elif _anim_player and _state in ["walk", "walk_slow", "walk_fast", "run"]:
		var base_spd: float = _clip_speed_for_state(_state)
		_anim_player.speed_scale = base_spd * (maxf(0.65, _speed_ratio) if _speed_ratio > 0.05 else 1.0)

func set_emotion(em: String) -> void:
	_emotion = em
	if _modifier:
		_modifier.emotion = em

func set_expression(expr: String) -> void:
	_expression_override = expr

func set_speech_text(ml_text: String, active: bool = true) -> void:
	_speech_text = ml_text
	_speech_cursor = 0.0
	_is_speaking_flag = active and ml_text.strip_edges() != ""

func set_look_target(world_pos: Vector3, enabled: bool = true) -> void:
	if _modifier:
		_modifier.look_target = world_pos
		_modifier.has_look_target = enabled

func get_state() -> String:
	return _state

func _clip_for_state(st: String) -> String:
	match st:
		"walk", "walk_slow", "walk_fast", "run": return "Walk"
		"wave": return "Wave"
		"talk", "speak": return "Talk"
		"confident": return "Confident"
		"argue": return "Argue"
		"cheer", "celebrate": return "Cheer"
		"laugh": return "Laugh"
		"drink": return "Drink"
		"clap": return "Clap"
		"think": return "Think"
		"shrug": return "Shrug"
		"phone": return "Phone"
		_: return "Idle"

func _clip_speed_for_state(st: String) -> float:
	var style_mult: float = 1.0
	match _walk_style:
		"confident": style_mult = 1.04
		"brisk": style_mult = 1.18
		"bouncy": style_mult = 1.12
		"graceful": style_mult = 0.94
		"heavy": style_mult = 0.88
		"shy": style_mult = 0.90
		"measured": style_mult = 0.93
	match st:
		"walk_slow": return 0.72 * style_mult
		"walk": return 1.0 * style_mult
		"walk_fast": return 1.32 * style_mult
		"run": return 1.62 * style_mult
		_: return 1.0

func _needs_bone_modifier(st: String) -> bool:
	return st in ["run", "sit", "sleep", "lie", "eat", "cook", "wash", "clean", "read", "exercise", "hug", "listen", "sad", "cry"]

func _apply_mocap_state(st: String, blend_t: float) -> void:
	if _anim_player == null:
		return
	var clip: String = _clip_for_state(st)
	if not _anim_player.has_animation(clip):
		clip = "Idle"
	if _anim_player.has_animation(clip) and (clip != _current_clip or not _anim_player.is_playing()):
		_anim_player.play(clip, blend_t)
		_current_clip = clip
	_anim_player.speed_scale = _clip_speed_for_state(st)

func _update_lod() -> void:
	var owner_node := get_parent() as Node3D
	if owner_node == null or not owner_node.is_inside_tree():
		_lod_level = 0
		return
	var cam := owner_node.get_viewport().get_camera_3d()
	if cam == null:
		_lod_level = 0
		return
	var dist: float = owner_node.global_position.distance_to(cam.global_position)
	if dist < 9.0:
		_lod_level = 0
	elif dist < 19.0:
		_lod_level = 1
	else:
		_lod_level = 2
	if _modifier:
		_modifier.lod_level = _lod_level

func _process(delta: float) -> void:
	_lod_acc += delta
	if _lod_acc >= 0.45:
		_lod_acc = 0.0
		_update_lod()

	var rate: float = 2.6 if _state in ["idle", "sit", "sleep", "lie", "sad", "cry"] else 4.2
	_phase += delta * rate

	# Blend layered SkeletonModifier3D cleanly
	var target_mw: float = 1.0 if _needs_bone_modifier(_state) else 0.0
	_mod_weight = lerpf(_mod_weight, target_mw, 1.0 - exp(-9.0 * delta))
	if _modifier:
		_modifier.state = _state
		_modifier.phase = _phase
		_modifier.blend_weight = _mod_weight

	# Update eye micro-saccades (only near LOD)
	if _lod_level == 0:
		_saccade_timer -= delta
		if _saccade_timer <= 0.0:
			_saccade_timer = 1.4 + fmod(absf(sin(_phase * 3.7)) * 3.2, 2.8)
			_saccade_target = Vector2(
				sin(_phase * 5.3) * 4.2,
				cos(_phase * 4.1) * 2.4
			)
		_saccade_cur = _saccade_cur.lerp(_saccade_target, 1.0 - exp(-14.0 * delta))
		if _modifier:
			_modifier.saccade = _saccade_cur

	# Distant LOD skips per-frame morph updates to save mobile CPU/GPU
	if _lod_level >= 2:
		return

	_update_blink(delta)
	_update_malayalam_lipsync(delta)
	_update_facial_blendshapes(delta)

func _update_blink(delta: float) -> void:
	if _state in ["sleep", "lie", "cry"]:
		_blink_dur = 0.2
		return
	if _blink_dur > 0.0:
		_blink_dur -= delta
	else:
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_dur = 0.14
			_blink_timer = 2.4 + fmod(absf(sin(_phase * 2.3)) * 4.1, 3.2)

func _update_malayalam_lipsync(delta: float) -> void:
	var voice_playing: bool = AudioManager.is_voice_playing() if AudioManager != null else false
	var energy: float = AudioManager.get_voice_energy() if voice_playing else 0.0
	var speaking_state: bool = _state in ["talk", "speak", "argue", "laugh", "cheer"]
	var tgt_open: float = 0.0
	var tgt_funnel: float = 0.0
	var tgt_pucker: float = 0.0
	var tgt_stretch: float = 0.0

	if _state == "laugh":
		tgt_open = 0.26 + 0.18 * absf(sin(_phase * 3.2))
		tgt_stretch = 0.30
	elif voice_playing and speaking_state and energy > 0.04:
		# Real audio-bus driven lip-sync (NEVER random flapping!)
		tgt_open = clampf(energy * 0.65, 0.0, 0.62)
		if _speech_text != "":
			_speech_cursor += delta * 11.5
			var idx: int = int(_speech_cursor) % _speech_text.length()
			var ch: String = _speech_text[idx]
			if ch in ["ഉ", "ഊ", "ു", "ൂ"]:
				tgt_pucker = 0.55 * energy; tgt_open *= 0.45
			elif ch in ["ഒ", "ഓ", "ൊ", "ോ", "ഔ"]:
				tgt_funnel = 0.52 * energy
			elif ch in ["ഇ", "ഈ", "ി", "ീ", "എ", "ഏ", "െ", "േ"]:
				tgt_stretch = 0.48 * energy; tgt_open *= 0.65
			elif ch in ["മ", "പ", "ബ", "ഭ"]:
				tgt_open *= 0.12
	elif _is_speaking_flag and _speech_text != "" and speaking_state:
		# Deterministic Malayalam text phoneme cadence when voice clip is absent/finished
		_speech_cursor += delta * 10.5
		if _speech_cursor < float(_speech_text.length()):
			var ch2: String = _speech_text[int(_speech_cursor)]
			if ch2 in ["അ", "ആ", "ാ"]: tgt_open = 0.46
			elif ch2 in ["ഉ", "ഊ", "ു", "ൂ"]: tgt_open = 0.18; tgt_pucker = 0.52
			elif ch2 in ["ഒ", "ഓ", "ൊ", "ോ"]: tgt_open = 0.28; tgt_funnel = 0.48
			elif ch2 in ["ഇ", "ഈ", "ി", "ീ", "എ", "ഏ", "െ", "േ"]: tgt_open = 0.22; tgt_stretch = 0.42
			elif ch2 in ["മ", "പ", "ബ", " ", ".", ","]: tgt_open = 0.02
			else: tgt_open = 0.20

	var k: float = 1.0 - exp(-20.0 * delta)
	_lip_open = lerpf(_lip_open, tgt_open, k)
	_lip_funnel = lerpf(_lip_funnel, tgt_funnel, k)
	_lip_pucker = lerpf(_lip_pucker, tgt_pucker, k)
	_lip_stretch = lerpf(_lip_stretch, tgt_stretch, k)

func _resolve_expression() -> String:
	if _expression_override != "":
		return _expression_override
	match _state:
		"laugh", "cheer", "celebrate": return "laugh"
		"argue": return "angry"
		"cry": return "sad"
		"sad": return "sad"
		"listen": return "listening"
		"confident": return "confident"
		"wave": return "smile"
		"talk":
			return _emotion if _emotion in ["angry", "sad", "happy", "jealous", "anxious", "hurt", "confident"] else "smile"
		_:
			return _emotion if ARKIT_EXPRESSIONS.has(_emotion) else "calm"

func _update_facial_blendshapes(delta: float) -> void:
	if _morph_meshes.is_empty():
		return
	var expr_key: String = _resolve_expression()
	var recipe: Dictionary = ARKIT_EXPRESSIONS.get(expr_key, {})
	var blink_v: float = 1.0 if (_blink_dur > 0.0 or _state in ["sleep", "lie"]) else 0.0
	var k_face: float = 1.0 - exp(-9.0 * delta)
	var k_blink: float = 1.0 - exp(-28.0 * delta)

	for key in FACIAL_KEYS:
		var tgt: float = float(recipe.get(key, 0.0))
		if key == "eyeBlinkLeft" or key == "eyeBlinkRight":
			tgt = maxf(tgt, blink_v)
		elif key == "jawOpen":
			tgt = maxf(tgt, _lip_open)
		elif key == "mouthFunnel":
			tgt = maxf(tgt, _lip_funnel)
		elif key == "mouthPucker":
			tgt = maxf(tgt, _lip_pucker)
		elif key == "mouthStretchLeft" or key == "mouthStretchRight":
			tgt = maxf(tgt, _lip_stretch)
		var kk: float = k_blink if (key == "eyeBlinkLeft" or key == "eyeBlinkRight") else k_face
		var v: float = lerpf(float(_cur_bs.get(key, 0.0)), tgt, kk)
		_cur_bs[key] = v
		for i in range(_morph_meshes.size()):
			var idx: int = int(_morph_idx_cache[i].get(key, -1))
			if idx >= 0:
				_morph_meshes[i].set_blend_shape_value(idx, v)
