extends Node3D
## v3.0 Realistic 3D Human Character Creator in Malayalam with live rotating preview,
## 20 unique Microsoft Rocketbox adult faces, swappable outfits, fabric-preserving color tints,
## 52-ARKit facial expressions, and live motion-captured animations.

const MALE_PRESETS: Array = [
	["arjun_smart", "അർജുൻ"], ["marcus_formal", "മാർക്കസ്"], ["carlos_casual", "കാർലോസ്"],
	["james_formal", "ജയിംസ്"], ["andre_casual", "ആൻഡ്രെ"], ["daniel_formal", "ഡാനിയേൽ"],
	["leo_smart", "ലിയോ"], ["luca_smart", "ലൂക്ക"], ["ryan_smart", "റയാൻ"],
	["kenji_formal", "കെൻജി"], ["noah_smart", "നോവ"], ["ethan_casual", "ഈഥൻ"]
]
const FEMALE_PRESETS: Array = [
	["priya_casual", "പ്രിയ"], ["aisha_formal", "ഐഷ"], ["mia_smart", "മിയ"],
	["mei_casual", "മെയ്"], ["sophia_formal", "സോഫിയ"], ["olivia_smart", "ഒലീവിയ"],
	["emma_casual", "എമ്മ"], ["hannah_casual", "ഹന്ന"]
]
const OUTFIT_MODES: Array = [
	["formal", "ഓഫീസ് ഫോർമൽ"],
	["original", "സ്വന്തം വസ്ത്രം"],
	["shirt", "വൈറ്റ് ഷർട്ട്"],
	["tee", "വൈറ്റ് ടീഷർട്ട്"]
]
const OUTFIT_TINTS: Array = [
	["original", Color(0.92, 0.92, 0.94)],
	["#2B3A55", Color("#2B3A55")], ["#3A3A3A", Color("#3A3A3A")],
	["#6B5A46", Color("#6B5A46")], ["#B8B2A6", Color("#B8B2A6")],
	["#7A1F2B", Color("#7A1F2B")], ["#2F5D50", Color("#2F5D50")],
	["#4A6FA5", Color("#4A6FA5")], ["#D9D4C7", Color("#D9D4C7")]
]
const ARCHETYPES: Array = [
	["natural_leader", "സ്വാഭാവിക നേതാവ്", {"leadership":88,"confidence":86,"social_intelligence":82}],
	["intelligent_strategist", "ബുദ്ധിശാലിയായ തന്ത്രജ്ഞൻ", {"intelligence":90,"strategic_thinking":92,"patience":82}],
	["friendly_caring", "സ്നേഹമുള്ളവൻ / സ്നേഹമയി", {"empathy":92,"loyalty":88,"trust":82}],
	["highly_competitive", "കടുത്ത മത്സരാർത്ഥി", {"competitiveness":94,"confidence":84,"risk_tolerance":82}],
	["funny_entertainer", "തമാശക്കാരൻ", {"social_intelligence":90,"empathy":76,"anger":24}],
	["honest_straightforward", "സത്യസന്ധൻ", {"honesty":95,"loyalty":84,"anger":48}]
]

var _preview_root: Node3D
var _preview_model: Node3D
var _preview_anim: HumanoidAnimator
var _rot_speed: float = 0.22
var _auto_rotate: bool = true
var _preset_opt: OptionButton
var _cur_expr: String = "smile"
var _cur_pose: String = "confident"

func _ready() -> void:
	AudioManager.play_music("ambient_house")
	_setup_stage()
	_rebuild_preview()
	_build_ui()

func _setup_stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var hdri := load("res://assets/hdri/bambanani_sunset_1k.hdr") if ResourceLoader.exists("res://assets/hdri/bambanani_sunset_1k.hdr") else null
	if hdri:
		var pm := PanoramaSkyMaterial.new()
		pm.panorama = hdri
		pm.energy_multiplier = 0.42
		sky.sky_material = pm
		env.sky_rotation = Vector3(0, deg_to_rad(55), 0)
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.08, 0.10, 0.15)
	else:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.08, 0.10, 0.15)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.76, 0.78, 0.85)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	# Balanced studio 3-point lighting so real skin & fabric never clip!
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-24, -26, 0)
	key.light_color = Color(1.0, 0.94, 0.86)
	key.light_energy = 0.62
	key.shadow_enabled = (String(GameState.settings.get("graphics_quality", "medium")) != "low")
	add_child(key)

	var fill := OmniLight3D.new()
	fill.position = Vector3(1.6, 1.8, 2.2)
	fill.light_color = Color(0.84, 0.90, 1.0)
	fill.light_energy = 0.36
	fill.omni_range = 8.0
	add_child(fill)

	var rim := OmniLight3D.new()
	rim.position = Vector3(-2.4, 2.1, -1.6)
	rim.light_color = Color(0.32, 0.86, 0.86)
	rim.light_energy = 1.25
	rim.omni_range = 6.0
	add_child(rim)

	# Studio turntable pedestal
	var ped := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.05; cm.bottom_radius = 1.15; cm.height = 0.14; cm.radial_segments = 36
	ped.mesh = cm
	var pm2 := StandardMaterial3D.new()
	pm2.albedo_color = Color(0.11, 0.14, 0.20)
	pm2.metallic = 0.45; pm2.roughness = 0.34
	ped.material_override = pm2
	ped.position = Vector3(-1.68, -0.07, 0)
	add_child(ped)

	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.02; tm.outer_radius = 1.07
	ring.mesh = tm
	var rm := StandardMaterial3D.new()
	rm.albedo_color = UITheme.COL_GOLD
	rm.emission_enabled = true; rm.emission = UITheme.COL_GOLD; rm.emission_energy_multiplier = 1.1
	ring.material_override = rm
	ring.position = Vector3(-1.68, 0.008, 0)
	add_child(ring)

	_preview_root = Node3D.new()
	_preview_root.position = Vector3(-1.68, 0.0, 0.0)
	add_child(_preview_root)

	var cam := Camera3D.new()
	cam.fov = 44.0
	cam.current = true
	add_child(cam)
	cam.look_at_from_position(Vector3(-0.35, 1.24, 3.35), Vector3(-0.98, 0.94, 0.0), Vector3.UP)

func _process(delta: float) -> void:
	if _preview_root and _auto_rotate:
		_preview_root.rotation.y += delta * _rot_speed

func _rebuild_preview() -> void:
	if _preview_model:
		_preview_model.queue_free()
	var fake_prof: Dictionary = {
		"id": "player_preview",
		"gender": GameState.player_customization.get("gender", "male"),
		"appearance": {
			"avatar_id": GameState.player_customization.get("avatar_id", "arjun_smart"),
			"clothing_style": GameState.player_customization.get("clothing_style", "formal"),
			"outfit_tint": GameState.player_customization.get("outfit_tint", "original"),
			"trousers_color": GameState.player_customization.get("trousers_color", "black"),
			"height_scale": GameState.player_customization.get("height_scale", 1.0),
			"walk_style": "confident"
		}
	}
	var b := HumanoidBuilder.build(fake_prof, false)
	_preview_model = b["root"]
	_preview_anim = b["animator"]
	# HumanoidBuilder front is -Z, camera is at +Z -> 180 deg faces camera!
	_preview_model.rotation_degrees = Vector3(0, 180, 0)
	_preview_root.add_child(_preview_model)
	_preview_anim.set_expression(_cur_expr)
	_preview_anim.set_state(_cur_pose, 0.0)
	_preview_anim.set_look_target(Vector3(-0.32, 1.38, 3.25), true)

func _refresh_preset_dropdown() -> void:
	if _preset_opt == null:
		return
	_preset_opt.clear()
	var g: String = String(GameState.player_customization.get("gender", "male"))
	var list: Array = FEMALE_PRESETS if g == "female" else MALE_PRESETS
	var cur_id: String = String(GameState.player_customization.get("avatar_id", list[0][0]))
	var sel_i: int = 0
	for i in range(list.size()):
		_preset_opt.add_item(String(list[i][1]))
		if String(list[i][0]) == cur_id:
			sel_i = i
	_preset_opt.selected = sel_i

func _build_ui() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = UITheme.get_theme()
	cl.add_child(root)

	var ttl := Label.new()
	ttl.text = "നിങ്ങളുടെ മത്സരാർത്ഥിയെ\nസൃഷ്ടിക്കൂ"
	ttl.position = Vector2(36, 22)
	ttl.add_theme_font_override("font", UITheme.get_font_bold())
	ttl.add_theme_font_size_override("font_size", 26)
	ttl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	root.add_child(ttl)

	var sub := Label.new()
	sub.text = "റിയലിസ്റ്റിക് 3D • 20 വ്യത്യസ്ത മുഖങ്ങൾ"
	sub.position = Vector2(36, 102)
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color(0.55, 0.90, 0.88))
	root.add_child(sub)

	var rot_btn := Button.new()
	rot_btn.text = "↻ റൊട്ടേറ്റ്"
	rot_btn.position = Vector2(36, 650)
	rot_btn.custom_minimum_size = Vector2(140, 42)
	rot_btn.pressed.connect(func(): _auto_rotate = not _auto_rotate)
	root.add_child(rot_btn)

	# Right customization panel (sized cleanly so all 5-button Malayalam rows fit with zero clipping)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -730; panel.offset_top = 18; panel.offset_right = -18; panel.offset_bottom = -18
	panel.add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.06, 0.08, 0.125, 0.94), Color(0.17, 0.77, 0.75, 0.45), 16, 2, 14))
	root.add_child(panel)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	scroll.add_child(vb)

	# Name
	var name_row := HBoxContainer.new()
	var nl := Label.new(); nl.text = "പേര്:"; nl.custom_minimum_size = Vector2(124, 0); name_row.add_child(nl)
	var name_ed := LineEdit.new()
	name_ed.text = String(GameState.player_customization["name_ml"])
	name_ed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_ed.text_changed.connect(func(t: String):
		if t.strip_edges() != "":
			GameState.player_customization["name_ml"] = t.strip_edges()
			GameState.player_customization["nickname_ml"] = t.strip_edges().split(" ")[0]
	)
	name_row.add_child(name_ed)
	vb.add_child(name_row)

	# Gender
	var g_row := HBoxContainer.new()
	var gl := Label.new(); gl.text = "ലിംഗം:"; gl.custom_minimum_size = Vector2(124, 0); g_row.add_child(gl)
	for gp in [["male", "പുരുഷൻ"], ["female", "സ്ത്രീ"]]:
		var b := Button.new()
		b.text = gp[1]; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var gv: String = gp[0]
		b.pressed.connect(func():
			GameState.player_customization["gender"] = gv
			GameState.player_customization["avatar_id"] = "priya_casual" if gv == "female" else "arjun_smart"
			_refresh_preset_dropdown()
			_rebuild_preview()
		)
		g_row.add_child(b)
	vb.add_child(g_row)

	# Real 3D Face Preset selector (20 unique Rocketbox models!)
	var p_row := HBoxContainer.new()
	var pl_lbl := Label.new(); pl_lbl.text = "മുഖം / രൂപം:"; pl_lbl.custom_minimum_size = Vector2(124, 0); p_row.add_child(pl_lbl)
	_preset_opt = OptionButton.new()
	_preset_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_refresh_preset_dropdown()
	_preset_opt.item_selected.connect(func(idx: int):
		var g: String = String(GameState.player_customization.get("gender", "male"))
		var list: Array = FEMALE_PRESETS if g == "female" else MALE_PRESETS
		if idx >= 0 and idx < list.size():
			GameState.player_customization["avatar_id"] = String(list[idx][0])
			_rebuild_preview()
	)
	p_row.add_child(_preset_opt)
	vb.add_child(p_row)

	# Age slider
	var age_row := HBoxContainer.new()
	var al := Label.new(); al.text = "പ്രായം: %d" % int(GameState.player_customization["age"]); al.custom_minimum_size = Vector2(124, 0); age_row.add_child(al)
	var age_sl := HSlider.new(); age_sl.min_value = 20; age_sl.max_value = 55; age_sl.step = 1
	age_sl.value = float(GameState.player_customization["age"])
	age_sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	age_sl.value_changed.connect(func(v: float):
		GameState.player_customization["age"] = int(v)
		al.text = "പ്രായം: %d" % int(v)
	)
	age_row.add_child(age_sl)
	vb.add_child(age_row)

	# Outfit Mode (4 swappable outfits preserving fabric folds!)
	vb.add_child(_option_row("വസ്ത്രം:", OUTFIT_MODES, "clothing_style"))

	# Trouser Color
	var tr_row := HBoxContainer.new()
	var trl := Label.new(); trl.text = "പാന്റ്സ് നിറം:"; trl.custom_minimum_size = Vector2(124, 0); tr_row.add_child(trl)
	for tp in [["black", "കറുപ്പ്"], ["blue", "നീല"]]:
		var tb := Button.new(); tb.text = tp[1]; tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tv: String = tp[0]
		tb.pressed.connect(func(): GameState.player_customization["trousers_color"] = tv; _rebuild_preview())
		tr_row.add_child(tb)
	vb.add_child(tr_row)

	# Outfit Fabric Color Swatches
	var tint_row := HBoxContainer.new()
	tint_row.add_theme_constant_override("separation", 4)
	var ttl_l := Label.new(); ttl_l.text = "വസ്ത്രനിറം:"; ttl_l.custom_minimum_size = Vector2(106, 0); tint_row.add_child(ttl_l)
	for item in OUTFIT_TINTS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(28, 30)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c: Color = item[1]
		b.add_theme_stylebox_override("normal", UITheme.make_stylebox(c, Color(1, 1, 1, 0.35), 7, 1, 2))
		b.add_theme_stylebox_override("hover", UITheme.make_stylebox(c, UITheme.COL_GOLD, 7, 2, 2))
		var tk: String = String(item[0])
		b.pressed.connect(func():
			GameState.player_customization["outfit_tint"] = tk
			_rebuild_preview()
		)
		tint_row.add_child(b)
	vb.add_child(tint_row)

	# Height
	var h_row := HBoxContainer.new()
	h_row.add_theme_constant_override("separation", 6)
	var hl := Label.new(); hl.text = "ഉയരം:"; hl.custom_minimum_size = Vector2(106, 0); h_row.add_child(hl)
	for hp in [[0.94, "ചെറുത്"], [1.0, "സാധാരണ"], [1.07, "ഉയരം"]]:
		var hb := Button.new(); hb.text = hp[1]; hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_theme_font_size_override("font_size", 14)
		var hv: float = hp[0]
		hb.pressed.connect(func(): GameState.player_customization["height_scale"] = hv; _rebuild_preview())
		h_row.add_child(hb)
	vb.add_child(h_row)

	# Facial Expression Preview (52 ARKit blendshapes!)
	var ex_row := HBoxContainer.new()
	ex_row.add_theme_constant_override("separation", 4)
	var exl := Label.new(); exl.text = "മുഖഭാവം:"; exl.custom_minimum_size = Vector2(106, 0); ex_row.add_child(exl)
	for ep in [["neutral", "സാധാരണ"], ["smile", "പുഞ്ചിരി"], ["laugh", "ചിരി"], ["angry", "ദേഷ്യം"], ["sad", "സങ്കടം"]]:
		var eb := Button.new(); eb.text = ep[1]; eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		eb.add_theme_font_size_override("font_size", 12)
		var ev: String = ep[0]
		eb.pressed.connect(func():
			_cur_expr = ev
			if _preview_anim: _preview_anim.set_expression(ev)
		)
		ex_row.add_child(eb)
	vb.add_child(ex_row)

	# Motion-Captured Pose Preview
	var pose_row := HBoxContainer.new()
	pose_row.add_theme_constant_override("separation", 4)
	var pol := Label.new(); pol.text = "ചലനം:"; pol.custom_minimum_size = Vector2(106, 0); pose_row.add_child(pol)
	for pp in [["idle", "നിൽപ്പ്"], ["walk", "നടത്തം"], ["talk", "സംസാരം"], ["wave", "വീശൽ"], ["sit", "ഇരിപ്പ്"]]:
		var pb := Button.new(); pb.text = pp[1]; pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.add_theme_font_size_override("font_size", 12)
		var pv: String = pp[0]
		pb.pressed.connect(func():
			_cur_pose = pv
			if _preview_anim: _preview_anim.set_state(pv, 1.0)
		)
		pose_row.add_child(pb)
	vb.add_child(pose_row)

	# Personality archetype selector
	var pr_row := HBoxContainer.new()
	var pl := Label.new(); pl.text = "വ്യക്തിത്വം:"; pl.custom_minimum_size = Vector2(124, 0); pr_row.add_child(pl)
	var opt := OptionButton.new()
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for a in ARCHETYPES:
		opt.add_item(String(a[1]))
	opt.item_selected.connect(func(idx: int):
		var chosen: Array = ARCHETYPES[idx]
		GameState.player_customization["archetype_id"] = chosen[0]
		GameState.player_customization["archetype_ml"] = chosen[1]
		var mods: Dictionary = chosen[2]
		for k in mods.keys():
			GameState.player_customization["traits"][k] = mods[k]
	)
	pr_row.add_child(opt)
	vb.add_child(pr_row)

	# Action buttons footer
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	outer.add_child(foot)

	var btn_back := Button.new()
	btn_back.text = "← പിന്നിലേക്ക്"
	btn_back.custom_minimum_size = Vector2(160, 50)
	btn_back.pressed.connect(func():
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")
	)
	foot.add_child(btn_back)

	var btn_go := Button.new()
	btn_go.text = "കണ്ണാടി വീട്ടിലേക്ക് കടക്കൂ! →"
	btn_go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_go.custom_minimum_size = Vector2(0, 50)
	UITheme.style_primary_button(btn_go)
	btn_go.pressed.connect(func():
		AudioManager.play_sfx("notify")
		GameState.reset_new_season()
		SaveManager.autosave()
		get_tree().change_scene_to_file("res://scenes/main/GameWorld.tscn")
	)
	foot.add_child(btn_go)

func _option_row(label_ml: String, pairs: Array, key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	var l := Label.new(); l.text = label_ml; l.custom_minimum_size = Vector2(124, 0); row.add_child(l)
	var opt := OptionButton.new()
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cur: String = String(GameState.player_customization.get(key, ""))
	var sel_idx: int = 0
	for i in range(pairs.size()):
		opt.add_item(String(pairs[i][1]))
		if String(pairs[i][0]) == cur:
			sel_idx = i
	opt.selected = sel_idx
	opt.item_selected.connect(func(idx: int):
		GameState.player_customization[key] = String(pairs[idx][0])
		_rebuild_preview()
	)
	row.add_child(opt)
	return row
