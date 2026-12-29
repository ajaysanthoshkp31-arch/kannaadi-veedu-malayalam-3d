class_name NPCBehaviorEngine
extends RefCounted
## v2.0 Deterministic Utility AI with 14 real-life activities driven by personality, emotions, needs & schedule.

static func choose_activity(cid: String, needs: Dictionary, day: int, hour: int) -> Dictionary:
	var intro: float = 100.0 - float(ContestantRegistry.get_trait(cid, "confidence", 50))
	var comp: float = float(ContestantRegistry.get_trait(cid, "competitiveness", 50))
	var strat: float = float(ContestantRegistry.get_trait(cid, "strategic_thinking", 50))
	var emp: float = float(ContestantRegistry.get_trait(cid, "empathy", 50))
	var ang: float = float(ContestantRegistry.get_trait(cid, "anger", 50))
	var emotion: String = RelationshipSystem.get_emotion(cid)
	var hunger_need: float = 100.0 - float(needs.get("hunger", 70.0))
	var energy_need: float = 100.0 - float(needs.get("energy", 75.0))
	var hygiene_need: float = 100.0 - float(needs.get("hygiene", 80.0))
	var social_need: float = 100.0 - float(needs.get("social", 60.0))
	var stress: float = float(needs.get("stress", 20.0))

	var slot_hash: int = abs(cid.hash() + hour * 13 + day * 31) % 24
	var scores: Dictionary = {
		"eat": hunger_need * 1.15 + (14.0 if hour in [8, 13, 20] else 0.0),
		"cook": (22.0 if hour in [7, 12, 19] and emp >= 68.0 else 6.0),
		"drink": (18.0 if slot_hash == 3 else 4.0) + hunger_need * 0.25,
		"clean": (26.0 if hour == 9 and slot_hash % 4 == 0 else 8.0),
		"sleep": energy_need * 1.10 + (34.0 if hour >= 22 or hour <= 6 else 0.0),
		"shower": hygiene_need * 0.95 + (12.0 if hour == 7 or hour == 18 else 0.0),
		"socialize": social_need * 0.85 + emp * 0.30 + (18.0 if slot_hash < 6 else 0.0),
		"exercise": comp * 0.65 + (24.0 if day in [3, 6, 8, 9] and hour >= 10 and hour <= 15 else 0.0) + (10.0 if slot_hash in [6, 7] else 0.0),
		"strategize": strat * 0.65 + (26.0 if day in [4, 7, 9] else 0.0) + (10.0 if slot_hash in [9, 10, 11] else 0.0),
		"relax": stress * 0.80 + intro * 0.48 + (16.0 if slot_hash >= 12 and slot_hash < 17 else 0.0),
		"pool_hangout": (38.0 if hour in [15, 16, 17] and slot_hash >= 16 else 12.0),
		"cry": (56.0 if emotion in ["hurt", "sad"] and emp >= 62.0 else 0.0),
		"argue": (48.0 if emotion == "angry" and ang >= 60.0 else 0.0),
		"walk": 18.0 if slot_hash in [18, 19] else 6.0
	}

	var best_act: String = "socialize"
	var best_sc: float = -1.0
	for k in scores.keys():
		var sc: float = float(scores[k])
		if sc > best_sc: best_sc = sc; best_act = String(k)

	var room: String = "living_room"; var anim: String = "idle"
	match best_act:
		"eat": room = "dining" if (slot_hash % 2 == 0) else "kitchen"; anim = "eat"
		"cook": room = "kitchen"; anim = "clean"
		"drink": room = "kitchen"; anim = "drink"
		"clean": room = "living_room" if (slot_hash % 2 == 0) else "kitchen"; anim = "clean"
		"sleep": room = "bedroom_a" if (slot_hash % 2 == 0) else "bedroom_b"; anim = "sleep"
		"shower": room = "bathroom"; anim = "idle"
		"exercise": room = "activity_area"; anim = "exercise"
		"strategize": room = "confession_room" if (slot_hash % 4 == 0) else ("nomination_area" if day in [4, 7, 9] else "living_room"); anim = "talk"
		"relax": room = "garden"; anim = "sit"
		"pool_hangout": room = "pool"; anim = "idle"
		"cry": room = "bedroom_a" if (slot_hash % 2 == 0) else "garden"; anim = "cry"
		"argue": room = "living_room"; anim = "argue"
		"walk": room = "garden" if (slot_hash % 2 == 0) else "main_entrance"; anim = "walk"
		_: room = "living_room" if (slot_hash % 3 != 0) else "garden"; anim = "talk"
	return {"activity": best_act, "room": room, "anim": anim}
