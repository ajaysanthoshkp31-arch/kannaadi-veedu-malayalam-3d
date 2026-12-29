extends Node
## Persistent 6-category memory system for all 20 contestants.
## Categories: short_term, long_term, emotional, relationship, event, strategic.

const CATEGORIES: Array[String] = [
	"short_term", "long_term", "emotional", "relationship", "event", "strategic"
]
const MAX_PER_CATEGORY: int = 40

# cid -> { category -> Array[Dictionary] }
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
	var cat: String = category if CATEGORIES.has(category) else "event"
	var entry: Dictionary = {
		"id": _next_mem_id,
		"day": day,
		"category": cat,
		"target_id": target_id,
		"event_type": event_type,
		"summary_ml": summary_ml,
		"valence": clampf(valence, -1.0, 1.0),
		"importance": clampf(importance, 0.0, 1.0)
	}
	_next_mem_id += 1
	var arr: Array = _store[owner_id][cat]
	arr.append(entry)
	# Keep memory bounded while retaining highest-importance entries for long-term persistence.
	if arr.size() > MAX_PER_CATEGORY:
		if cat == "short_term":
			arr.remove_at(0)
		else:
			var lowest_idx: int = 0
			var lowest_imp: float = 999.0
			for i in range(arr.size()):
				var imp: float = float(arr[i].get("importance", 0.5))
				if imp < lowest_imp:
					lowest_imp = imp
					lowest_idx = i
			arr.remove_at(lowest_idx)
	return entry

func broadcast_event(recipient_ids: Array[String], day: int, summary_ml: String, target_id: String = "", valence: float = 0.0) -> void:
	for rid in recipient_ids:
		add_memory(rid, "event", day, target_id, "house_event", summary_ml, valence, 0.6)

func get_memories(owner_id: String, category: String = "") -> Array[Dictionary]:
	_ensure_owner(owner_id)
	var out: Array[Dictionary] = []
	if category != "" and CATEGORIES.has(category):
		for m in _store[owner_id][category]:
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

func has_event_about(owner_id: String, target_id: String, event_type: String) -> bool:
	for m in get_memories_about(owner_id, target_id):
		if String(m.get("event_type", "")) == event_type:
			return true
	return false

func compute_memory_bias(owner_id: String, target_id: String) -> float:
	# Returns net emotional/strategic sentiment (-100..+100) from memories about target_id.
	var total: float = 0.0
	for m in get_memories_about(owner_id, target_id):
		var val: float = float(m.get("valence", 0.0))
		var imp: float = float(m.get("importance", 0.5))
		var cat: String = String(m.get("category", "event"))
		var weight: float = 18.0
		if cat == "emotional" or cat == "strategic":
			weight = 28.0
		elif cat == "long_term":
			weight = 24.0
		elif cat == "short_term":
			weight = 12.0
		total += val * imp * weight
	return clampf(total, -100.0, 100.0)

func prune_short_term_for_new_day(current_day: int) -> void:
	# Long-term, emotional, relationship, event, and strategic memories ALWAYS survive!
	for cid in _store.keys():
		var arr: Array = _store[cid]["short_term"]
		var kept: Array = []
		for m in arr:
			if int(m.get("day", current_day)) >= current_day - 1:
				kept.append(m)
		_store[cid]["short_term"] = kept

func get_recent_ml_summary(owner_id: String, limit: int = 8) -> Array[String]:
	var mems: Array[Dictionary] = get_memories(owner_id)
	var out: Array[String] = []
	for i in range(mini(limit, mems.size())):
		var m: Dictionary = mems[i]
		out.append("ദിവസം %d: %s" % [int(m.get("day", 1)), String(m.get("summary_ml", ""))])
	return out

func to_dict() -> Dictionary:
	return {
		"next_mem_id": _next_mem_id,
		"store": _store.duplicate(true)
	}

func from_dict(data: Dictionary) -> void:
	_next_mem_id = int(data.get("next_mem_id", 1))
	_store = data.get("store", {}).duplicate(true)
	for cid in ContestantRegistry.get_all_ids():
		_ensure_owner(cid)
