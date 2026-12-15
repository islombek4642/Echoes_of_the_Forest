extends Node

signal mode_changed(new_mode: String)
signal hint_requested(text: String)

var mode: String = "menu"
var last_hint: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func set_mode(new_mode: String) -> void:
	mode = new_mode
	var tree := get_tree()
	if tree != null:
		tree.paused = GameFlow.pauses_simulation(new_mode)
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.apply_mode(new_mode)
	mode_changed.emit(new_mode)


func show_hint(text: String) -> void:
	last_hint = text
	hint_requested.emit(text)


func start_new_game() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.current_save = SaveRules.new_game()
		sm.write_save(sm.current_save)
	var wm := get_node_or_null("/root/WorldMap")
	if wm != null:
		wm.reveal("g01")
	set_mode("playing")
	load_room("g01")


func continue_game() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm == null:
		return
	var res: Dictionary = sm.read_save()
	if not res.get("ok", false):
		return
	sm.current_save = res["data"]
	var target: String = SaveRules.continue_target(sm.current_save)
	if target == "ending":
		set_mode("ending")
		get_tree().call_deferred("change_scene_to_file", "res://scenes/main/ending.tscn")
	else:
		set_mode("playing")
		load_room(target)


func load_room(room_id: String) -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.current_save["room_id"] = room_id
	var wm := get_node_or_null("/root/WorldMap")
	if wm != null:
		wm.reveal(room_id)
	var qm := get_node_or_null("/root/QuestManager")
	if qm != null:
		qm.notify("enter_room", {"room_id": room_id})
	var room_path := "res://scenes/rooms/%s.tscn" % room_id
	if ResourceLoader.exists(room_path) and get_tree() != null:
		get_tree().call_deferred("change_scene_to_file", room_path)
