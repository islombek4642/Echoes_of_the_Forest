extends RefCounted


func run(runner: TestRunner) -> void:
	runner.check(is_equal_approx(MoveRules.WALK_SPEED, 120.0), "WALK_SPEED is 120")
	runner.check(not MoveRules.jump_allowed(false, 0.0, 0.1, 0, false), "air without coyote or double jump is false")
	runner.check(MoveRules.jump_allowed(false, 0.05, 0.1, 0, false), "coyote time allows jump")
	runner.check(MoveRules.jump_allowed(false, 0.0, 0.1, 0, true), "double jump allows first air jump")
	runner.check(not MoveRules.jump_allowed(false, 0.0, 0.1, 1, true), "double jump disallows second air jump")
	runner.check(not MoveRules.dash_allowed(false, 0.0), "dash not owned is false")
	runner.check(MoveRules.dash_allowed(true, 0.0), "dash owned with 0 cooldown is true")
	runner.check(not MoveRules.dash_allowed(true, 0.3), "dash on cooldown is false")
	runner.check(not MoveRules.wall_climb_allowed(false, true), "wall climb not owned is false")
	runner.check(MoveRules.wall_climb_allowed(true, true), "wall climb owned and on wall is true")

	var bindings := {"attack": "J", "map": "M"}
	runner.check(InputBindings.conflict(bindings, "dash", "J"), "exclusive action dash conflicts with attack on J")
	runner.check(not InputBindings.conflict(bindings, "map", "J"), "non-exclusive action map does not conflict with attack on J")
	runner.check(not InputBindings.conflict(bindings, "attack", "J"), "same action rebinding to its own key does not conflict")
	runner.check(not InputBindings.conflict(bindings, "dash", "K"), "unused key K does not conflict")
