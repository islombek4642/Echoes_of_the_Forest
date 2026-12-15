extends RefCounted


func run(runner: TestRunner) -> void:
	var q: Dictionary = QuestRules.initial()
	runner.check(QuestRules.active_id(q) == "q01", "initial active quest is q01")
	runner.check(q.get("q02") == "locked", "q02 starts locked")

	var empty_progress := {
		"abilities": [],
		"bosses_defeated": [],
		"lore": [],
		"ending": null,
		"map_rooms": ["g01"],
		"shards": [],
	}
	var q_early_boss := QuestRules.on_event(q, "boss_defeated", {"boss": "root_warden"}, empty_progress)
	runner.check(q_early_boss.get("q03") == "locked", "boss_defeated on new game leaves q03 locked")

	var retro_progress := {
		"abilities": ["double_jump"],
		"bosses_defeated": [],
		"lore": [],
		"ending": null,
		"map_rooms": ["g01", "g03"],
		"shards": [],
	}
	var q_retro := QuestRules.on_event(q, "enter_room", {"room_id": "g03"}, retro_progress)
	runner.check(q_retro.get("q01") == "done", "q01 done on enter g03")
	runner.check(q_retro.get("q02") == "done", "q02 retroactively done when double_jump already owned")
	runner.check(QuestRules.active_id(q_retro) == "q03", "q03 becomes active after retroactive q02")

	var shard_progress := {
		"abilities": ["double_jump", "dash", "wall_climb", "special_attack"],
		"bosses_defeated": ["root_warden", "echo", "branch_king"],
		"lore": ["lore_1", "lore_2", "lore_3", "lore_4"],
		"ending": null,
		"map_rooms": ["g01"],
		"shards": ["shard_g02", "shard_g05", "shard_c04", "shard_c05", "shard_n03", "shard_n04", "shard_h01", "shard_h03"],
	}
	var q_shards := QuestRules.on_event(q_retro, "enter_room", {"room_id": "h03"}, shard_progress)
	runner.check(q_shards.get("q09") == "done", "q09 done when all 4 lore owned")
	runner.check(QuestRules.active_id(q_shards) == "q10", "q10 active with 8 shards and no ending")
	runner.check(q_shards.get("q10") == "active", "q10 stays active without ending")

	var q_early_end := QuestRules.on_event(q, "ending_chosen", {"ending": "seal"}, empty_progress)
	runner.check(q_early_end.get("q10") == "locked", "ending_chosen does not complete q10 before q09")

	var end_progress := shard_progress.duplicate(true)
	end_progress["ending"] = "seal"
	var q_done := QuestRules.on_event(q_shards, "ending_chosen", {"ending": "seal"}, end_progress)
	runner.check(q_done.get("q10") == "done", "q10 completes after q09 and ending_chosen")
