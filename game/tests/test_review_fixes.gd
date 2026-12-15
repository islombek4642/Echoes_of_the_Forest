extends RefCounted


func run(runner: TestRunner) -> void:
	# Critical #1: Pause, Map, QuestLog must use PROCESS_MODE_ALWAYS (3) so they open during playing
	for path in [
		"res://scenes/main/pause.tscn",
		"res://scenes/ui/map.tscn",
		"res://scenes/ui/quest_log.tscn",
	]:
		var packed: PackedScene = load(path)
		if packed != null:
			var inst := packed.instantiate()
			runner.check(inst.process_mode == Node.PROCESS_MODE_ALWAYS, path + " uses PROCESS_MODE_ALWAYS")
			inst.free()

	# Critical #2 & #3: c04 Pit/InternalGate not overlapped by solid floor or Spawn; g01 has boundary walls
	var g01_packed: PackedScene = load("res://scenes/rooms/g01.tscn")
	if g01_packed != null:
		var g01 := g01_packed.instantiate()
		runner.check(g01.find_child("LeftWall", true, false) != null, "g01 has LeftWall")
		runner.check(g01.find_child("RightWall", true, false) != null, "g01 has RightWall")
		g01.free()

	var c04_packed: PackedScene = load("res://scenes/rooms/c04.tscn")
	if c04_packed != null:
		var c04 := c04_packed.instantiate()
		var spawn := c04.get_node_or_null("Spawn") as Node2D
		var gate := c04.get_node_or_null("InternalGate") as Node2D
		runner.check(spawn != null and gate != null and spawn.position.distance_to(gate.position) > 80.0, "c04 Spawn is outside InternalGate")
		c04.free()

	# Important #4: AudioManager applies saved music/sfx volume on boot
	var sm_script: GDScript = load("res://scripts/managers/save_manager.gd")
	var sm_src := sm_script.source_code
	runner.check(sm_src.contains("set_music_volume") and sm_src.contains("set_sfx_volume"), "SaveManager.apply_settings applies music and sfx volume")

	# Important #7: SettingsMenu has Uzbek labels
	var set_script: GDScript = load("res://scripts/ui/settings_menu.gd")
	runner.check(set_script.source_code.contains("Sakrash"), "settings_menu.gd uses Uzbek action labels")
