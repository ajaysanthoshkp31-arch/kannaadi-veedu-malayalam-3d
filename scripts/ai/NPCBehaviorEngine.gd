class_name NPCBehaviorEngine
extends RefCounted
## v4.1 Normalized Utility AI (0..1 response curves + positive-only inertia hysteresis)
## for 14 real-life activities driven by personality, emotions, needs & schedule.

const INERTIA_BONUS: float = 0.08

static func score_activities(cid: String, needs: Dictionary, day: int, hour: int, current_activity: String = "") -> Dictionary:
	var intro: float = clampf((100.0 - float(ContestantRegistry.get_trait(cid, "confidence", 50))) / 100.0, 0.0, 1.0)
	var comp: float = clampf(float(ContestantRegistry.get_trait(cid, "competitiveness", 50)) / 100.0, 0.0, 1.0)
	var strat: float = clampf(float(ContestantRegistry.get_trait(cid, "strategic_thinking", 50)) / 100.0, 0.0, 1.0)
	var emp: float = clampf(float(ContestantRegistry.get_trait(cid, "empathy", 50)) / 100.0, 0.0, 1.0)
	var ang: float = clampf(float(ContestantRegistry.get_trait(cid, "anger", 50)) / 100.0, 0.0, 1.0)
	var emotion: String = RelationshipSystem.get_emotion(cid)
	var hunger_need: float = clampf((100.0 - float(needs.get("hunger", 70.0))) / 100.0, 0.0, 1.0)
	var energy_need: float = clampf((100.0 - float(needs.get("energy", 75.0))) / 100.0, 0.0, 1.0)
	var hygiene_need: float = clampf((100.0 - float(needs.get("hygiene", 80.0))) / 100.0, 0.0, 1.0)
	var social_need: float = clampf((100.0 - float(needs.get("social", 60.0))) / 100.0, 0.0, 1.0)
	var stress: float = clampf(float(needs.get("stress", 20.0)) / 100.0, 0.0, 1.0)

	var slot_hash: int = abs(cid.hash() + hour * 13 + day * 31) % 24
	var raw_scores: Dictionary = {
		"eat": clampf(hunger_need * 1.15 + (0.14 if hour in [8, 13, 20] else 0.0), 0.0, 1.0),
		"cook": clampf(0.22 if hour in [7, 12, 19] and emp >= 0.68 else 0.06, 0.0, 1.0),
		"drink": clampf((0.18 if slot_hash == 3 else 0.04) + hunger_need * 0.25, 0.0, 1.0),
		"clean": clampf(0.26 if hour == 9 and slot_hash % 4 == 0 else 0.08, 0.0, 1.0),
		"sleep": clampf(energy_need * 1.10 + (0.34 if hour >= 22 or hour <= 6 else 0.0), 0.0, 1.0),
		"shower": clampf(hygiene_need * 0.95 + (0.12 if hour == 7 or hour == 18 else 0.0), 0.0, 1.0),
		"socialize": clampf(social_need * 0.85 + emp * 0.30 + (0.18 if slot_hash < 6 else 0.0), 0.0, 1.0),
		"exercise": clampf(comp * 0.65 + (0.24 if day in [3, 6, 8, 9] and hour >= 10 and hour <= 15 else 0.0) + (0.10 if slot_hash in [6, 7] else 0.0), 0.0, 1.0),
		"strategize": clampf(strat * 0.65 + (0.26 if day in [4, 7, 9] else 0.0) + (0.10 if slot_hash in [9, 10, 11] else 0.0), 0.0, 1.0),
		"relax": clampf(stress * 0.80 + intro * 0.48 + (0.16 if slot_hash >= 12 and slot_hash < 17 else 0.0), 0.0, 1.0),
		"pool_hangout": clampf(0.38 if hour in [15, 16, 17] and slot_hash >= 16 else 0.12, 0.0, 1.0),
		"cry": 0.56 if emotion in ["hurt", "sad"] and emp >= 0.62 else 0.0,
		"argue": 0.48 if emotion == "angry" and ang >= 0.60 else 0.0,
		"walk": 0.18 if slot_hash in [18, 19] else 0.06
	}

	# Positive-only inertia hysteresis (ai-behavior-trees-utility-ai): never revives vetoed (0.0) actions.
	if current_activity != "" and raw_scores.has(current_activity):
		var cur_raw: float = float(raw_scores[current_activity])
		if cur_raw > 0.0:
			raw_scores[current_activity] = clampf(cur_raw + INERTIA_BONUS, 0.0, 1.0)
	return raw_scores

static func choose_activity(cid: String, needs: Dictionary, day: int, hour: int, current_activity: String = "") -> Dictionary:
	var slot_hash: int = abs(cid.hash() + hour * 13 + day * 31) % 24
	var scores: Dictionary = score_activities(cid, needs, day, hour, current_activity)

	var best_act: String = "socialize"
	var best_sc: float = -1.0
	for k in scores.keys():
		var sc: float = float(scores[k])
		if sc > best_sc:
			best_sc = sc
			best_act = String(k)

	var room: String = "living_room"
	var anim: String = "idle"
	match best_act:
		"eat": room = "dining" if (slot_hash % 2 == 0) else "kitchen"; anim = "eat"
		"cook": room = "kitchen"; anim = "cook"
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
	return {"activity": best_act, "room": room, "anim": anim, "score": best_sc}
