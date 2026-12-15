class_name EndingScreen
extends Control

@onready var summary_label: Label = $Center/VBox/Summary
@onready var to_title_btn: Button = $Center/VBox/ToTitle


static func text_for(ending: String) -> String:
	if ending == "seal":
		return "Yurak muhrlandi. O‘rmon saqlanadi."
	if ending == "release":
		return "Aks-sado erkin. O‘rmon jonlandi."
	return ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	theme = ModernTheme.build()
	var sm := get_node_or_null("/root/SaveManager") if is_inside_tree() else null
	var ending := str(sm.current_save.get("ending", "")) if sm != null else ""
	if summary_label != null:
		summary_label.text = text_for(ending)
	if to_title_btn != null:
		to_title_btn.pressed.connect(_on_to_title)
		to_title_btn.grab_focus()


func _on_to_title() -> void:
	var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
	if gs != null:
		gs.set_mode("menu")
	get_tree().call_deferred("change_scene_to_file", "res://scenes/main/title.tscn")
