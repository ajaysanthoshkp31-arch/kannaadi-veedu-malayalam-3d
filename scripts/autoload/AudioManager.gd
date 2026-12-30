extends Node
## v2.0 Offline-first audio manager with Master/Music/Voice/SFX buses & smooth Music Ducking under voice!

var _music_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0
var _current_music: String = ""
var _sfx_cache: Dictionary = {}
var _voice_cache: Dictionary = {}
var _duck_db: float = 0.0

func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = &"Music"
	add_child(_music_player)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.bus = &"Voice"
	add_child(_voice_player)

	for i in range(4):
		var sp := AudioStreamPlayer.new()
		sp.bus = &"SFX"
		add_child(sp)
		_sfx_players.append(sp)

	apply_audio_settings()
	GameState.settings_changed.connect(apply_audio_settings)

func _exit_tree() -> void:
	if _music_player:
		_music_player.stop()
		_music_player.stream = null
	if _voice_player:
		_voice_player.stop()
		_voice_player.stream = null
	for sp in _sfx_players:
		if sp:
			sp.stop()
			sp.stream = null
	_sfx_cache.clear()
	_voice_cache.clear()

func _process(delta: float) -> void:
	# Smooth automatic music ducking (-9 dB) whenever Malayalam voice is playing!
	var target_duck: float = -9.0 if _voice_player.playing else 0.0
	if not is_equal_approx(_duck_db, target_duck):
		_duck_db = lerpf(_duck_db, target_duck, 1.0 - exp(-8.0 * delta))
		_music_player.volume_db = _duck_db

func get_voice_energy() -> float:
	if _voice_player == null or not _voice_player.playing:
		return 0.0
	var idx: int = AudioServer.get_bus_index("Voice")
	if idx < 0:
		return 0.0
	var peak_db: float = maxf(
		AudioServer.get_bus_peak_volume_left_db(idx, 0),
		AudioServer.get_bus_peak_volume_right_db(idx, 0)
	)
	if peak_db <= -60.0:
		return 0.0
	return clampf(db_to_linear(peak_db) * 1.9, 0.0, 1.0)

func apply_audio_settings() -> void:
	var muted: bool = bool(GameState.settings.get("muted", false))
	_set_bus_vol("Master", float(GameState.settings.get("master_volume", 0.85)), muted)
	_set_bus_vol("Music", float(GameState.settings.get("music_volume", 0.45)), muted)
	_set_bus_vol("Voice", float(GameState.settings.get("voice_volume", 0.95)), muted)
	_set_bus_vol("SFX", float(GameState.settings.get("sfx_volume", 0.75)), muted)

func _set_bus_vol(bus_name: String, linear: float, muted: bool) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	AudioServer.set_bus_mute(idx, muted or linear <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(0.001, linear)))

func play_music(track_name: String) -> void:
	if _current_music == track_name and _music_player.playing:
		return
	var path: String = "res://assets/audio/music/%s.ogg" % track_name
	if not ResourceLoader.exists(path):
		return
	var stream = load(path)
	if stream == null:
		return
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	_music_player.stream = stream
	_music_player.play()
	_current_music = track_name

func stop_music() -> void:
	_music_player.stop()
	_current_music = ""

func play_sfx(sfx_name: String, pitch_scale: float = 1.0) -> void:
	if not _sfx_cache.has(sfx_name):
		var path: String = "res://assets/audio/sfx/%s.wav" % sfx_name
		if ResourceLoader.exists(path):
			_sfx_cache[sfx_name] = load(path)
		else:
			return
	var stream = _sfx_cache[sfx_name]
	if stream == null:
		return
	var p: AudioStreamPlayer = _sfx_players[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_players.size()
	p.stream = stream
	p.pitch_scale = pitch_scale
	p.play()

func play_voice(voice_name: String, pitch_scale: float = 1.0) -> void:
	if not _voice_cache.has(voice_name):
		var path: String = "res://assets/audio/voice/%s.ogg" % voice_name
		if ResourceLoader.exists(path):
			_voice_cache[voice_name] = load(path)
		else:
			return
	var stream = _voice_cache[voice_name]
	if stream == null:
		return
	_voice_player.stop()
	_voice_player.stream = stream
	_voice_player.pitch_scale = clampf(pitch_scale, 0.72, 1.38)
	_voice_player.play()

func is_voice_playing() -> bool:
	return _voice_player.playing
