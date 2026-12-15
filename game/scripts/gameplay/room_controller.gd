extends Node2D

@export var room_id: String = "g01"


func _ready() -> void:
	var spawn := get_node_or_null("Spawn") as Marker2D
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		var player_scene: PackedScene = load("res://scenes/player/player.tscn")
		if player_scene != null:
			player = player_scene.instantiate()
			add_child(player)
	if player != null and spawn != null:
		player.global_position = spawn.global_position
	elif player != null:
		push_warning("Missing Spawn marker in room: " + room_id)
		player.global_position = Vector2(240, 135)

	var cam := get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = 0
		cam.limit_top = 0
		cam.limit_right = 480
		cam.limit_bottom = 270
		cam.make_current()

	var pit := get_node_or_null("Pit") as Area2D
	if pit != null:
		pit.body_entered.connect(_on_pit_entered)

	var gate := get_node_or_null("InternalGate") as Area2D
	if gate != null:
		gate.body_entered.connect(_on_internal_gate_entered)

	_spawn_actors()
	_attach_ui()
	_maybe_show_tutorial()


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
			dlg.open_entry("h04")
			get_viewport().set_input_as_handled()


func _on_pit_entered(body: Node) -> void:
	if body.is_in_group("player"):
		var spawn := get_node_or_null("Spawn") as Marker2D
		if spawn != null:
			body.global_position = spawn.global_position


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
		var spawn := get_node_or_null("Spawn") as Marker2D
		if spawn != null:
			body.global_position = spawn.global_position


func _spawn_actors() -> void:
	for child in get_children():
		if child.name.begins_with("EnemySpawn") and child.has_meta("kind"):
			var kind := str(child.get_meta("kind"))
			var path := "res://scenes/enemies/%s.tscn" % kind
			if ResourceLoader.exists(path):
				var packed: PackedScene = load(path)
				if packed != null:
					var inst := packed.instantiate()
					inst.global_position = (child as Node2D).global_position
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
						var binst := bpacked.instantiate()
						binst.global_position = (child as Node2D).global_position
						add_child(binst)


func _maybe_show_tutorial() -> void:
	if room_id != "g01":
		return
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null and not bool(sm.current_save.get("tutorial_seen", false)):
		sm.current_save["tutorial_seen"] = true
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			gs.show_hint("WASD — yurish, Space — sakrash, J — hujum, E — muloqot, Esc — pauza")
