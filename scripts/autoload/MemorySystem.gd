extends Node
## v2.0 Persistent 6-category memory system with importance*recency recall & decision reason tracing.
## Categories: short_term, long_term, emotional, relationship (social), event, strategic.

const CATEGORIES: Array[String] = [
	"short_term", "long_term", "emotional", "relationship", "event", "strategic"
]
const MAX_PER_CATEGORY: int = 45

var _store: Dictionary = {}
var _next_mem_id: int = 1

func reset_all() -> void:
	_store.clear()
	_next_mem_id = 1
	for cid in ContestantRegistry.get_all_ids():
		_ensure_owner(cid)

func _ensure_owner(cid: String) -> void:
	if not _store.has(cid):
		var cats: Dictionary = {}
		for cat in CATEGORIES:
			cats[cat] = []
		_store[cid] = cats

func add_memory(
	owner_id: String,
	category: String,
	day: int,
	target_id: String,
	event_type: String,
	summary_ml: String,
	valence: float = 0.0,
	importance: float = 0.5
) -> Dictionary:
	_ensure_owner(owner_id)
	var cat: String = category
	if cat == "social":
		cat = "relationship"
	if not CATEGORIES.has(cat):
		cat = "event"
	var entry: Dictionary = {
		"id": _next_mem_id,
		"day": day,
		"category": cat,
		"target_id": target_id,
		"event_type": event_type,
		"summary_ml": summary_ml,
		"valence": clampf(valence, -1.0, 1.0),
		"importance": clampf(importance, 0.0, 1.0),
		"recall_count": 0
	}
	_next_mem_id += 1
	var arr: Array = _store[owner_id][cat]
	arr.append(entry)
	if arr.size() > MAX_PER_CATEGORY:
		if cat == "short_term":
			arr.remove_at(0)
		else:
			var lowest_idx: int = 0
			var lowest_imp: float = 999.0
			for i in range(arr.size()):
				var imp: float = float(arr[i].get("importance", 0.5))
				if imp < lowest_imp:
					lowest_imp = imp; lowest_idx = i
			arr.remove_at(lowest_idx)
	return entry

func broadcast_event(recipient_ids: Array[String], day: int, summary_ml: String, target_id: String = "", valence: float = 0.0) -> void:
	for rid in recipient_ids:
		add_memory(rid, "event", day, target_id, "house_event", summary_ml, valence, 0.6)

func get_memories(owner_id: String, category: String = "") -> Array[Dictionary]:
	_ensure_owner(owner_id)
	var out: Array[Dictionary] = []
	var c: String = "relationship" if category == "social" else category
	if c != "" and CATEGORIES.has(c):
		for m in _store[owner_id][c]:
			out.append(m)
	else:
		for cat in CATEGORIES:
			for m in _store[owner_id][cat]:
				out.append(m)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("id", 0)) > int(b.get("id", 0))
	)
	return out

func get_memories_about(owner_id: String, target_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m in get_memories(owner_id):
		if String(m.get("target_id", "")) == target_id:
			out.append(m)
	return out

func get_most_impactful_negative_about(owner_id: String, target_id: String) -> Dictionary:
	var best: Dictionary = {}
	var best_score: float = 0.0
	for m in get_memories_about(owner_id, target_id):
		var val: float = float(m.get("valence", 0.0))
		if val >= -0.05:
			continue
		var score: float = absf(val) * float(m.get("importance", 0.5)) * (1.0 + float(m.get("day", 1)) * 0.04)
		if score > best_score:
			best_score = score
			best = m
	return best

func get_best_reason_about(owner_id: String, target_id: String) -> String:
	var neg: Dictionary = get_most_impactful_negative_about(owner_id, target_id)
	if not neg.is_empty():
		neg["recall_count"] = int(neg.get("recall_count", 0)) + 1
		return "ദിവസം %d: %s" % [int(neg.get("day", 1)), String(neg.get("summary_ml", ""))]
	return ""

func has_event_about(owner_id: String, target_id: String, event_type: String) -> bool:
	for m in get_memories_about(owner_id, target_id):
		if String(m.get("event_type", "")) == event_type:
			return true
	return false

func compute_memory_bias(owner_id: String, target_id: String) -> float:
	var total: float = 0.0
	for m in get_memories_about(owner_id, target_id):
		var val: float = float(m.get("valence", 0.0))
		var imp: float = float(m.get("importance", 0.5))
		var cat: String = String(m.get("category", "event"))
		var weight: float = 18.0
		if cat == "emotional" or cat == "strategic": weight = 28.0
		elif cat == "long_term": weight = 24.0
		elif cat == "short_term": weight = 12.0
		total += val * imp * weight
	return clampf(total, -100.0, 100.0)

func prune_short_term_for_new_day(current_day: int) -> void:
	for cid in _store.keys():
		var kept: Array = []
		for m in _store[cid]["short_term"]:
			if int(m.get("day", current_day)) >= current_day - 1:
				kept.append(m)
		_store[cid]["short_term"] = kept

func get_recent_ml_summary(owner_id: String, limit: int = 10) -> Array[String]:
	var mems: Array[Dictionary] = get_memories(owner_id)
	var out: Array[String] = []
	for i in range(mini(limit, mems.size())):
		var m: Dictionary = mems[i]
		out.append("ദിവസം %d: %s" % [int(m.get("day", 1)), String(m.get("summary_ml", ""))])
	return out

func to_dict() -> Dictionary:
	return {"next_mem_id": _next_mem_id, "store": _store.duplicate(true)}

func from_dict(data: Dictionary) -> void:
	_next_mem_id = int(data.get("next_mem_id", 1))
	_store = data.get("store", {}).duplicate(true)
	for cid in ContestantRegistry.get_all_ids():
		_ensure_owner(cid)
