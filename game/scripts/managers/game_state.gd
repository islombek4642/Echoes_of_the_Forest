extends Node

signal mode_changed(new_mode: String)
signal hint_requested(text: String)

var mode: String = "menu"
var last_hint: String = ""

var _hit_stop_until: int = 0
var _hit_stop_prev: float = 1.0
var _fade_rect: ColorRect = null
var _transitioning: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 100
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.03, 0.05, 0.04, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade_rect)
	add_child(layer)


func _process(_delta: float) -> void:
	if _hit_stop_until > 0 and Time.get_ticks_usec() >= _hit_stop_until:
		Engine.time_scale = _hit_stop_prev
		_hit_stop_until = 0


func hit_stop(duration: float = 0.045, slow: float = 0.06) -> void:
	if duration <= 0.0 or not is_inside_tree():
		return
	if _hit_stop_until == 0:
		_hit_stop_prev = Engine.time_scale
	_hit_stop_until = maxi(_hit_stop_until, Time.get_ticks_usec() + ceili(duration * 1_000_000.0))
	Engine.time_scale = minf(Engine.time_scale, maxf(slow, 0.01))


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
	if not ResourceLoader.exists(room_path) or get_tree() == null:
		return
	if DisplayServer.get_name() == "headless" or _fade_rect == null or _transitioning:
		get_tree().call_deferred("change_scene_to_file", room_path)
		return
	_transitioning = true
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_fade_rect, "color:a", 1.0, 0.14)
	tw.tween_callback(func() -> void:
		get_tree().change_scene_to_file(room_path)
	)
	tw.tween_property(_fade_rect, "color:a", 0.0, 0.2)
	tw.tween_callback(func() -> void:
		_transitioning = false
	)
