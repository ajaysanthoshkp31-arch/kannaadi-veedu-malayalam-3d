extends Node3D
## Live 3D animated Main Menu for Kannaadi Veedu (കണ്ണാടി വീട്).

var _cam_pivot: Node3D
var _orbit_t: float = 0.0
var _settings_panel: PanelContainer
var _save_panel: PanelContainer

func _ready() -> void:
	AudioManager.play_music("ambient_house")
	# Build live 3D luxury house backdrop with 4 showcase contestants
	var house := HouseBuilder.new()
	house.name = "House"
	add_child(house)
	house.build_house()

	var preview_ids := ["c01", "c02", "c04", "c05"]
	var positions := [Vector3(-1.4, 0, 1.5), Vector3(0.2, 0, 2.0), Vector3(1.8, 0, 1.4), Vector3(-0.6, 0, 2.8)]
	for i in range(preview_ids.size()):
		var p: Dictionary = ContestantRegistry.get_contestant(preview_ids[i])
		if not p.is_empty():
			var b := HumanoidBuilder.build(p, false)
			var n: Node3D = b["root"]
			n.position = positions[i]
			n.rotation_degrees = Vector3(0, 165.0 + float(i) * 14.0, 0)
			add_child(n)
			(b["animator"] as HumanoidAnimator).set_state("talk" if i % 2 == 0 else "idle", 0.0)

	_cam_pivot = Node3D.new()
	_cam_pivot.position = Vector3(0, 1.35, 1.0)
	add_child(_cam_pivot)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2.0, 6.8)
	cam.rotation_degrees = Vector3(-12, 0, 0)
	cam.fov = 54.0
	cam.current = true
	_cam_pivot.add_child(cam)

	_build_ui()

func _process(delta: float) -> void:
	_orbit_t += delta * 0.14
	if _cam_pivot:
		_cam_pivot.rotation.y = sin(_orbit_t) * 0.52

func _build_ui() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = UITheme.get_theme()
	UITheme.wrap_with_safe_area(cl, root)

	# Left dark gradient showcase panel
	var side := PanelContainer.new()
	side.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	side.offset_left = 48
	side.offset_top = 48
	side.offset_right = 478
	side.offset_bottom = -48
	side.add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.05, 0.065, 0.11, 0.88), Color(0.96, 0.72, 0.26, 0.55), 18, 2, 28))
	root.add_child(side)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	side.add_child(vb)

	var badge := Label.new()
	badge.text = "✦ 3D റിയാലിറ്റി ഷോ സിമുലേഷൻ ✦"
	badge.add_theme_color_override("font_color", UITheme.COL_TEAL)
	badge.add_theme_font_size_override("font_size", 15)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(badge)

	var title := Label.new()
	title.text = "കണ്ണാടി വീട്"
	title.add_theme_font_override("font", UITheme.get_font_bold())
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", UITheme.COL_GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)

	var sub := Label.new()
	sub.text = "20 മത്സരാർത്ഥികൾ • 10 ദിവസങ്ങൾ\nനിങ്ങളുടെ വോട്ട് • നിങ്ങളുടെ വിധി"
	sub.add_theme_color_override("font_color", UITheme.COL_MUTED)
	sub.add_theme_font_size_override("font_size", 17)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(sub)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 12)
	vb.add_child(sp)

	var btn_new := Button.new()
	btn_new.text = "പുതിയ സീസൺ ആരംഭിക്കൂ"
	btn_new.custom_minimum_size = Vector2(0, 56)
	UITheme.style_primary_button(btn_new)
	btn_new.pressed.connect(func():
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/main/CharacterCreator.tscn")
	)
	vb.add_child(btn_new)

	if SaveManager.has_save("auto") or SaveManager.has_save("slot1"):
		var btn_cont := Button.new()
		btn_cont.text = "തുടരുക (കഴിഞ്ഞ ഗെയിം)"
		btn_cont.custom_minimum_size = Vector2(0, 50)
		UITheme.style_teal_button(btn_cont)
		btn_cont.pressed.connect(func():
			AudioManager.play_sfx("click")
			var slot := "auto" if SaveManager.has_save("auto") else "slot1"
			if SaveManager.load_game(slot):
				get_tree().change_scene_to_file("res://scenes/main/GameWorld.tscn")
		)
		vb.add_child(btn_cont)

	var btn_load := Button.new()
	btn_load.text = "സേവ് ലോഡ് ചെയ്യുക"
	btn_load.custom_minimum_size = Vector2(0, 48)
	btn_load.pressed.connect(func():
		AudioManager.play_sfx("click")
		_open_save_panel(root)
	)
	vb.add_child(btn_load)

	var btn_set := Button.new()
	btn_set.text = "സെറ്റിംഗുകൾ / ശബ്ദം"
	btn_set.custom_minimum_size = Vector2(0, 48)
	btn_set.pressed.connect(func():
		AudioManager.play_sfx("click")
		_open_settings_panel(root)
	)
	vb.add_child(btn_set)

	var btn_quit := Button.new()
	btn_quit.text = "പുറത്തേക്ക്"
	btn_quit.custom_minimum_size = Vector2(0, 44)
	btn_quit.pressed.connect(func(): get_tree().quit())
	vb.add_child(btn_quit)

	# Bottom-right subtle version badge
	var ver := Label.new()
	ver.text = "കണ്ണാടി വീട് v5.0 • ബീഹേവ് + ഡയറക്ടർ ക്യാമറ • ഓഫ്‌ലൈൻ റെഡി"
	ver.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.offset_left = -520
	ver.offset_top = -40
	ver.offset_right = -24
	ver.offset_bottom = -14
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ver.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98, 0.95))
	ver.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.10, 0.9))
	ver.add_theme_constant_override("outline_size", 5)
	ver.add_theme_font_size_override("font_size", 14)
	root.add_child(ver)

func _open_settings_panel(root: Control) -> void:
	if _settings_panel:
		_settings_panel.queue_free()
	var p := PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	p.offset_left = -260; p.offset_top = -220; p.offset_right = 260; p.offset_bottom = 220
	p.add_theme_stylebox_override("panel", UITheme.make_stylebox(UITheme.COL_BG_DARK, UITheme.COL_GOLD, 16, 2, 22))
	root.add_child(p)
	_settings_panel = p

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	p.add_child(vb)

	var h := Label.new()
	h.text = "സെറ്റിംഗുകൾ"
	h.add_theme_font_override("font", UITheme.get_font_bold())
	h.add_theme_font_size_override("font_size", 26)
	h.add_theme_color_override("font_color", UITheme.COL_GOLD)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	for pair in [["മാസ്റ്റർ ശബ്ദം", "master_volume"], ["സംഗീതം", "music_volume"], ["ശബ്ദ അഭിനയം", "voice_volume"], ["ഇഫക്റ്റുകൾ", "sfx_volume"], ["ക്യാമറ വേഗത", "camera_sensitivity"]]:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = pair[0]
		lbl.custom_minimum_size = Vector2(180, 0)
		row.add_child(lbl)
		var sl := HSlider.new()
		sl.min_value = 0.0 if pair[1] != "camera_sensitivity" else 0.4
		sl.max_value = 1.0 if pair[1] != "camera_sensitivity" else 2.2
		sl.step = 0.05
		sl.value = float(GameState.settings.get(pair[1], 0.8))
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var key_name: String = pair[1]
		sl.value_changed.connect(func(v: float):
			GameState.settings[key_name] = v
			GameState.save_settings()
		)
		row.add_child(sl)
		vb.add_child(row)

	var mute_cb := CheckButton.new()
	mute_cb.text = "നിശബ്ദമാക്കുക (Mute)"
	mute_cb.button_pressed = bool(GameState.settings.get("muted", false))
	mute_cb.toggled.connect(func(on: bool):
		GameState.settings["muted"] = on
		GameState.save_settings()
	)
	vb.add_child(mute_cb)

	var q_row := HBoxContainer.new()
	var ql := Label.new()
	ql.text = "ഗ്രാഫിക്സ് നിലവാരം"
	ql.custom_minimum_size = Vector2(180, 0)
	q_row.add_child(ql)
	for q_pair in [["കുറഞ്ഞത്", "low"], ["മധ്യമം", "medium"], ["ഉയർന്നത്", "high"]]:
		var qb := Button.new()
		qb.text = q_pair[0]
		qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var qv: String = q_pair[1]
		qb.pressed.connect(func():
			GameState.settings["graphics_quality"] = qv
			GameState.save_settings()
		)
		q_row.add_child(qb)
	vb.add_child(q_row)

	var close_b := Button.new()
	close_b.text = "അടയ്ക്കുക"
	UITheme.style_primary_button(close_b)
	close_b.pressed.connect(func(): p.queue_free(); _settings_panel = null)
	vb.add_child(close_b)

func _open_save_panel(root: Control) -> void:
	if _save_panel:
		_save_panel.queue_free()
	var p := PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	p.offset_left = -280; p.offset_top = -180; p.offset_right = 280; p.offset_bottom = 180
	p.add_theme_stylebox_override("panel", UITheme.make_stylebox(UITheme.COL_BG_DARK, UITheme.COL_TEAL, 16, 2, 22))
	root.add_child(p)
	_save_panel = p

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	p.add_child(vb)

	var h := Label.new()
	h.text = "സേവ് ചെയ്ത സീസണുകൾ"
	h.add_theme_font_override("font", UITheme.get_font_bold())
	h.add_theme_font_size_override("font_size", 24)
	h.add_theme_color_override("font_color", UITheme.COL_TEAL)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	for slot in ["auto", "slot1", "slot2", "slot3"]:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		var sname: String = "ഓട്ടോസേവ്" if slot == "auto" else ("സ്ലോട്ട് " + String(slot).right(1))
		lbl.text = "%s: %s" % [sname, SaveManager.get_slot_summary_ml(slot)]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var lb := Button.new()
		lb.text = "ലോഡ്"
		lb.disabled = not SaveManager.has_save(slot)
		var s: String = slot
		lb.pressed.connect(func():
			if SaveManager.load_game(s):
				get_tree().change_scene_to_file("res://scenes/main/GameWorld.tscn")
		)
		row.add_child(lb)
		vb.add_child(row)

	var close_b := Button.new()
	close_b.text = "അടയ്ക്കുക"
	close_b.pressed.connect(func(): p.queue_free(); _save_panel = null)
	vb.add_child(close_b)
