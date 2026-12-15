extends Control

@onready var text_label: Label = $Panel/VBox/Text
@onready var choices_box: HBoxContainer = $Panel/VBox/Choices
@onready var close_btn: Button = $Panel/VBox/Close


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	theme = ModernTheme.build()
	visible = false
	if close_btn != null:
		close_btn.pressed.connect(close)


func open_entry(entry_id: String) -> void:
	var raw := FileAccess.get_file_as_string("res://data/dialogue/lines.json")
	var parsed: Variant = JSON.parse_string(raw) if raw != "" else {}
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has(entry_id):
		return
	var entry: Dictionary = parsed[entry_id]
	text_label.text = str(entry.get("text", ""))
	for c in choices_box.get_children():
		c.queue_free()
	var choices: Array = entry.get("choices", [])
	close_btn.visible = choices.is_empty()
	for ch in choices:
		var btn := Button.new()
		btn.text = str(ch.get("label", ""))
		var cid := str(ch.get("id", ""))
		btn.pressed.connect(_on_choice_pressed.bind(cid))
		choices_box.add_child(btn)
	visible = true
	ModernTheme.pop_in(self)
	var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
	if gs != null:
		gs.set_mode("dialogue")


func _on_choice_pressed(choice_id: String) -> void:
	var sm := get_node_or_null("/root/SaveManager") if is_inside_tree() else null
	if sm != null:
		var curr: Variant = sm.current_save.get("ending", null)
		sm.current_save["ending"] = EndingRules.choose(curr, choice_id)
		var qm := get_node_or_null("/root/QuestManager")
		if qm != null:
			qm.notify("ending_chosen", {"ending": sm.current_save["ending"]})
		sm.write_save(sm.current_save)
	close()


func close() -> void:
	visible = false
	var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
	if gs != null:
		gs.set_mode("playing")
