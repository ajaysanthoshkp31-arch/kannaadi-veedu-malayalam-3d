class_name HousematesPanel
extends PanelContainer
## Full 20-contestant roster viewer showing personalities, skills, relationships, memories & voting history.

signal closed()

var _list_vb: VBoxContainer
var _detail_vb: VBoxContainer
var _selected_id: String = ""
var _showing_history: bool = false

func _ready() -> void:
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_left = 40; offset_top = 32; offset_right = -40; offset_bottom = -32
	add_theme_stylebox_override("panel", UITheme.make_stylebox(UITheme.COL_BG_DARK, UITheme.COL_TEAL, 16, 2, 18))

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	add_child(outer)

	var top := HBoxContainer.new()
	outer.add_child(top)
	var title := Label.new()
	title.text = "കണ്ണാടി വീട് — 10 മത്സരാർത്ഥികളും ചരിത്രവും"
	title.add_theme_font_override("font", UITheme.get_font_bold())
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", UITheme.COL_GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)

	var btn_hist := Button.new()
	btn_hist.text = "വോട്ടിംഗ് ചരിത്രം"
	UITheme.style_teal_button(btn_hist)
	btn_hist.pressed.connect(func():
		_showing_history = not _showing_history
		_refresh_detail()
	)
	top.add_child(btn_hist)

	var btn_close := Button.new()
	btn_close.text = "അടയ്ക്കുക ✕"
	UITheme.style_primary_button(btn_close)
	btn_close.pressed.connect(func():
		visible = false
		emit_signal("closed")
	)
	top.add_child(btn_close)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	outer.add_child(body)

	var left_scroll := ScrollContainer.new()
	left_scroll.custom_minimum_size = Vector2(360, 0)
	body.add_child(left_scroll)
	_list_vb = VBoxContainer.new()
	_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vb.add_theme_constant_override("separation", 6)
	left_scroll.add_child(_list_vb)

	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", UITheme.make_stylebox(UITheme.COL_CARD, Color(0.96, 0.72, 0.26, 0.25), 12, 1, 14))
	body.add_child(right_panel)
	var right_scroll := ScrollContainer.new()
	right_panel.add_child(right_scroll)
	_detail_vb = VBoxContainer.new()
	_detail_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_vb.add_theme_constant_override("separation", 8)
	right_scroll.add_child(_detail_vb)
	visible = false

func open_panel() -> void:
	visible = true
	_showing_history = false
	_populate_list()
	if _selected_id == "":
		_selected_id = GameState.PLAYER_ID
	_refresh_detail()

func _populate_list() -> void:
	for c in _list_vb.get_children():
		c.queue_free()
	for p in ContestantRegistry.get_all_contestants():
		var cid: String = String(p["id"])
		var active: bool = GameState.is_active(cid)
		var b := Button.new()
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var tag: String = " [നിങ്ങൾ]" if cid == GameState.PLAYER_ID else (" [പുറത്തായി]" if not active else "")
		b.text = "%s (%s)%s" % [String(p["name_ml"]), String(p["archetype_ml"]), tag]
		if not active:
			b.modulate = Color(0.65, 0.55, 0.55, 0.85)
		b.custom_minimum_size = Vector2(0, 42)
		b.add_theme_font_size_override("font_size", 15)
		b.pressed.connect(func():
			_selected_id = cid
			_showing_history = false
			_refresh_detail()
		)
		_list_vb.add_child(b)

func _refresh_detail() -> void:
	for c in _detail_vb.get_children():
		c.queue_free()
	if _showing_history:
		_render_voting_history()
		return
	var p: Dictionary = ContestantRegistry.get_contestant(_selected_id)
	if p.is_empty():
		return

	var nm := Label.new()
	nm.text = String(p["name_ml"]) + ("  ★ നിങ്ങൾ" if _selected_id == GameState.PLAYER_ID else "")
	nm.add_theme_font_override("font", UITheme.get_font_bold())
	nm.add_theme_font_size_override("font_size", 26)
	nm.add_theme_color_override("font_color", UITheme.COL_GOLD)
	_detail_vb.add_child(nm)

	var status_txt: String = "നില: വീട്ടിൽ സജീവം" if GameState.is_active(_selected_id) else "നില: പുറത്താക്കപ്പെട്ടു"
	var meta := Label.new()
	meta.text = "%s • %d വയസ്സ് • %s • %s\n%s • ടാസ്ക് വിജയങ്ങൾ: %d" % [
		String(p["archetype_ml"]), int(p["age"]), String(p["hometown_ml"]), String(p.get("profession_ml", "")),
		status_txt, GameState.get_task_wins(_selected_id)
	]
	meta.add_theme_color_override("font_color", UITheme.COL_TEAL)
	_detail_vb.add_child(meta)

	var bio := Label.new()
	bio.text = String(p.get("bio_ml", ""))
	bio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_vb.add_child(bio)

	if _selected_id != GameState.PLAYER_ID:
		var rel: Dictionary = RelationshipSystem.get_rel(_selected_id, GameState.PLAYER_ID)
		var rh := Label.new()
		rh.text = "നിങ്ങളുമായുള്ള ബന്ധം%s" % (" (🤝 സഖ്യകക്ഷി)" if RelationshipSystem.are_allied(_selected_id, GameState.PLAYER_ID) else "")
		rh.add_theme_font_override("font", UITheme.get_font_bold())
		rh.add_theme_color_override("font_color", UITheme.COL_GOLD)
		_detail_vb.add_child(rh)

		var rtxt := Label.new()
		rtxt.text = "സൗഹൃദം: %d | വിശ്വാസം: %d | ബഹുമാനം: %d | കൂറ്: %d\nകോപം: %d | മത്സരം: %d | അസൂയ: %d | ഭയം: %d" % [
			int(rel["friendship"]), int(rel["trust"]), int(rel["respect"]), int(rel["loyalty"]),
			int(rel["anger"]), int(rel["rivalry"]), int(rel["jealousy"]), int(rel["fear"])
		]
		_detail_vb.add_child(rtxt)

	# Skills & Traits summary
	var sh := Label.new()
	sh.text = "പ്രധാന കഴിവുകളും സ്വഭാവവും"
	sh.add_theme_font_override("font", UITheme.get_font_bold())
	sh.add_theme_color_override("font_color", UITheme.COL_TEAL)
	_detail_vb.add_child(sh)

	var sk: Dictionary = p.get("skills", {})
	var tr: Dictionary = p.get("traits", {})
	var slbl := Label.new()
	slbl.text = "ഓർമ്മ: %d | ബുദ്ധി: %d | കരുത്ത്: %d | നിരീക്ഷണം: %d | തന്ത്രം: %d\nആത്മവിശ്വാസം: %d | കോപം: %d | സത്യസന്ധത: %d | സഹാനുഭൂതി: %d | നേതൃത്വം: %d" % [
		int(sk.get("memory", 50)), int(sk.get("intelligence", 50)), int(sk.get("strength", 50)),
		int(sk.get("observation", 50)), int(sk.get("strategy", 50)),
		int(tr.get("confidence", 50)), int(tr.get("anger", 50)), int(tr.get("honesty", 50)),
		int(tr.get("empathy", 50)), int(tr.get("leadership", 50))
	]
	slbl.add_theme_font_size_override("font_size", 15)
	_detail_vb.add_child(slbl)

	# Persistent Memories
	var mh := Label.new()
	mh.text = "സ്ഥിരമായ ഓർമ്മകൾ (Memories)"
	mh.add_theme_font_override("font", UITheme.get_font_bold())
	mh.add_theme_color_override("font_color", UITheme.COL_GOLD)
	_detail_vb.add_child(mh)

	var mems: Array[String] = MemorySystem.get_recent_ml_summary(_selected_id, 8)
	if mems.is_empty():
		var e := Label.new()
		e.text = "ഇതുവരെ ഓർമ്മകൾ രേഖപ്പെടുത്തിയിട്ടില്ല."
		e.add_theme_color_override("font_color", UITheme.COL_MUTED)
		_detail_vb.add_child(e)
	else:
		for line in mems:
			var ml := Label.new()
			ml.text = "• " + line
			ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ml.add_theme_font_size_override("font_size", 14)
			_detail_vb.add_child(ml)

func _render_voting_history() -> void:
	var h := Label.new()
	h.text = "വോട്ടിംഗും പുറത്താക്കൽ ചരിത്രവും"
	h.add_theme_font_override("font", UITheme.get_font_bold())
	h.add_theme_font_size_override("font_size", 24)
	h.add_theme_color_override("font_color", UITheme.COL_GOLD)
	_detail_vb.add_child(h)

	if VotingEngine.voting_history.is_empty():
		var e := Label.new()
		e.text = "ഇതുവരെ വോട്ടെടുപ്പ് നടന്നിട്ടില്ല. (ദിവസം 4, 7, 9, 10)"
		e.add_theme_color_override("font_color", UITheme.COL_MUTED)
		_detail_vb.add_child(e)
		return

	for rec in VotingEngine.voting_history:
		var box := PanelContainer.new()
		var vb := VBoxContainer.new()
		box.add_child(vb)
		if String(rec.get("type", "")) == "finale":
			var wl := Label.new()
			wl.text = "🏆 ദിവസം 10 — ഗ്രാൻഡ് ഫിനാലെ വിജയി: %s" % String(rec.get("winner_name_ml", ""))
			wl.add_theme_color_override("font_color", UITheme.COL_GOLD)
			vb.add_child(wl)
		else:
			var tl := Label.new()
			tl.text = "ദിവസം %d — പുറത്തായത്: %s%s" % [
				int(rec.get("day", 4)), String(rec.get("evicted_name_ml", "")),
				" (ടൈ-ബ്രേക്ക്)" if bool(rec.get("tie_break_used", false)) else ""
			]
			tl.add_theme_color_override("font_color", UITheme.COL_RED)
			vb.add_child(tl)
			var totals: Dictionary = rec.get("eviction_totals", {})
			var parts: Array[String] = []
			for nid in totals.keys():
				parts.append("%s: %d വോട്ട്" % [ContestantRegistry.get_nickname(String(nid)), int(totals[nid])])
			var dt := Label.new()
			dt.text = "വോട്ട് നില — " + ", ".join(parts)
			dt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dt.add_theme_font_size_override("font_size", 14)
			vb.add_child(dt)
		_detail_vb.add_child(box)
