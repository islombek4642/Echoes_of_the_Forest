extends Control

@onready var new_game_btn: Button = $Center/VBox/NewGame
@onready var continue_btn: Button = $Center/VBox/Continue
@onready var settings_btn: Button = $Center/VBox/Settings
@onready var quit_btn: Button = $Center/VBox/Quit
@onready var confirm_panel: PanelContainer = $ConfirmPanel
@onready var confirm_label: Label = $ConfirmPanel/VBox/Message
@onready var confirm_yes: Button = $ConfirmPanel/VBox/Buttons/Yes
@onready var confirm_no: Button = $ConfirmPanel/VBox/Buttons/No
@onready var status_label: Label = $Center/VBox/StatusLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.set_mode("menu")
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_music("music_grove")

	new_game_btn.pressed.connect(_on_new_game_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	confirm_yes.pressed.connect(_on_confirm_yes)
	confirm_no.pressed.connect(_on_confirm_no)
	confirm_panel.visible = false

	_refresh_save_state()


func _refresh_save_state() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	var res: Dictionary = sm.read_save() if sm != null else SaveFiles.read_save()
	var ok := bool(res.get("ok", false))
	continue_btn.disabled = not ok
	if not ok and FileAccess.file_exists(SaveFiles.DEFAULT_PATH):
		status_label.text = str(res.get("error", "Saqlash fayli buzuq")) + " (.bak nusxa saqlandi)"
	else:
		status_label.text = ""


func _on_new_game_pressed() -> void:
	var save_exists := FileAccess.file_exists(SaveFiles.DEFAULT_PATH)
	if NewGameRules.needs_confirm(save_exists) and not NewGameRules.may_replace(save_exists, false):
		confirm_label.text = "Saqlangan o‘yin almashtirilsinmi?"
		confirm_panel.visible = true
		return
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.start_new_game()


func _on_confirm_yes() -> void:
	confirm_panel.visible = false
	if NewGameRules.may_replace(true, true):
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			gs.start_new_game()


func _on_confirm_no() -> void:
	confirm_panel.visible = false


func _on_continue_pressed() -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.continue_game()


func _on_settings_pressed() -> void:
	var settings_scene: PackedScene = load("res://scenes/main/settings.tscn")
	if settings_scene != null:
		add_child(settings_scene.instantiate())


func _on_quit_pressed() -> void:
	get_tree().quit()
