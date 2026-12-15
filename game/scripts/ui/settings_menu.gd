extends Control

@onready var music_slider: HSlider = $Panel/VBox/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $Panel/VBox/SfxRow/SfxSlider
@onready var fullscreen_check: CheckBox = $Panel/VBox/FullscreenCheck
@onready var bindings_box: VBoxContainer = $Panel/VBox/BindingsBox
@onready var feedback_label: Label = $Panel/VBox/FeedbackLabel
@onready var back_btn: Button = $Panel/VBox/Back

var _listening_action: String = ""
var _binding_buttons: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	theme = ModernTheme.build()
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		music_slider.value = float(sm.settings.get("music", 1.0))
		sfx_slider.value = float(sm.settings.get("sfx", 1.0))
		fullscreen_check.button_pressed = bool(sm.settings.get("fullscreen", false))

	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	back_btn.pressed.connect(_on_back_pressed)

	_build_binding_rows()


const ACTION_LABELS := {
	"jump": "Sakrash",
	"attack": "Hujum",
	"dash": "Dash",
	"special": "Maxsus hujum",
	"interact": "Muloqot / eshik",
	"map": "Xarita",
	"quests": "Questlar",
	"pause": "Pauza",
}


func _build_binding_rows() -> void:
	for action in ["jump", "attack", "dash", "special", "interact", "map", "quests", "pause"]:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = str(ACTION_LABELS.get(action, action))
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var btn := Button.new()
		btn.text = _action_key_label(action)
		btn.pressed.connect(_on_rebind_pressed.bind(action))
		row.add_child(lbl)
		row.add_child(btn)
		bindings_box.add_child(row)
		_binding_buttons[action] = btn


func _action_key_label(action: String) -> String:
	var sm := get_node_or_null("/root/SaveManager")
	var bindings: Dictionary = sm.settings.get("bindings", {}) if sm != null else {}
	if bindings.has(action):
		return str(bindings[action])
	var events := InputMap.action_get_events(action)
	if events.size() > 0 and events[0] is InputEventKey:
		return OS.get_keycode_string((events[0] as InputEventKey).physical_keycode)
	return "?"


func _on_rebind_pressed(action: String) -> void:
	_listening_action = action
	feedback_label.text = "Yangi tugmani bosing: " + action


func _unhandled_key_input(event: InputEvent) -> void:
	if _listening_action == "":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key_name := OS.get_keycode_string((event as InputEventKey).physical_keycode)
		var current_bindings: Dictionary = {}
		for act in _binding_buttons.keys():
			current_bindings[act] = _action_key_label(act)
		if InputBindings.conflict(current_bindings, _listening_action, key_name):
			feedback_label.text = "Bu tugma band: " + key_name
			_listening_action = ""
			get_viewport().set_input_as_handled()
			return
		var sm := get_node_or_null("/root/SaveManager")
		if sm != null:
			var bindings: Dictionary = sm.settings.get("bindings", {})
			bindings[_listening_action] = key_name
			sm.settings["bindings"] = bindings
			sm.apply_settings()
			sm.save_settings()
		(_binding_buttons[_listening_action] as Button).text = key_name
		feedback_label.text = "Saqlandi: " + key_name
		_listening_action = ""
		get_viewport().set_input_as_handled()


func _on_music_changed(val: float) -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.settings["music"] = val
		sm.save_settings()
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.set_music_volume(val)


func _on_sfx_changed(val: float) -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.settings["sfx"] = val
		sm.save_settings()
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.set_sfx_volume(val)


func _on_fullscreen_toggled(pressed: bool) -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.settings["fullscreen"] = pressed
		sm.apply_settings()
		sm.save_settings()


func _on_back_pressed() -> void:
	queue_free()
