extends Control

@onready var list_label: Label = $Panel/VBox/List


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = ModernTheme.build()
	visible = false
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quests"):
		var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
		if not visible and gs != null and gs.mode != "playing":
			return
		visible = not visible
		if visible:
			refresh()
			ModernTheme.pop_in(self)
		get_viewport().set_input_as_handled()


func refresh() -> void:
	if list_label == null or not is_inside_tree():
		return
	var sm := get_node_or_null("/root/SaveManager")
	var quests: Dictionary = sm.current_save.get("quests", QuestRules.initial()) if sm != null else QuestRules.initial()
	var active := QuestRules.active_id(quests)
	var lines: Array[String] = []
	if active != "":
		lines.append("Faol: " + str(QuestRules.QUEST_TITLES.get(active, active)))
	for qid in QuestRules.QUEST_ORDER:
		if quests.get(qid, "locked") == "done":
			lines.append("[x] " + str(QuestRules.QUEST_TITLES.get(qid, qid)))
	list_label.text = "\n".join(lines)
