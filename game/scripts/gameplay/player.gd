extends CharacterBody3D

signal health_changed(new_health: int)
signal abilities_changed(new_abilities: Array)

const UNIT_SCALE := 20.0
const JUMP_VELOCITY := 11.5
const WALL_CLIMB_SPEED := 5.5
const GROUND_ACCEL := 44.0
const GROUND_DECEL := 38.0

var _health: int = SaveRules.MAX_HEALTH
var _abilities: Array = []
var _iframes_left: float = 0.0
var _coyote_left: float = 0.0
var _buffer_left: float = 0.0
var _air_jumps_used: int = 0
var _dash_left: float = 0.0
var _dash_cooldown: float = 0.0
var _attack_cooldown: float = 0.0
var _special_cooldown: float = 0.0
var _shoot_cooldown: float = 0.0
var _facing: int = 1
var _anim_lock: float = 0.0
var _was_on_floor: bool = true
var _step_timer: float = 0.0
var _pop_tween: Tween

@onready var attack_area: Area3D = $AttackArea
@onready var visual_pivot: Node3D = $VisualPivot
@onready var slash_fx: MeshInstance3D = $AttackArea/SlashFX
@onready var dust_fx: CPUParticles3D = $DustFX
var _anim_player: AnimationPlayer = null
var _anim_tree: AnimationTree = null
var _playback: AnimationNodeStateMachinePlayback = null


func _init() -> void:
	add_to_group("player")


func _autoload(autoload_name: String) -> Node:
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/" + autoload_name)


func _ready() -> void:
	axis_lock_linear_z = true
	var sm := _autoload("SaveManager")
	if sm != null:
		_health = int(sm.current_save.get("health", SaveRules.MAX_HEALTH))
		_abilities = sm.current_save.get("abilities", []).duplicate()

	if visual_pivot != null:
		var model_scene: PackedScene = load("res://assets/models/characters/Rogue_Hooded.glb")
		if model_scene != null:
			var model := model_scene.instantiate()
			model.name = "Model"
			visual_pivot.add_child(model)
			_anim_player = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
			_setup_anim_tree(model)
			_play_anim("Idle")
	if slash_fx != null:
		slash_fx.visible = false


func health() -> int:
	return _health


func abilities() -> Array:
	return _abilities.duplicate()


func grant_ability(id: String) -> void:
	if not _abilities.has(id):
		_abilities.append(id)
		var sm := _autoload("SaveManager")
		if sm != null:
			sm.current_save["abilities"] = _abilities.duplicate()
		abilities_changed.emit(_abilities)
		var am := _autoload("AudioManager")
		if am != null:
			am.play_sfx("unlock", 0.02)
		_pop_visual(Vector3(1.22, 1.22, 1.22))


func take_damage(amount: int) -> void:
	var res: Dictionary = CombatRules.apply_player_damage(_health, _iframes_left, amount)
	var old_health := _health
	_health = int(res.get("health", _health))
	_iframes_left = float(res.get("iframes_left", _iframes_left))
	if _health != old_health:
		health_changed.emit(_health)
		var sm := _autoload("SaveManager")
		if sm != null:
			sm.current_save["health"] = _health
		var am := _autoload("AudioManager")
		if am != null:
			am.play_sfx("hit")
		var gs := _autoload("GameState")
		if gs != null:
			gs.hit_stop(0.05, 0.06)
		_shake_camera(0.45)
		_play_anim("Hit_A")
		_anim_lock = 0.22
		velocity.x = -_facing * 4.5
		if _health <= 0:
			_on_player_death()


func begin_dash() -> void:
	if not MoveRules.dash_allowed(_abilities.has("dash"), _dash_cooldown):
		return
	_dash_left = MoveRules.DASH_DURATION
	_dash_cooldown = MoveRules.DASH_COOLDOWN
	_iframes_left = maxf(_iframes_left, MoveRules.DASH_DURATION)
	_play_anim("Dodge_Forward")
	_anim_lock = MoveRules.DASH_DURATION
	_pop_visual(Vector3(1.28, 0.82, 1.0))
	_emit_dust()
	var am := _autoload("AudioManager")
	if am != null:
		am.play_sfx("dash")


func _physics_process(delta: float) -> void:
	_iframes_left = maxf(0.0, _iframes_left - delta)
	_dash_cooldown = maxf(0.0, _dash_cooldown - delta)
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_special_cooldown = maxf(0.0, _special_cooldown - delta)
	_shoot_cooldown = maxf(0.0, _shoot_cooldown - delta)
	_buffer_left = maxf(0.0, _buffer_left - delta)
	_anim_lock = maxf(0.0, _anim_lock - delta)

	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		_pop_visual(Vector3(1.18, 0.82, 1.18))
		_emit_dust()
		if _anim_lock <= 0.0:
			_play_anim("Jump_Land")
			_anim_lock = 0.1
		var am_land := _autoload("AudioManager")
		if am_land != null:
			am_land.play_sfx("step", 0.12)
	_was_on_floor = on_floor

	if on_floor:
		_coyote_left = MoveRules.COYOTE_TIME
		_air_jumps_used = 0
	else:
		_coyote_left = maxf(0.0, _coyote_left - delta)

	if Input.is_action_just_pressed("jump"):
		_buffer_left = MoveRules.JUMP_BUFFER

	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		_facing = 1 if dir > 0.0 else -1
		if attack_area != null:
			attack_area.position.x = _facing * 1.15

	if visual_pivot != null:
		var target_yaw := PI * 0.5 if _facing > 0 else -PI * 0.5
		visual_pivot.rotation.y = lerp_angle(visual_pivot.rotation.y, target_yaw, 1.0 - exp(-16.0 * delta))

	if Input.is_action_just_pressed("dash"):
		if _abilities.has("dash"):
			begin_dash()
		else:
			_show_locked_hint()

	if Input.is_action_just_pressed("attack") and _attack_cooldown <= 0.0:
		_attack_cooldown = MoveRules.ATTACK_COOLDOWN
		_perform_attack("normal")

	if InputMap.has_action("shoot") and Input.is_action_just_pressed("shoot") and _shoot_cooldown <= 0.0:
		_shoot_cooldown = 0.45
		_fire_crossbow()

	if Input.is_action_just_pressed("special"):
		if _abilities.has("special_attack"):
			if _special_cooldown <= 0.0:
				_special_cooldown = MoveRules.SPECIAL_COOLDOWN
				_perform_attack("special")
		else:
			_show_locked_hint()

	if _dash_left > 0.0:
		_dash_left = maxf(0.0, _dash_left - delta)
		velocity.x = _facing * ((MoveRules.DASH_DISTANCE / MoveRules.DASH_DURATION) / UNIT_SCALE)
		velocity.y = 0.0
	else:
		var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 24.0))
		if MoveRules.wall_climb_allowed(_abilities.has("wall_climb"), is_on_wall()) and Input.is_action_pressed("move_up"):
			velocity.y = WALL_CLIMB_SPEED
		elif not on_floor:
			velocity.y -= gravity * delta
			if Input.is_action_just_released("jump") and velocity.y > 2.5:
				velocity.y *= 0.55

		var target_vx := dir * (MoveRules.WALK_SPEED / UNIT_SCALE)
		var rate := GROUND_ACCEL if absf(dir) > 0.05 else GROUND_DECEL
		velocity.x = move_toward(velocity.x, target_vx, rate * delta)

		if MoveRules.jump_allowed(on_floor, _coyote_left, _buffer_left, _air_jumps_used, _abilities.has("double_jump")):
			if not on_floor and _coyote_left <= 0.0:
				_air_jumps_used += 1
			velocity.y = JUMP_VELOCITY
			_buffer_left = 0.0
			_coyote_left = 0.0
			_pop_visual(Vector3(0.84, 1.22, 0.84))
			_emit_dust()
			_play_anim("Jump_Start")
			_anim_lock = 0.14
			var am := _autoload("AudioManager")
			if am != null:
				am.play_sfx("jump")

	if on_floor and absf(velocity.x) > 1.5:
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = 0.28
			var am_step := _autoload("AudioManager")
			if am_step != null:
				am_step.play_sfx("step", 0.14)
	else:
		_step_timer = 0.05

	move_and_slide()
	_update_locomotion_anim(dir)


func _update_locomotion_anim(dir: float) -> void:
	if _anim_lock > 0.0:
		return
	if not is_on_floor():
		_play_anim("Jump_Idle")
	elif absf(dir) > 0.1:
		_play_anim("Running_A")
	else:
		_play_anim("Idle")


func _setup_anim_tree(model: Node) -> void:
	if _anim_player == null:
		return
	var sm := AnimationNodeStateMachine.new()
	var states := ["Idle", "Running_A", "Jump_Start", "Jump_Idle", "Jump_Land", "Dodge_Forward", "1H_Melee_Attack_Slice_Diagonal", "2H_Melee_Attack_Spin", "1H_Ranged_Shoot", "Hit_A"]
	for s in states:
		if _anim_player.has_animation(s):
			var node := AnimationNodeAnimation.new()
			node.animation = StringName(s)
			sm.add_node(StringName(s), node)
	for a in ["Idle", "Running_A", "Jump_Idle"]:
		for b in ["Idle", "Running_A", "Jump_Idle", "Jump_Start", "Jump_Land", "Dodge_Forward", "1H_Melee_Attack_Slice_Diagonal", "2H_Melee_Attack_Spin", "1H_Ranged_Shoot", "Hit_A"]:
			if a != b and sm.has_node(StringName(a)) and sm.has_node(StringName(b)):
				var tr := AnimationNodeStateMachineTransition.new()
				tr.xfade_time = 0.14
				sm.add_transition(StringName(a), StringName(b), tr)
	for one_shot in ["Jump_Start", "Jump_Land", "Dodge_Forward", "1H_Melee_Attack_Slice_Diagonal", "2H_Melee_Attack_Spin", "1H_Ranged_Shoot", "Hit_A"]:
		if sm.has_node(StringName(one_shot)) and sm.has_node(&"Idle"):
			var back := AnimationNodeStateMachineTransition.new()
			back.xfade_time = 0.12
			sm.add_transition(StringName(one_shot), &"Idle", back)
	_anim_tree = AnimationTree.new()
	_anim_tree.tree_root = sm
	model.add_child(_anim_tree)
	_anim_tree.anim_player = _anim_tree.get_path_to(_anim_player)
	_anim_tree.active = true
	_playback = _anim_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if _playback != null:
		_playback.start(&"Idle")


func _play_anim(anim_name: String) -> void:
	if _playback != null:
		var target := StringName(anim_name)
		if _playback.get_current_node() != target:
			_playback.travel(target)
	elif _anim_player != null and _anim_player.has_animation(anim_name):
		if _anim_player.current_animation != anim_name:
			_anim_player.play(anim_name, 0.12)


func _pop_visual(squash: Vector3) -> void:
	if visual_pivot == null or not is_inside_tree():
		return
	if _pop_tween and _pop_tween.is_valid():
		_pop_tween.kill()
	visual_pivot.scale = squash
	_pop_tween = create_tween()
	_pop_tween.tween_property(visual_pivot, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _emit_dust() -> void:
	if dust_fx != null:
		dust_fx.restart()
		dust_fx.emitting = true


func _shake_camera(amount: float) -> void:
	if not is_inside_tree():
		return
	var cam := get_viewport().get_camera_3d()
	if cam != null and cam.has_method("add_trauma"):
		cam.add_trauma(amount)


func _perform_attack(kind: String) -> void:
	_play_anim("2H_Melee_Attack_Spin" if kind == "special" else "1H_Melee_Attack_Slice_Diagonal")
	_anim_lock = 0.26
	if slash_fx != null and is_inside_tree():
		slash_fx.visible = true
		slash_fx.scale = Vector3(0.4, 1.0, 1.0)
		var tw := create_tween()
		tw.tween_property(slash_fx, "scale", Vector3(1.25, 1.0, 1.0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void:
			if is_instance_valid(slash_fx):
				slash_fx.visible = false
		)
	if attack_area == null:
		return
	var hit_any := false
	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("hurtbox") and body.has_method("apply_hit"):
			if body.apply_hit(kind) > 0:
				hit_any = true
	for area in attack_area.get_overlapping_areas():
		if area.is_in_group("hurtbox") and area.has_method("apply_hit"):
			if area.apply_hit(kind) > 0:
				hit_any = true
	if hit_any:
		_spawn_hit_sparks()
		var gs := _autoload("GameState")
		if gs != null:
			gs.hit_stop(0.045, 0.06)
		var am := _autoload("AudioManager")
		if am != null:
			am.play_sfx("hit")
		_shake_camera(0.35 if kind == "special" else 0.2)


func _spawn_hit_sparks(at_pos: Vector3 = Vector3.INF) -> void:
	if not is_inside_tree() or attack_area == null:
		return
	var pos := at_pos if at_pos != Vector3.INF else attack_area.global_position
	var sparks := CPUParticles3D.new()
	sparks.emitting = true
	sparks.one_shot = true
	sparks.explosiveness = 0.95
	sparks.amount = 14
	sparks.lifetime = 0.28
	sparks.direction = Vector3(_facing, 0.5, 0.0)
	sparks.spread = 55.0
	sparks.initial_velocity_min = 3.5
	sparks.initial_velocity_max = 6.5
	var smesh := SphereMesh.new()
	smesh.radius = 0.06
	smesh.height = 0.12
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 1.0, 0.85)
	mat.emission_enabled = true
	mat.emission = Color(0.45, 1.0, 0.8)
	mat.emission_energy_multiplier = 3.0
	smesh.material = mat
	sparks.mesh = smesh
	get_parent().add_child(sparks)
	sparks.global_position = pos
	var tw := sparks.create_tween()
	tw.tween_interval(0.35)
	tw.tween_callback(sparks.queue_free)


func _fire_crossbow() -> void:
	if not is_inside_tree():
		return
	_play_anim("1H_Ranged_Shoot")
	_anim_lock = 0.22
	var am := _autoload("AudioManager")
	if am != null:
		am.play_sfx("dash", 0.1)
	var bolt := Area3D.new()
	var col := CollisionShape3D.new()
	var bshape := BoxShape3D.new()
	bshape.size = Vector3(0.7, 0.25, 0.4)
	col.shape = bshape
	bolt.add_child(col)
	var mesh_inst := MeshInstance3D.new()
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(0.65, 0.1, 0.1)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.85, 0.35)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.8, 0.25)
	mat.emission_energy_multiplier = 2.6
	bmesh.material = mat
	mesh_inst.mesh = bmesh
	bolt.add_child(mesh_inst)

	var dir_x := float(_facing)
	var start_pos := global_position + Vector3(dir_x * 0.9, 0.95, 0.0)
	get_parent().add_child(bolt)
	bolt.global_position = start_pos
	bolt.body_entered.connect(func(b: Node) -> void:
		if b == self:
			return
		if b.is_in_group("hurtbox") and b.has_method("apply_hit"):
			if b.apply_hit("normal") > 0:
				_spawn_hit_sparks(bolt.global_position)
				_shake_camera(0.18)
			bolt.queue_free()
		elif b is StaticBody3D:
			bolt.queue_free()
	)
	var tw := bolt.create_tween()
	tw.tween_property(bolt, "position:x", bolt.position.x + dir_x * 16.0, 0.9)
	tw.tween_callback(bolt.queue_free)


func _show_locked_hint() -> void:
	var gs := _autoload("GameState")
	if gs != null:
		gs.show_hint("Hali ochilmagan")


func _on_player_death() -> void:
	var sm := _autoload("SaveManager")
	var gs := _autoload("GameState")
	if sm != null:
		var res: Dictionary = sm.read_save()
		var base: Dictionary = res["data"] if res.get("ok", false) else sm.current_save
		sm.current_save = SaveRules.death_snapshot(base)
		if gs != null:
			gs.load_room(str(sm.current_save.get("room_id", "g01")))
