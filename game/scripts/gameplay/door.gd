extends Area3D

@export var direction: String = "east"
var _player_inside: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var lbl := get_node_or_null("Label3D") as Label3D
	if lbl != null:
		lbl.text = "E — Sharq →" if direction == "east" else "← G‘arb — E"
		lbl.scale = Vector3.ZERO


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = true
		_tween_label(Vector3.ONE)


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = false
		_tween_label(Vector3.ZERO)


func _tween_label(target_scale: Vector3) -> void:
	var lbl := get_node_or_null("Label3D") as Label3D
	if lbl != null and is_inside_tree():
		var tw := create_tween()
		tw.tween_property(lbl, "scale", target_scale, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _unhandled_input(event: InputEvent) -> void:
	if _player_inside and event.is_action_pressed("interact"):
		var vp := get_viewport()
		if vp != null:
			vp.set_input_as_handled()
		try_enter()


func try_enter() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	var gs := get_node_or_null("/root/GameState")
	var from_id := "g01"
	var p := get_parent()
	if p != null and p.get("room_id") != null:
		from_id = str(p.get("room_id"))
	var state: Dictionary = sm.current_save if sm != null else SaveRules.new_game()
	var res: Dictionary = RoomLoader.change_room(from_id, direction, state, get_tree())
	if res.get("ok", false):
		if gs != null:
			gs.load_room(str(res["room_id"]))
	else:
		if gs != null:
			gs.show_hint(str(res.get("reason", "")))
