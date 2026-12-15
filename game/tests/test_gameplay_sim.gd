extends RefCounted


func run(runner: TestRunner) -> void:
	var gs_src := (load("res://scripts/managers/game_state.gd") as GDScript).source_code
	runner.check(gs_src.contains("call_deferred(\"change_scene_to_file\""), "GameState uses call_deferred for scene changes")

	var door_src := (load("res://scripts/gameplay/door.gd") as GDScript).source_code
	runner.check(door_src.find("set_input_as_handled") < door_src.find("try_enter()"), "door.gd marks input handled before try_enter()")

	var rc_src := (load("res://scripts/gameplay/room_controller.gd") as GDScript).source_code
	runner.check(not rc_src.contains("inst.global_position ="), "room_controller sets local position before add_child")

	var cam_src := (load("res://scripts/gameplay/camera_rig_3d.gd") as GDScript).source_code
	runner.check(cam_src.contains("exp(-follow_speed"), "CameraRig3D uses frame-rate-independent exponential smoothing")

	var player_src := (load("res://scripts/gameplay/player.gd") as GDScript).source_code
	runner.check(player_src.contains("_fire_crossbow"), "Player supports crossbow ranged attack")
	runner.check(InputMap.has_action("shoot"), "InputMap has shoot action for crossbow")
