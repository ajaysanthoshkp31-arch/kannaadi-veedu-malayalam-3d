extends Node
## 10-day season progression clock, daily schedule events, and background AI social simulation.

signal time_updated(day: int, hour: int, minute: int)
signal day_changed(new_day: int, title_ml: String, phase_ml: String)
signal event_triggered(event_type: String, payload: Dictionary)

const RULES_PATH: String = "res://data/events/season_rules.json"

var rules: Dictionary = {}
var current_day: int = 1
var current_hour: int = 7
var current_minute: int = 0
var _time_accum: float = 0.0
var _event_done_for_day: Dictionary = {} # day -> bool
var clock_running: bool = false
var _bg_tick_counter: int = 0

func _ready() -> void:
	if FileAccess.file_exists(RULES_PATH):
		var f := FileAccess.open(RULES_PATH, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				rules = parsed

func reset_season() -> void:
	current_day = 1
	current_hour = 7
	current_minute = 0
	_time_accum = 0.0
	_event_done_for_day.clear()
	_bg_tick_counter = 0
	clock_running = true

func get_total_days() -> int:
	return int(rules.get("total_days", 10))

func get_day_info(day: int = -1) -> Dictionary:
	var d: int = current_day if day < 0 else day
	var sched: Dictionary = rules.get("schedule", {})
	return sched.get(str(d), {"title_ml": "ദിവസം %d" % d, "phase_ml": "വീട്ടിലെ ജീവിതം", "event_type": "activity"})

func is_event_completed(day: int = -1) -> bool:
	var d: int = current_day if day < 0 else day
	return bool(_event_done_for_day.get(str(d), false))

func mark_event_completed(day: int = -1) -> void:
	var d: int = current_day if day < 0 else day
	_event_done_for_day[str(d)] = true

func _process(delta: float) -> void:
	if not clock_running or GameState.paused or GameState.active_dialog_open or not GameState.season_started:
		return
	var sec_per_hr: float = float(rules.get("seconds_per_game_hour", 30.0))
	_time_accum += delta * (60.0 / maxf(4.0, sec_per_hr))
	if _time_accum >= 1.0:
		var mins: int = int(_time_accum)
		_time_accum -= float(mins)
		_advance_minutes(mins)

func _advance_minutes(mins: int) -> void:
	var prev_hour: int = current_hour
	current_minute += mins
	while current_minute >= 60:
		current_minute -= 60
		current_hour += 1
	# Gentle realistic player needs decay each game minute
	GameState.adjust_player_need("hunger", -0.055 * mins)
	GameState.adjust_player_need("energy", -0.045 * mins)
	GameState.adjust_player_need("hygiene", -0.030 * mins)
	GameState.adjust_player_need("social", -0.025 * mins)
	if current_hour != prev_hour:
		simulate_background_social_hour()
	emit_signal("time_updated", current_day, current_hour, current_minute)
	var end_h: int = int(rules.get("hours_per_day", {}).get("end", 23))
	if current_hour >= end_h:
		advance_to_next_day()

func advance_to_next_day() -> void:
	if current_day >= get_total_days():
		trigger_day_event()
		return
	current_day += 1
	current_hour = int(rules.get("hours_per_day", {}).get("start", 7))
	current_minute = 0
	MemorySystem.prune_short_term_for_new_day(current_day)
	GameState.adjust_player_need("energy", 32.0)
	GameState.adjust_player_need("stress", -10.0)
	simulate_background_social_hour()
	var info: Dictionary = get_day_info(current_day)
	emit_signal("day_changed", current_day, String(info.get("title_ml", "")), String(info.get("phase_ml", "")))
	GameState.post_notification(
		"ദിവസം %d — %s" % [current_day, String(info.get("title_ml", ""))],
		String(info.get("phase_ml", ""))
	)
	AudioManager.play_voice("host_morning", 1.0)
	SaveManager.autosave()

func trigger_day_event() -> void:
	var info: Dictionary = get_day_info(current_day)
	var ev_type: String = String(info.get("event_type", "activity"))
	emit_signal("event_triggered", ev_type, info)

func simulate_background_social_hour() -> void:
	# Deterministic AI-to-AI social interactions keeping the house alive even off-screen!
	var active_ai: Array[String] = []
	for cid in GameState.get_active_ids():
		if cid != GameState.PLAYER_ID:
			active_ai.append(cid)
	if active_ai.size() < 2:
		return
	_bg_tick_counter += 1
	var pairs: int = mini(3, active_ai.size() / 2)
	for i in range(pairs):
		var idx_a: int = (_bg_tick_counter * 5 + i * 3 + current_day) % active_ai.size()
		var idx_b: int = (_bg_tick_counter * 7 + i * 5 + current_day * 2 + 1) % active_ai.size()
		if idx_a == idx_b:
			idx_b = (idx_b + 1) % active_ai.size()
		var a: String = active_ai[idx_a]
		var b: String = active_ai[idx_b]
		var ang_a: int = ContestantRegistry.get_trait(a, "anger", 50)
		var emp_a: int = ContestantRegistry.get_trait(a, "empathy", 50)
		var rel: Dictionary = RelationshipSystem.get_rel(a, b)
		if (ang_a >= 65 and float(rel["anger"]) > 22.0) or float(rel["rivalry"]) >= 45.0:
			RelationshipSystem.apply_event(a, b, "insult", current_day, true)
			RelationshipSystem.apply_event(b, a, "insult", current_day, true)
		elif float(rel["trust"]) >= 58.0 and ContestantRegistry.get_trait(a, "strategic_thinking", 50) >= 65 and not RelationshipSystem.are_allied(a, b):
			RelationshipSystem.form_alliance(a, b, current_day)
		elif emp_a >= 75:
			RelationshipSystem.apply_event(a, b, "help", current_day, true)
		else:
			RelationshipSystem.apply_event(a, b, "chat", current_day, true)

func get_time_string() -> String:
	return "%02d:%02d" % [current_hour, current_minute]

func to_dict() -> Dictionary:
	return {
		"current_day": current_day,
		"current_hour": current_hour,
		"current_minute": current_minute,
		"event_done_for_day": _event_done_for_day.duplicate(true),
		"bg_tick_counter": _bg_tick_counter
	}

func from_dict(data: Dictionary) -> void:
	current_day = int(data.get("current_day", 1))
	current_hour = int(data.get("current_hour", 7))
	current_minute = int(data.get("current_minute", 0))
	_event_done_for_day = data.get("event_done_for_day", {}).duplicate(true)
	_bg_tick_counter = int(data.get("bg_tick_counter", 0))
	clock_running = true
