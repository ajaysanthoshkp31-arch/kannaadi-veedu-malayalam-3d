extends Node3D
## Interactive 3D Character Creator in Malayalam with live rotating preview of the player's contestant.

const SKIN_TONES: Array[String] = ["#E0B18B", "#D29F78", "#C48B62", "#B2754C", "#9C633E", "#885230"]
const CLOTH_COLORS: Array[String] = ["#23486E", "#A63446", "#287D5C", "#6C4AB6", "#D9822B", "#1D5C63", "#E8DFC5", "#2B2D42"]
const HAIR_STYLES: Array = [
	["short_crop", "ചെറിയ മുടി"], ["parted", "സൈഡ് പാർട്ട്"], ["curly_vol", "ചുരുണ്ട മുടി"],
	["slick", "സ്ലിക്ക്"], ["fade", "ഫേഡ്"], ["long_wave", "നീണ്ട മുടി"],
	["bob", "ബോബ്"], ["bun", "കൊണ്ട കെട്ടിയത്"], ["ponytail", "പോണിടെയിൽ"], ["braid", "പിന്നിയത്"]
]
const CLOTHING_STYLES: Array = [
	["shirt_trouser", "ഷർട്ട് & പാന്റ്"], ["kurta", "കുർത്ത"], ["hoodie_jeans", "ഹുഡി"],
	["blazer", "ബ്ലേസർ"], ["polo_chino", "പോളോ"], ["jacket_cargo", "ജാക്കറ്റ്"],
	["saree_drape", "സാരി"], ["churidar", "ചുരിദാർ"], ["ethnic_dress", "ട്രഡീഷണൽ ഡ്രസ്സ്"], ["casual_tee", "ടീഷർട്ട്"]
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
var _rot_speed: float = 0.45

func _ready() -> void:
	AudioManager.play_music("ambient_house")
	_setup_stage()
	_rebuild_preview()
	_build_ui()

func _setup_stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.06, 0.08, 0.13)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.68, 0.78)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-30, -28, 0)
	key.light_color = Color(1.0, 0.94, 0.84)
	key.light_energy = 1.45
	add_child(key)

	var rim := OmniLight3D.new()
	rim.position = Vector3(-2.0, 2.2, -1.8)
	rim.light_color = Color(0.28, 0.86, 0.86)
	rim.light_energy = 2.2
	add_child(rim)

	# Glowing turntable pedestal on left side of screen
	var ped := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.15; cm.bottom_radius = 1.25; cm.height = 0.16; cm.radial_segments = 28
	ped.mesh = cm
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.12, 0.15, 0.22)
	pm.metallic = 0.5; pm.roughness = 0.3
	ped.material_override = pm
	ped.position = Vector3(-1.35, -0.08, 0)
	add_child(ped)

	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.12; tm.outer_radius = 1.19
	ring.mesh = tm
	var rm := StandardMaterial3D.new()
	rm.albedo_color = UITheme.COL_GOLD
	rm.emission_enabled = true; rm.emission = UITheme.COL_GOLD; rm.emission_energy_multiplier = 1.5
	ring.material_override = rm
	ring.position = Vector3(-1.35, 0.01, 0)
	add_child(ring)

	_preview_root = Node3D.new()
	_preview_root.position = Vector3(-1.35, 0.0, 0.0)
	add_child(_preview_root)

	var cam := Camera3D.new()
	cam.position = Vector3(-0.20, 1.15, 3.72)
	cam.rotation_degrees = Vector3(-5, -14, 0)
	cam.fov = 48.0
	cam.current = true
	add_child(cam)

func _process(delta: float) -> void:
	if _preview_root:
		_preview_root.rotation.y += delta * _rot_speed

func _rebuild_preview() -> void:
	if _preview_model:
		_preview_model.queue_free()
	var fake_prof: Dictionary = {
		"gender": GameState.player_customization["gender"],
		"appearance": {
			"skin_tone": GameState.player_customization["skin_tone"],
			"face_shape": GameState.player_customization["face_shape"],
			"hair_style": GameState.player_customization["hair_style"],
			"hair_color": GameState.player_customization["hair_color"],
			"facial_hair": GameState.player_customization["facial_hair"],
			"build_type": GameState.player_customization["build_type"],
			"height_scale": GameState.player_customization["height_scale"],
			"clothing_style": GameState.player_customization["clothing_style"],
			"primary_color": GameState.player_customization["primary_color"],
			"secondary_color": GameState.player_customization["secondary_color"],
			"accent_color": GameState.player_customization["accent_color"],
			"walk_style": "confident"
		}
	}
	var b := HumanoidBuilder.build(fake_prof, false)
	_preview_model = b["root"]
	_preview_anim = b["animator"]
	# HumanoidBuilder front (eyes/nose) is -Z, camera is at +Z -> 180 deg faces camera!
	_preview_model.rotation_degrees = Vector3(0, 180, 0)
	_preview_root.add_child(_preview_model)
	_preview_anim.set_state("talk", 0.0)

func _build_ui() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = UITheme.get_theme()
	cl.add_child(root)

	# Title floating top-left over 3D preview
	var ttl := Label.new()
	ttl.text = "നിങ്ങളുടെ മത്സരാർത്ഥിയെ\nസൃഷ്ടിക്കൂ"
	ttl.position = Vector2(36, 26)
	ttl.add_theme_font_override("font", UITheme.get_font_bold())
	ttl.add_theme_font_size_override("font_size", 28)
	ttl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	root.add_child(ttl)

	# Right customization panel
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -690; panel.offset_top = 24; panel.offset_right = -24; panel.offset_bottom = -24
	panel.add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.06, 0.08, 0.125, 0.94), Color(0.17, 0.77, 0.75, 0.45), 16, 2, 18))
	root.add_child(panel)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	panel.add_child(outer)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 11)
	scroll.add_child(vb)

	# Name
	var name_row := HBoxContainer.new()
	var nl := Label.new(); nl.text = "പേര്:"; nl.custom_minimum_size = Vector2(120, 0); name_row.add_child(nl)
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
	var gl := Label.new(); gl.text = "ലിംഗം:"; gl.custom_minimum_size = Vector2(120, 0); g_row.add_child(gl)
	for gp in [["male", "പുരുഷൻ"], ["female", "സ്ത്രീ"]]:
		var b := Button.new()
		b.text = gp[1]; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var gv: String = gp[0]
		b.pressed.connect(func():
			GameState.player_customization["gender"] = gv
			if gv == "female":
				GameState.player_customization["facial_hair"] = "none"
				GameState.player_customization["hair_style"] = "long_wave"
				GameState.player_customization["clothing_style"] = "churidar"
			else:
				GameState.player_customization["hair_style"] = "short_crop"
				GameState.player_customization["clothing_style"] = "shirt_trouser"
			_rebuild_preview()
		)
		g_row.add_child(b)
	vb.add_child(g_row)

	# Age slider
	var age_row := HBoxContainer.new()
	var al := Label.new(); al.text = "പ്രായം: %d" % int(GameState.player_customization["age"]); al.custom_minimum_size = Vector2(120, 0); age_row.add_child(al)
	var age_sl := HSlider.new(); age_sl.min_value = 20; age_sl.max_value = 55; age_sl.step = 1
	age_sl.value = float(GameState.player_customization["age"])
	age_sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	age_sl.value_changed.connect(func(v: float):
		GameState.player_customization["age"] = int(v)
		al.text = "പ്രായം: %d" % int(v)
	)
	age_row.add_child(age_sl)
	vb.add_child(age_row)

	# Skin Tone swatches
	vb.add_child(_swatch_row("ചർമ്മനിറം:", SKIN_TONES, "skin_tone"))
	# Clothing Color swatches
	vb.add_child(_swatch_row("വസ്ത്രനിറം:", CLOTH_COLORS, "primary_color"))

	# Build type & Height
	var b_row := HBoxContainer.new()
	var bl := Label.new(); bl.text = "ശരീരപ്രകൃതി:"; bl.custom_minimum_size = Vector2(120, 0); b_row.add_child(bl)
	for bp in [["slim", "മെലിഞ്ഞത്"], ["average", "സാധാരണ"], ["athletic", "ഫിറ്റ്"], ["broad", "കരുത്തുറ്റത്"]]:
		var bb := Button.new(); bb.text = bp[1]; bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bv: String = bp[0]
		bb.pressed.connect(func(): GameState.player_customization["build_type"] = bv; _rebuild_preview())
		b_row.add_child(bb)
	vb.add_child(b_row)

	var h_row := HBoxContainer.new()
	var hl := Label.new(); hl.text = "ഉയരം:"; hl.custom_minimum_size = Vector2(120, 0); h_row.add_child(hl)
	for hp in [[0.93, "ചെറുത്"], [1.0, "സാധാരണ"], [1.08, "ഉയരം"]]:
		var hb := Button.new(); hb.text = hp[1]; hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var hv: float = hp[0]
		hb.pressed.connect(func(): GameState.player_customization["height_scale"] = hv; _rebuild_preview())
		h_row.add_child(hb)
	vb.add_child(h_row)

	# Hair Style option button
	vb.add_child(_option_row("മുടി സ്റ്റൈൽ:", HAIR_STYLES, "hair_style"))
	# Clothing option button
	vb.add_child(_option_row("വസ്ത്രം:", CLOTHING_STYLES, "clothing_style"))
	# Facial Hair selector (v2.0)
	vb.add_child(_option_row("മുഖരോമം:", [["none", "ഒന്നുമില്ല"], ["stubble", "സ്റ്റബിൾ"], ["mustache", "മീശ"], ["beard", "താടി"], ["goatee", "ഗോട്ടി"]], "facial_hair"))
	# Live pose preview (v2.0)
	var pose_row := HBoxContainer.new()
	var pol := Label.new(); pol.text = "പോസ്:"; pol.custom_minimum_size = Vector2(120, 0); pose_row.add_child(pol)
	for pp in [["idle", "നിൽക്കുക"], ["talk", "സംസാരിക്കുക"], ["laugh", "ചിരി"], ["celebrate", "സന്തോഷം"]]:
		var pb := Button.new(); pb.text = pp[1]; pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pv: String = pp[0]
		pb.pressed.connect(func(): if _preview_anim: _preview_anim.set_state(pv, 0.0))
		pose_row.add_child(pb)
	vb.add_child(pose_row)

	# Personality archetype selector
	var pr_row := HBoxContainer.new()
	var pl := Label.new(); pl.text = "വ്യക്തിത്വം:"; pl.custom_minimum_size = Vector2(120, 0); pr_row.add_child(pl)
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

	# Strengths / Weaknesses
	var sw_row := HBoxContainer.new()
	var sl_lbl := Label.new(); sl_lbl.text = "കഴിവ്:"; sl_lbl.custom_minimum_size = Vector2(120, 0); sw_row.add_child(sl_lbl)
	for sw in ["ഓർമ്മ", "തന്ത്രം", "സൗഹൃദം", "ശാരീരികക്ഷമത"]:
		var sb := Button.new(); sb.text = sw; sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sname: String = sw
		sb.pressed.connect(func():
			GameState.player_customization["strength_ml"] = sname
			match sname:
				"ഓർമ്മ": GameState.player_customization["skills"]["memory"] = 88
				"തന്ത്രം": GameState.player_customization["skills"]["strategy"] = 88
				"സൗഹൃദം": GameState.player_customization["skills"]["communication"] = 88
				"ശാരീരികക്ഷമത":
					GameState.player_customization["skills"]["strength"] = 88
					GameState.player_customization["skills"]["stamina"] = 88
		)
		sw_row.add_child(sb)
	vb.add_child(sw_row)

	# Action buttons footer
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	outer.add_child(foot)

	var btn_back := Button.new()
	btn_back.text = "← പിന്നിലേക്ക്"
	btn_back.custom_minimum_size = Vector2(160, 52)
	btn_back.pressed.connect(func():
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")
	)
	foot.add_child(btn_back)

	var btn_go := Button.new()
	btn_go.text = "കണ്ണാടി വീട്ടിലേക്ക് കടക്കൂ! →"
	btn_go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_go.custom_minimum_size = Vector2(0, 52)
	UITheme.style_primary_button(btn_go)
	btn_go.pressed.connect(func():
		AudioManager.play_sfx("notify")
		GameState.reset_new_season()
		SaveManager.autosave()
		get_tree().change_scene_to_file("res://scenes/main/GameWorld.tscn")
	)
	foot.add_child(btn_go)

func _swatch_row(label_ml: String, colors: Array[String], key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	var l := Label.new(); l.text = label_ml; l.custom_minimum_size = Vector2(120, 0); row.add_child(l)
	for hex in colors:
		var b := Button.new()
		b.custom_minimum_size = Vector2(38, 34)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c := Color.html(hex)
		b.add_theme_stylebox_override("normal", UITheme.make_stylebox(c, Color(1, 1, 1, 0.35), 8, 1, 2))
		b.add_theme_stylebox_override("hover", UITheme.make_stylebox(c, UITheme.COL_GOLD, 8, 2, 2))
		var hv: String = hex
		b.pressed.connect(func():
			GameState.player_customization[key] = hv
			_rebuild_preview()
		)
		row.add_child(b)
	return row

func _option_row(label_ml: String, pairs: Array, key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	var l := Label.new(); l.text = label_ml; l.custom_minimum_size = Vector2(120, 0); row.add_child(l)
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
