extends Node
## Registry holding all 10 unique contestants (slot c01 customized for the player).

const DATA_PATH: String = "res://data/contestants/contestants.json"

var _base_profiles: Array[Dictionary] = []
var _contestants: Dictionary = {} # id -> Dictionary
var _ordered_ids: Array[String] = []

func _ready() -> void:
	_load_base_profiles()
	build_season_contestants(GameState.player_customization)

func _load_base_profiles() -> void:
	_base_profiles.clear()
	if not FileAccess.file_exists(DATA_PATH):
		push_error("Contestant data missing: " + DATA_PATH)
		return
	var f := FileAccess.open(DATA_PATH, FileAccess.READ)
	if not f:
		push_error("Failed to open contestant data: " + DATA_PATH)
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("contestants"):
		push_error("Invalid contestant JSON schema.")
		return
	for item in parsed["contestants"]:
		if typeof(item) == TYPE_DICTIONARY:
			_base_profiles.append(item)

func build_season_contestants(player_custom: Dictionary) -> void:
	_contestants.clear()
	_ordered_ids.clear()
	for base in _base_profiles:
		var prof: Dictionary = base.duplicate(true)
		var cid: String = String(prof["id"])
		if cid == GameState.PLAYER_ID and not player_custom.is_empty():
			prof["name_ml"] = String(player_custom.get("name_ml", prof["name_ml"]))
			prof["nickname_ml"] = String(player_custom.get("nickname_ml", prof["name_ml"]))
			prof["gender"] = String(player_custom.get("gender", prof["gender"]))
			prof["age"] = int(player_custom.get("age", prof["age"]))
			prof["hometown_ml"] = String(player_custom.get("hometown_ml", prof["hometown_ml"]))
			prof["profession_ml"] = String(player_custom.get("profession_ml", prof["profession_ml"]))
			prof["archetype_id"] = String(player_custom.get("archetype_id", prof["archetype_id"]))
			prof["archetype_ml"] = String(player_custom.get("archetype_ml", prof["archetype_ml"]))
			prof["style"] = String(player_custom.get("style", prof["style"]))
			prof["is_player"] = true
			if player_custom.has("traits"):
				prof["traits"] = player_custom["traits"].duplicate(true)
			if player_custom.has("skills"):
				prof["skills"] = player_custom["skills"].duplicate(true)
			var app: Dictionary = prof["appearance"].duplicate(true)
			for k in ["avatar_id", "outfit_tint", "trousers_color", "skin_tone", "face_shape", "hair_style", "hair_color", "facial_hair", "build_type", "height_scale", "clothing_style", "primary_color", "secondary_color", "accent_color"]:
				if player_custom.has(k):
					app[k] = player_custom[k]
			prof["appearance"] = app
		else:
			prof["is_player"] = (cid == GameState.PLAYER_ID)
		_contestants[cid] = prof
		_ordered_ids.append(cid)

func get_all_ids() -> Array[String]:
	return _ordered_ids.duplicate()

func get_all_contestants() -> Array[Dictionary]:
	var arr: Array[Dictionary] = []
	for cid in _ordered_ids:
		arr.append(_contestants[cid])
	return arr

func has_contestant(cid: String) -> bool:
	return _contestants.has(cid)

func get_contestant(cid: String) -> Dictionary:
	return _contestants.get(cid, {})

func get_display_name(cid: String) -> String:
	if not _contestants.has(cid):
		return "അജ്ഞാതൻ"
	return String(_contestants[cid].get("name_ml", cid))

func get_nickname(cid: String) -> String:
	if not _contestants.has(cid):
		return "അജ്ഞാതൻ"
	return String(_contestants[cid].get("nickname_ml", get_display_name(cid)))

func get_trait(cid: String, trait_name: String, default_val: int = 50) -> int:
	if not _contestants.has(cid):
		return default_val
	return int(_contestants[cid].get("traits", {}).get(trait_name, default_val))

func get_skill(cid: String, skill_name: String, default_val: int = 50) -> int:
	if not _contestants.has(cid):
		return default_val
	return int(_contestants[cid].get("skills", {}).get(skill_name, default_val))

func get_appearance(cid: String) -> Dictionary:
	if not _contestants.has(cid):
		return {}
	return _contestants[cid].get("appearance", {})

func get_gender(cid: String) -> String:
	if not _contestants.has(cid):
		return "male"
	return String(_contestants[cid].get("gender", "male"))

func get_style(cid: String) -> String:
	if not _contestants.has(cid):
		return "warm"
	return String(_contestants[cid].get("style", "warm"))

func to_dict() -> Dictionary:
	return {
		"ordered_ids": _ordered_ids.duplicate(),
		"contestants": _contestants.duplicate(true)
	}

func from_dict(data: Dictionary) -> void:
	if not data.has("contestants") or typeof(data["contestants"]) != TYPE_DICTIONARY:
		return
	_contestants = data["contestants"].duplicate(true)
	_ordered_ids.clear()
	for cid in data.get("ordered_ids", _contestants.keys()):
		_ordered_ids.append(String(cid))
