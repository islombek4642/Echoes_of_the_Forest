extends Node

var _music_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _ambience_player: AudioStreamPlayer
var _current_music_id: String = ""
var _base_music_linear: float = 1.0
var _base_sfx_linear: float = 1.0
var _duck_tween: Tween
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_ensure_bus("Music", "Master")
	_ensure_bus("MusicDuck", "Music")
	_ensure_bus("SFX", "Master")
	_ensure_bus("Ambience", "Master")

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "MusicDuck"
	_music_player.finished.connect(_on_music_finished)
	add_child(_music_player)

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.bus = "Ambience"
	_ambience_player.finished.connect(func() -> void:
		if _ambience_player.stream != null:
			_ambience_player.play()
	)
	add_child(_ambience_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = "SFX"
	_sfx_player.max_polyphony = 6
	add_child(_sfx_player)


func _ensure_bus(bus_name: String, send_to: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, send_to)


func set_music_volume(linear: float) -> void:
	_base_music_linear = clampf(linear, 0.0, 1.0)
	_apply_bus_volume("Music", _base_music_linear)
	_apply_bus_volume("Ambience", _base_music_linear * 0.7)


func set_sfx_volume(linear: float) -> void:
	_base_sfx_linear = clampf(linear, 0.0, 1.0)
	_apply_bus_volume("SFX", _base_sfx_linear)


func _apply_bus_volume(bus_name: String, slider01: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var gain := clampf(slider01, 0.0, 1.0)
	if gain <= 0.001:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_linear(idx, gain * gain)


func apply_mode(mode: String) -> void:
	var factor := 0.55 if mode == "paused" else 1.0
	_apply_bus_volume("Music", _base_music_linear * factor)
	duck_music(mode == "dialogue")


func duck_music(active: bool) -> void:
	var idx := AudioServer.get_bus_index("MusicDuck")
	if idx == -1 or not is_inside_tree():
		return
	if _duck_tween and _duck_tween.is_valid():
		_duck_tween.kill()
	var from_db := AudioServer.get_bus_volume_db(idx)
	var to_db := -10.0 if active else 0.0
	_duck_tween = create_tween()
	_duck_tween.tween_method(func(db: float) -> void:
		AudioServer.set_bus_volume_db(idx, db), from_db, to_db, 0.25)


func play_sfx(id: String, pitch_jitter: float = 0.08) -> void:
	var path := "res://assets/audio/sfx/%s.wav" % id
	if not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStream
	if stream == null:
		return
	_sfx_player.stream = stream
	_sfx_player.pitch_scale = 1.0 + _rng.randf_range(-pitch_jitter, pitch_jitter)
	_sfx_player.play()


func play_music(id: String) -> void:
	if _current_music_id == id and _music_player.playing:
		return
	var path := "res://assets/audio/music/%s.wav" % id
	if not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStream
	if stream == null:
		return
	_current_music_id = id
	_music_player.stream = stream
	_music_player.play()


func _on_music_finished() -> void:
	if _current_music_id != "" and _music_player.stream != null:
		_music_player.play()


func play_ambience(id: String = "ambience_forest") -> void:
	if _ambience_player.playing:
		return
	var path := "res://assets/audio/music/%s.wav" % id
	if not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStream
	if stream != null:
		_ambience_player.stream = stream
		_ambience_player.play()
