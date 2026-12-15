extends CharacterBody3D

signal health_changed(new_health: int, max_health: int)
signal defeated(boss_id: String)

@export var boss_id: String = "root_warden"

const MODEL_MAP := {
	"root_warden": "res://assets/models/enemies/Skeleton_Warrior.glb",
	"echo": "res://assets/models/enemies/Skeleton_Rogue.glb",
	"branch_king": "res://assets/models/enemies/Skeleton_Warrior.glb",
	"forest_heart": "res://assets/models/enemies/Skeleton_Mage.glb",
}

var max_health: int = 10
var health: int = 10
var _window_open: bool = false
var _phase: int = 1
var _timer: float = 1.2
var _dir: float = -1.0
var _anim_player: AnimationPlayer = null
var _shield_mesh: MeshInstance3D = null

@onready var visual_pivot: Node3D = $VisualPivot
@onready var aura_light: OmniLight3D = $AuraLight


func _init() -> void:
	add_to_group("hurtbox")
	add_to_group("boss")


func _ready() -> void:
	axis_lock_linear_z = true
	var info: Dictionary = EnemyCatalog.bosses().get(boss_id, {})
	max_health = int(info.get("max_health", 10))
	health = max_health
	var model_path: String = str(MODEL_MAP.get(boss_id, "res://assets/models/enemies/Skeleton_Warrior.glb"))
	if visual_pivot != null and ResourceLoader.exists(model_path):
		var packed: PackedScene = load(model_path)
		if packed != null:
			var model := packed.instantiate()
			visual_pivot.add_child(model)
			_anim_player = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
			_play_anim("Idle_Combat")
	if boss_id == "forest_heart":
		_shield_mesh = MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 1.6
		sp.height = 3.2
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.65, 0.3, 0.95, 0.32)
		mat.emission_enabled = true
		mat.emission = Color(0.65, 0.25, 0.95)
		mat.emission_energy_multiplier = 1.6
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sp.material = mat
		_shield_mesh.mesh = sp
		_shield_mesh.position = Vector3(0.0, 1.3, 0.0)
		add_child(_shield_mesh)
	set_window(_window_open)
	var hit_area := get_node_or_null("ContactArea") as Area3D
	if hit_area != null:
		hit_area.body_entered.connect(_on_contact_body_entered)


func set_window(open: bool) -> void:
	_window_open = open
	if _shield_mesh != null:
		_shield_mesh.visible = not open
	if aura_light != null:
		if boss_id == "forest_heart":
			aura_light.light_color = Color(1.0, 0.45, 0.85) if open else Color(0.35, 0.15, 0.55)
			aura_light.light_energy = 3.2 if open else 1.1


func apply_hit(kind: String) -> int:
	if health <= 0:
		return 0
	var dmg: int = CombatRules.attack_damage(kind, boss_id, _window_open)
	if dmg <= 0:
		return 0
	health = maxi(0, health - dmg)
	_phase = BossBrain.phase(health, max_health)
	health_changed.emit(health, max_health)
	_pop_visual(Vector3(1.18, 0.85, 1.18))
	_play_anim("Hit_A")
	if health <= 0:
		_on_boss_defeated()
	return dmg


func _pop_visual(squash: Vector3) -> void:
	if visual_pivot == null or not is_inside_tree():
		return
	var base := Vector3(1.65, 1.65, 1.65)
	visual_pivot.scale = base * squash
	var tw := create_tween()
	tw.tween_property(visual_pivot, "scale", base, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _physics_process(delta: float) -> void:
	if health <= 0:
		return
	var speed_mult := 1.6 if _phase == 2 else 1.0
	_timer -= delta * speed_mult
	if boss_id == "forest_heart":
		if _timer <= 0.0:
			set_window(not _window_open)
			_timer = 1.6 if _window_open else 2.2
			_play_anim("Spellcast_Summon" if _window_open else "Idle_Combat")
	elif boss_id == "root_warden":
		velocity.x = _dir * 2.4 * speed_mult
		if _timer <= 0.0:
			_dir *= -1.0
			_timer = 1.8
			_play_anim("2H_Melee_Attack_Spin")
		move_and_slide()
	elif boss_id == "echo":
		velocity.x = _dir * (6.2 if _timer < 0.45 else 2.8) * speed_mult
		if _timer <= 0.0:
			_dir *= -1.0
			_timer = 1.4
			_play_anim("Dodge_Forward")
		move_and_slide()
	elif boss_id == "branch_king":
		velocity.x = _dir * 6.8 * speed_mult
		if _timer <= 0.0:
			_dir *= -1.0
			_timer = 1.3
			_play_anim("1H_Melee_Attack_Jump_Chop")
		move_and_slide()

	if visual_pivot != null:
		var target_yaw := PI * 0.5 if _dir > 0.0 else -PI * 0.5
		visual_pivot.rotation.y = lerp_angle(visual_pivot.rotation.y, target_yaw, 1.0 - exp(-10.0 * delta))


func _play_anim(anim_name: String) -> void:
	if _anim_player != null and _anim_player.has_animation(anim_name):
		_anim_player.play(anim_name, 0.1)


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
				get_tree().call_deferred("change_scene_to_file", "res://scenes/main/ending.tscn")
	defeated.emit(boss_id)
	queue_free()
