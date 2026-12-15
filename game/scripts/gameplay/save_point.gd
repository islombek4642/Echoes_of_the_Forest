extends Area3D

@export var room_id: String = "g01"
var _player_inside: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = true


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = false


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
