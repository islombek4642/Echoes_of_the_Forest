extends Node

var _music_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _current_music_id: String = ""
var _base_music_linear: float = 1.0
var _base_sfx_linear: float = 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("Music")
	_ensure_bus("SFX")
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	_music_player.finished.connect(_on_music_finished)
	add_child(_music_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = "SFX"
	add_child(_sfx_player)


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)


func set_music_volume(linear: float) -> void:
	_base_music_linear = clampf(linear, 0.0, 1.0)
	_apply_bus_volume("Music", _base_music_linear)


func set_sfx_volume(linear: float) -> void:
	_base_sfx_linear = clampf(linear, 0.0, 1.0)
	_apply_bus_volume("SFX", _base_sfx_linear)


func _apply_bus_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	if linear <= 0.001:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, linear_to_db(linear))


func apply_mode(mode: String) -> void:
	var factor := 0.35 if mode == "paused" else 1.0
	_apply_bus_volume("Music", _base_music_linear * factor)


func play_sfx(id: String) -> void:
	var path := "res://assets/audio/sfx/%s.wav" % id
	if not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStream
	if stream == null:
		return
	_sfx_player.stream = stream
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
