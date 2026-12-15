extends CharacterBody2D

signal health_changed(new_health: int, max_health: int)
signal defeated(boss_id: String)

@export var boss_id: String = "root_warden"

var max_health: int = 10
var health: int = 10
var _window_open: bool = false
var _phase: int = 1
var _timer: float = 1.2
var _dir: float = -1.0


func _init() -> void:
	add_to_group("hurtbox")
	add_to_group("boss")


func _ready() -> void:
	var info: Dictionary = EnemyCatalog.bosses().get(boss_id, {})
	max_health = int(info.get("max_health", 10))
	health = max_health
	var spr := get_node_or_null("Sprite2D") as Sprite2D
	var tex_path := "res://assets/sprites/%s.png" % boss_id
	if spr != null and ResourceLoader.exists(tex_path):
		spr.texture = load(tex_path)
	var hit_area := get_node_or_null("ContactArea") as Area2D
	if hit_area != null:
		hit_area.body_entered.connect(_on_contact_body_entered)


func set_window(open: bool) -> void:
	_window_open = open
	var spr := get_node_or_null("Sprite2D") as Sprite2D
	if spr != null:
		spr.modulate = Color(1.0, 1.0, 1.0, 1.0) if open else Color(0.45, 0.35, 0.55, 1.0)


func apply_hit(kind: String) -> int:
	if health <= 0:
		return 0
	var dmg: int = CombatRules.attack_damage(kind, boss_id, _window_open)
	if dmg <= 0:
		return 0
	health = maxi(0, health - dmg)
	_phase = BossBrain.phase(health, max_health)
	health_changed.emit(health, max_health)
	if health <= 0:
		_on_boss_defeated()
	return dmg


func _physics_process(delta: float) -> void:
	if health <= 0:
		return
	var speed_mult := 1.6 if _phase == 2 else 1.0
	_timer -= delta * speed_mult
	if boss_id == "forest_heart" and _timer <= 0.0:
		set_window(not _window_open)
		_timer = 1.5 if _window_open else 2.2
	elif boss_id == "root_warden":
		velocity.x = _dir * 35.0 * speed_mult
		if _timer <= 0.0:
			_dir *= -1.0
			_timer = 1.8
		move_and_slide()
	elif boss_id == "echo":
		velocity.x = _dir * (110.0 if _timer < 0.4 else 55.0) * speed_mult
		if _timer <= 0.0:
			_dir *= -1.0
			_timer = 1.4
		move_and_slide()
	elif boss_id == "branch_king":
		velocity.x = _dir * 130.0 * speed_mult
		if _timer <= 0.0:
			_dir *= -1.0
			_timer = 1.3
		move_and_slide()


func _on_contact_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(1)


func _on_boss_defeated() -> void:
	if is_inside_tree():
		var sm := get_node_or_null("/root/SaveManager")
		if sm != null:
			var bosses: Array = sm.current_save.get("bosses_defeated", [])
			if not bosses.has(boss_id):
				bosses.append(boss_id)
				sm.current_save["bosses_defeated"] = bosses
		var qm := get_node_or_null("/root/QuestManager")
		if qm != null:
			qm.notify("boss_defeated", {"boss": boss_id})
		if boss_id == "forest_heart" and sm != null:
			var ending: Variant = sm.current_save.get("ending", null)
			if ending == "seal" or ending == "release":
				sm.write_save(sm.current_save)
				var gs := get_node_or_null("/root/GameState")
				if gs != null:
					gs.set_mode("ending")
				get_tree().change_scene_to_file("res://scenes/main/ending.tscn")
	defeated.emit(boss_id)
	queue_free()
