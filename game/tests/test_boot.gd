extends RefCounted


func run(runner: TestRunner) -> void:
	var main_scene := str(ProjectSettings.get_setting("application/run/main_scene", ""))
	runner.check(main_scene.contains("title.tscn"), "main_scene contains title.tscn")
	runner.check(InputMap.has_action("pause"), "InputMap has pause action")

	var packed: PackedScene = load("res://scenes/main/title.tscn")
	runner.check(packed != null, "title.tscn loads")
	if packed != null:
		var inst: Node = packed.instantiate()
		runner.check(inst.find_child("NewGame", true, false) != null, "title has NewGame button")
		runner.check(inst.find_child("Continue", true, false) != null, "title has Continue button")
		runner.check(inst.find_child("Settings", true, false) != null, "title has Settings button")
		runner.check(inst.find_child("Quit", true, false) != null, "title has Quit button")
		inst.free()
