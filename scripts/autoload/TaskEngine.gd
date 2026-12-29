extends Node
## Interactive Task & Competition Engine scoring real contestant skills deterministically.

const TASKS_PATH: String = "res://data/tasks/tasks.json"

var _tasks: Dictionary = {} # task_id -> Dictionary
var task_history: Array[Dictionary] = []

func _ready() -> void:
	if FileAccess.file_exists(TASKS_PATH):
		var f := FileAccess.open(TASKS_PATH, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				for t in parsed.get("tasks", []):
					_tasks[String(t["id"])] = t

func reset_history() -> void:
	task_history.clear()

func get_task(task_id: String) -> Dictionary:
	return _tasks.get(task_id, {})

func get_all_task_ids() -> Array[String]:
	var out: Array[String] = []
	for k in _tasks.keys():
		out.append(String(k))
	return out

func compute_npc_task_score(cid: String, task_id: String, day: int) -> float:
	var task: Dictionary = get_task(task_id)
	var weights: Dictionary = task.get("skill_weights", {"intelligence": 1.0})
	var weighted: float = 0.0
	for skill_name in weights.keys():
		weighted += float(ContestantRegistry.get_skill(cid, String(skill_name), 50)) * float(weights[skill_name])
	# Mild deterministic competitiveness modifier (zero randomness).
	var comp: float = float(ContestantRegistry.get_trait(cid, "competitiveness", 50))
	var focus: float = (comp - 50.0) * 0.14 + float((cid.hash() + day * 17) % 9 - 4) * 0.6
	return clampf(weighted + focus, 10.0, 100.0)

func finalize_task(task_id: String, player_score: float, day: int) -> Dictionary:
	var task: Dictionary = get_task(task_id)
	var active: Array[String] = GameState.get_active_ids()
	var results: Array[Dictionary] = []
	for cid in active:
		var score: float = clampf(player_score, 0.0, 100.0) if cid == GameState.PLAYER_ID else compute_npc_task_score(cid, task_id, day)
		results.append({
			"id": cid,
			"name_ml": ContestantRegistry.get_display_name(cid),
			"score": snappedf(score, 0.1)
		})
	results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if not is_equal_approx(float(a["score"]), float(b["score"])):
			return float(a["score"]) > float(b["score"])
		return String(a["id"]) < String(b["id"])
	)
	var winner_id: String = String(results[0]["id"]) if not results.is_empty() else ""
	var title_ml: String = String(task.get("title_ml", task_id))
	var resp_gain: float = float(task.get("reward_respect", 12))
	var jeal_gain: float = float(task.get("reward_jealousy", 8))

	if winner_id != "":
		GameState.add_task_win(winner_id)
		var winner_name: String = ContestantRegistry.get_display_name(winner_id)
		for cid in active:
			if cid == winner_id:
				MemorySystem.add_memory(cid, "event", day, winner_id, "won_task", "ഞാൻ '%s' ടാസ്കിൽ ഒന്നാമതായി!" % title_ml, 0.9, 0.85)
			else:
				RelationshipSystem.modify_rel(cid, winner_id, {"respect": resp_gain, "jealousy": jeal_gain * (float(ContestantRegistry.get_trait(cid, "competitiveness", 50)) / 70.0)})
				MemorySystem.add_memory(cid, "strategic", day, winner_id, "rival_won_task", "%s '%s' ചുമതലയിൽ ജയിച്ചു. ശക്തമായ എതിരാളിയാണ്." % [winner_name, title_ml], 0.1, 0.72)

	var record: Dictionary = {
		"day": day,
		"task_id": task_id,
		"title_ml": title_ml,
		"winner_id": winner_id,
		"winner_name_ml": ContestantRegistry.get_display_name(winner_id),
		"rankings": results
	}
	task_history.append(record)
	return record

func has_completed_today(day: int) -> bool:
	for rec in task_history:
		if int(rec.get("day", -1)) == day:
			return true
	return false

func to_dict() -> Dictionary:
	return {"task_history": task_history.duplicate(true)}

func from_dict(data: Dictionary) -> void:
	task_history.clear()
	for item in data.get("task_history", []):
		if typeof(item) == TYPE_DICTIONARY:
			task_history.append(item)
