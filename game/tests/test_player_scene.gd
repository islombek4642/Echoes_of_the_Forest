extends RefCounted


func run(runner: TestRunner) -> void:
	var packed: PackedScene = load("res://scenes/player/player.tscn")
	runner.check(packed != null, "player.tscn loads")
	if packed == null:
		return
	var player: Node = packed.instantiate()
	runner.check(player.is_in_group("player"), "player is in group player")
	runner.check(player.health() == 5, "player starts with 5 health")

	player.grant_ability("dash")
	runner.check(player.abilities().has("dash"), "grant_ability adds dash")

	player.take_damage(1)
	runner.check(player.health() == 4, "take_damage(1) reduces health to 4")

	player.take_damage(1)
	runner.check(player.health() == 4, "take_damage(1) during iframes keeps health at 4")

	# Reset iframes via a fresh instance to test begin_dash invulnerability
	var p2: Node = packed.instantiate()
	p2.grant_ability("dash")
	p2.begin_dash()
	p2.take_damage(1)
	runner.check(p2.health() == 5, "begin_dash grants iframes against take_damage")

	player.free()
	p2.free()
