extends Node3D
## Renders all 8 required v3.0 Realistic Human demonstration shots (A–G) inside the actual
## CC0 Kerala Reality House. Shot H is rendered directly from CharacterCreator.tscn.

var _frame: int = 0
var _shot_idx: int = 0
var _cam: Camera3D
var _caption: Label
var _stage_actors: Array[Node3D] = []
var _shots: Array[Dictionary] = []

func _ready() -> void:
	var hb := HouseBuilder.new()
	hb.build_house()
	add_child(hb)

	_cam = Camera3D.new()
	_cam.current = true
	_cam.fov = 48.0
	add_child(_cam)

	var cl := CanvasLayer.new()
	add_child(cl)
	var bar := PanelContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = 40; bar.offset_right = -40; bar.offset_bottom = -20; bar.offset_top = -78
	bar.add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.05, 0.07, 0.12, 0.90), UITheme.COL_GOLD, 12, 2, 12))
	cl.add_child(bar)
	_caption = Label.new()
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.add_theme_font_override("font", UITheme.get_font_bold())
	_caption.add_theme_font_size_override("font_size", 20)
	_caption.add_theme_color_override("font_color", UITheme.COL_GOLD)
	bar.add_child(_caption)

	_shots = [
		{"id": "A_male_stand_walk", "cap": "A. യഥാർത്ഥ പുരുഷ മത്സരാർത്ഥി — നിൽപ്പും നടത്തവും (Arjun / റിയൽ മോഷൻ ക്യാപ്ചർ)"},
		{"id": "B_female_stand_walk", "cap": "B. യഥാർത്ഥ സ്ത്രീ മത്സരാർത്ഥി — നിൽപ്പും നടത്തവും (Priya / റിയൽ മോഷൻ ക്യാപ്ചർ)"},
		{"id": "C_malayalam_convo", "cap": "C. മലയാളം സംഭാഷണം — \"നമസ്കാരം അഞ്ജലി, ഇന്നത്തെ ടാസ്കിനെപ്പറ്റി എന്താണ് അഭിപ്രായം?\""},
		{"id": "D_sofa_sitting", "cap": "D. സോഫയിൽ ഒരുമിച്ച് ഇരിക്കുന്ന മത്സരാർത്ഥികൾ (CC0 Poly Haven Sofa + Seated Rig)"},
		{"id": "E_eating_food", "cap": "E. ഭക്ഷണം കഴിക്കുന്ന മത്സരാർത്ഥി (Dining Table + Wooden Bowl + Eat Pose)"},
		{"id": "F_anger_sadness", "cap": "F. മുഖഭാവങ്ങൾ — ദേഷ്യവും (Angry ARKit) സങ്കടവും (Sad ARKit)"},
		{"id": "G_all_20_contestants", "cap": "G. കണ്ണാടി വീട്ടിലെ 20 വ്യത്യസ്ത യഥാർത്ഥ മത്സരാർത്ഥികൾ (100% Unique Faces)"}
	]
	_setup_shot(0)

func _clear_actors() -> void:
	for a in _stage_actors:
		if is_instance_valid(a):
			a.queue_free()
	_stage_actors.clear()

func _spawn(cid: String, pos: Vector3, yaw_deg: float, state: String, expr: String = "", speech: String = "") -> Dictionary:
	var prof: Dictionary = ContestantRegistry.get_contestant(cid)
	var b := HumanoidBuilder.build(prof, false)
	var root := b["root"] as Node3D
	root.position = pos
	root.rotation_degrees = Vector3(0, yaw_deg, 0)
	add_child(root)
	_stage_actors.append(root)
	var anim := b["animator"] as HumanoidAnimator
	if expr != "":
		anim.set_expression(expr)
	anim.set_state(state, 1.0)
	if speech != "":
		anim.set_speech_text(speech, true)
	return b

func _setup_shot(idx: int) -> void:
	_clear_actors()
	_shot_idx = idx
	_caption.text = String(_shots[idx]["cap"])
	match idx:
		0: # A: Male standing + walking
			_spawn("c01", Vector3(-0.62, 0.04, 1.3), 165.0, "confident", "confident")
			_spawn("c01", Vector3(0.62, 0.04, 1.1), 145.0, "walk", "calm")
			_cam.fov = 44.0
			_cam.look_at_from_position(Vector3(0.0, 1.32, 4.35), Vector3(0.0, 0.98, 1.2), Vector3.UP)
		1: # B: Female standing + walking
			_spawn("c02", Vector3(-0.62, 0.04, 1.3), 165.0, "wave", "smile")
			_spawn("c02", Vector3(0.62, 0.04, 1.1), 145.0, "walk", "calm")
			_cam.fov = 44.0
			_cam.look_at_from_position(Vector3(0.0, 1.28, 4.20), Vector3(0.0, 0.95, 1.2), Vector3.UP)
		2: # C: Two contestants in Malayalam conversation (face to face + eye contact)
			var a := _spawn("c01", Vector3(-0.68, 0.04, 1.2), -95.0, "talk", "smile", "നമസ്കാരം അഞ്ജലി, ഇന്നത്തെ ടാസ്കിനെപ്പറ്റി എന്താണ് അഭിപ്രായം?")
			var b2 := _spawn("c02", Vector3(0.68, 0.04, 1.2), 95.0, "listen", "listening")
			(a["animator"] as HumanoidAnimator).set_look_target(Vector3(0.68, 1.56, 1.2), true)
			(b2["animator"] as HumanoidAnimator).set_look_target(Vector3(-0.68, 1.56, 1.2), true)
			_cam.fov = 42.0
			_cam.look_at_from_position(Vector3(0.0, 1.48, 3.35), Vector3(0.0, 1.26, 1.2), Vector3.UP)
		3: # D: Two contestants sitting together on the real CC0 leather sofa!
			_spawn("c04", Vector3(-0.56, 0.04, -2.18), 178.0, "sit", "smile")
			_spawn("c07", Vector3(0.56, 0.04, -2.18), 182.0, "sit", "confident")
			_cam.fov = 46.0
			_cam.look_at_from_position(Vector3(0.10, 1.48, 0.85), Vector3(0.0, 0.86, -2.35), Vector3.UP)
		4: # E: Eating food at the CC0 dining table (both seated cleanly on chairs!)
			_spawn("c05", Vector3(-15.0, 0.04, 11.00), 180.0, "eat", "happy")
			_spawn("c06", Vector3(-15.8, 0.04, 13.00), 0.0, "sit", "smile")
			_cam.fov = 48.0
			_cam.look_at_from_position(Vector3(-12.3, 1.62, 13.2), Vector3(-15.2, 0.90, 11.5), Vector3.UP)
		5: # F: Close-up anger & sadness (52 ARKit blendshapes!)
			_spawn("c03", Vector3(-0.46, 0.04, 1.2), 165.0, "argue", "angry")
			_spawn("c13", Vector3(0.46, 0.04, 1.2), 195.0, "sad", "sad")
			_cam.fov = 38.0
			_cam.look_at_from_position(Vector3(0.0, 1.50, 2.75), Vector3(0.0, 1.38, 1.2), Vector3.UP)
		6: # G: All 20 unique contestants standing cleanly in the house!
			var all := ContestantRegistry.get_all_contestants()
			var states: Array[String] = ["idle", "wave", "talk", "confident", "think", "shrug", "cheer", "clap", "laugh", "phone"]
			for i in range(all.size()):
				var row: int = i / 5
				var col: int = i % 5
				var px: float = -3.8 + float(col) * 1.9 + (0.35 if row % 2 == 1 else 0.0)
				var pz: float = 1.6 + float(row) * 1.45
				var cid: String = String(all[i]["id"])
				var st: String = states[i % states.size()]
				_spawn(cid, Vector3(px, 0.04, pz), 180.0, st, "smile" if i % 2 == 0 else "confident")
			_cam.fov = 56.0
			_cam.look_at_from_position(Vector3(0.2, 2.75, 10.6), Vector3(0.0, 1.05, 3.2), Vector3.UP)

func _process(_delta: float) -> void:
	_frame += 1
	var target_shot: int = _frame / 14
	if target_shot != _shot_idx and target_shot < _shots.size():
		_setup_shot(target_shot)
	elif target_shot >= _shots.size():
		get_tree().quit(0)
