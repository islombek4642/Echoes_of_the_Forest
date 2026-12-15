extends CharacterBody2D

@export var enemy_id: String = "qovoq"
@export var max_health: int = 3

var health: int = 3
var state: String = "patrol"
var _dir: float = 1.0
var _timer: float = 0.0
var _origin: Vector2 = Vector2.ZERO

@onready var sprite: Sprite2D = $Sprite2D


func _init() -> void:
	add_to_group("hurtbox")


func _ready() -> void:
	health = max_health
	_origin = global_position
	var tex_path := "res://assets/sprites/%s.png" % enemy_id
	if sprite != null and ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path)
	var hit_area := get_node_or_null("ContactArea") as Area2D
	if hit_area != null:
		hit_area.body_entered.connect(_on_contact_body_entered)


func apply_hit(kind: String) -> int:
	if state == "dead":
		return 0
	var dmg: int = CombatRules.attack_damage(kind, enemy_id, false)
	if dmg <= 0:
		return 0
	health = maxi(0, health - dmg)
	state = EnemyBrain.next_state(state, "die" if health <= 0 else "hurt")
	_timer = 0.2
	if state == "dead":
		queue_free()
	return dmg


func _physics_process(delta: float) -> void:
	if state == "dead":
		return
	_timer -= delta
	if state == "hurt" and _timer <= 0.0:
		state = EnemyBrain.next_state(state, "recover")
	elif state == "alert" and _timer <= 0.0:
		state = EnemyBrain.next_state(state, "windup_done")
		_timer = 0.45
	elif state == "attack" and _timer <= 0.0:
		state = EnemyBrain.next_state(state, "recover")

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if state == "patrol" and player != null and global_position.distance_to(player.global_position) < 96.0:
		state = EnemyBrain.next_state(state, "see")
		_timer = 0.35

	match enemy_id:
		"qovoq", "qoriqchi":
			velocity.x = _dir * 35.0
			if absf(global_position.x - _origin.x) > 36.0:
				_dir *= -1.0
		"ninachi":
			velocity.x = _dir * 45.0
			velocity.y = 60.0 if state == "attack" else sin(Time.get_ticks_msec() * 0.004) * 20.0
		"ildiz_tish":
			velocity.y = -30.0 if state == "attack" else 0.0
		"spor":
			velocity = Vector2.ZERO
			if state == "attack" and _timer > 0.4 and player != null:
				_spawn_spit(signf(player.global_position.x - global_position.x))
		"shoxchi":
			velocity.x = (_dir * 95.0) if state == "attack" else (_dir * 25.0)
			if absf(global_position.x - _origin.x) > 48.0:
				_dir *= -1.0
		"barg":
			velocity.x = _dir * 40.0
			velocity.y = sin(Time.get_ticks_msec() * 0.005) * 35.0
		"aks_soya":
			if state == "attack" and player != null:
				global_position.x = lerpf(global_position.x, player.global_position.x, 0.08)

	move_and_slide()


func _spawn_spit(dir_x: float) -> void:
	var proj := Area2D.new()
	proj.add_to_group("hurtbox")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(6, 6)
	shape.shape = rect
	proj.add_child(shape)
	var vis := ColorRect.new()
	vis.offset_left = -3
	vis.offset_top = -3
	vis.offset_right = 3
	vis.offset_bottom = 3
	vis.color = Color(0.6, 0.95, 0.35, 1.0)
	proj.add_child(vis)
	proj.global_position = global_position + Vector2(dir_x * 10.0, -4.0)
	proj.body_entered.connect(func(b: Node) -> void:
		if b.is_in_group("player") and b.has_method("take_damage"):
			b.take_damage(1)
			proj.queue_free()
	)
	get_parent().add_child(proj)
	var tw := proj.create_tween()
	tw.tween_property(proj, "position:x", proj.position.x + dir_x * 160.0, 1.2)
	tw.tween_callback(proj.queue_free)


func _on_contact_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(1)
