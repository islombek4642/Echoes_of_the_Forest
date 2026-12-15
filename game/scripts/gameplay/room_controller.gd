extends Node3D

@export var room_id: String = "g01"


func _ready() -> void:
	_setup_environment()
	var spawn := get_node_or_null("Spawn") as Marker3D
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		var player_scene: PackedScene = load("res://scenes/player/player.tscn")
		if player_scene != null:
			player = player_scene.instantiate() as Node3D
			add_child(player)
	if player != null and spawn != null:
		player.global_position = spawn.global_position
	elif player != null:
		push_warning("Missing Spawn marker in room: " + room_id)
		player.global_position = Vector3(0.0, 0.2, 0.0)

	var cam := get_node_or_null("Camera3D") as Camera3D
	if cam != null:
		cam.make_current()

	var pit := get_node_or_null("Pit") as Area3D
	if pit != null:
		pit.body_entered.connect(_on_pit_entered)

	var gate := get_node_or_null("InternalGate") as Area3D
	if gate != null:
		gate.body_entered.connect(_on_internal_gate_entered)

	_spawn_actors()
	_attach_ui()
	_maybe_show_tutorial()
	_play_biome_music()


func _setup_environment() -> void:
	if get_node_or_null("WorldEnvironment") != null:
		return
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	var region := WorldGraph.region_of(room_id)
	match region:
		"grove":
			sky_mat.sky_top_color = Color(0.11, 0.26, 0.22)
			sky_mat.sky_horizon_color = Color(0.28, 0.48, 0.36)
			sky_mat.ground_bottom_color = Color(0.04, 0.08, 0.06)
			env.fog_light_color = Color(0.22, 0.38, 0.28)
		"caves":
			sky_mat.sky_top_color = Color(0.05, 0.09, 0.16)
			sky_mat.sky_horizon_color = Color(0.12, 0.22, 0.36)
			sky_mat.ground_bottom_color = Color(0.03, 0.04, 0.08)
			env.fog_light_color = Color(0.1, 0.18, 0.3)
		"canopy":
			sky_mat.sky_top_color = Color(0.24, 0.16, 0.1)
			sky_mat.sky_horizon_color = Color(0.55, 0.36, 0.18)
			sky_mat.ground_bottom_color = Color(0.08, 0.06, 0.04)
			env.fog_light_color = Color(0.42, 0.28, 0.16)
		"heart":
			sky_mat.sky_top_color = Color(0.14, 0.06, 0.2)
			sky_mat.sky_horizon_color = Color(0.32, 0.14, 0.42)
			sky_mat.ground_bottom_color = Color(0.05, 0.02, 0.08)
			env.fog_light_color = Color(0.26, 0.12, 0.34)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.2
	env.fog_enabled = true
	env.fog_density = 0.018

	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	add_child(we)

	var motes := CPUParticles3D.new()
	motes.name = "AmbientMotes"
	motes.amount = 24
	motes.lifetime = 4.0
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(12.0, 3.5, 2.5)
	motes.position = Vector3(0.0, 2.5, -0.5)
	motes.gravity = Vector3(0.0, 0.15, 0.0)
	motes.initial_velocity_min = 0.1
	motes.initial_velocity_max = 0.4
	var smesh := SphereMesh.new()
	smesh.radius = 0.04
	smesh.height = 0.08
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 1.0, 0.75, 0.75)
	mat.emission_enabled = true
	mat.emission = env.fog_light_color * 1.8
	mat.emission_energy_multiplier = 2.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smesh.material = mat
	motes.mesh = smesh
	add_child(motes)


func _play_biome_music() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am == null:
		return
	if am.has_method("play_ambience"):
		am.play_ambience("ambience_forest")
	if get_node_or_null("BossSpawn") != null:
		am.play_music("music_boss")
	else:
		am.play_music("music_grove")


func _on_pit_entered(body: Node) -> void:
	if body.is_in_group("player"):
		var spawn := get_node_or_null("Spawn") as Marker3D
		if spawn != null:
			(body as Node3D).global_position = spawn.global_position


func _on_internal_gate_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	var req: Dictionary = WorldGraph.internal_gate(room_id)
	var sm := get_node_or_null("/root/SaveManager")
	var state: Dictionary = sm.current_save if sm != null else {}
	if not DoorRules.can_pass(req, state):
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			gs.show_hint(DoorRules.deny_reason(req, state))
		var spawn := get_node_or_null("Spawn") as Marker3D
		if spawn != null:
			(body as Node3D).global_position = spawn.global_position


func _spawn_actors() -> void:
	for child in get_children():
		if child.name.begins_with("EnemySpawn") and child.has_meta("kind"):
			var kind := str(child.get_meta("kind"))
			var path := "res://scenes/enemies/%s.tscn" % kind
			if ResourceLoader.exists(path):
				var packed: PackedScene = load(path)
				if packed != null:
					var inst := packed.instantiate() as Node3D
					inst.position = (child as Node3D).position
					add_child(inst)
		elif child.name == "BossSpawn" and child.has_meta("kind"):
			var boss_id := str(child.get_meta("kind"))
			var sm := get_node_or_null("/root/SaveManager")
			var defeated: Array = sm.current_save.get("bosses_defeated", []) if sm != null else []
			if not defeated.has(boss_id):
				var bpath := "res://scenes/enemies/%s.tscn" % boss_id
				if ResourceLoader.exists(bpath):
					var bpacked: PackedScene = load(bpath)
					if bpacked != null:
						var binst := bpacked.instantiate() as Node3D
						binst.position = (child as Node3D).position
						add_child(binst)


func _attach_ui() -> void:
	var hud_scene: PackedScene = load("res://scenes/ui/hud.tscn")
	if hud_scene != null:
		var hud := hud_scene.instantiate()
		add_child(hud)
		for overlay_path in [
			"res://scenes/ui/map.tscn",
			"res://scenes/ui/quest_log.tscn",
			"res://scenes/ui/dialogue.tscn",
			"res://scenes/main/pause.tscn",
		]:
			var overlay_scene: PackedScene = load(overlay_path)
			if overlay_scene != null:
				hud.add_child(overlay_scene.instantiate())


func _unhandled_input(event: InputEvent) -> void:
	if room_id == "h04" and event.is_action_pressed("interact"):
		var dlg := find_child("DialogueBox", true, false)
		if dlg != null and dlg.has_method("open_entry"):
			var vp := get_viewport()
			if vp != null:
				vp.set_input_as_handled()
			dlg.open_entry("h04")


func _maybe_show_tutorial() -> void:
	if room_id != "g01":
		return
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null and not bool(sm.current_save.get("tutorial_seen", false)):
		sm.current_save["tutorial_seen"] = true
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			gs.show_hint("WASD — yurish, Space — sakrash, J — hujum, E — muloqot, Esc — pauza")
