extends RefCounted


func run(runner: TestRunner) -> void:
	for eid in EnemyCatalog.enemies():
		var epacked: PackedScene = load("res://scenes/enemies/%s.tscn" % eid)
		runner.check(epacked != null, "enemy scene loads: " + eid)
		if epacked != null:
			var einst := epacked.instantiate()
			runner.check(einst.is_in_group("hurtbox"), eid + " is in hurtbox group")
			einst.free()

	for bid in EnemyCatalog.bosses().keys():
		var bpacked: PackedScene = load("res://scenes/enemies/%s.tscn" % bid)
		runner.check(bpacked != null, "boss scene loads: " + bid)
		if bpacked != null:
			var binst := bpacked.instantiate()
			runner.check(binst.is_in_group("hurtbox"), bid + " is in hurtbox group")
			binst.free()

	var q_scene: PackedScene = load("res://scenes/enemies/qoriqchi.tscn")
	if q_scene != null:
		var q := q_scene.instantiate()
		var max_hp: int = q.health
		runner.check(q.apply_hit("normal") == 0, "qoriqchi normal hit returns 0")
		runner.check(q.health == max_hp, "qoriqchi health unchanged on normal hit")
		runner.check(q.apply_hit("special") == 2, "qoriqchi special hit returns 2")
		q.free()

	var fh_scene: PackedScene = load("res://scenes/enemies/forest_heart.tscn")
	if fh_scene != null:
		var fh := fh_scene.instantiate()
		fh.set_window(false)
		runner.check(fh.apply_hit("special") == 0, "forest_heart closed window special returns 0")
		fh.set_window(true)
		runner.check(fh.apply_hit("special") == 2, "forest_heart open window special returns 2")
		fh.free()
