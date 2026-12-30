extends Node3D
## Main 3D gameplay coordinator: house, player, 19 AI contestants, camera, HUD & overlays.

var _house: HouseBuilder
var _player: PlayerController
var _camera_rig: ThirdPersonCamera
var _npcs: Dictionary = {} # cid -> NPCController

# UI refs
var _ui_root: Control
var _lbl_day: Label
var _lbl_clock: Label
var _lbl_loc: Label
var _lbl_event: Label
var _need_bars: Dictionary = {}
var _btn_interact: Button
var _btn_event: Button
var _toast_panel: PanelContainer
var _toast_title: Label
var _toast_body: Label
var _toast_timer: float = 0.0

var _dialogue: DialogueOverlay
var _housemates: HousematesPanel
var _task_ui: TaskOverlay
var _voting_ui: VotingOverlay
var _pause_panel: PanelContainer
var _active_target_npc: NPCController = null
var _active_station: Dictionary = {}
var _confess_panel: PanelContainer

func _ready() -> void:
	if not GameState.season_started:
		GameState.reset_new_season()
	SeasonManager.clock_running = true
	AudioManager.play_music("ambient_house")

	_house = HouseBuilder.new()
	_house.name = "RealityHouse"
	add_child(_house)
	_house.build_house()

	_camera_rig = ThirdPersonCamera.new()
	_camera_rig.name = "ThirdPersonCamera"
	add_child(_camera_rig)

	_player = PlayerController.new()
	_player.position = Vector3(0.0, 0.05, 3.6)
	add_child(_player)
	_player.setup(ContestantRegistry.get_contestant(GameState.PLAYER_ID), _camera_rig)
	_camera_rig.set_target(_player)

	_spawn_npcs()
	_build_hud_and_overlays()

	GameState.location_changed.connect(_on_location_changed)
	GameState.notification_posted.connect(_show_toast)
	GameState.player_needs_changed.connect(_update_needs)
	SeasonManager.time_updated.connect(_on_time_updated)
	SeasonManager.day_changed.connect(_on_day_changed)

	_on_time_updated(SeasonManager.current_day, SeasonManager.current_hour, SeasonManager.current_minute)
	_update_needs(GameState.player_needs)
	_refresh_day_event_btn()

	AudioManager.play_voice("host_welcome", 1.0)
	_show_toast("കണ്ണാടി വീട്ടിലേക്ക് സ്വാഗതം!", "മത്സരാർത്ഥികളോട് സംസാരിക്കൂ, സഖ്യങ്ങളുണ്ടാക്കൂ, 10 ദിവസം അതിജീവിക്കൂ!")

func _spawn_npcs() -> void:
	var rooms := ["living_room", "kitchen", "dining", "bedroom_a", "bedroom_b", "garden", "pool", "activity_area", "bathroom", "confession_room"]
	var idx: int = 0
	for p in ContestantRegistry.get_all_contestants():
		var cid: String = String(p["id"])
		if cid == GameState.PLAYER_ID or not GameState.is_active(cid):
			continue
		var room: String = rooms[idx % rooms.size()]
		var wp: Vector3 = HouseBuilder.get_room_waypoint(room, idx)
		# Spread cleanly so nobody overlaps on spawn
		var ang: float = float(idx) * 2.1
		wp += Vector3(cos(ang) * 0.75, 0.05, sin(ang) * 0.75)
		var npc := NPCController.new()
		add_child(npc)
		npc.setup(cid, p, wp, idx)
		npc.current_room = room
		_npcs[cid] = npc
		idx += 1

func _build_hud_and_overlays() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	_ui_root = Control.new()
	_ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.theme = UITheme.get_theme()
	UITheme.wrap_with_safe_area(cl, _ui_root)

	# TOP HUD BAR
	var top_bar := PanelContainer.new()
	top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14; top_bar.offset_top = 10; top_bar.offset_right = -14; top_bar.offset_bottom = 78
	top_bar.add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.05, 0.065, 0.11, 0.86), Color(0.96, 0.72, 0.26, 0.35), 12, 1, 10))
	_ui_root.add_child(top_bar)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	top_bar.add_child(hb)

	# Day + Clock + Location
	var status_vb := VBoxContainer.new()
	status_vb.custom_minimum_size = Vector2(220, 0)
	hb.add_child(status_vb)
	var day_row := HBoxContainer.new()
	day_row.add_theme_constant_override("separation", 10)
	status_vb.add_child(day_row)
	_lbl_day = Label.new()
	_lbl_day.add_theme_font_override("font", UITheme.get_font_bold())
	_lbl_day.add_theme_color_override("font_color", UITheme.COL_GOLD)
	_lbl_day.add_theme_font_size_override("font_size", 18)
	day_row.add_child(_lbl_day)
	_lbl_clock = Label.new()
	_lbl_clock.add_theme_color_override("font_color", UITheme.COL_TEAL)
	_lbl_clock.add_theme_font_size_override("font_size", 17)
	day_row.add_child(_lbl_clock)
	_lbl_loc = Label.new()
	_lbl_loc.text = "📍 സ്വീകരണ മുറി"
	_lbl_loc.add_theme_font_size_override("font_size", 14)
	_lbl_loc.add_theme_color_override("font_color", UITheme.COL_MUTED)
	status_vb.add_child(_lbl_loc)

	# Compact needs meters
	var needs_grid := GridContainer.new()
	needs_grid.columns = 2
	needs_grid.add_theme_constant_override("h_separation", 10)
	needs_grid.add_theme_constant_override("v_separation", 3)
	hb.add_child(needs_grid)
	for pair in [["വിശപ്പ്", "hunger", UITheme.COL_GOLD], ["ഊർജ്ജം", "energy", UITheme.COL_GREEN], ["ശുചിത്വം", "hygiene", UITheme.COL_TEAL], ["സൗഹൃദം", "social", Color(0.84, 0.56, 0.96)]]:
		var nr := HBoxContainer.new()
		var nl := Label.new()
		nl.text = pair[0]
		nl.custom_minimum_size = Vector2(58, 0)
		nl.add_theme_font_size_override("font_size", 12)
		nr.add_child(nl)
		var pb := ProgressBar.new()
		pb.min_value = 0; pb.max_value = 100
		pb.custom_minimum_size = Vector2(72, 11)
		pb.show_percentage = false
		pb.add_theme_stylebox_override("fill", UITheme.make_stylebox(pair[2], Color(0, 0, 0, 0), 3, 0, 0))
		nr.add_child(pb)
		needs_grid.add_child(nr)
		_need_bars[pair[1]] = pb

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(spacer)

	# Action buttons on top-right
	_btn_event = Button.new()
	_btn_event.custom_minimum_size = Vector2(150, 42)
	_btn_event.add_theme_font_size_override("font_size", 14)
	UITheme.style_primary_button(_btn_event)
	_btn_event.pressed.connect(_trigger_current_day_event)
	hb.add_child(_btn_event)

	var btn_roster := Button.new()
	btn_roster.text = "മത്സരാർത്ഥികൾ"
	btn_roster.custom_minimum_size = Vector2(124, 42)
	btn_roster.add_theme_font_size_override("font_size", 14)
	btn_roster.pressed.connect(func():
		AudioManager.play_sfx("click")
		GameState.active_dialog_open = true
		_housemates.open_panel()
	)
	hb.add_child(btn_roster)

	var btn_next := Button.new()
	btn_next.text = "അടുത്ത ദിവസം →"
	btn_next.custom_minimum_size = Vector2(128, 42)
	btn_next.add_theme_font_size_override("font_size", 14)
	UITheme.style_teal_button(btn_next)
	btn_next.pressed.connect(func():
		AudioManager.play_sfx("notify")
		if SeasonManager.current_day >= 10:
			_trigger_current_day_event()
		else:
			SeasonManager.advance_to_next_day()
	)
	hb.add_child(btn_next)

	var btn_pause := Button.new()
	btn_pause.text = "☰"
	btn_pause.custom_minimum_size = Vector2(46, 42)
	btn_pause.pressed.connect(_toggle_pause)
	hb.add_child(btn_pause)

	# Subtle day phase label below top bar
	_lbl_event = Label.new()
	_lbl_event.position = Vector2(22, 86)
	_lbl_event.add_theme_font_size_override("font_size", 14)
	_lbl_event.add_theme_color_override("font_color", Color(0.98, 0.92, 0.72, 0.92))
	_lbl_event.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_lbl_event.add_theme_constant_override("outline_size", 4)
	_ui_root.add_child(_lbl_event)

	# BOTTOM-LEFT VIRTUAL JOYSTICK
	var joy := TouchJoystick.new()
	joy.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	joy.offset_left = 30; joy.offset_top = -210; joy.offset_right = 210; joy.offset_bottom = -30
	joy.moved.connect(func(v: Vector2): _player.virtual_move = v)
	_ui_root.add_child(joy)

	# BOTTOM-RIGHT DEDICATED ANDROID CONTROLS (Run, Sit/Stand, Talk/Interact)
	var ctrl_hb := HBoxContainer.new()
	ctrl_hb.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ctrl_hb.offset_left = -360; ctrl_hb.offset_top = -104; ctrl_hb.offset_right = -24; ctrl_hb.offset_bottom = -42
	ctrl_hb.add_theme_constant_override("separation", 10)
	ctrl_hb.alignment = BoxContainer.ALIGNMENT_END
	_ui_root.add_child(ctrl_hb)

	var btn_run := Button.new()
	btn_run.text = "ഓടൂ"
	btn_run.toggle_mode = true
	btn_run.custom_minimum_size = Vector2(78, 54)
	btn_run.add_theme_font_size_override("font_size", 15)
	btn_run.toggled.connect(func(on: bool):
		_player.set_run(on)
		btn_run.text = "നടക്കൂ" if on else "ഓടൂ"
	)
	ctrl_hb.add_child(btn_run)

	var btn_sit := Button.new()
	btn_sit.text = "ഇരിക്കൂ"
	btn_sit.custom_minimum_size = Vector2(88, 54)
	btn_sit.add_theme_font_size_override("font_size", 14)
	btn_sit.pressed.connect(func():
		var seated: bool = _player.toggle_sit()
		btn_sit.text = "എഴുന്നേൽക്കൂ" if seated else "ഇരിക്കൂ"
	)
	ctrl_hb.add_child(btn_sit)

	_btn_interact = Button.new()
	_btn_interact.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_btn_interact.offset_left = -280; _btn_interact.offset_top = -170; _btn_interact.offset_right = -24; _btn_interact.offset_bottom = -114
	_btn_interact.text = "സംസാരിക്കൂ"
	_btn_interact.add_theme_font_size_override("font_size", 16)
	UITheme.style_primary_button(_btn_interact)
	_btn_interact.visible = false
	_btn_interact.pressed.connect(_on_interact_pressed)
	_ui_root.add_child(_btn_interact)

	# Small hint label bottom-right for touch camera
	var cam_hint := Label.new()
	cam_hint.text = "വലതുവശം സ്വൈപ്പ് ചെയ്ത് ക്യാമറ തിരിക്കുക"
	cam_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	cam_hint.offset_left = -330; cam_hint.offset_top = -32; cam_hint.offset_right = -24; cam_hint.offset_bottom = -10
	cam_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cam_hint.add_theme_font_size_override("font_size", 12)
	cam_hint.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98, 0.95))
	cam_hint.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.10, 0.9))
	cam_hint.add_theme_constant_override("outline_size", 5)
	_ui_root.add_child(cam_hint)

	# Live Malayalam house activity feed label (bottom-center subtle ticker)
	var feed_lbl := Label.new()
	feed_lbl.name = "HouseFeedLabel"
	feed_lbl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	feed_lbl.offset_left = 230; feed_lbl.offset_right = -380; feed_lbl.offset_top = -36; feed_lbl.offset_bottom = -10
	feed_lbl.add_theme_font_size_override("font_size", 13)
	feed_lbl.add_theme_color_override("font_color", Color(0.98, 0.90, 0.68, 0.96))
	feed_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.09, 0.92))
	feed_lbl.add_theme_constant_override("outline_size", 5)
	feed_lbl.clip_text = true
	_ui_root.add_child(feed_lbl)
	SeasonManager.house_event_logged.connect(func(msg: String): feed_lbl.text = "● " + msg)
	if not SeasonManager.house_feed.is_empty():
		feed_lbl.text = "● " + SeasonManager.house_feed[0]

	# NOTIFICATION TOAST (compact upper-center-right so room signage stays clear)
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_toast_panel.offset_left = 430; _toast_panel.offset_top = 86; _toast_panel.offset_right = -180; _toast_panel.offset_bottom = 148
	_toast_panel.add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.06, 0.08, 0.14, 0.90), UITheme.COL_GOLD, 10, 1, 8))
	var tvb := VBoxContainer.new()
	_toast_panel.add_child(tvb)
	_toast_title = Label.new()
	_toast_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_title.add_theme_font_override("font", UITheme.get_font_bold())
	_toast_title.add_theme_color_override("font_color", UITheme.COL_GOLD)
	tvb.add_child(_toast_title)
	_toast_body = Label.new()
	_toast_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_body.add_theme_font_size_override("font_size", 14)
	tvb.add_child(_toast_body)
	_toast_panel.visible = false
	_ui_root.add_child(_toast_panel)

	# OVERLAYS
	_dialogue = DialogueOverlay.new()
	_dialogue.npc_reacted.connect(func(nid: String, anim_name: String):
		if _npcs.has(nid):
			(_npcs[nid] as NPCController).trigger_reaction_anim(anim_name, 2.8)
		if anim_name == "hug":
			_player.play_action_anim("hug", 2.0)
		elif anim_name == "argue" and _camera_rig:
			_camera_rig.add_trauma(0.32)
	)
	_dialogue.speech_started.connect(func(nid: String, text_ml: String):
		if _npcs.has(nid):
			var npc := _npcs[nid] as NPCController
			if npc.animator:
				npc.animator.set_speech_text(text_ml, true)
	)
	_dialogue.closed.connect(func():
		GameState.active_dialog_open = false
		_player.set_talk_anim(false)
		if _active_target_npc:
			_active_target_npc.set_talking_to_player(false)
	)
	_ui_root.add_child(_dialogue)

	_housemates = HousematesPanel.new()
	_housemates.closed.connect(func(): GameState.active_dialog_open = false)
	_ui_root.add_child(_housemates)

	_task_ui = TaskOverlay.new()
	_task_ui.finished.connect(func(res: Dictionary):
		GameState.active_dialog_open = false
		if _camera_rig: _camera_rig.add_trauma(0.22)
		_show_toast("ചുമതല പൂർത്തിയായി!", "വിജയി: %s" % String(res["winner_name_ml"]))
		_refresh_day_event_btn()
	)
	_ui_root.add_child(_task_ui)

	_voting_ui = VotingOverlay.new()
	_voting_ui.completed.connect(func(rec: Dictionary):
		GameState.active_dialog_open = false
		var eid: String = String(rec["evicted_id"])
		if eid == GameState.PLAYER_ID:
			get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")
		elif _npcs.has(eid):
			(_npcs[eid] as NPCController).visible = false
		_refresh_day_event_btn()
	)
	_ui_root.add_child(_voting_ui)

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false

	if GameState.active_dialog_open or GameState.paused:
		_btn_interact.visible = false
		return

	_scan_nearby_interactables()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _btn_interact.visible and not GameState.active_dialog_open and not GameState.paused:
		_on_interact_pressed()
	elif event.is_action_pressed("pause"):
		_toggle_pause()

func _scan_nearby_interactables() -> void:
	_active_target_npc = null
	_active_station = {}
	var ppos: Vector3 = _player.global_position
	var best_d: float = 3.2
	for cid in _npcs.keys():
		var npc: NPCController = _npcs[cid]
		if not npc.visible or not GameState.is_active(cid):
			continue
		var d: float = ppos.distance_to(npc.global_position)
		if d < best_d:
			best_d = d
			_active_target_npc = npc

	if _active_target_npc:
		_btn_interact.text = "സംസാരിക്കൂ: %s" % ContestantRegistry.get_nickname(_active_target_npc.contestant_id)
		_btn_interact.visible = true
		return

	best_d = 3.0
	for st in _house.interactive_stations:
		var sp: Vector3 = st["pos"]
		var d: float = ppos.distance_to(sp)
		if d < best_d:
			best_d = d
			_active_station = st

	if not _active_station.is_empty():
		_btn_interact.text = String(_active_station["label_ml"])
		_btn_interact.visible = true
	else:
		_btn_interact.visible = false

func _on_interact_pressed() -> void:
	AudioManager.play_sfx("click")
	if _active_target_npc:
		GameState.active_dialog_open = true
		_player.set_talk_anim(true)
		_active_target_npc.set_talking_to_player(true, _player.global_position)
		_dialogue.open_with(_active_target_npc.contestant_id)
	elif not _active_station.is_empty():
		var act: String = String(_active_station["action_type"])
		match act:
			"eat":
				AudioManager.play_sfx("kitchen")
				_player.play_action_anim("eat", 2.2)
				GameState.adjust_player_need("hunger", 35.0)
				GameState.adjust_player_need("comfort", 10.0)
				_show_toast("അടുക്കള", "ചൂടുള്ള ഭക്ഷണം കഴിച്ചു! വിശപ്പ് മാറി.")
			"drink":
				AudioManager.play_sfx("drink")
				_player.play_action_anim("drink", 1.8)
				GameState.adjust_player_need("energy", 15.0)
				GameState.adjust_player_need("hunger", 8.0)
				_show_toast("അടുക്കള", "തണുത്ത വെള്ളം കുടിച്ചു! ഉന്മേഷം ലഭിച്ചു.")
			"clean":
				AudioManager.play_sfx("clean")
				_player.play_action_anim("clean", 2.2)
				GameState.adjust_player_need("hygiene", 20.0)
				GameState.adjust_player_need("comfort", 12.0)
				_show_toast("വീട്ടുജോലി", "സ്വീകരണ മുറി വൃത്തിയാക്കി!")
			"exercise":
				AudioManager.play_sfx("exercise")
				_player.play_action_anim("exercise", 2.6)
				GameState.adjust_player_need("energy", -10.0)
				GameState.adjust_player_need("stress", -20.0)
				_show_toast("പ്രവർത്തന വേദി", "വ്യായാമം പൂർത്തിയാക്കി! സമ്മർദ്ദം കുറഞ്ഞു.")
			"sleep":
				_player.play_action_anim("sleep", 2.4)
				GameState.adjust_player_need("energy", 40.0)
				GameState.adjust_player_need("stress", -15.0)
				_show_toast("കിടപ്പുമുറി", "നന്നായി വിശ്രമിച്ചു! ഊർജ്ജം വർദ്ധിച്ചു.")
			"shower":
				AudioManager.play_sfx("water")
				GameState.adjust_player_need("hygiene", 45.0)
				GameState.adjust_player_need("stress", -10.0)
				_show_toast("കുളിമുറി", "വൃത്തിയായി കുളിച്ചു! ഉന്മേഷം ലഭിച്ചു.")
			"relax":
				GameState.adjust_player_need("stress", -20.0)
				GameState.adjust_player_need("comfort", 15.0)
				_show_toast("പൂന്തോട്ടം", "ശാന്തമായ കാറ്റ് ആസ്വദിച്ചു. മനസ്സ് ശാന്തമായി.")
			"confess":
				_open_confession_room()
			"task":
				_trigger_task_or_fallback()
			"vote":
				_trigger_current_day_event()

func _trigger_task_or_fallback() -> void:
	var info: Dictionary = SeasonManager.get_day_info()
	var tid: String = String(info.get("task_id", "memory_grid"))
	GameState.active_dialog_open = true
	_task_ui.start_task(tid)

func _trigger_current_day_event() -> void:
	AudioManager.play_sfx("click")
	var info: Dictionary = SeasonManager.get_day_info()
	var ev_type: String = String(info.get("event_type", "activity"))
	match ev_type:
		"task":
			GameState.active_dialog_open = true
			_task_ui.start_task(String(info.get("task_id", "memory_grid")))
		"nomination_eviction":
			if SeasonManager.is_event_completed():
				_show_toast("ദിവസം %d" % SeasonManager.current_day, "ഇന്നത്തെ നാമനിർദ്ദേശവും വോട്ടെടുപ്പും പൂർത്തിയായി!")
			else:
				GameState.active_dialog_open = true
				_voting_ui.open_nomination_round()
		"final_nomination":
			if not SeasonManager.is_task_completed():
				SeasonManager.mark_task_completed()
				GameState.active_dialog_open = true
				_task_ui.start_task(String(info.get("task_id", "house_observation")))
			elif not SeasonManager.is_event_completed():
				GameState.active_dialog_open = true
				_voting_ui.open_nomination_round()
			else:
				_show_toast("ദിവസം 9", "അന്തിമ പോരാട്ടവും നാമനിർദ്ദേശവും പൂർത്തിയായി!")
		"finale":
			SaveManager.autosave()
			get_tree().change_scene_to_file("res://scenes/main/Finale.tscn")
		_:
			GameState.active_dialog_open = true
			var fallback_t: String = ["memory_grid", "balance_endurance", "house_observation"][SeasonManager.current_day % 3]
			_task_ui.start_task(fallback_t)

func _open_confession_room() -> void:
	if _confess_panel:
		_confess_panel.queue_free()
	GameState.active_dialog_open = true
	var p := PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	p.offset_left = -310; p.offset_top = -170; p.offset_right = 310; p.offset_bottom = 170
	p.add_theme_stylebox_override("panel", UITheme.make_stylebox(UITheme.COL_BG_DARK, UITheme.COL_GOLD, 16, 2, 22))
	_ui_root.add_child(p)
	_confess_panel = p

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	p.add_child(vb)
	var h := Label.new()
	h.text = "കൺഫെഷൻ മുറി — സ്വകാര്യ സംസാരം"
	h.add_theme_font_override("font", UITheme.get_font_bold())
	h.add_theme_color_override("font_color", UITheme.COL_GOLD)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	var txt := Label.new()
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var allies := RelationshipSystem.get_allies(GameState.PLAYER_ID)
	txt.text = "കണ്ണാടി വീട് നിങ്ങളോട് സംസാരിക്കുന്നു…\n\nദിവസം %d/10 • വീട്ടിൽ ബാക്കിയുള്ളവർ: %d പേർ\nനിങ്ങളുടെ സഖ്യകക്ഷികൾ: %d പേർ\nടാസ്ക് വിജയങ്ങൾ: %d\n\nമനസ്സ് ശാന്തമാക്കി അടുത്ത തന്ത്രം ആലോചിക്കൂ!" % [
		SeasonManager.current_day, GameState.get_active_ids().size(), allies.size(), GameState.get_task_wins(GameState.PLAYER_ID)
	]
	vb.add_child(txt)
	var btn := Button.new()
	btn.text = "പുറത്തേക്ക് ഇറങ്ങൂ"
	UITheme.style_primary_button(btn)
	btn.pressed.connect(func():
		GameState.adjust_player_need("stress", -18.0)
		p.queue_free(); _confess_panel = null
		GameState.active_dialog_open = false
	)
	vb.add_child(btn)

func _toggle_pause() -> void:
	if _pause_panel:
		_pause_panel.queue_free()
		_pause_panel = null
		GameState.paused = false
		return
	GameState.paused = true
	var p := PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	p.offset_left = -280; p.offset_top = -230; p.offset_right = 280; p.offset_bottom = 230
	p.add_theme_stylebox_override("panel", UITheme.make_stylebox(UITheme.COL_BG_DARK, UITheme.COL_GOLD, 16, 2, 22))
	_ui_root.add_child(p)
	_pause_panel = p

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	p.add_child(vb)

	var h := Label.new()
	h.text = "മെനു / സേവ് / സെറ്റിംഗുകൾ"
	h.add_theme_font_override("font", UITheme.get_font_bold())
	h.add_theme_color_override("font_color", UITheme.COL_GOLD)
	h.add_theme_font_size_override("font_size", 24)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	var btn_res := Button.new(); btn_res.text = "ഗെയിം തുടരുക"; UITheme.style_primary_button(btn_res)
	btn_res.pressed.connect(_toggle_pause); vb.add_child(btn_res)

	for slot in ["slot1", "slot2"]:
		var row := HBoxContainer.new()
		var sn: String = "സ്ലോട്ട് " + String(slot).right(1)
		var l := Label.new(); l.text = "%s: %s" % [sn, SaveManager.get_slot_summary_ml(slot)]; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_font_size_override("font_size", 13)
		row.add_child(l)
		var sb := Button.new(); sb.text = "സേവ്"
		var s: String = slot
		sb.pressed.connect(func():
			SaveManager.save_game(s)
			l.text = "%s: %s" % [sn, SaveManager.get_slot_summary_ml(s)]
			_show_toast("സേവ് ചെയ്തു", "നിങ്ങളുടെ സീസൺ സുരക്ഷിതമായി സേവ് ചെയ്തു.")
		)
		row.add_child(sb)
		var lb := Button.new(); lb.text = "ലോഡ്"; lb.disabled = not SaveManager.has_save(slot)
		lb.pressed.connect(func():
			if SaveManager.load_game(s):
				GameState.paused = false
				get_tree().reload_current_scene()
		)
		row.add_child(lb)
		vb.add_child(row)

	var mute_cb := CheckButton.new()
	mute_cb.text = "ശബ്ദം നിശബ്ദമാക്കുക (Mute)"
	mute_cb.button_pressed = bool(GameState.settings.get("muted", false))
	mute_cb.toggled.connect(func(on: bool): GameState.settings["muted"] = on; GameState.save_settings())
	vb.add_child(mute_cb)

	var s_row := HBoxContainer.new()
	var slbl := Label.new(); slbl.text = "മാസ്റ്റർ ശബ്ദം"; slbl.custom_minimum_size = Vector2(140, 0); s_row.add_child(slbl)
	var sl := HSlider.new(); sl.min_value = 0.0; sl.max_value = 1.0; sl.step = 0.05; sl.value = float(GameState.settings.get("master_volume", 0.85)); sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.value_changed.connect(func(v: float): GameState.settings["master_volume"] = v; GameState.save_settings())
	s_row.add_child(sl); vb.add_child(s_row)

	var btn_menu := Button.new(); btn_menu.text = "പ്രധാന മെനുവിലേക്ക്"
	btn_menu.pressed.connect(func():
		SaveManager.autosave()
		GameState.paused = false
		get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")
	)
	vb.add_child(btn_menu)

func _on_location_changed(_id: String, name_ml: String) -> void:
	_lbl_loc.text = "📍 " + name_ml

func _on_time_updated(day: int, _hour: int, _min: int) -> void:
	_lbl_day.text = "ദിവസം %d/%d" % [day, SeasonManager.get_total_days()]
	_lbl_clock.text = SeasonManager.get_time_string()
	var info: Dictionary = SeasonManager.get_day_info(day)
	_lbl_event.text = "★ %s — %s" % [String(info.get("title_ml", "")), String(info.get("phase_ml", ""))]

func _on_day_changed(_new_day: int, _t: String, _p: String) -> void:
	_refresh_day_event_btn()

func _refresh_day_event_btn() -> void:
	var ev_type: String = String(SeasonManager.get_day_info().get("event_type", "activity"))
	match ev_type:
		"task": _btn_event.text = "★ ഇന്നത്തെ ചുമതല"
		"nomination_eviction": _btn_event.text = "🗳 നാമനിർദ്ദേശം"
		"final_nomination": _btn_event.text = "🔥 അന്തിമ പോരാട്ടം"
		"finale": _btn_event.text = "🏆 ഗ്രാൻഡ് ഫിനാലെ"
		_: _btn_event.text = "🎮 പരിശീലന ടാസ്ക്"

func _update_needs(needs: Dictionary) -> void:
	for k in _need_bars.keys():
		(_need_bars[k] as ProgressBar).value = float(needs.get(k, 50.0))

func _show_toast(title_ml: String, body_ml: String) -> void:
	_toast_title.text = title_ml
	_toast_body.text = body_ml
	_toast_panel.visible = true
	_toast_timer = 4.2
