class_name VotingOverlay
extends PanelContainer
## Transparent participant-vote nomination, eviction voting, tie-break & eviction announcement overlay.

signal completed(eviction_record: Dictionary)

var _title_lbl: Label
var _sub_lbl: Label
var _body_vb: VBoxContainer
var _nom_result: Dictionary = {}

func _ready() -> void:
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	offset_left = -410; offset_top = -270; offset_right = 410; offset_bottom = 270
	add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.06, 0.055, 0.10, 0.97), UITheme.COL_RED, 16, 2, 22))

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	add_child(vb)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 28)
	_title_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_lbl.add_theme_color_override("font_color", UITheme.COL_MUTED)
	vb.add_child(_sub_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)
	_body_vb = VBoxContainer.new()
	_body_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_vb.add_theme_constant_override("separation", 8)
	scroll.add_child(_body_vb)
	visible = false

func _clear() -> void:
	for c in _body_vb.get_children():
		c.queue_free()

func open_nomination_round() -> void:
	_clear()
	visible = true
	AudioManager.play_music("tension_nomination")
	AudioManager.play_sfx("nomination_bell")
	AudioManager.play_voice("host_nomination", 1.0)
	_title_lbl.text = "ദിവസം %d — നാമനിർദ്ദേശ പ്രക്രിയ" % SeasonManager.current_day
	_sub_lbl.text = "പുറത്താക്കാൻ നിങ്ങൾ നാമനിർദ്ദേശം ചെയ്യേണ്ട ഒരു മത്സരാർത്ഥിയെ തിരഞ്ഞെടുക്കുക. (സ്വന്തം പേര് പറ്റില്ല!)"

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_body_vb.add_child(grid)

	for cid in GameState.get_active_ids():
		if cid == GameState.PLAYER_ID:
			continue
		var rel: Dictionary = RelationshipSystem.get_rel(cid, GameState.PLAYER_ID)
		var b := Button.new()
		b.text = "%s\nസൗ:%d കോ:%d" % [ContestantRegistry.get_nickname(cid), int(rel["friendship"]), int(rel["anger"])]
		b.custom_minimum_size = Vector2(0, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tid: String = cid
		b.pressed.connect(func(): _after_player_nomination(tid))
		grid.add_child(b)

func _after_player_nomination(player_nom_id: String) -> void:
	AudioManager.play_sfx("click")
	var eligible: Array[String] = GameState.get_active_ids()
	var n_cnt: int = int(SeasonManager.get_day_info().get("nominees_count", 3))
	_nom_result = VotingEngine.compute_all_nominations(player_nom_id, eligible, n_cnt)
	_clear()
	AudioManager.play_voice("host_voting", 1.0)
	_title_lbl.text = "നാമനിർദ്ദേശ ഫലം & എവിക്ഷൻ വോട്ടെടുപ്പ്"
	var nominees: Array = _nom_result["nominees"]
	var totals: Dictionary = _nom_result["totals"]
	var player_is_nom: bool = nominees.has(GameState.PLAYER_ID)
	_sub_lbl.text = "അപകട മേഖലയിൽ ഉള്ളവർ! ഇനി നിങ്ങളുടെ എവിക്ഷൻ വോട്ട് രേഖപ്പെടുത്തൂ." + ("\n⚠ ശ്രദ്ധിക്കുക: നിങ്ങളും നാമനിർദ്ദേശം ചെയ്യപ്പെട്ടിരിക്കുന്നു!" if player_is_nom else "")

	for nid in nominees:
		var cid: String = String(nid)
		var is_self: bool = (cid == GameState.PLAYER_ID)
		var b := Button.new()
		b.text = "%s — നാമനിർദ്ദേശ വോട്ടുകൾ: %d%s" % [
			ContestantRegistry.get_display_name(cid), int(totals.get(cid, 0)),
			" (നിങ്ങൾ — വോട്ട് ചെയ്യാനാകില്ല)" if is_self else "  → എവിക്ഷൻ വോട്ട് ചെയ്യുക"
		]
		b.disabled = is_self
		b.custom_minimum_size = Vector2(0, 54)
		UITheme.style_danger_button(b)
		b.pressed.connect(func(): _after_player_eviction_vote(cid))
		_body_vb.add_child(b)

func _after_player_eviction_vote(player_vote_id: String) -> void:
	_clear()
	var eligible: Array[String] = GameState.get_active_ids()
	var nominees: Array[String] = []
	for nid in _nom_result["nominees"]:
		nominees.append(String(nid))
	var rec: Dictionary = VotingEngine.resolve_eviction_round(
		SeasonManager.current_day, player_vote_id, eligible, nominees, _nom_result, true
	)
	SeasonManager.mark_event_completed(SeasonManager.current_day)
	AudioManager.play_sfx("eviction_gong")

	var evicted_id: String = String(rec["evicted_id"])
	if evicted_id == GameState.PLAYER_ID:
		AudioManager.play_voice("host_player_out", 1.0)
		_title_lbl.text = "നിങ്ങളുടെ കണ്ണാടി വീട് യാത്ര അവസാനിച്ചു!"
		_sub_lbl.text = "വീട്ടുകാരുടെ വോട്ടിലൂടെ നിങ്ങൾ പുറത്തായി. ഇതാണ് സത്യസന്ധമായ വോട്ടിംഗ് വിവരങ്ങൾ:"
	else:
		AudioManager.play_voice("host_eviction", 1.0)
		_title_lbl.text = "പുറത്താക്കൽ പ്രഖ്യാപനം!"
		_sub_lbl.text = "%s കണ്ണാടി വീട്ടിൽ നിന്ന് പുറത്തായി! (ബാക്കി %d മത്സരാർത്ഥികൾ)" % [
			String(rec["evicted_name_ml"]), int(rec["remaining_count"])
		]

	# Full transparent vote totals & ballot log
	var totals: Dictionary = rec["eviction_totals"]
	for nid in totals.keys():
		var l := Label.new()
		l.text = "• %s: %d എവിക്ഷൻ വോട്ട്" % [ContestantRegistry.get_display_name(String(nid)), int(totals[nid])]
		l.add_theme_font_size_override("font_size", 19)
		if String(nid) == evicted_id:
			l.add_theme_color_override("font_color", UITheme.COL_RED)
		_body_vb.add_child(l)

	if bool(rec["tie_break_used"]):
		var tb := Label.new()
		tb.text = "⚖ " + String(rec["tie_break_reason_ml"])
		tb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tb.add_theme_color_override("font_color", UITheme.COL_GOLD)
		_body_vb.add_child(tb)

	var detail_hdr := Label.new()
	detail_hdr.text = "ആർ ആർക്ക് വോട്ട് ചെയ്തു:"
	detail_hdr.add_theme_color_override("font_color", UITheme.COL_TEAL)
	_body_vb.add_child(detail_hdr)
	var ballots: Dictionary = rec["eviction_ballots"]
	var reasons: Dictionary = rec.get("eviction_reasons", {})
	var lines: Array[String] = []
	for vid in ballots.keys():
		var rtxt: String = String(reasons.get(vid, ""))
		if rtxt != "":
			lines.append("%s → %s (%s)" % [ContestantRegistry.get_nickname(String(vid)), ContestantRegistry.get_nickname(String(ballots[vid])), rtxt])
		else:
			lines.append("%s → %s" % [ContestantRegistry.get_nickname(String(vid)), ContestantRegistry.get_nickname(String(ballots[vid]))])
	var bl := Label.new()
	bl.text = "\n".join(lines)
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.add_theme_font_size_override("font_size", 13)
	_body_vb.add_child(bl)

	var done_b := Button.new()
	done_b.text = "പ്രധാന മെനുവിലേക്ക്" if evicted_id == GameState.PLAYER_ID else "തുടരുക"
	done_b.custom_minimum_size = Vector2(220, 48)
	UITheme.style_primary_button(done_b)
	done_b.pressed.connect(func():
		visible = false
		AudioManager.play_music("ambient_house")
		SaveManager.autosave()
		emit_signal("completed", rec)
	)
	_body_vb.add_child(done_b)
