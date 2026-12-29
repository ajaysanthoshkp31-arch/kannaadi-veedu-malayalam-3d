extends Node
## Context-sensitive colloquial Malayalam dialogue engine driven by personality, mood, relationships & memory.

const DIALOGUE_PATH: String = "res://data/dialogue/dialogue_ml.json"

var _data: Dictionary = {}
var _line_counter: int = 0

func _ready() -> void:
	if FileAccess.file_exists(DIALOGUE_PATH):
		var f := FileAccess.open(DIALOGUE_PATH, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				_data = parsed

func get_interactions() -> Array:
	return _data.get("interactions", [])

func get_observation_quiz() -> Array:
	return _data.get("observation_quiz", [])

func get_mood_label_ml(cid: String, target_id: String) -> String:
	var rel: Dictionary = RelationshipSystem.get_rel(cid, target_id)
	if float(rel["anger"]) >= 55.0:
		return "കോപം"
	if float(rel["friendship"]) >= 70.0 and float(rel["trust"]) >= 60.0:
		return "സൗഹൃദം"
	if float(rel["rivalry"]) >= 55.0:
		return "മത്സരം"
	if float(rel["trust"]) < 32.0:
		return "സംശയം"
	return "സാധാരണം"

func _pick(arr: Array) -> String:
	if arr.is_empty():
		return "നമസ്കാരം, എല്ലാം നല്ലതുപോലെ പോകട്ടെ."
	_line_counter += 1
	return String(arr[_line_counter % arr.size()])

func get_greeting(npc_id: String, player_id: String) -> Dictionary:
	var style: String = ContestantRegistry.get_style(npc_id)
	var greetings: Dictionary = _data.get("greetings", {})
	var line: String = _pick(greetings.get(style, greetings.get("warm", [])))
	var mem_note: String = ""
	var callbacks: Dictionary = _data.get("memory_callbacks", {})
	if MemorySystem.has_event_about(npc_id, player_id, "nominated_me"):
		mem_note = String(callbacks.get("nominated_me", ""))
	elif MemorySystem.has_event_about(npc_id, player_id, "insulted_me"):
		mem_note = String(callbacks.get("insulted_me", ""))
	elif RelationshipSystem.are_allied(npc_id, player_id):
		mem_note = String(callbacks.get("alliance_partner", ""))
	elif MemorySystem.has_event_about(npc_id, player_id, "helped_me"):
		mem_note = String(callbacks.get("helped_me", ""))
	var full_text: String = line if mem_note == "" else ("%s\n\n%s" % [mem_note, line])
	return {
		"speaker_id": npc_id,
		"speaker_ml": ContestantRegistry.get_display_name(npc_id),
		"mood_ml": get_mood_label_ml(npc_id, player_id),
		"text_ml": full_text,
		"voice_tag": _voice_tag_for(npc_id, "friendly")
	}

func perform_interaction(player_id: String, npc_id: String, interaction_id: String, day: int) -> Dictionary:
	var rel: Dictionary = RelationshipSystem.get_rel(npc_id, player_id)
	var responses: Dictionary = _data.get("responses", {})
	var text: String = ""
	var effect_ml: String = ""
	var voice_mood: String = "friendly"
	var accepted: bool = true

	match interaction_id:
		"greet":
			RelationshipSystem.apply_event(player_id, npc_id, "greet", day, false)
			var g := get_greeting(npc_id, player_id)
			text = String(g["text_ml"])
			effect_ml = "സൗഹൃദം +2, വിശ്വാസം +1"
			voice_mood = "friendly"
		"chat":
			RelationshipSystem.apply_event(player_id, npc_id, "chat", day, true)
			var bucket := "friendly" if float(rel["friendship"]) >= 50.0 else ("hostile" if float(rel["anger"]) >= 50.0 else "neutral")
			text = _pick(responses.get("chat", {}).get(bucket, []))
			effect_ml = "സൗഹൃദം +5, വിശ്വാസം +3"
			voice_mood = "happy" if bucket == "friendly" else "gossip"
		"question":
			RelationshipSystem.apply_event(player_id, npc_id, "question", day, true)
			var bucket := "friendly" if float(rel["friendship"]) >= 50.0 else ("hostile" if float(rel["anger"]) >= 55.0 else "neutral")
			text = _pick(responses.get("question", {}).get(bucket, []))
			effect_ml = "ബഹുമാനം +3, സൗഹൃദം +2"
			voice_mood = "gossip"
		"compliment":
			RelationshipSystem.apply_event(player_id, npc_id, "compliment", day, true)
			var susp: bool = ContestantRegistry.get_trait(npc_id, "trust", 50) < 35
			var bucket := "guarded" if susp else ("friendly" if float(rel["anger"]) < 45.0 else "neutral")
			text = _pick(responses.get("compliment", {}).get(bucket, []))
			effect_ml = "സൗഹൃദം +8, വിശ്വാസം +5, ബഹുമാനം +5" if not susp else "സൗഹൃദം +2, സംശയം കൂടി"
			voice_mood = "happy" if not susp else "gossip"
		"insult":
			RelationshipSystem.apply_event(player_id, npc_id, "insult", day, true)
			var ang_t: int = ContestantRegistry.get_trait(npc_id, "anger", 50)
			var bucket := "angry" if ang_t >= 58 else ("hurt" if ContestantRegistry.get_trait(npc_id, "empathy", 50) >= 65 else "cold")
			text = _pick(responses.get("insult", {}).get(bucket, []))
			effect_ml = "കോപം വർദ്ധിച്ചു! വിശ്വാസവും സൗഹൃദവും കുറഞ്ഞു!"
			voice_mood = "angry" if bucket != "hurt" else "sad"
		"apologize":
			RelationshipSystem.apply_event(player_id, npc_id, "apologize", day, true)
			accepted = ContestantRegistry.get_trait(npc_id, "empathy", 50) >= 50 or float(rel["anger"]) < 60.0
			var bucket := "accepted" if accepted else "hesitant"
			text = _pick(responses.get("apologize", {}).get(bucket, []))
			effect_ml = "കോപം കുറഞ്ഞു, ബന്ധം മെച്ചപ്പെട്ടു"
			voice_mood = "apology"
		"alliance":
			accepted = RelationshipSystem.form_alliance(player_id, npc_id, day)
			text = _pick(responses.get("alliance", {}).get("accepted" if accepted else "rejected", []))
			effect_ml = "സഖ്യം രൂപീകരിച്ചു! (വിശ്വാസം +12, കൂറ് +16)" if accepted else "ഇപ്പോൾ സഖ്യം നിരസിച്ചു — കൂടുതൽ വിശ്വാസം നേടൂ"
			voice_mood = "alliance" if accepted else "sad"
		"promise":
			RelationshipSystem.make_promise(player_id, npc_id, day)
			var skep: bool = ContestantRegistry.get_trait(npc_id, "trust", 50) < 35
			text = _pick(responses.get("promise", {}).get("skeptical" if skep else "accepted", []))
			effect_ml = "വാക്ക് രേഖപ്പെടുത്തി (വിശ്വാസം +8, കൂറ് +7)"
			voice_mood = "alliance"
		"gossip":
			RelationshipSystem.apply_event(player_id, npc_id, "gossip", day, true)
			var honest_rej: bool = ContestantRegistry.get_trait(npc_id, "honesty", 50) >= 85
			text = _pick(responses.get("gossip", {}).get("honest_reject" if honest_rej else "engaged", []))
			effect_ml = "തന്ത്രപരമായ വിവരം പങ്കുവെച്ചു"
			voice_mood = "gossip"
		"strategy":
			RelationshipSystem.apply_event(player_id, npc_id, "strategy", day, true)
			var open_s: bool = float(rel["trust"]) >= 42.0 or RelationshipSystem.are_allied(player_id, npc_id)
			text = _pick(responses.get("strategy", {}).get("open" if open_s else "guarded", []))
			effect_ml = "നാമനിർദ്ദേശ തന്ത്രം (വിശ്വാസം +4, ബഹുമാനം +4)"
			voice_mood = "alliance" if open_s else "gossip"
		_:
			text = "നമ്മൾ പിന്നീട് വീണ്ടും സംസാരിക്കാം."
			effect_ml = ""

	GameState.adjust_player_need("social", 10.0)
	if interaction_id == "insult":
		GameState.adjust_player_need("stress", 14.0)
	elif interaction_id == "compliment" or interaction_id == "apologize":
		GameState.adjust_player_need("stress", -8.0)

	var vtag: String = _voice_tag_for(npc_id, voice_mood)
	AudioManager.play_voice(vtag, float(ContestantRegistry.get_appearance(npc_id).get("voice_pitch", 1.0)))

	return {
		"speaker_id": npc_id,
		"speaker_ml": ContestantRegistry.get_display_name(npc_id),
		"mood_ml": get_mood_label_ml(npc_id, player_id),
		"text_ml": text,
		"effect_ml": effect_ml,
		"accepted": accepted,
		"voice_tag": vtag
	}

func _voice_tag_for(cid: String, mood: String) -> String:
	var g: String = "f" if ContestantRegistry.get_gender(cid) == "female" else "m"
	var allowed := ["friendly", "happy", "angry", "sad", "alliance", "apology", "gossip"]
	var m: String = mood if allowed.has(mood) else "friendly"
	return "react_%s_%s" % [m, g]
