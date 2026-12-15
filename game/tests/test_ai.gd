extends RefCounted


func run(runner: TestRunner) -> void:
	runner.check(EnemyBrain.next_state("patrol", "see") == "alert", "patrol + see -> alert")
	runner.check(EnemyBrain.next_state("alert", "windup_done") == "attack", "alert + windup_done -> attack")
	runner.check(EnemyBrain.next_state("attack", "recover") == "patrol", "attack + recover -> patrol")
	runner.check(EnemyBrain.next_state("attack", "see") == "alert", "attack + see -> alert")
	runner.check(EnemyBrain.next_state("patrol", "hurt") == "hurt", "patrol + hurt -> hurt")
	runner.check(EnemyBrain.next_state("hurt", "recover") == "patrol", "hurt + recover -> patrol")
	runner.check(EnemyBrain.next_state("hurt", "die") == "dead", "hurt + die -> dead")
	runner.check(EnemyBrain.next_state("dead", "hurt") == "dead", "dead + hurt stays dead")

	runner.check(BossBrain.phase(6, 10) == 1, "boss health 6/10 is phase 1")
	runner.check(BossBrain.phase(5, 10) == 2, "boss health 5/10 is phase 2")

	var enemies: Array = EnemyCatalog.enemies()
	var bosses: Dictionary = EnemyCatalog.bosses()
	runner.check(enemies.size() == 8, "catalog has 8 enemies")
	runner.check(bosses.size() == 4, "catalog has 4 bosses")
	runner.check(enemies.has("qoriqchi"), "qoriqchi is in enemy list")
	runner.check(not bosses.has("qoriqchi"), "qoriqchi is not in boss list")
	runner.check(bosses.get("forest_heart", {}).get("room") == "h05", "forest_heart room is h05")
	runner.check(bosses.get("forest_heart", {}).get("max_health") == 16, "forest_heart max_health is 16")
	runner.check(bosses.get("root_warden", {}).get("max_health") == 10, "root_warden max_health is 10")
