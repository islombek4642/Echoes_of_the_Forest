class_name MapView
extends Control

@onready var grid: GridContainer = $Panel/VBox/Grid


static func revealed_count(revealed: Array) -> int:
	return revealed.size()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = ModernTheme.build()
	visible = false
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map"):
		var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
		if not visible and gs != null and gs.mode != "playing":
			return
		visible = not visible
		if visible:
			refresh()
			ModernTheme.pop_in(self)
		get_viewport().set_input_as_handled()


func refresh() -> void:
	if grid == null:
		return
	for child in grid.get_children():
		child.queue_free()
	var wm := get_node_or_null("/root/WorldMap") if is_inside_tree() else null
	var revealed: Array = wm.revealed_rooms() if wm != null else ["g01"]
	var curr: String = wm.current() if wm != null else "g01"
	for id in WorldGraph.ids():
		var cell := ColorRect.new()
		cell.custom_minimum_size = Vector2(22, 14)
		if id == curr:
			cell.color = Color(0.95, 0.85, 0.25, 1.0)
		elif revealed.has(id):
			cell.color = Color(0.35, 0.72, 0.45, 1.0)
		else:
			cell.color = Color(0.15, 0.17, 0.2, 0.45)
		cell.tooltip_text = WorldGraph.display_name(id) if revealed.has(id) else "???"
		grid.add_child(cell)
