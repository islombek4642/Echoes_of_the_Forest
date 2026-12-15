extends RefCounted


func run(runner: TestRunner) -> void:
	for id in WorldGraph.ids():
		var packed: PackedScene = load("res://scenes/rooms/%s.tscn" % id)
		runner.check(packed != null, "room scene loads: " + id)
		if packed != null:
			var inst: Node = packed.instantiate()
			runner.check(inst.find_child("Spawn", true, false) != null, "room has Spawn: " + id)
			inst.free()

	var state_no_boss := {
		"abilities": ["double_jump"],
		"bosses_defeated": [],
		"lore": [],
		"ending": null,
	}
	var res_fail: Dictionary = RoomLoader.change_room("g06", "east", state_no_boss)
	runner.check(res_fail.get("ok") == false, "g06 east blocked without root_warden")
	runner.check(res_fail.get("reason") == "Avval bossni yengish kerak", "g06 east deny reason")
	runner.check(res_fail.get("room_id") == "g06", "g06 east stays in g06")

	var state_with_boss := {
		"abilities": ["double_jump"],
		"bosses_defeated": ["root_warden"],
		"lore": [],
		"ending": null,
	}
	var res_ok: Dictionary = RoomLoader.change_room("g06", "east", state_with_boss)
	runner.check(res_ok.get("ok") == true, "g06 east passes with root_warden")
	runner.check(res_ok.get("room_id") == "g07", "g06 east moves to g07")

	var res_h04: Dictionary = RoomLoader.change_room("h04", "east", state_with_boss)
	runner.check(res_h04.get("ok") == false, "h04 east blocked without ending")
	runner.check(res_h04.get("room_id") == "h04", "h04 east stays in h04")
