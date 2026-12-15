extends RefCounted


func run(runner: TestRunner) -> void:
	var path := "user://test_save.json"
	var bak_path := path + ".bak"
	_cleanup(path, bak_path)

	var fresh: Dictionary = SaveRules.new_game()
	runner.check(fresh.get("version") == 1, "new_game version is 1")
	runner.check(fresh.get("room_id") == "g01", "new_game room_id is g01")
	runner.check(fresh.get("tutorial_seen") == false, "new_game tutorial_seen is false")

	SaveFiles.write_save(fresh, path)
	var read_ok: Dictionary = SaveFiles.read_save(path)
	runner.check(read_ok.get("ok") == true, "round-trip save ok is true")
	runner.check(read_ok.get("data", {}).get("room_id") == "g01", "round-trip room_id is g01")

	var f_v2 := FileAccess.open(path, FileAccess.WRITE)
	f_v2.store_string("{\"version\": 2}")
	f_v2.close()
	var read_v2: Dictionary = SaveFiles.read_save(path)
	runner.check(read_v2.get("ok") == false, "version 2 rejected")
	runner.check(FileAccess.file_exists(path), "version 2 original file remains")

	var f_bad := FileAccess.open(path, FileAccess.WRITE)
	f_bad.store_string("not-json")
	f_bad.close()
	var read_bad: Dictionary = SaveFiles.read_save(path)
	runner.check(read_bad.get("ok") == false, "corrupt json rejected")
	runner.check(FileAccess.file_exists(path), "corrupt json original remains")
	runner.check(FileAccess.get_file_as_string(path) == "not-json", "corrupt json bytes unchanged")
	runner.check(FileAccess.file_exists(bak_path), "corrupt json bak exists")

	var snap_in := {
		"version": 1,
		"room_id": "g06",
		"save_point": "g01",
		"health": 0,
		"bosses_defeated": ["root_warden"],
		"abilities": [],
		"lore": [],
		"shards": [],
		"map_rooms": ["g01", "g06"],
		"quests": QuestRules.initial(),
		"ending": null,
		"tutorial_seen": true,
	}
	var snap_out: Dictionary = SaveRules.death_snapshot(snap_in)
	runner.check(snap_out.get("room_id") == "g01", "death_snapshot restores save_point room")
	runner.check(snap_out.get("health") == 5, "death_snapshot restores health to 5")
	runner.check(snap_out.get("bosses_defeated") == ["root_warden"], "death_snapshot keeps bosses_defeated")
	runner.check(snap_out.get("save_point") == "g01", "death_snapshot keeps save_point")

	var end_save := {
		"room_id": "h05",
		"ending": "seal",
		"bosses_defeated": ["forest_heart"],
	}
	runner.check(SaveRules.continue_target(end_save) == "ending", "continue_target returns ending when forest_heart defeated and ending set")

	var mid_save := {
		"room_id": "c03",
		"ending": null,
		"bosses_defeated": [],
	}
	runner.check(SaveRules.continue_target(mid_save) == "c03", "continue_target returns room_id when ending null")

	_cleanup(path, bak_path)


func _cleanup(path: String, bak_path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if FileAccess.file_exists(bak_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(bak_path))
