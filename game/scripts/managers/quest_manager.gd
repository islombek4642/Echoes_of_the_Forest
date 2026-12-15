extends Node

signal quests_updated(quests: Dictionary)


func notify(event: String, payload: Dictionary) -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm == null:
		return
	var progress: Dictionary = sm.current_save
	var current_quests: Dictionary = progress.get("quests", QuestRules.initial())
	var next_quests: Dictionary = QuestRules.on_event(current_quests, event, payload, progress)
	sm.current_save["quests"] = next_quests
	quests_updated.emit(next_quests)
