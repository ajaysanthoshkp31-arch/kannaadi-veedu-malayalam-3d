class_name DialogueOverlay
extends PanelContainer
## Interactive Malayalam conversation overlay with live mood, relationship meters, memory log & 10 choices.

signal closed()
signal npc_reacted(npc_id: String, anim_name: String)
signal speech_started(npc_id: String, text_ml: String)

var _npc_id: String = ""
var _pop_tween: Tween
var _lbl_name: Label
var _lbl_meta: Label
var _lbl_mood: Label
var _lbl_text: Label
var _lbl_effect: Label
var _lbl_mem: Label
var _rel_bars: Dictionary = {}
var _choices_grid: GridContainer
var _typing_full: String = ""
var _typing_pos: float = 0.0

func _ready() -> void:
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	offset_left = 24
	offset_right = -24
	offset_bottom = -16
	offset_top = -368
	add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.055, 0.072, 0.12, 0.96), UITheme.COL_GOLD, 16, 2, 14))

	var root_hb := HBoxContainer.new()
	root_hb.add_theme_constant_override("separation", 14)
	add_child(root_hb)

	# Left column: Speaker info + live relationship meters + memory callback
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(236, 0)
	left.add_theme_constant_override("separation", 5)
	root_hb.add_child(left)

	_lbl_name = Label.new()
	_lbl_name.add_theme_font_override("font", UITheme.get_font_bold())
	_lbl_name.add_theme_font_size_override("font_size", 22)
	_lbl_name.add_theme_color_override("font_color", UITheme.COL_GOLD)
	left.add_child(_lbl_name)

	_lbl_meta = Label.new()
	_lbl_meta.add_theme_color_override("font_color", UITheme.COL_MUTED)
	_lbl_meta.add_theme_font_size_override("font_size", 13)
	left.add_child(_lbl_meta)

	_lbl_mood = Label.new()
	_lbl_mood.add_theme_font_override("font", UITheme.get_font_bold())
	_lbl_mood.add_theme_font_size_override("font_size", 14)
	_lbl_mood.add_theme_color_override("font_color", UITheme.COL_TEAL)
	left.add_child(_lbl_mood)

	for pair in [["സൗഹൃദം", "friendship", UITheme.COL_GREEN], ["വിശ്വാസം", "trust", UITheme.COL_TEAL], ["ബഹുമാനം", "respect", UITheme.COL_GOLD], ["കോപം", "anger", UITheme.COL_RED], ["മത്സരം", "rivalry", Color(0.95, 0.55, 0.25)]]:
		var r := HBoxContainer.new()
		var ml := Label.new()
		ml.text = pair[0]
		ml.custom_minimum_size = Vector2(80, 0)
		ml.add_theme_font_size_override("font_size", 13)
		r.add_child(ml)
		var pb := ProgressBar.new()
		pb.min_value = 0; pb.max_value = 100
		pb.custom_minimum_size = Vector2(0, 12)
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.show_percentage = false
		pb.add_theme_stylebox_override("fill", UITheme.make_stylebox(pair[2], Color(0, 0, 0, 0), 4, 0, 0))
		r.add_child(pb)
		left.add_child(r)
		_rel_bars[pair[1]] = pb

	_lbl_mem = Label.new()
	_lbl_mem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_mem.add_theme_font_size_override("font_size", 12)
	_lbl_mem.add_theme_color_override("font_color", Color(0.84, 0.86, 0.92))
	left.add_child(_lbl_mem)

	# Right column: Malayalam subtitle box + 14 interactive choices (5 cols x 3 rows!) + close
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.clip_contents = true
	right.add_theme_constant_override("separation", 8)
	root_hb.add_child(right)

	var sub_box := PanelContainer.new()
	sub_box.custom_minimum_size = Vector2(0, 92)
	sub_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_box.add_theme_stylebox_override("panel", UITheme.make_stylebox(Color(0.08, 0.10, 0.16, 0.96), Color(0.17, 0.77, 0.75, 0.35), 10, 1, 10))
	right.add_child(sub_box)

	var sub_vb := VBoxContainer.new()
	sub_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_box.add_child(sub_vb)
	_lbl_text = Label.new()
	_lbl_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_text.custom_minimum_size = Vector2(100, 0)
	_lbl_text.add_theme_font_size_override("font_size", 18)
	sub_vb.add_child(_lbl_text)

	_lbl_effect = Label.new()
	_lbl_effect.add_theme_font_size_override("font_size", 13)
	_lbl_effect.add_theme_color_override("font_color", UITheme.COL_GOLD)
	sub_vb.add_child(_lbl_effect)

	_choices_grid = GridContainer.new()
	_choices_grid.columns = 5
	_choices_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choices_grid.add_theme_constant_override("h_separation", 5)
	_choices_grid.add_theme_constant_override("v_separation", 5)
	right.add_child(_choices_grid)

	for item in DialogueEngine.get_interactions():
		var btn := Button.new()
		btn.text = String(item.get("label_ml", ""))
		btn.custom_minimum_size = Vector2(0, 42)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.clip_text = true
		btn.add_theme_font_size_override("font_size", 12)
		var iid: String = String(item.get("id", "chat"))
		if iid in ["insult", "confront"]:
			UITheme.style_danger_button(btn)
		elif iid in ["alliance", "hug", "support"]:
			UITheme.style_teal_button(btn)
		btn.pressed.connect(func(): _on_choice(iid))
		_choices_grid.add_child(btn)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	right.add_child(foot)

	var btn_end := Button.new()
	btn_end.text = "സംഭാഷണം നിർത്തുക"
	btn_end.custom_minimum_size = Vector2(210, 40)
	UITheme.style_primary_button(btn_end)
	btn_end.pressed.connect(func():
		AudioManager.play_sfx("click")
		visible = false
		emit_signal("closed")
	)
	foot.add_child(btn_end)
	visible = false

func open_with(npc_id: String) -> void:
	_npc_id = npc_id
	visible = true
	if _pop_tween and _pop_tween.is_valid():
		_pop_tween.kill()
	modulate.a = 0.0
	_pop_tween = create_tween()
	_pop_tween.tween_property(self, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var prof: Dictionary = ContestantRegistry.get_contestant(npc_id)
	_lbl_name.text = String(prof.get("name_ml", npc_id))
	_lbl_meta.text = "%s • %d വയസ്സ് • %s" % [String(prof.get("archetype_ml", "")), int(prof.get("age", 25)), String(prof.get("hometown_ml", ""))]
	var greet: Dictionary = DialogueEngine.get_greeting(npc_id, GameState.PLAYER_ID)
	_start_typing(String(greet["text_ml"]))
	_lbl_effect.text = ""
	AudioManager.play_voice(String(greet.get("voice_tag", "react_friendly_m")), float(ContestantRegistry.get_appearance(npc_id).get("voice_pitch", 1.0)))
	_refresh_stats()

func _on_choice(interaction_id: String) -> void:
	AudioManager.play_sfx("click")
	var res: Dictionary = DialogueEngine.perform_interaction(GameState.PLAYER_ID, _npc_id, interaction_id, SeasonManager.current_day)
	_start_typing(String(res["text_ml"]))
	_lbl_effect.text = String(res["effect_ml"])
	emit_signal("npc_reacted", _npc_id, String(res.get("npc_anim", "talk")))
	_refresh_stats()

func _refresh_stats() -> void:
	var rel: Dictionary = RelationshipSystem.get_rel(_npc_id, GameState.PLAYER_ID)
	_lbl_mood.text = "ഭാവം: %s%s" % [
		DialogueEngine.get_mood_label_ml(_npc_id, GameState.PLAYER_ID),
		" • 🤝 സഖ്യം" if RelationshipSystem.are_allied(_npc_id, GameState.PLAYER_ID) else ""
	]
	for k in _rel_bars.keys():
		(_rel_bars[k] as ProgressBar).value = float(rel.get(k, 50.0))
	var mems: Array[Dictionary] = MemorySystem.get_memories_about(_npc_id, GameState.PLAYER_ID)
	if mems.is_empty():
		_lbl_mem.text = "ഓർമ്മ: ഇതുവരെ പ്രത്യേക സംഭവങ്ങളൊന്നുമില്ല."
	else:
		_lbl_mem.text = "അവസാന ഓർമ്മ (ദിവസം %d): %s" % [int(mems[0].get("day", 1)), String(mems[0].get("summary_ml", ""))]

func _start_typing(full_text: String) -> void:
	_typing_full = full_text
	_typing_pos = 0.0
	_lbl_text.text = ""
	emit_signal("speech_started", _npc_id, full_text)

func _process(delta: float) -> void:
	if visible and _typing_pos < float(_typing_full.length()):
		_typing_pos = minf(float(_typing_full.length()), _typing_pos + delta * 68.0)
		_lbl_text.text = _typing_full.substr(0, int(_typing_pos))
