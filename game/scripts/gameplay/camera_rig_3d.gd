class_name CameraRig3D
extends Camera3D

@export var follow_speed: float = 6.5
@export var look_ahead: float = 1.8
@export var min_x: float = -12.0
@export var max_x: float = 12.0

var trauma: float = 0.0
var _t: float = 0.0
var _last_usec: int = 0
var _base_offset := Vector3(0.0, 3.2, 13.5)


func _ready() -> void:
	current = true
	fov = 44.0
	rotation_degrees = Vector3(-9.0, 0.0, 0.0)


func add_trauma(amount: float) -> void:
	if trauma <= 0.0:
		_last_usec = Time.get_ticks_usec()
	trauma = minf(trauma + maxf(0.0, amount), 1.0)


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player != null:
		var facing := 1.0
		if player.get("_facing") != null:
			facing = float(player.get("_facing"))
		var target_x := clampf(player.global_position.x + facing * look_ahead, min_x, max_x)
		var target_y := clampf(player.global_position.y + _base_offset.y, 1.8, 7.5)
		global_position.x = lerpf(global_position.x, target_x, clampf(follow_speed * delta, 0.0, 1.0))
		global_position.y = lerpf(global_position.y, target_y, clampf(follow_speed * delta, 0.0, 1.0))
		global_position.z = _base_offset.z

	if trauma > 0.0:
		var now := Time.get_ticks_usec()
		var dt := (now - _last_usec) / 1_000_000.0
		_last_usec = now
		trauma = maxf(trauma - 1.5 * dt, 0.0)
		var shake := trauma * trauma
		_t += dt * 32.0
		h_offset = sin(_t * 1.7) * 0.35 * shake
		v_offset = sin(_t * 2.3) * 0.25 * shake
	else:
		h_offset = 0.0
		v_offset = 0.0
