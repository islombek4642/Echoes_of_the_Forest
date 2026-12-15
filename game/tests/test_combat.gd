extends RefCounted


func run(runner: TestRunner) -> void:
	var hit1: Dictionary = CombatRules.apply_player_damage(5, 0.0, 1)
	runner.check(hit1.get("health") == 4, "health drops from 5 to 4")
	runner.check(is_equal_approx(hit1.get("iframes_left", 0.0), 0.7), "iframes set to 0.7")

	var hit2: Dictionary = CombatRules.apply_player_damage(4, 0.2, 1)
	runner.check(hit2.get("health") == 4, "health stays 4 during iframes")
	runner.check(is_equal_approx(hit2.get("iframes_left", 0.0), 0.2), "iframes stay 0.2 when active")

	runner.check(CombatRules.attack_damage("normal", "forest_heart", true) == 0, "normal hit on forest_heart is 0")
	runner.check(CombatRules.attack_damage("special", "forest_heart", false) == 0, "special hit on closed forest_heart is 0")
	runner.check(CombatRules.attack_damage("special", "forest_heart", true) == 2, "special hit on open forest_heart is 2")
	runner.check(CombatRules.attack_damage("normal", "qoriqchi", true) == 0, "normal hit on qoriqchi is 0")
	runner.check(CombatRules.attack_damage("special", "qoriqchi", false) == 2, "special hit on qoriqchi is 2")
	runner.check(CombatRules.attack_damage("normal", "qovoq", false) == 1, "normal hit on qovoq is 1")

	runner.check(EndingRules.choose(null, "seal") == "seal", "choose seal from null")
	runner.check(EndingRules.choose("seal", "release") == "seal", "choose release after seal stays seal")
	runner.check(EndingRules.choose(null, "other") == null, "invalid choice keeps null")

	runner.check(not GameFlow.pauses_simulation("playing"), "playing does not pause simulation")
	runner.check(GameFlow.pauses_simulation("paused"), "paused pauses simulation")
	runner.check(GameFlow.pauses_simulation("menu"), "menu pauses simulation")
	runner.check(GameFlow.pauses_simulation("dialogue"), "dialogue pauses simulation")
	runner.check(GameFlow.pauses_simulation("ending"), "ending pauses simulation")

	runner.check(NewGameRules.needs_confirm(true), "needs_confirm true when save exists")
	runner.check(not NewGameRules.needs_confirm(false), "needs_confirm false when no save")
	runner.check(not NewGameRules.may_replace(true, false), "may_replace false without confirm")
	runner.check(NewGameRules.may_replace(true, true), "may_replace true with confirm")
	runner.check(NewGameRules.may_replace(false, false), "may_replace true when no save exists")
