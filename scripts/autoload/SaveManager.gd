extends Node
## v2.0 Crash-safe atomic versioned Save/Load manager with v1->v2 migration & .bak recovery.

const SAVE_VERSION: int = 2
const SAVE_DIR: String = "user://saves"
const AUTOSAVE_SLOT: String = "auto"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))

func _slot_path(slot: String) -> String:
	return "%s/save_%s.json" % [SAVE_DIR, slot]

func has_save(slot: String = "slot1") -> bool:
	return FileAccess.file_exists(_slot_path(slot)) or FileAccess.file_exists(_slot_path(slot) + ".bak")

func save_game(slot: String = "slot1") -> Error:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
	var payload: Dictionary = {
		"version": SAVE_VERSION,
		"timestamp": Time.get_datetime_string_from_system(),
		"game_state": GameState.to_dict(),
		"contestants": ContestantRegistry.to_dict(),
		"memory": MemorySystem.to_dict(),
		"relationships": RelationshipSystem.to_dict(),
		"dialogue": DialogueEngine.to_dict(),
		"season": SeasonManager.to_dict(),
		"voting": VotingEngine.to_dict(),
		"tasks": TaskEngine.to_dict()
	}
	var json_str: String = JSON.stringify(payload, "\t")
	var path: String = _slot_path(slot)
	var tmp_path: String = path + ".tmp"
	var bak_path: String = path + ".bak"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null: return FileAccess.get_open_error()
	f.store_string(json_str); f.flush(); f.close()
	var abs_p: String = ProjectSettings.globalize_path(path)
	var abs_t: String = ProjectSettings.globalize_path(tmp_path)
	var abs_b: String = ProjectSettings.globalize_path(bak_path)
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(abs_p, abs_b)
	return DirAccess.rename_absolute(abs_t, abs_p)

func autosave() -> Error:
	return save_game(AUTOSAVE_SLOT)

func load_game(slot: String = "slot1") -> bool:
	var path: String = _slot_path(slot)
	var bak_path: String = path + ".bak"
	var data: Dictionary = _read_and_validate(path)
	if data.is_empty() and FileAccess.file_exists(bak_path):
		push_warning("Primary save corrupted; attempting backup recovery for slot: " + slot)
		data = _read_and_validate(bak_path)
	if data.is_empty(): return false
	# Automatic v1 -> v2 migration (fills missing v2 keys cleanly)
	if int(data.get("version", 1)) == 1:
		data = _migrate_v1_to_v2(data)
	GameState.from_dict(data.get("game_state", {}))
	ContestantRegistry.from_dict(data.get("contestants", {}))
	MemorySystem.from_dict(data.get("memory", {}))
	RelationshipSystem.from_dict(data.get("relationships", {}))
	DialogueEngine.from_dict(data.get("dialogue", {}))
	SeasonManager.from_dict(data.get("season", {}))
	VotingEngine.from_dict(data.get("voting", {}))
	TaskEngine.from_dict(data.get("tasks", {}))
	return true

func _migrate_v1_to_v2(data: Dictionary) -> Dictionary:
	var m: Dictionary = data.duplicate(true)
	m["version"] = 2
	if not m.has("dialogue"): m["dialogue"] = {"last_lines": {}}
	if not m.get("relationships", {}).has("emotions"): m["relationships"]["emotions"] = {}
	if not m.get("season", {}).has("house_feed"): m["season"]["house_feed"] = []
	return m

func _read_and_validate(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if not f: return {}
	var raw: String = f.get_as_text(); f.close()
	var json := JSON.new()
	if json.parse(raw) != OK: return {}
	var parsed = json.data
	if typeof(parsed) != TYPE_DICTIONARY: return {}
	var ver: int = int(parsed.get("version", -1))
	if ver < 1 or ver > SAVE_VERSION: return {}
	if not parsed.has("game_state") or not parsed.has("contestants") or not parsed.has("memory"): return {}
	return parsed

func get_slot_summary_ml(slot: String = "slot1") -> String:
	var data: Dictionary = _read_and_validate(_slot_path(slot))
	if data.is_empty(): data = _read_and_validate(_slot_path(slot) + ".bak")
	if data.is_empty(): return "ശൂന്യം"
	var day: int = int(data.get("season", {}).get("current_day", 1))
	var pname: String = String(data.get("game_state", {}).get("player_customization", {}).get("name_ml", "കളിക്കാരൻ"))
	var elim_cnt: int = data.get("game_state", {}).get("eliminated_ids", []).size()
	return "%s • ദിവസം %d • ബാക്കി %d പേർ (v%d)" % [pname, day, maxi(0, ContestantRegistry.get_all_ids().size() - elim_cnt), int(data.get("version", 1))]

func delete_save(slot: String) -> void:
	var abs_p: String = ProjectSettings.globalize_path(_slot_path(slot))
	var abs_b: String = abs_p + ".bak"
	if FileAccess.file_exists(_slot_path(slot)): DirAccess.remove_absolute(abs_p)
	if FileAccess.file_exists(_slot_path(slot) + ".bak"): DirAccess.remove_absolute(abs_b)
