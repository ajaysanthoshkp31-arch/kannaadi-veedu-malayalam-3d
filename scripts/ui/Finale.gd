extends Node3D
## Day 10 Grand Finale scene on the Elimination Stage with deterministic participant jury voting.

var _stage_root: Node3D
var _winner_panel: PanelContainer
var _result: Dictionary = {}

func _ready() -> void:
	AudioManager.play_music("finale_fanfare")
	AudioManager.play_voice("host_finale", 1.0)
	_build_3d_stage()
	_run_finale_vote()
	_build_ui()

func _build_3d_stage() -> void:
	var house := HouseBuilder.new()
	add_child(house)
	house.build_house()

	# Place finalists on the Elimination Stage (0.5, 0.28, 21.8)
	var finalists: Array[String] = _get_finalists()
	for i in range(mini(4, finalists.size())):
		var prof: Dictionary = ContestantRegistry.get_contestant(finalists[i])
		var b := HumanoidBuilder.build(prof, finalists[i] == GameState.PLAYER_ID)
		var m: Node3D = b["root"]
		var offset_x: float = (float(i) - float(mini(4, finalists.size()) - 1) * 0.5) * 1.45
		m.position = Vector3(0.5 + offset_x, 0.28, 21.4)
		# -Z is face front; camera is at z=16.2 looking +Z -> 0 deg faces camera!
		m.rotation_degrees = Vector3(0, 0, 0)
		add_child(m)
		(b["animator"] as HumanoidAnimator).set_state("celebrate" if i == 0 else "wave", 0.0)

	var cam := Camera3D.new()
	cam.position = Vector3(0.5, 1.85, 16.6)
	cam.rotation_degrees = Vector3(-9, 180, 0)
	cam.fov = 52.0
	cam.current = true
	add_child(cam)

func _get_finalists() -> Array[String]:
	var active: Array[String] = GameState.get_active_ids()
	active.sort_custom(func(a: String, b: String) -> bool:
		var sa: float = RelationshipSystem.get_average_peer_standing(a, ContestantRegistry.get_all_ids()) + float(GameState.get_task_wins(a)) * 12.0
		var sb: float = RelationshipSystem.get_average_peer_standing(b, ContestantRegistry.get_all_ids()) + float(GameState.get_task_wins(b)) * 12.0
		if not is_equal_approx(sa, sb):
			return sa > sb
		return a < b
	)
	var out: Array[String] = []
	for i in range(mini(3, active.size())):
		out.append(active[i])
	return out

func _run_finale_vote() -> void:
	var finalists: Array[String] = _get_finalists()
	var voters: Array[String] = ContestantRegistry.get_all_ids()
	# Pick player's top-respected non-self finalist automatically if player is in jury
	var p_pick: String = ""
	var best_sc: float = -99999.0
	for fid in finalists:
		if fid != GameState.PLAYER_ID:
			var sc: float = RelationshipSystem.compute_jury_score(GameState.PLAYER_ID, fid)
			if sc > best_sc:
				best_sc = sc
				p_pick = fid
	_result = VotingEngine.resolve_finale_winner(p_pick, finalists, voters)
	SaveManager.autosave()

func _build_ui() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = UITheme.get_theme()
	cl.add_child(root)

	var p := PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	p.offset_left = 120; p.offset_right = -120; p.offset_bottom = -28; p.offset_top = -310
	p.add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.06, 0.07, 0.12, 0.94), UITheme.COL_GOLD, 18, 2, 24))
	root.add_child(p)
	_winner_panel = p

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(vb)

	var badge := Label.new()
	badge.text = "🏆 കണ്ണാടി വീട് — ഗ്രാൻഡ് ഫിനാലെ 🏆"
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_font_override("font", UITheme.get_font_bold())
	badge.add_theme_color_override("font_color", UITheme.COL_TEAL)
	badge.add_theme_font_size_override("font_size", 22)
	vb.add_child(badge)

	var winner_id: String = String(_result.get("winner_id", ""))
	var is_player_win: bool = (winner_id == GameState.PLAYER_ID)
	if is_player_win:
		AudioManager.play_voice("host_winner", 1.0)

	var wl := Label.new()
	wl.text = "വിജയി: %s%s" % [String(_result.get("winner_name_ml", "")), "  (അഭിനന്ദനങ്ങൾ! നിങ്ങൾ ജയിച്ചു!)" if is_player_win else ""]
	wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wl.add_theme_font_override("font", UITheme.get_font_bold())
	wl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	wl.add_theme_font_size_override("font_size", 32)
	vb.add_child(wl)

	var totals: Dictionary = _result.get("totals", {})
	var parts: Array[String] = []
	for fid in totals.keys():
		parts.append("%s: %d വോട്ട്" % [ContestantRegistry.get_display_name(String(fid)), int(totals[fid])])
	var tl := Label.new()
	tl.text = "അന്തിമ ജൂറി വോട്ട് നില — " + "  |  ".join(parts)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(tl)

	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 18)
	vb.add_child(hb)

	var btn_again := Button.new()
	btn_again.text = "പുതിയ സീസൺ കളിക്കൂ"
	btn_again.custom_minimum_size = Vector2(230, 50)
	UITheme.style_primary_button(btn_again)
	btn_again.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/main/CharacterCreator.tscn")
	)
	hb.add_child(btn_again)

	var btn_menu := Button.new()
	btn_menu.text = "പ്രധാന മെനു"
	btn_menu.custom_minimum_size = Vector2(180, 50)
	btn_menu.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")
	)
	hb.add_child(btn_menu)
