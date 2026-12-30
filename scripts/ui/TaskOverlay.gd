class_name TaskOverlay
extends PanelContainer
## Hosts all 3 genuinely playable Malayalam competition mini-games + real skill-scored leaderboard.

signal finished(result: Dictionary)

var _task_id: String = ""
var _content: VBoxContainer
var _title_lbl: Label
var _sub_lbl: Label

# Memory Grid state
var _mem_seq: Array[int] = []
var _mem_input: Array[int] = []
var _mem_round: int = 1
var _mem_score: float = 0.0
var _mem_showing: bool = false
var _mem_btns: Array[Button] = []

# Balance Endurance state
var _bal_active: bool = false
var _bal_pos: float = 0.0 # -1..1
var _bal_vel: float = 0.0
var _bal_time: float = 0.0
var _bal_hold: float = 0.0
var _bal_bar: ProgressBar
var _bal_info: Label
var _bal_push: float = 0.0
var _bal_last_in_green: int = -1

# Observation Quiz state
var _quiz_idx: int = 0
var _quiz_correct: int = 0

func _ready() -> void:
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	offset_left = -380; offset_top = -255; offset_right = 380; offset_bottom = 255
	add_theme_stylebox_override("panel", UITheme.make_stylebox(UITheme.COL_BG_DARK, UITheme.COL_TEAL, 16, 2, 22))

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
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

	_content = VBoxContainer.new()
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 10)
	vb.add_child(_content)
	visible = false

func _clear() -> void:
	_bal_active = false
	for c in _content.get_children():
		c.queue_free()

func start_task(task_id: String) -> void:
	_task_id = task_id
	visible = true
	var t: Dictionary = TaskEngine.get_task(task_id)
	_title_lbl.text = "★ " + String(t.get("title_ml", "ചുമതല")) + " ★"
	_sub_lbl.text = String(t.get("description_ml", ""))
	AudioManager.play_voice("host_task", 1.0)
	match task_id:
		"memory_grid": _start_memory_task()
		"balance_endurance": _start_balance_task()
		_: _start_quiz_task()

# === TASK 1: MEMORY PATTERN GRID ===
func _start_memory_task() -> void:
	_clear()
	_mem_round = 1
	_mem_score = 0.0
	_mem_btns.clear()
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	_content.add_child(grid)

	var cols := [Color(0.86, 0.28, 0.30), Color(0.18, 0.68, 0.64), Color(0.92, 0.68, 0.22), Color(0.32, 0.48, 0.88)]
	var labels := ["ചുവപ്പ്", "പച്ച", "മഞ്ഞ", "നീല"]
	for i in range(4):
		var b := Button.new()
		b.text = labels[i]
		b.custom_minimum_size = Vector2(180, 96)
		b.add_theme_stylebox_override("normal", UITheme.make_stylebox(cols[i].darkened(0.35), cols[i], 14, 2, 8))
		var idx: int = i
		b.pressed.connect(func(): _on_mem_press(idx, cols[idx]))
		grid.add_child(b)
		_mem_btns.append(b)
	_run_mem_round()

func _run_mem_round() -> void:
	_mem_input.clear()
	_mem_seq = []
	var len_r: int = 2 + _mem_round # 3, 4, 5 steps
	for i in range(len_r):
		_mem_seq.append((SeasonManager.current_day * 3 + _mem_round * 5 + i * 2 + 1) % 4)
	_sub_lbl.text = "ഘട്ടം %d/3 — തിളങ്ങുന്ന ക്രമം ശ്രദ്ധിക്കുക!" % _mem_round
	_mem_showing = true
	_flash_seq(0)

func _flash_seq(step: int) -> void:
	if not visible or step >= _mem_seq.size():
		_mem_showing = false
		_sub_lbl.text = "ഘട്ടം %d/3 — ഇനി അതേ ക്രമത്തിൽ അമർത്തൂ!" % _mem_round
		return
	var idx: int = _mem_seq[step]
	var btn: Button = _mem_btns[idx]
	btn.modulate = Color(1.5, 1.5, 1.5)
	AudioManager.play_sfx("click", 0.85 + float(idx) * 0.14)
	await get_tree().create_timer(0.45).timeout
	if not is_instance_valid(btn):
		return
	btn.modulate = Color(1, 1, 1)
	await get_tree().create_timer(0.20).timeout
	_flash_seq(step + 1)

func _on_mem_press(idx: int, _col: Color) -> void:
	if _mem_showing:
		return
	AudioManager.play_sfx("click", 0.85 + float(idx) * 0.14)
	_mem_input.append(idx)
	var pos: int = _mem_input.size() - 1
	if _mem_input[pos] != _mem_seq[pos]:
		AudioManager.play_sfx("task_fail")
		_finish_with_score(_mem_score + float(pos) * 5.0)
		return
	if _mem_input.size() == _mem_seq.size():
		_mem_score += 32.0
		AudioManager.play_sfx("notify")
		if _mem_round >= 3:
			_finish_with_score(minf(100.0, _mem_score + 4.0))
		else:
			_mem_round += 1
			await get_tree().create_timer(0.4).timeout
			_run_mem_round()

# === TASK 2: BALANCE ENDURANCE ===
func _start_balance_task() -> void:
	_clear()
	_bal_pos = 0.0; _bal_vel = 0.0; _bal_time = 0.0; _bal_hold = 0.0; _bal_push = 0.0; _bal_last_in_green = -1
	_bal_active = true
	_bal_info = Label.new()
	_bal_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bal_info.add_theme_font_size_override("font_size", 22)
	_bal_info.add_theme_color_override("font_color", UITheme.COL_TEAL)
	_content.add_child(_bal_info)

	_bal_bar = ProgressBar.new()
	_bal_bar.min_value = -100; _bal_bar.max_value = 100; _bal_bar.value = 0
	_bal_bar.custom_minimum_size = Vector2(0, 48)
	_bal_bar.show_percentage = false
	_content.add_child(_bal_bar)

	var hint := Label.new()
	hint.text = "ലക്ഷ്യം: മൂല്യം -35 മുതൽ +35 വരെ പച്ച മേഖലയിൽ പിടിച്ചുനിർത്തുക!"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(hint)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 24)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_child(hb)
	var btn_l := Button.new(); btn_l.text = "◄ ഇടത്"; btn_l.custom_minimum_size = Vector2(180, 68)
	UITheme.style_teal_button(btn_l)
	btn_l.button_down.connect(func(): _bal_push = -1.6)
	btn_l.button_up.connect(func(): _bal_push = 0.0)
	hb.add_child(btn_l)

	var btn_r := Button.new(); btn_r.text = "വലത് ►"; btn_r.custom_minimum_size = Vector2(180, 68)
	UITheme.style_teal_button(btn_r)
	btn_r.button_down.connect(func(): _bal_push = 1.6)
	btn_r.button_up.connect(func(): _bal_push = 0.0)
	hb.add_child(btn_r)

func _process(delta: float) -> void:
	if not _bal_active or not visible:
		return
	_bal_time += delta
	var wind: float = sin(_bal_time * 1.9) * 0.72 + cos(_bal_time * 3.1) * 0.38
	_bal_vel += (wind + _bal_push) * delta
	_bal_vel *= 0.96
	_bal_pos = clampf(_bal_pos + _bal_vel * delta, -1.0, 1.0)
	_bal_bar.value = _bal_pos * 100.0
	var in_green: bool = absf(_bal_pos) <= 0.35
	if in_green:
		_bal_hold += delta
	_bal_info.text = "സമയം: %.1f / 12.0s  •  പച്ച മേഖലയിൽ: %.1fs" % [_bal_time, _bal_hold]
	var ig_i: int = 1 if in_green else 0
	if ig_i != _bal_last_in_green:
		_bal_last_in_green = ig_i
		_bal_info.add_theme_color_override("font_color", UITheme.COL_GREEN if in_green else UITheme.COL_RED)
	if _bal_time >= 12.0:
		_bal_active = false
		var score: float = clampf((_bal_hold / 12.0) * 100.0, 15.0, 100.0)
		_finish_with_score(score)

# === TASK 3: HOUSE OBSERVATION QUIZ ===
func _start_quiz_task() -> void:
	_clear()
	_quiz_idx = 0
	_quiz_correct = 0
	_show_quiz_q()

func _show_quiz_q() -> void:
	_clear()
	var qs: Array = DialogueEngine.get_observation_quiz()
	if _quiz_idx >= qs.size():
		_finish_with_score((float(_quiz_correct) / float(maxi(1, qs.size()))) * 100.0)
		return
	var q: Dictionary = qs[_quiz_idx]
	_sub_lbl.text = "ചോദ്യം %d / %d" % [_quiz_idx + 1, qs.size()]
	var ql := Label.new()
	ql.text = String(q.get("q_ml", ""))
	ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ql.add_theme_font_override("font", UITheme.get_font_bold())
	ql.add_theme_font_size_override("font_size", 21)
	ql.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(ql)
	var ans_i: int = int(q.get("answer_idx", 0))
	var opts: Array = q.get("options_ml", [])
	for i in range(opts.size()):
		var b := Button.new()
		b.text = String(opts[i])
		b.custom_minimum_size = Vector2(0, 48)
		var oi: int = i
		b.pressed.connect(func():
			if oi == ans_i:
				_quiz_correct += 1
				AudioManager.play_sfx("notify")
			else:
				AudioManager.play_sfx("task_fail")
			_quiz_idx += 1
			_show_quiz_q()
		)
		_content.add_child(b)

func _finish_with_score(player_score: float) -> void:
	_clear()
	var res: Dictionary = TaskEngine.finalize_task(_task_id, player_score, SeasonManager.current_day)
	SeasonManager.mark_event_completed(SeasonManager.current_day)
	AudioManager.play_sfx("task_win")
	_sub_lbl.text = "വിജയി: %s (നിങ്ങളുടെ സ്കോർ: %.1f)" % [String(res["winner_name_ml"]), player_score]

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(scroll)
	var lvb := VBoxContainer.new()
	lvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(lvb)
	var rankings: Array = res.get("rankings", [])
	for i in range(mini(10, rankings.size())):
		var r: Dictionary = rankings[i]
		var rl := Label.new()
		rl.text = "%d. %s — %.1f പോയിന്റ്" % [i + 1, String(r["name_ml"]), float(r["score"])]
		if String(r["id"]) == GameState.PLAYER_ID:
			rl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		lvb.add_child(rl)

	var done_b := Button.new()
	done_b.text = "തുടരുക"
	done_b.custom_minimum_size = Vector2(200, 48)
	UITheme.style_primary_button(done_b)
	done_b.pressed.connect(func():
		visible = false
		emit_signal("finished", res)
	)
	_content.add_child(done_b)
