extends Node
## v2.0 Directed 20x20 relationship matrix with 8 metrics, alliances, promises, dynamic emotions & decision explanations.

const METRICS: Array[String] = [
	"friendship", "trust", "respect", "jealousy", "anger", "fear", "rivalry", "loyalty"
]

const EMOTION_LABELS_ML: Dictionary = {
	"calm": "ശാന്തം",
	"happy": "സന്തോഷം",
	"angry": "കോപം",
	"sad": "സങ്കടം",
	"hurt": "വേദന",
	"jealous": "അസൂയ",
	"anxious": "ആശങ്ക",
	"confident": "ആത്മവിശ്വാസം"
}

var _matrix: Dictionary = {}
var _alliances: Array = []
var _promises: Array = []
var _emotions: Dictionary = {} # cid -> { "state": String, "intensity": float }

func reset_all(ids: Array[String]) -> void:
	_matrix.clear()
	_alliances.clear()
	_promises.clear()
	_emotions.clear()
	for a in ids:
		_matrix[a] = {}
		_emotions[a] = {"state": "calm", "intensity": 30.0}
		for b in ids:
			if a == b: continue
			_matrix[a][b] = _initial_relationship(a, b)

func _initial_relationship(a: String, b: String) -> Dictionary:
	var emp_a: int = ContestantRegistry.get_trait(a, "empathy", 50)
	var hon_a: int = ContestantRegistry.get_trait(a, "honesty", 50)
	var hon_b: int = ContestantRegistry.get_trait(b, "honesty", 50)
	var comp_a: int = ContestantRegistry.get_trait(a, "competitiveness", 50)
	var comp_b: int = ContestantRegistry.get_trait(b, "competitiveness", 50)
	var trust_a: int = ContestantRegistry.get_trait(a, "trust", 50)
	var lead_b: int = ContestantRegistry.get_trait(b, "leadership", 50)
	var ang_a: int = ContestantRegistry.get_trait(a, "anger", 50)
	var compat: float = 100.0 - absf(float(hon_a - hon_b)) * 0.6
	return {
		"friendship": clampf(35.0 + emp_a * 0.18 + compat * 0.12, 15.0, 75.0),
		"trust": clampf(28.0 + trust_a * 0.30 + hon_b * 0.12, 10.0, 72.0),
		"respect": clampf(38.0 + lead_b * 0.22 + hon_b * 0.14, 18.0, 78.0),
		"jealousy": clampf(8.0 + (comp_a + comp_b) * 0.10, 0.0, 40.0),
		"anger": clampf(4.0 + ang_a * 0.12, 0.0, 30.0),
		"fear": clampf(5.0 + maxf(0.0, float(lead_b - 55)) * 0.20, 0.0, 35.0),
		"rivalry": clampf(8.0 + (comp_a * comp_b) / 450.0, 0.0, 42.0),
		"loyalty": clampf(25.0 + emp_a * 0.15, 10.0, 60.0)
	}

func set_emotion(cid: String, state: String, intensity: float = 65.0) -> void:
	_emotions[cid] = {"state": state if EMOTION_LABELS_ML.has(state) else "calm", "intensity": clampf(intensity, 0.0, 100.0)}

func get_emotion(cid: String) -> String:
	return String(_emotions.get(cid, {}).get("state", "calm"))

func get_emotion_ml(cid: String) -> String:
	return String(EMOTION_LABELS_ML.get(get_emotion(cid), "ശാന്തം"))

func get_rel(from_id: String, to_id: String) -> Dictionary:
	if not _matrix.has(from_id) or not _matrix[from_id].has(to_id):
		return {"friendship": 50.0, "trust": 45.0, "respect": 50.0, "jealousy": 10.0, "anger": 5.0, "fear": 5.0, "rivalry": 10.0, "loyalty": 35.0}
	return _matrix[from_id][to_id]

func modify_rel(from_id: String, to_id: String, deltas: Dictionary) -> void:
	if from_id == to_id or not _matrix.has(from_id) or not _matrix[from_id].has(to_id):
		return
	var r: Dictionary = _matrix[from_id][to_id]
	for k in deltas.keys():
		if METRICS.has(k):
			r[k] = clampf(float(r[k]) + float(deltas[k]), 0.0, 100.0)

func apply_event(from_id: String, to_id: String, event_type: String, day: int, record_memory: bool = true) -> void:
	if from_id == to_id: return
	var from_name: String = ContestantRegistry.get_nickname(from_id)
	var stab_to: float = float(ContestantRegistry.get_trait(to_id, "emotional_stability", 50)) / 100.0
	var ang_t_to: float = float(ContestantRegistry.get_trait(to_id, "anger", 50)) / 100.0
	var sens: float = 1.35 - stab_to * 0.55

	match event_type:
		"greet":
			modify_rel(to_id, from_id, {"friendship": 2.5, "trust": 1.5, "respect": 1.0})
			modify_rel(from_id, to_id, {"friendship": 2.0})
		"chat":
			modify_rel(to_id, from_id, {"friendship": 5.5, "trust": 3.5, "respect": 2.5, "anger": -2.5})
			modify_rel(from_id, to_id, {"friendship": 4.5, "trust": 2.5})
			if record_memory:
				MemorySystem.add_memory(to_id, "short_term", day, from_id, "chat", "%s എന്നോട് നന്നായി സംസാരിച്ചു." % from_name, 0.35, 0.4)
		"question":
			modify_rel(to_id, from_id, {"respect": 3.0, "friendship": 2.5, "trust": 1.5})
		"compliment":
			var susp: bool = ContestantRegistry.get_trait(to_id, "trust", 50) < 35
			if susp:
				modify_rel(to_id, from_id, {"friendship": 2.0, "respect": 2.0, "trust": -1.5})
			else:
				modify_rel(to_id, from_id, {"friendship": 8.0, "trust": 5.0, "respect": 5.5, "anger": -4.0, "loyalty": 3.0})
				set_emotion(to_id, "happy", 72.0)
			if record_memory:
				MemorySystem.add_memory(to_id, "emotional", day, from_id, "compliment", "%s എന്നെ ഹൃദയം തുറന്ന് പ്രശംസിച്ചു." % from_name, 0.65, 0.6)
		"support", "hug":
			modify_rel(to_id, from_id, {"friendship": 11.0, "trust": 11.0, "respect": 8.0, "loyalty": 10.0, "anger": -8.0})
			set_emotion(to_id, "happy", 78.0)
			if record_memory:
				MemorySystem.add_memory(to_id, "long_term", day, from_id, "helped_me", "%s വിഷമ ഘട്ടത്തിൽ എന്നെ പിന്തുണച്ച് ആശ്വസിപ്പിച്ചു." % from_name, 0.88, 0.92)
		"secret":
			modify_rel(to_id, from_id, {"trust": 10.0, "friendship": 6.0, "loyalty": 6.0})
			if record_memory:
				MemorySystem.add_memory(to_id, "strategic", day, from_id, "secret", "%s എന്നോട് ഒരു വലിയ രഹസ്യം പങ്കുവെച്ചു." % from_name, 0.55, 0.78)
		"confront":
			modify_rel(to_id, from_id, {"anger": 10.0 * sens, "rivalry": 10.0, "respect": 2.0, "trust": -6.0})
			set_emotion(to_id, "angry" if ang_t_to > 0.5 else "anxious", 68.0)
			if record_memory:
				MemorySystem.add_memory(to_id, "emotional", day, from_id, "confronted_me", "%s എന്നെ നേരിട്ട് ചോദ്യം ചെയ്തു." % from_name, -0.5, 0.75)
		"insult":
			var ang_gain: float = (18.0 + 14.0 * ang_t_to) * sens
			modify_rel(to_id, from_id, {"friendship": -16.0 * sens, "trust": -15.0, "respect": -12.0, "anger": ang_gain, "rivalry": 16.0, "loyalty": -18.0})
			set_emotion(to_id, "angry" if ang_t_to >= 0.5 else "hurt", 86.0)
			if record_memory:
				MemorySystem.add_memory(to_id, "emotional", day, from_id, "insulted_me", "%s എന്നെ അപമാനിക്കുകയും വഴക്കുകൂടുകയും ചെയ്തു!" % from_name, -0.9, 0.95)
				MemorySystem.add_memory(to_id, "long_term", day, from_id, "insulted_me", "%s-ഉമായി രൂക്ഷമായ വാക്കുതർക്കം നടന്നു." % from_name, -0.85, 0.9)
			# Ally defense reaction! Loyal allies of to_id lose trust in from_id!
			for ally in get_allies(to_id):
				if ally != from_id and GameState.is_active(ally):
					var loy: float = float(ContestantRegistry.get_trait(ally, "loyalty", 50)) / 100.0
					if loy >= 0.55:
						modify_rel(ally, from_id, {"anger": 9.0 * loy, "trust": -8.0 * loy, "friendship": -6.0 * loy})
						MemorySystem.add_memory(ally, "relationship", day, from_id, "attacked_ally", "%s എന്റെ സുഹൃത്തായ %s-നെ അപമാനിച്ചു!" % [from_name, ContestantRegistry.get_nickname(to_id)], -0.65, 0.72)
		"apologize":
			var emp_to: float = float(ContestantRegistry.get_trait(to_id, "empathy", 50)) / 100.0
			var heal: float = 8.0 + 12.0 * emp_to
			modify_rel(to_id, from_id, {"anger": -heal, "friendship": heal * 0.6, "trust": heal * 0.45, "rivalry": -6.0})
			set_emotion(to_id, "calm", 40.0)
			if record_memory:
				MemorySystem.add_memory(to_id, "relationship", day, from_id, "apologized", "%s എന്നോട് മനസ്സ് തുറന്ന് ക്ഷമ ചോദിച്ചു." % from_name, 0.5, 0.7)
		"help":
			modify_rel(to_id, from_id, {"friendship": 11.0, "trust": 12.0, "respect": 9.0, "loyalty": 10.0, "anger": -6.0})
			set_emotion(to_id, "happy", 70.0)
			if record_memory:
				MemorySystem.add_memory(to_id, "long_term", day, from_id, "helped_me", "%s വിഷമ ഘട്ടത്തിൽ എന്നെ സഹായിച്ചു." % from_name, 0.85, 0.92)
		"gossip":
			modify_rel(to_id, from_id, {"trust": -2.0, "friendship": 3.5, "rivalry": 2.0})
			if record_memory:
				MemorySystem.add_memory(to_id, "strategic", day, from_id, "gossip", "%s എന്നോട് വീട്ടിലെ രഹസ്യ തന്ത്രങ്ങൾ പങ്കുവെച്ചു." % from_name, 0.15, 0.55)
		"strategy":
			modify_rel(to_id, from_id, {"trust": 4.0, "respect": 4.5, "loyalty": 3.5})
			if record_memory:
				MemorySystem.add_memory(to_id, "strategic", day, from_id, "strategy", "%s-ഉം ഞാനും നാമനിർദ്ദേശ തന്ത്രം ചർച്ച ചെയ്തു." % from_name, 0.4, 0.72)
		"nominated_me":
			modify_rel(to_id, from_id, {"trust": -22.0, "friendship": -18.0, "anger": 24.0, "rivalry": 22.0, "loyalty": -25.0})
			set_emotion(to_id, "angry", 90.0)
			if record_memory:
				MemorySystem.add_memory(to_id, "strategic", day, from_id, "nominated_me", "%s എന്നെ പുറത്താക്കാൻ നാമനിർദ്ദേശം ചെയ്തു!" % from_name, -0.95, 1.0)
				MemorySystem.add_memory(to_id, "long_term", day, from_id, "nominated_me", "%s എന്നെ നോമിനേറ്റ് ചെയ്തത് ഞാൻ മറക്കില്ല." % from_name, -0.9, 0.98)
		"voted_against_me":
			modify_rel(to_id, from_id, {"trust": -24.0, "friendship": -20.0, "anger": 26.0, "rivalry": 24.0, "loyalty": -28.0})
			set_emotion(to_id, "hurt", 88.0)
			if record_memory:
				MemorySystem.add_memory(to_id, "emotional", day, from_id, "voted_against_me", "%s എനിക്കെതിരെ എവിക്ഷൻ വോട്ട് ചെയ്തു!" % from_name, -1.0, 1.0)
		"betrayal":
			modify_rel(to_id, from_id, {"trust": -35.0, "loyalty": -35.0, "friendship": -28.0, "anger": 32.0, "rivalry": 28.0})
			set_emotion(to_id, "hurt", 95.0)
			if record_memory:
				MemorySystem.add_memory(to_id, "long_term", day, from_id, "betrayed_me", "%s നൽകിയ വാക്ക് തെറ്റിച്ച് എന്നെ ചതിച്ചു!" % from_name, -1.0, 1.0)

func form_alliance(a: String, b: String, day: int) -> bool:
	if a == b or are_allied(a, b): return false
	var rel_b_a: Dictionary = get_rel(b, a)
	var willingness: float = float(rel_b_a["trust"]) * 0.45 + float(rel_b_a["friendship"]) * 0.35 + float(ContestantRegistry.get_trait(b, "strategic_thinking", 50)) * 0.2
	if willingness < 40.0 and not MemorySystem.has_event_about(b, a, "helped_me"):
		return false
	var pair: Array = [a, b]; pair.sort()
	_alliances.append(pair)
	modify_rel(a, b, {"trust": 12.0, "loyalty": 16.0, "friendship": 10.0})
	modify_rel(b, a, {"trust": 12.0, "loyalty": 16.0, "friendship": 10.0})
	MemorySystem.add_memory(a, "relationship", day, b, "alliance_partner", "%s-ഉം ഞാനും ശക്തമായ സഖ്യമുണ്ടാക്കി." % ContestantRegistry.get_nickname(b), 0.85, 0.92)
	MemorySystem.add_memory(b, "relationship", day, a, "alliance_partner", "%s-ഉം ഞാനും ശക്തമായ സഖ്യമുണ്ടാക്കി." % ContestantRegistry.get_nickname(a), 0.85, 0.92)
	return true

func are_allied(a: String, b: String) -> bool:
	var pair: Array = [a, b]; pair.sort()
	for p in _alliances:
		if p[0] == pair[0] and p[1] == pair[1]: return true
	return false

func get_allies(cid: String) -> Array[String]:
	var out: Array[String] = []
	for p in _alliances:
		if p[0] == cid: out.append(String(p[1]))
		elif p[1] == cid: out.append(String(p[0]))
	return out

func make_promise(from_id: String, to_id: String, day: int) -> void:
	_promises.append({"from_id": from_id, "to_id": to_id, "day": day, "broken": false})
	modify_rel(to_id, from_id, {"trust": 8.0, "loyalty": 7.0, "friendship": 4.0})
	MemorySystem.add_memory(to_id, "relationship", day, from_id, "promise", "%s എനിക്ക് പിന്തുണ നൽകാമെന്ന് വാക്ക് തന്നു." % ContestantRegistry.get_nickname(from_id), 0.65, 0.78)

func check_and_break_promise(voter_id: String, target_id: String, day: int) -> bool:
	var broke: bool = false
	for p in _promises:
		if not bool(p["broken"]) and String(p["from_id"]) == voter_id and String(p["to_id"]) == target_id:
			p["broken"] = true; broke = true
			apply_event(voter_id, target_id, "betrayal", day, true)
	return broke

func compute_nomination_hostility(voter_id: String, target_id: String) -> float:
	var r: Dictionary = get_rel(voter_id, target_id)
	var strat: float = float(ContestantRegistry.get_trait(voter_id, "strategic_thinking", 50)) / 100.0
	var loy: float = float(ContestantRegistry.get_trait(voter_id, "loyalty", 50)) / 100.0
	var mem_bias: float = MemorySystem.compute_memory_bias(voter_id, target_id)
	var wins_threat: float = float(GameState.get_task_wins(target_id)) * 14.0 * strat
	var alliance_shield: float = (42.0 * (0.5 + loy * 0.5)) if are_allied(voter_id, target_id) else 0.0
	var promise_shield: float = 0.0
	for p in _promises:
		if not bool(p["broken"]) and String(p["from_id"]) == voter_id and String(p["to_id"]) == target_id:
			promise_shield = 28.0 * loy
	return float(r["anger"]) * 1.15 + float(r["rivalry"]) * 0.90 + float(r["jealousy"]) * 0.65 + (100.0 - float(r["trust"])) * 0.55 + (100.0 - float(r["friendship"])) * 0.50 - mem_bias * 0.55 + wins_threat - alliance_shield - promise_shield

func explain_nomination_reason_ml(voter_id: String, target_id: String) -> String:
	var mem_reason: String = MemorySystem.get_best_reason_about(voter_id, target_id)
	if mem_reason != "":
		return mem_reason
	var r: Dictionary = get_rel(voter_id, target_id)
	if float(r["anger"]) >= 45.0:
		return "കോപം കൂടുതലാണ് (%d)" % int(r["anger"])
	if float(r["rivalry"]) >= 40.0:
		return "കടുത്ത മത്സരം (%d)" % int(r["rivalry"])
	if GameState.get_task_wins(target_id) >= 1:
		return "ടാസ്ക് വിജയി — തന്ത്രപരമായ ഭീഷണി"
	if float(r["trust"]) < 35.0:
		return "വിശ്വാസക്കുറവ് (%d)" % int(r["trust"])
	return "കുറഞ്ഞ സൗഹൃദ നില (%d)" % int(r["friendship"])

func compute_jury_score(juror_id: String, finalist_id: String) -> float:
	var r: Dictionary = get_rel(juror_id, finalist_id)
	var mem_bias: float = MemorySystem.compute_memory_bias(juror_id, finalist_id)
	var wins_bonus: float = float(GameState.get_task_wins(finalist_id)) * 12.0
	var ally_bonus: float = 20.0 if are_allied(juror_id, finalist_id) else 0.0
	return float(r["respect"]) * 1.10 + float(r["friendship"]) * 0.95 + float(r["loyalty"]) * 0.85 + float(r["trust"]) * 0.70 - float(r["anger"]) * 0.90 - float(r["rivalry"]) * 0.55 + mem_bias * 0.45 + wins_bonus + ally_bonus

func get_average_peer_standing(target_id: String, peer_ids: Array[String]) -> float:
	var total: float = 0.0; var cnt: int = 0
	for pid in peer_ids:
		if pid == target_id: continue
		var r: Dictionary = get_rel(pid, target_id)
		total += float(r["respect"]) + float(r["friendship"]) - float(r["anger"]) * 0.5
		cnt += 1
	return total / float(maxi(1, cnt))

func to_dict() -> Dictionary:
	return {"matrix": _matrix.duplicate(true), "alliances": _alliances.duplicate(true), "promises": _promises.duplicate(true), "emotions": _emotions.duplicate(true)}

func from_dict(data: Dictionary) -> void:
	_matrix = data.get("matrix", {}).duplicate(true)
	_alliances = data.get("alliances", []).duplicate(true)
	_promises = data.get("promises", []).duplicate(true)
	_emotions = data.get("emotions", {}).duplicate(true)
