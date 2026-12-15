extends RefCounted


func run(runner: TestRunner) -> void:
	runner.check(AbilityRules.can_unlock([], "double_jump"), "can unlock double_jump first")
	runner.check(not AbilityRules.can_unlock([], "dash"), "cannot unlock dash before double_jump")
	runner.check(AbilityRules.can_unlock(["double_jump"], "dash"), "can unlock dash after double_jump")
	runner.check(not AbilityRules.can_unlock(["double_jump"], "double_jump"), "cannot re-unlock double_jump")

	var empty_state := {
		"abilities": [],
		"bosses_defeated": [],
		"lore": [],
		"ending": null,
	}
	runner.check(DoorRules.can_pass({}, empty_state), "empty req passes")
	runner.check(DoorRules.deny_reason({}, empty_state) == "", "empty req reason is empty")

	var dash_req := {"ability": "dash"}
	runner.check(not DoorRules.can_pass(dash_req, empty_state), "missing dash denies")
	runner.check(DoorRules.deny_reason(dash_req, empty_state).begins_with("Bu yo‘l uchun qobiliyat kerak:"), "dash deny reason prefix")

	var boss_req := {"boss": "root_warden"}
	runner.check(not DoorRules.can_pass(boss_req, empty_state), "missing boss denies")
	runner.check(DoorRules.deny_reason(boss_req, empty_state) == "Avval bossni yengish kerak", "boss deny reason")

	var lore_req := {"lore": ["lore_1", "lore_2", "lore_3", "lore_4"]}
	var partial_lore_state := {
		"abilities": [],
		"bosses_defeated": [],
		"lore": ["lore_1"],
		"ending": null,
	}
	runner.check(not DoorRules.can_pass(lore_req, partial_lore_state), "partial lore denies")
	runner.check(DoorRules.deny_reason(lore_req, partial_lore_state) == "To‘rtta yozuv yig‘ilishi kerak", "lore deny reason")

	var full_lore_state := {
		"abilities": [],
		"bosses_defeated": [],
		"lore": ["lore_1", "lore_2", "lore_3", "lore_4"],
		"ending": null,
	}
	runner.check(DoorRules.can_pass(lore_req, full_lore_state), "full lore passes")

	var ending_req := {"ending_set": true}
	runner.check(not DoorRules.can_pass(ending_req, empty_state), "null ending denies")
	runner.check(DoorRules.deny_reason(ending_req, empty_state) == "Avval tanlov qilish kerak", "ending deny reason")

	var seal_state := {
		"abilities": [],
		"bosses_defeated": [],
		"lore": [],
		"ending": "seal",
	}
	runner.check(DoorRules.can_pass(ending_req, seal_state), "seal ending passes")
