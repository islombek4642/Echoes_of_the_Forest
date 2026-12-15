extends CharacterBody2D

signal health_changed(new_health: int)
signal abilities_changed(new_abilities: Array)

const JUMP_VELOCITY := -280.0
const WALL_CLIMB_SPEED := 90.0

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
var _facing: int = 1

@onready var attack_area: Area2D = $AttackArea
@onready var sprite: Sprite2D = $Sprite2D


func _init() -> void:
	add_to_group("player")


func _autoload(autoload_name: String) -> Node:
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/" + autoload_name)


func _ready() -> void:
	var sm := _autoload("SaveManager")
	if sm != null:
		_health = int(sm.current_save.get("health", SaveRules.MAX_HEALTH))
		_abilities = sm.current_save.get("abilities", []).duplicate()
	if sprite != null and ResourceLoader.exists("res://assets/sprites/player.png"):
		sprite.texture = load("res://assets/sprites/player.png")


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
		velocity.x = -_facing * 80.0
		if _health <= 0:
			_on_player_death()


func begin_dash() -> void:
	if not MoveRules.dash_allowed(_abilities.has("dash"), _dash_cooldown):
		return
	_dash_left = MoveRules.DASH_DURATION
	_dash_cooldown = MoveRules.DASH_COOLDOWN
	_iframes_left = maxf(_iframes_left, MoveRules.DASH_DURATION)


func _physics_process(delta: float) -> void:
	_iframes_left = maxf(0.0, _iframes_left - delta)
	_dash_cooldown = maxf(0.0, _dash_cooldown - delta)
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_special_cooldown = maxf(0.0, _special_cooldown - delta)
	_buffer_left = maxf(0.0, _buffer_left - delta)

	if is_on_floor():
		_coyote_left = MoveRules.COYOTE_TIME
		_air_jumps_used = 0
	else:
		_coyote_left = maxf(0.0, _coyote_left - delta)

	if Input.is_action_just_pressed("jump"):
		_buffer_left = MoveRules.JUMP_BUFFER

	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		_facing = 1 if dir > 0.0 else -1
		if sprite != null:
			sprite.flip_h = _facing < 0
		if attack_area != null:
			attack_area.position.x = _facing * 14.0

	if Input.is_action_just_pressed("dash"):
		if _abilities.has("dash"):
			begin_dash()
		else:
			_show_locked_hint()

	if Input.is_action_just_pressed("attack") and _attack_cooldown <= 0.0:
		_attack_cooldown = MoveRules.ATTACK_COOLDOWN
		_perform_attack("normal")

	if Input.is_action_just_pressed("special"):
		if _abilities.has("special_attack"):
			if _special_cooldown <= 0.0:
				_special_cooldown = MoveRules.SPECIAL_COOLDOWN
				_perform_attack("special")
		else:
			_show_locked_hint()

	if _dash_left > 0.0:
		_dash_left = maxf(0.0, _dash_left - delta)
		velocity.x = _facing * (MoveRules.DASH_DISTANCE / MoveRules.DASH_DURATION)
		velocity.y = 0.0
	else:
		var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity", 980.0)
		if MoveRules.wall_climb_allowed(_abilities.has("wall_climb"), is_on_wall()) and Input.is_action_pressed("move_up"):
			velocity.y = -WALL_CLIMB_SPEED
		elif not is_on_floor():
			velocity.y += gravity * delta
		velocity.x = dir * MoveRules.WALK_SPEED

		if MoveRules.jump_allowed(is_on_floor(), _coyote_left, _buffer_left, _air_jumps_used, _abilities.has("double_jump")):
			if not is_on_floor() and _coyote_left <= 0.0:
				_air_jumps_used += 1
			velocity.y = JUMP_VELOCITY
			_buffer_left = 0.0
			_coyote_left = 0.0
			var am := _autoload("AudioManager")
			if am != null:
				am.play_sfx("jump")

	move_and_slide()


func _perform_attack(kind: String) -> void:
	if attack_area == null:
		return
	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("hurtbox") and body.has_method("apply_hit"):
			body.apply_hit(kind)
	for area in attack_area.get_overlapping_areas():
		if area.is_in_group("hurtbox") and area.has_method("apply_hit"):
			area.apply_hit(kind)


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
