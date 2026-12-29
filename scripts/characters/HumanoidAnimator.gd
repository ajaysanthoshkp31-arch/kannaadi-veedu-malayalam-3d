class_name HumanoidAnimator
extends Node
## v2.0 Procedural Animator with 16 expressive states:
## idle, walk, run, sit, sleep, eat, drink, talk, laugh, cry, argue, hug, wave, celebrate, sad, exercise, clean.

var _joints: Dictionary = {}
var _walk_style: String = "relaxed"
var _state: String = "idle"
var _phase: float = 0.0
var _blink_timer: float = 2.4
var _blinking: bool = false
var _lip_phase: float = 0.0
var _speed_ratio: float = 0.0
var _emotion: String = "calm"

func setup(joints: Dictionary, walk_style: String) -> void:
	_joints = joints
	_walk_style = walk_style
	_phase = fmod(float(abs(walk_style.hash())), 6.28)
	_blink_timer = 1.6 + fmod(float(abs(walk_style.hash() * 3)), 2.5)

func set_state(new_state: String, speed_ratio: float = 0.0) -> void:
	_state = new_state
	_speed_ratio = clampf(speed_ratio, 0.0, 1.8)

func set_emotion(em: String) -> void:
	_emotion = em

func get_state() -> String:
	return _state

func _process(delta: float) -> void:
	if _joints.is_empty():
		return
	var tempo: float = 1.0
	var stride_amp: float = 0.54
	var bounce_amp: float = 0.024
	match _walk_style:
		"confident": tempo = 1.05; stride_amp = 0.60; bounce_amp = 0.020
		"brisk": tempo = 1.24; stride_amp = 0.64; bounce_amp = 0.030
		"bouncy": tempo = 1.18; stride_amp = 0.56; bounce_amp = 0.042
		"graceful": tempo = 0.94; stride_amp = 0.44; bounce_amp = 0.018
		"heavy": tempo = 0.86; stride_amp = 0.50; bounce_amp = 0.034
		"shy": tempo = 0.88; stride_amp = 0.38; bounce_amp = 0.014
		"measured": tempo = 0.92; stride_amp = 0.46; bounce_amp = 0.016

	var rate: float = 2.2 if _state in ["idle", "sit", "sleep", "sad", "cry"] else (10.5 if _state == "run" else 7.0 * tempo * maxf(0.45, _speed_ratio))
	_phase += delta * rate
	var k: float = 1.0 - exp(-10.0 * delta)

	var hip := _joints.get("hip") as Node3D
	var torso := _joints.get("torso") as Node3D
	var head := _joints.get("head") as Node3D
	var arm_l := _joints.get("arm_l") as Node3D
	var arm_r := _joints.get("arm_r") as Node3D
	var fore_l := _joints.get("forearm_l") as Node3D
	var fore_r := _joints.get("forearm_r") as Node3D
	var leg_l := _joints.get("leg_l") as Node3D
	var leg_r := _joints.get("leg_r") as Node3D
	var shin_l := _joints.get("shin_l") as Node3D
	var shin_r := _joints.get("shin_r") as Node3D
	var jaw := _joints.get("jaw") as Node3D
	var brow_l := _joints.get("brow_l") as Node3D
	var brow_r := _joints.get("brow_r") as Node3D

	var th_y: float = 0.90
	var tt_x: float = 0.0; var tt_y: float = 0.0
	var hd_x: float = 0.0; var hd_y: float = 0.0
	var al_x: float = 0.0; var ar_x: float = 0.0
	var al_z: float = 0.09; var ar_z: float = -0.09
	var fl_x: float = 0.16; var fr_x: float = 0.16
	var ll_x: float = 0.0; var lr_x: float = 0.0
	var sl_x: float = 0.0; var sr_x: float = 0.0
	var bz: float = 0.0

	match _emotion:
		"angry", "jealous": bz = 0.24
		"sad", "hurt", "anxious": bz = -0.20
		"happy", "confident": bz = -0.06

	match _state:
		"walk", "run":
			var s: float = sin(_phase); var c: float = cos(_phase)
			var mult: float = 1.42 if _state == "run" else 1.0
			th_y = 0.90 + absf(s) * bounce_amp * mult
			ll_x = s * stride_amp * mult; lr_x = -s * stride_amp * mult
			sl_x = -maxf(0.0, -c) * 0.62 * mult; sr_x = -maxf(0.0, c) * 0.62 * mult
			al_x = -s * stride_amp * 0.72 * mult; ar_x = s * stride_amp * 0.72 * mult
			fl_x = 0.28 + (0.55 if _state == "run" else maxf(0.0, al_x) * 0.35)
			fr_x = 0.28 + (0.55 if _state == "run" else maxf(0.0, ar_x) * 0.35)
			tt_y = s * 0.09
			tt_x = -0.10 if _state == "run" else -0.02
		"talk":
			tt_y = sin(_phase * 0.8) * 0.06
			hd_x = sin(_phase * 1.4) * 0.07; hd_y = cos(_phase * 0.7) * 0.10
			ar_x = 0.56 + sin(_phase * 1.6) * 0.22; fr_x = 0.86 + cos(_phase * 1.8) * 0.20
			al_x = 0.24 + sin(_phase * 1.1) * 0.12; fl_x = 0.55
		"laugh":
			th_y = 0.90 + absf(sin(_phase * 3.0)) * 0.032
			tt_x = -0.08 + sin(_phase * 3.0) * 0.06
			hd_x = -0.14 + sin(_phase * 3.0) * 0.10
			al_x = 0.35; ar_x = 0.35; fl_x = 0.95; fr_x = 0.95
			bz = -0.16
		"cry":
			tt_x = 0.20; hd_x = 0.32 + sin(_phase * 4.0) * 0.06
			al_x = 1.05; ar_x = 1.05; fl_x = 1.45; fr_x = 1.45
			al_z = -0.18; ar_z = 0.18
			bz = -0.30
		"argue":
			tt_x = -0.09; hd_x = sin(_phase * 2.5) * 0.11
			al_x = 0.80 + sin(_phase * 3.0) * 0.30; ar_x = 0.88 + cos(_phase * 3.2) * 0.32
			fl_x = 0.88; fr_x = 0.92
			bz = 0.34
		"hug":
			al_x = 1.10; ar_x = 1.10; al_z = -0.32; ar_z = 0.32
			fl_x = 0.90; fr_x = 0.90; tt_x = 0.08
		"eat", "drink":
			var lift: float = 0.5 + 0.5 * sin(_phase * 1.4)
			ar_x = 0.45 + lift * 0.65; fr_x = 0.95 + lift * 0.55
			hd_x = (0.14 if _state == "eat" else -0.12) * lift
		"clean":
			var sw: float = sin(_phase * 1.6)
			al_x = 0.65; ar_x = 0.72 + sw * 0.26; fl_x = 0.80; fr_x = 0.85
			tt_y = sw * 0.16; tt_x = 0.14
		"exercise":
			var rep: float = 0.5 + 0.5 * sin(_phase * 1.8)
			th_y = 0.90 - rep * 0.14
			ll_x = rep * 0.55; lr_x = rep * 0.55
			sl_x = -rep * 0.75; sr_x = -rep * 0.75
			al_x = 0.4 + rep * 1.1; ar_x = 0.4 + rep * 1.1
			fl_x = 0.4; fr_x = 0.4
		"sit":
			th_y = 0.54
			ll_x = 1.45; lr_x = 1.45; sl_x = -1.45; sr_x = -1.45
			al_x = 0.26; ar_x = 0.26; fl_x = 0.65; fr_x = 0.65
		"sleep":
			th_y = 0.48
			tt_x = -1.35; hd_x = 0.15
			ll_x = 0.15; lr_x = 0.15; al_x = 0.2; ar_x = 0.2
		"wave":
			ar_x = 2.05; ar_z = -0.35; fr_x = 0.55 + sin(_phase * 2.8) * 0.35
		"celebrate":
			ar_x = 2.35 + sin(_phase * 2.5) * 0.22; al_x = 2.35 + cos(_phase * 2.5) * 0.22
			ar_z = -0.32; al_z = 0.32; fr_x = 0.24; fl_x = 0.24
			th_y = 0.90 + absf(sin(_phase * 2.2)) * 0.055
		"sad":
			tt_x = 0.14; hd_x = 0.26; al_x = 0.10; ar_x = 0.10; bz = -0.24
		_:
			var br: float = sin(_phase * 0.8)
			th_y = 0.90 + br * 0.008; tt_x = br * 0.015; hd_y = sin(_phase * 0.35) * 0.07
			al_z = 0.09 + br * 0.02; ar_z = -0.09 - br * 0.02

	if hip: hip.position.y = lerpf(hip.position.y, th_y, k)
	if torso:
		torso.rotation.x = lerpf(torso.rotation.x, tt_x, k)
		torso.rotation.y = lerpf(torso.rotation.y, tt_y, k)
	if head:
		head.rotation.x = lerpf(head.rotation.x, hd_x, k)
		head.rotation.y = lerpf(head.rotation.y, hd_y, k)
	if arm_l:
		arm_l.rotation.x = lerpf(arm_l.rotation.x, al_x, k)
		arm_l.rotation.z = lerpf(arm_l.rotation.z, al_z, k)
	if arm_r:
		arm_r.rotation.x = lerpf(arm_r.rotation.x, ar_x, k)
		arm_r.rotation.z = lerpf(arm_r.rotation.z, ar_z, k)
	if fore_l: fore_l.rotation.x = lerpf(fore_l.rotation.x, fl_x, k)
	if fore_r: fore_r.rotation.x = lerpf(fore_r.rotation.x, fr_x, k)
	if leg_l: leg_l.rotation.x = lerpf(leg_l.rotation.x, ll_x, k)
	if leg_r: leg_r.rotation.x = lerpf(leg_r.rotation.x, lr_x, k)
	if shin_l: shin_l.rotation.x = lerpf(shin_l.rotation.x, sl_x, k)
	if shin_r: shin_r.rotation.x = lerpf(shin_r.rotation.x, sr_x, k)
	if brow_l: brow_l.rotation.z = lerpf(brow_l.rotation.z, -bz, k)
	if brow_r: brow_r.rotation.z = lerpf(brow_r.rotation.z, bz, k)

	if jaw:
		if _state in ["talk", "argue", "laugh"]:
			_lip_phase += delta * (18.0 if _state == "laugh" else 15.0)
			jaw.position.y = -0.065 - absf(sin(_lip_phase)) * (0.017 if _state == "laugh" else 0.013)
		else:
			jaw.position.y = lerpf(jaw.position.y, -0.065, k)

	_blink_timer -= delta
	if _blink_timer <= 0.0:
		if not _blinking:
			_blinking = true; _blink_timer = 0.12
		else:
			_blinking = false; _blink_timer = 2.6 + fmod(absf(_phase), 2.4)
	var lid_sy: float = 1.05 if (_blinking or _state == "sleep" or _state == "cry") else 0.18
	var ll := _joints.get("eyelid_l") as Node3D
	var lr := _joints.get("eyelid_r") as Node3D
	if ll: ll.scale.y = lerpf(ll.scale.y, lid_sy, 0.5)
	if lr: lr.scale.y = lerpf(lr.scale.y, lid_sy, 0.5)
