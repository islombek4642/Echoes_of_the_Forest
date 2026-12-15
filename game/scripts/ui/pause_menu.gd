extends Control

@onready var resume_btn: Button = $Panel/VBox/Resume
@onready var reload_btn: Button = $Panel/VBox/ToSavePoint
@onready var settings_btn: Button = $Panel/VBox/Settings
@onready var title_btn: Button = $Panel/VBox/Title
@onready var quit_btn: Button = $Panel/VBox/Quit


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = ModernTheme.build()
	visible = false
	resume_btn.pressed.connect(_on_resume)
	reload_btn.pressed.connect(_on_to_save_point)
	settings_btn.pressed.connect(_on_settings)
	title_btn.pressed.connect(_on_title)
	if quit_btn != null:
		quit_btn.pressed.connect(func() -> void: get_tree().quit())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if find_child("Settings", true, false) != null:
			return
		var gs := get_node_or_null("/root/GameState")
		if gs == null:
			return
		if gs.mode == "playing":
			open_pause()
			get_viewport().set_input_as_handled()
		elif gs.mode == "paused":
			_on_resume()
			get_viewport().set_input_as_handled()


func open_pause() -> void:
	visible = true
	ModernTheme.pop_in(self)
	if resume_btn != null:
		resume_btn.grab_focus()
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.set_mode("paused")


func _on_resume() -> void:
	visible = false
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.set_mode("playing")


func _on_to_save_point() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		var res: Dictionary = sm.read_save()
		if res.get("ok", false):
			sm.current_save = SaveRules.death_snapshot(res["data"])
		else:
			sm.current_save = SaveRules.death_snapshot(sm.current_save)
	visible = false
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.set_mode("playing")
		var room := str(sm.current_save.get("room_id", "g01")) if sm != null else "g01"
		gs.load_room(room)


func _on_settings() -> void:
	var settings_scene: PackedScene = load("res://scenes/main/settings.tscn")
	if settings_scene != null:
		add_child(settings_scene.instantiate())


func _on_title() -> void:
	visible = false
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.set_mode("menu")
	get_tree().call_deferred("change_scene_to_file", "res://scenes/main/title.tscn")
