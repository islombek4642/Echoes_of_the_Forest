extends Node

const SETTINGS_PATH := "user://settings.cfg"

var current_save: Dictionary = SaveRules.new_game()
var settings: Dictionary = {
	"music": 1.0,
	"sfx": 1.0,
	"fullscreen": false,
	"bindings": {},
}


func _ready() -> void:
	load_settings()
	apply_settings()


func write_save(data: Dictionary = current_save, path: String = SaveFiles.DEFAULT_PATH) -> void:
	current_save = data.duplicate(true)
	SaveFiles.write_save(current_save, path)


func read_save(path: String = SaveFiles.DEFAULT_PATH) -> Dictionary:
	return SaveFiles.read_save(path)


func has_valid_save(path: String = SaveFiles.DEFAULT_PATH) -> bool:
	return bool(read_save(path).get("ok", false))


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	settings["music"] = float(cfg.get_value("audio", "music", 1.0))
	settings["sfx"] = float(cfg.get_value("audio", "sfx", 1.0))
	settings["fullscreen"] = bool(cfg.get_value("display", "fullscreen", false))
	var saved_bindings: Variant = cfg.get_value("input", "bindings", {})
	if typeof(saved_bindings) == TYPE_DICTIONARY:
		settings["bindings"] = saved_bindings


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", settings.get("music", 1.0))
	cfg.set_value("audio", "sfx", settings.get("sfx", 1.0))
	cfg.set_value("display", "fullscreen", settings.get("fullscreen", false))
	cfg.set_value("input", "bindings", settings.get("bindings", {}))
	cfg.save(SETTINGS_PATH)


func apply_settings() -> void:
	var am := get_node_or_null("/root/AudioManager") if is_inside_tree() else null
	if am != null:
		am.set_music_volume(float(settings.get("music", 1.0)))
		am.set_sfx_volume(float(settings.get("sfx", 1.0)))
	if DisplayServer.get_name() != "headless":
		var fs := bool(settings.get("fullscreen", false))
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fs else DisplayServer.WINDOW_MODE_WINDOWED)
	var bindings: Dictionary = settings.get("bindings", {})
	for action in bindings.keys():
		var key_str := str(bindings[action])
		if key_str != "" and InputMap.has_action(action):
			_rebind_action(action, key_str)


func _rebind_action(action: String, key_str: String) -> void:
	var keycode := OS.find_keycode_from_string(key_str)
	if keycode == KEY_NONE:
		return
	InputMap.action_erase_events(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	InputMap.action_add_event(action, ev)
