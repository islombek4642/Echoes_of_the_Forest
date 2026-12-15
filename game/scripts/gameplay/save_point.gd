extends Area3D

@export var room_id: String = "g01"
var _player_inside: bool = false
var _t: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var lbl := get_node_or_null("Label3D") as Label3D
	if lbl != null:
		lbl.scale = Vector3.ZERO


func _process(delta: float) -> void:
	_t += delta
	var l := get_node_or_null("SaveLight") as OmniLight3D
	if l != null:
		l.light_energy = 2.2 + sin(_t * 6.5) * 0.35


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
		interact()


func interact() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.current_save = SaveRules.apply_save_point(sm.current_save, room_id)
		sm.write_save(sm.current_save)
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_sfx("save")
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.show_hint("Saqlandi")
