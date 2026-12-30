extends Node
## Central game state, settings, and shared signals for Kannaadi Veedu.

signal location_changed(loc_id: String, loc_name_ml: String)
signal notification_posted(title_ml: String, body_ml: String)
signal player_needs_changed(needs: Dictionary)
signal settings_changed()
signal state_reset()

const PLAYER_ID: String = "c01"
const SAVE_VERSION: int = 1

var player_customization: Dictionary = {
	"name_ml": "ആദർശ്",
	"nickname_ml": "ആദർശ്",
	"gender": "male",
	"age": 27,
	"hometown_ml": "കൊച്ചി",
	"profession_ml": "ഡിസൈനർ",
	"archetype_id": "natural_leader",
	"archetype_ml": "സ്വാഭാവിക നേതാവ്",
	"style": "warm",
	"avatar_id": "arjun_smart",
	"skin_tone": "#C48B62",
	"face_shape": "oval",
	"hair_style": "short_crop",
	"hair_color": "#1A1512",
	"facial_hair": "stubble",
	"build_type": "athletic",
	"height_scale": 1.02,
	"clothing_style": "formal",
	"outfit_tint": "original",
	"trousers_color": "black",
	"primary_color": "#23486E",
	"secondary_color": "#1F242D",
	"accent_color": "#F5B742",
	"strength_ml": "സൗഹൃദം",
	"weakness_ml": "മുൻകോപം",
	"traits": {
		"confidence": 75, "intelligence": 75, "emotional_stability": 70,
		"anger": 40, "empathy": 78, "honesty": 80, "loyalty": 82,
		"competitiveness": 72, "social_intelligence": 78, "patience": 70,
		"trust": 68, "leadership": 76, "strategic_thinking": 72, "risk_tolerance": 64
	},
	"skills": {
		"memory": 74, "intelligence": 75, "strength": 70, "stamina": 72,
		"observation": 75, "communication": 78, "coordination": 74,
		"problem_solving": 74, "strategy": 72
	}
}

var current_location_id: String = "living_room"
var current_location_ml: String = "സ്വീകരണ മുറി"
var season_started: bool = false
var player_evicted: bool = false
var season_winner_id: String = ""
var eliminated_ids: Array[String] = []
var task_wins: Dictionary = {} # contestant_id -> int
var immunity_id: String = "" # optional respect bonus tracking
var active_dialog_open: bool = false
var paused: bool = false

# Player live needs (0..100, higher is better except stress where higher is worse)
var player_needs: Dictionary = {
	"hunger": 82.0,
	"energy": 88.0,
	"hygiene": 90.0,
	"social": 65.0,
	"comfort": 80.0,
	"stress": 18.0
}

# Settings (persisted to user://settings.json)
var settings: Dictionary = {
	"master_volume": 0.85,
	"music_volume": 0.45,
	"voice_volume": 0.95,
	"sfx_volume": 0.75,
	"muted": false,
	"camera_sensitivity": 1.0,
	"graphics_quality": "medium" # low | medium | high
}

const LOCATION_NAMES_ML: Dictionary = {
	"living_room": "സ്വീകരണ മുറി",
	"kitchen": "അടുക്കള",
	"dining": "ഭക്ഷണശാല",
	"bedroom_a": "കിടപ്പുമുറി A",
	"bedroom_b": "കിടപ്പുമുറി B",
	"bathroom": "കുളിമുറി",
	"garden": "പൂന്തോട്ടം",
	"pool": "നീന്തൽക്കുളം",
	"activity_area": "പ്രവർത്തന വേദി",
	"confession_room": "കൺഫെഷൻ മുറി",
	"main_entrance": "പ്രധാന കവാടം",
	"nomination_area": "നാമനിർദ്ദേശ വേദി",
	"elimination_stage": "പുറത്താക്കൽ വേദി"
}

func _ready() -> void:
	print("Kannaadi Veedu v%s starting" % String(ProjectSettings.get_setting("application/config/version", "4.0.0")))
	load_settings()

func reset_new_season() -> void:
	season_started = true
	player_evicted = false
	season_winner_id = ""
	eliminated_ids.clear()
	task_wins.clear()
	immunity_id = ""
	active_dialog_open = false
	paused = false
	current_location_id = "living_room"
	current_location_ml = LOCATION_NAMES_ML["living_room"]
	player_needs = {
		"hunger": 82.0, "energy": 88.0, "hygiene": 90.0,
		"social": 65.0, "comfort": 80.0, "stress": 18.0
	}
	ContestantRegistry.build_season_contestants(player_customization)
	MemorySystem.reset_all()
	RelationshipSystem.reset_all(ContestantRegistry.get_all_ids())
	VotingEngine.reset_history()
	TaskEngine.reset_history()
	SeasonManager.reset_season()
	emit_signal("state_reset")

func get_active_ids() -> Array[String]:
	var result: Array[String] = []
	for cid in ContestantRegistry.get_all_ids():
		if not eliminated_ids.has(cid):
			result.append(cid)
	return result

func is_active(cid: String) -> bool:
	return not eliminated_ids.has(cid) and ContestantRegistry.has_contestant(cid)

func eliminate_contestant(cid: String, day: int, reason_ml: String) -> void:
	if not eliminated_ids.has(cid):
		eliminated_ids.append(cid)
	if cid == PLAYER_ID:
		player_evicted = true
	MemorySystem.broadcast_event(
		get_active_ids(), day,
		"%s (ദിവസം %d) വീട്ടിൽ നിന്ന് പുറത്തായി: %s" % [ContestantRegistry.get_display_name(cid), day, reason_ml],
		cid, -0.15
	)

func add_task_win(cid: String) -> void:
	task_wins[cid] = int(task_wins.get(cid, 0)) + 1

func get_task_wins(cid: String) -> int:
	return int(task_wins.get(cid, 0))

func set_location(loc_id: String) -> void:
	if loc_id == current_location_id:
		return
	current_location_id = loc_id
	current_location_ml = String(LOCATION_NAMES_ML.get(loc_id, "കണ്ണാടി വീട്"))
	emit_signal("location_changed", current_location_id, current_location_ml)

func adjust_player_need(need_key: String, delta: float) -> void:
	var val: float = float(player_needs.get(need_key, 50.0)) + delta
	player_needs[need_key] = clampf(val, 0.0, 100.0)
	emit_signal("player_needs_changed", player_needs)

func post_notification(title_ml: String, body_ml: String) -> void:
	emit_signal("notification_posted", title_ml, body_ml)

func save_settings() -> void:
	var f := FileAccess.open("user://settings.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings, "\t"))
		f.close()
	emit_signal("settings_changed")

func load_settings() -> void:
	if not FileAccess.file_exists("user://settings.json"):
		return
	var f := FileAccess.open("user://settings.json", FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		for k in parsed.keys():
			settings[k] = parsed[k]

func to_dict() -> Dictionary:
	return {
		"player_customization": player_customization.duplicate(true),
		"current_location_id": current_location_id,
		"season_started": season_started,
		"player_evicted": player_evicted,
		"season_winner_id": season_winner_id,
		"eliminated_ids": eliminated_ids.duplicate(),
		"task_wins": task_wins.duplicate(true),
		"immunity_id": immunity_id,
		"player_needs": player_needs.duplicate(true)
	}

func from_dict(data: Dictionary) -> void:
	if data.has("player_customization") and typeof(data["player_customization"]) == TYPE_DICTIONARY:
		player_customization = data["player_customization"].duplicate(true)
	current_location_id = String(data.get("current_location_id", "living_room"))
	current_location_ml = String(LOCATION_NAMES_ML.get(current_location_id, "സ്വീകരണ മുറി"))
	season_started = bool(data.get("season_started", true))
	player_evicted = bool(data.get("player_evicted", false))
	season_winner_id = String(data.get("season_winner_id", ""))
	eliminated_ids.clear()
	for eid in data.get("eliminated_ids", []):
		eliminated_ids.append(String(eid))
	task_wins = data.get("task_wins", {}).duplicate(true)
	immunity_id = String(data.get("immunity_id", ""))
	if data.has("player_needs") and typeof(data["player_needs"]) == TYPE_DICTIONARY:
		player_needs = data["player_needs"].duplicate(true)
