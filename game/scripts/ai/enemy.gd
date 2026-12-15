extends CharacterBody3D

@export var enemy_id: String = "qovoq"
@export var max_health: int = 3

const MODEL_MAP := {
	"qovoq": "res://assets/models/enemies/Skeleton_Minion.glb",
	"ninachi": "res://assets/models/enemies/Skeleton_Rogue.glb",
	"ildiz_tish": "res://assets/models/enemies/Skeleton_Minion.glb",
	"spor": "res://assets/models/enemies/Skeleton_Mage.glb",
	"shoxchi": "res://assets/models/enemies/Skeleton_Warrior.glb",
	"barg": "res://assets/models/enemies/Skeleton_Rogue.glb",
	"qoriqchi": "res://assets/models/enemies/Skeleton_Warrior.glb",
	"aks_soya": "res://assets/models/enemies/Skeleton_Mage.glb",
}

var health: int = 3
var state: String = "patrol"
var _dir: float = 1.0
var _timer: float = 0.0
var _origin: Vector3 = Vector3.ZERO
var _anim_player: AnimationPlayer = null
var _hp_label: Label3D = null

@onready var visual_pivot: Node3D = $VisualPivot


func _init() -> void:
	add_to_group("hurtbox")


func _ready() -> void:
	axis_lock_linear_z = true
	health = max_health
	_origin = global_position
	var model_path: String = str(MODEL_MAP.get(enemy_id, "res://assets/models/enemies/Skeleton_Minion.glb"))
	if visual_pivot != null and ResourceLoader.exists(model_path):
		var packed: PackedScene = load(model_path)
		if packed != null:
			var model := packed.instantiate()
			visual_pivot.add_child(model)
			_anim_player = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
			_play_anim("Idle")
	if enemy_id == "qoriqchi" and visual_pivot != null:
		visual_pivot.scale = Vector3(1.2, 1.2, 1.2)
	var hit_area := get_node_or_null("ContactArea") as Area3D
	if hit_area != null:
		hit_area.body_entered.connect(_on_contact_body_entered)
	_hp_label = Label3D.new()
	_hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_hp_label.position = Vector3(0.0, 2.0, 0.0)
	_hp_label.font_size = 24
	_hp_label.outline_size = 6
	_hp_label.visible = false
	add_child(_hp_label)


func apply_hit(kind: String) -> int:
	if state == "dead":
		return 0
	var dmg: int = CombatRules.attack_damage(kind, enemy_id, false)
	if dmg <= 0:
		return 0
	health = maxi(0, health - dmg)
	if _hp_label != null:
		_hp_label.visible = health > 0
		_hp_label.text = "%d/%d" % [health, max_health]
	state = EnemyBrain.next_state(state, "die" if health <= 0 else "hurt")
	_timer = 0.25
	_pop_visual(Vector3(1.24, 0.8, 1.24))
	if state == "dead":
		_play_anim("Death_A")
		set_physics_process(false)
		var col := get_node_or_null("CollisionShape3D") as CollisionShape3D
		if col != null:
			col.set_deferred("disabled", true)
		var hit_area := get_node_or_null("ContactArea") as Area3D
		if hit_area != null:
			hit_area.set_deferred("monitoring", false)
		if is_inside_tree():
			var tw := create_tween()
			tw.tween_interval(0.55)
			tw.tween_callback(queue_free)
		else:
			queue_free()
	else:
		_play_anim("Hit_A")
	return dmg


func _pop_visual(squash: Vector3) -> void:
	if visual_pivot == null or not is_inside_tree():
		return
	var base := Vector3(1.2, 1.2, 1.2) if enemy_id == "qoriqchi" else Vector3.ONE
	visual_pivot.scale = base * squash
	var tw := create_tween()
	tw.tween_property(visual_pivot, "scale", base, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _physics_process(delta: float) -> void:
	if state == "dead":
		return
	_timer -= delta
	if state == "hurt" and _timer <= 0.0:
		state = EnemyBrain.next_state(state, "recover")
	elif state == "alert" and _timer <= 0.0:
		state = EnemyBrain.next_state(state, "windup_done")
		_timer = 0.5
		_play_anim("Spellcast_Shoot" if enemy_id == "spor" else "1H_Melee_Attack_Chop")
	elif state == "attack" and _timer <= 0.0:
		state = EnemyBrain.next_state(state, "recover")

	var player := get_tree().get_first_node_in_group("player") as Node3D
	var dist := global_position.distance_to(player.global_position) if player != null else 999.0
	if state == "patrol" and player != null and dist < 7.0:
		state = EnemyBrain.next_state(state, "see")
		_timer = 0.3
		_play_anim("Taunt")
		_dir = signf(player.global_position.x - global_position.x)
		if _dir == 0.0:
			_dir = -1.0

	if (state == "alert" or state == "attack") and player != null:
		var to_player := signf(player.global_position.x - global_position.x)
		if to_player != 0.0:
			_dir = to_player

	match enemy_id:
		"qovoq", "qoriqchi":
			if state == "alert":
				velocity.x = 0.0
			elif state == "attack":
				velocity.x = _dir * (3.6 if enemy_id == "qovoq" else 3.0)
			else:
				velocity.x = _dir * 2.0
				if absf(global_position.x - _origin.x) > 2.4:
					_dir *= -1.0
		"ninachi":
			velocity.x = _dir * (3.8 if state == "attack" else 2.6)
			velocity.y = -3.0 if state == "attack" else sin(Time.get_ticks_msec() * 0.004) * 1.2
		"ildiz_tish":
			velocity.y = 2.0 if state == "attack" else 0.0
		"spor":
			velocity = Vector3.ZERO
			if state == "attack" and _timer > 0.45 and player != null:
				_spawn_spit(_dir)
		"shoxchi":
			velocity.x = (_dir * 5.6) if state == "attack" else (_dir * 1.8)
			if state == "patrol" and absf(global_position.x - _origin.x) > 3.0:
				_dir *= -1.0
		"barg":
			velocity.x = _dir * 2.6
			velocity.y = sin(Time.get_ticks_msec() * 0.005) * 1.8
		"aks_soya":
			if state == "attack" and player != null:
				global_position.x = lerpf(global_position.x, player.global_position.x, 0.1)

	if visual_pivot != null:
		var target_yaw := PI * 0.5 if _dir > 0.0 else -PI * 0.5
		visual_pivot.rotation.y = lerp_angle(visual_pivot.rotation.y, target_yaw, 1.0 - exp(-12.0 * delta))
	if state == "patrol" or state == "attack":
		if enemy_id != "spor":
			_play_anim("Running_A" if state == "attack" else ("Walking_A" if absf(velocity.x) > 0.1 else "Idle"))
	move_and_slide()


func _play_anim(anim_name: String) -> void:
	if _anim_player != null and _anim_player.has_animation(anim_name):
		if _anim_player.current_animation != anim_name:
			_anim_player.play(anim_name, 0.1)


func _spawn_spit(dir_x: float) -> void:
	var proj := Area3D.new()
	proj.add_to_group("hurtbox")
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.2
	shape.shape = sphere
	proj.add_child(shape)
	var mesh_inst := MeshInstance3D.new()
	var smesh := SphereMesh.new()
	smesh.radius = 0.18
	smesh.height = 0.36
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 1.0, 0.35)
	mat.emission_enabled = true
	mat.emission = Color(0.5, 1.0, 0.3)
	mat.emission_energy_multiplier = 2.5
	smesh.material = mat
	mesh_inst.mesh = smesh
	proj.add_child(mesh_inst)
	proj.global_position = global_position + Vector3(dir_x * 0.8, 0.9, 0.0)
	proj.body_entered.connect(func(b: Node) -> void:
		if b.is_in_group("player") and b.has_method("take_damage"):
			b.take_damage(1)
			proj.queue_free()
	)
	get_parent().add_child(proj)
	var tw := proj.create_tween()
	tw.tween_property(proj, "position:x", proj.position.x + dir_x * 9.0, 1.2)
	tw.tween_callback(proj.queue_free)


func _on_contact_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(1)
