extends Node
## v2.0 Context-sensitive colloquial Malayalam dialogue engine with anti-repetition,
## location/day/emotion awareness, 14 interactions & memory-specific callbacks.

const DIALOGUE_PATH: String = "res://data/dialogue/dialogue_ml.json"

var _data: Dictionary = {}
var _line_counter: int = 0
var _last_lines: Dictionary = {} # npc_id -> Array[String] (anti-repetition buffer)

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
	if float(rel["anger"]) >= 55.0: return "കോപം"
	if float(rel["friendship"]) >= 70.0 and float(rel["trust"]) >= 60.0: return "സൗഹൃദം"
	if float(rel["rivalry"]) >= 55.0: return "മത്സരം"
	if float(rel["trust"]) < 32.0: return "സംശയം"
	return RelationshipSystem.get_emotion_ml(cid)

func _pick_unique(npc_id: String, arr: Array) -> String:
	if arr.is_empty():
		return "നമസ്കാരം, എല്ലാം നല്ലതുപോലെ പോകട്ടെ."
	var seen: Array = _last_lines.get(npc_id, [])
	for offset in range(arr.size()):
		var candidate: String = String(arr[(_line_counter + offset) % arr.size()])
		if not seen.has(candidate):
			_line_counter += 1
			seen.append(candidate)
			if seen.size() > 6: seen.remove_at(0)
			_last_lines[npc_id] = seen
			return candidate
	_line_counter += 1
	return String(arr[_line_counter % arr.size()])

func get_greeting(npc_id: String, player_id: String) -> Dictionary:
	var style: String = ContestantRegistry.get_style(npc_id)
	var greetings: Dictionary = _data.get("greetings", {})
	var line: String = _pick_unique(npc_id, greetings.get(style, greetings.get("warm", [])))
	var mem_note: String = ""
	var callbacks: Dictionary = _data.get("memory_callbacks", {})
	if MemorySystem.has_event_about(npc_id, player_id, "betrayed_me"):
		mem_note = String(callbacks.get("betrayed_me", ""))
	elif MemorySystem.has_event_about(npc_id, player_id, "nominated_me"):
		mem_note = String(callbacks.get("nominated_me", ""))
	elif MemorySystem.has_event_about(npc_id, player_id, "insulted_me"):
		mem_note = String(callbacks.get("insulted_me", ""))
	elif RelationshipSystem.are_allied(npc_id, player_id):
		mem_note = String(callbacks.get("alliance_partner", ""))
	elif MemorySystem.has_event_about(npc_id, player_id, "helped_me"):
		mem_note = String(callbacks.get("helped_me", ""))
	var loc_note: String = String(_data.get("location_remarks", {}).get(GameState.current_location_id, ""))
	var full_text: String = line
	if mem_note != "":
		full_text = "%s\n%s" % [mem_note, line]
	elif loc_note != "":
		full_text = "%s %s" % [line, loc_note]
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
	var npc_anim: String = "talk"

	match interaction_id:
		"greet":
			RelationshipSystem.apply_event(player_id, npc_id, "greet", day, false)
			var g := get_greeting(npc_id, player_id)
			text = String(g["text_ml"]); effect_ml = "സൗഹൃദം +2, വിശ്വാസം +1"; voice_mood = "friendly"
		"chat":
			RelationshipSystem.apply_event(player_id, npc_id, "chat", day, true)
			var bucket := "friendly" if float(rel["friendship"]) >= 50.0 else ("hostile" if float(rel["anger"]) >= 50.0 else "neutral")
			text = _pick_unique(npc_id, responses.get("chat", {}).get(bucket, []))
			effect_ml = "സൗഹൃദം +5, വിശ്വാസം +3"
			voice_mood = "laugh" if (bucket == "friendly" and ContestantRegistry.get_style(npc_id) == "humorous") else ("happy" if bucket == "friendly" else "gossip")
			npc_anim = "laugh" if voice_mood == "laugh" else "talk"
		"question":
			RelationshipSystem.apply_event(player_id, npc_id, "question", day, true)
			var bucket := "friendly" if float(rel["friendship"]) >= 50.0 else ("hostile" if float(rel["anger"]) >= 55.0 else "neutral")
			text = _pick_unique(npc_id, responses.get("question", {}).get(bucket, []))
			effect_ml = "ബഹുമാനം +3, സൗഹൃദം +2"; voice_mood = "gossip"
		"compliment":
			RelationshipSystem.apply_event(player_id, npc_id, "compliment", day, true)
			var susp: bool = ContestantRegistry.get_trait(npc_id, "trust", 50) < 35
			var bucket := "guarded" if susp else ("friendly" if float(rel["anger"]) < 45.0 else "neutral")
			text = _pick_unique(npc_id, responses.get("compliment", {}).get(bucket, []))
			effect_ml = "സൗഹൃദം +8, വിശ്വാസം +5, ബഹുമാനം +5" if not susp else "സൗഹൃദം +2, സംശയം കൂടി"
			voice_mood = "happy" if not susp else "gossip"
		"support":
			RelationshipSystem.apply_event(player_id, npc_id, "support", day, true)
			var bucket := "friendly" if float(rel["anger"]) < 50.0 else "neutral"
			text = _pick_unique(npc_id, responses.get("support", {}).get(bucket, []))
			effect_ml = "വലിയ പിന്തുണ! (സൗഹൃദം +11, വിശ്വാസം +11, കൂറ് +10)"
			voice_mood = "support"
		"hug":
			accepted = float(rel["anger"]) < 55.0 and float(rel["friendship"]) >= 36.0
			if accepted:
				RelationshipSystem.apply_event(player_id, npc_id, "hug", day, true)
				AudioManager.play_sfx("hug")
				npc_anim = "hug"
			text = _pick_unique(npc_id, responses.get("hug", {}).get("accepted" if accepted else "rejected", []))
			effect_ml = "ആശ്വാസം! (സൗഹൃദം +11, കോപം -8)" if accepted else "ഇപ്പോൾ അടുപ്പം നിരസിച്ചു."
			voice_mood = "hug" if accepted else "sad"
		"secret":
			var trusted: bool = float(rel["trust"]) >= 42.0
			RelationshipSystem.apply_event(player_id, npc_id, "secret", day, true)
			text = _pick_unique(npc_id, responses.get("secret", {}).get("trusted" if trusted else "guarded", []))
			effect_ml = "രഹസ്യം പങ്കിട്ടു! (വിശ്വാസം +10, കൂറ് +6)"
			voice_mood = "secret"
		"confront":
			RelationshipSystem.apply_event(player_id, npc_id, "confront", day, true)
			var is_ang: bool = ContestantRegistry.get_trait(npc_id, "anger", 50) >= 55
			text = _pick_unique(npc_id, responses.get("confront", {}).get("angry" if is_ang else "honest", []))
			effect_ml = "നേരിട്ടുള്ള ചോദ്യം! (മത്സരം +10, കോപം ഉയർന്നു)"
			voice_mood = "confront"; npc_anim = "argue"
		"insult":
			RelationshipSystem.apply_event(player_id, npc_id, "insult", day, true)
			var ang_t: int = ContestantRegistry.get_trait(npc_id, "anger", 50)
			var is_hurt: bool = ang_t < 58 and ContestantRegistry.get_trait(npc_id, "empathy", 50) >= 65
			var bucket := "angry" if ang_t >= 58 else ("hurt" if is_hurt else "cold")
			text = _pick_unique(npc_id, responses.get("insult", {}).get(bucket, []))
			effect_ml = "കോപം വർദ്ധിച്ചു! വിശ്വാസവും സൗഹൃദവും കുറഞ്ഞു!"
			voice_mood = "cry" if is_hurt else "angry"
			npc_anim = "cry" if is_hurt else "argue"
		"apologize":
			RelationshipSystem.apply_event(player_id, npc_id, "apologize", day, true)
			accepted = ContestantRegistry.get_trait(npc_id, "empathy", 50) >= 50 or float(rel["anger"]) < 60.0
			text = _pick_unique(npc_id, responses.get("apologize", {}).get("accepted" if accepted else "hesitant", []))
			effect_ml = "കോപം കുറഞ്ഞു, ബന്ധം മെച്ചപ്പെട്ടു"; voice_mood = "apology"
		"alliance":
			accepted = RelationshipSystem.form_alliance(player_id, npc_id, day)
			text = _pick_unique(npc_id, responses.get("alliance", {}).get("accepted" if accepted else "rejected", []))
			effect_ml = "സഖ്യം രൂപീകരിച്ചു! (വിശ്വാസം +12, കൂറ് +16)" if accepted else "ഇപ്പോൾ സഖ്യം നിരസിച്ചു — കൂടുതൽ വിശ്വാസം നേടൂ"
			voice_mood = "alliance" if accepted else "sad"
		"promise":
			RelationshipSystem.make_promise(player_id, npc_id, day)
			var skep: bool = ContestantRegistry.get_trait(npc_id, "trust", 50) < 35
			text = _pick_unique(npc_id, responses.get("promise", {}).get("skeptical" if skep else "accepted", []))
			effect_ml = "വാക്ക് രേഖപ്പെടുത്തി (വിശ്വാസം +8, കൂറ് +7)"; voice_mood = "alliance"
		"gossip":
			RelationshipSystem.apply_event(player_id, npc_id, "gossip", day, true)
			var honest_rej: bool = ContestantRegistry.get_trait(npc_id, "honesty", 50) >= 85
			text = _pick_unique(npc_id, responses.get("gossip", {}).get("honest_reject" if honest_rej else "engaged", []))
			effect_ml = "തന്ത്രപരമായ വിവരം പങ്കുവെച്ചു"; voice_mood = "secret"
		"strategy":
			RelationshipSystem.apply_event(player_id, npc_id, "strategy", day, true)
			var open_s: bool = float(rel["trust"]) >= 42.0 or RelationshipSystem.are_allied(player_id, npc_id)
			text = _pick_unique(npc_id, responses.get("strategy", {}).get("open" if open_s else "guarded", []))
			effect_ml = "നാമനിർദ്ദേശ തന്ത്രം (വിശ്വാസം +4, ബഹുമാനം +4)"; voice_mood = "alliance" if open_s else "gossip"
		_:
			text = "നമ്മൾ പിന്നീട് വീണ്ടും സംസാരിക്കാം."

	GameState.adjust_player_need("social", 10.0)
	if interaction_id in ["insult", "confront"]:
		GameState.adjust_player_need("stress", 14.0)
	elif interaction_id in ["compliment", "apologize", "hug", "support"]:
		GameState.adjust_player_need("stress", -10.0)

	var vtag: String = _voice_tag_for(npc_id, voice_mood)
	AudioManager.play_voice(vtag, float(ContestantRegistry.get_appearance(npc_id).get("voice_pitch", 1.0)))

	return {
		"speaker_id": npc_id,
		"speaker_ml": ContestantRegistry.get_display_name(npc_id),
		"mood_ml": get_mood_label_ml(npc_id, player_id),
		"text_ml": text,
		"effect_ml": effect_ml,
		"accepted": accepted,
		"voice_tag": vtag,
		"npc_anim": npc_anim
	}

func _voice_tag_for(cid: String, mood: String) -> String:
	var g: String = "f" if ContestantRegistry.get_gender(cid) == "female" else "m"
	var allowed := ["friendly", "happy", "angry", "sad", "alliance", "apology", "gossip", "laugh", "cry", "hug", "secret", "confront", "support"]
	var m: String = mood if allowed.has(mood) else "friendly"
	return "react_%s_%s" % [m, g]

func to_dict() -> Dictionary:
	return {"last_lines": _last_lines.duplicate(true)}

func from_dict(data: Dictionary) -> void:
	_last_lines = data.get("last_lines", {}).duplicate(true)
