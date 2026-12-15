extends RefCounted


func run(runner: TestRunner) -> void:
	var ids: Array = WorldGraph.ids()
	runner.check(ids.size() == 25, "world has 25 rooms")

	for id in ids:
		var east: String = WorldGraph.neighbor(id, "east")
		if east != "":
			runner.check(WorldGraph.neighbor(east, "west") == id, "east neighbor has west link back for " + id)

	runner.check(WorldGraph.requirement("g06", "east").get("boss") == "root_warden", "g06 east requires root_warden")
	runner.check(WorldGraph.requirement("c06", "east").get("boss") == "echo", "c06 east requires echo")
	runner.check(WorldGraph.requirement("n05", "east").get("boss") == "branch_king", "n05 east requires branch_king")
	runner.check(WorldGraph.internal_gate("c04").get("ability") == "dash", "c04 internal gate requires dash")
	runner.check(WorldGraph.internal_gate("n03").get("ability") == "wall_climb", "n03 internal gate requires wall_climb")
	runner.check(WorldGraph.internal_gate("g01").is_empty(), "g01 has no internal gate")

	var h03_lore: Array = WorldGraph.requirement("h03", "east").get("lore", [])
	runner.check(h03_lore.size() == 4, "h03 east requires 4 lore ids")
	runner.check(WorldGraph.requirement("h04", "east").get("ending_set") == true, "h04 east requires ending_set")
	runner.check(WorldGraph.requirement("g05", "east").is_empty(), "g05 east has no requirement")

	runner.check(WorldGraph.SAVE_POINTS.size() == 8, "8 save points")
	for sp in WorldGraph.SAVE_POINTS:
		runner.check(ids.has(sp), "save point is a valid room: " + sp)

	var expected_shards := ["shard_g02", "shard_g05", "shard_c04", "shard_c05", "shard_n03", "shard_n04", "shard_h01", "shard_h03"]
	runner.check(WorldGraph.SHARDS == expected_shards, "shard list matches spec")
	for s in expected_shards:
		if s == "shard_g05":
			runner.check(WorldGraph.shard_gate(s).get("ability") == "double_jump", "shard_g05 requires double_jump")
		else:
			runner.check(WorldGraph.shard_gate(s).is_empty(), s + " has no gate")

	runner.check(WorldGraph.display_name("g01") == "Boshlanish", "g01 display name")
	runner.check(WorldGraph.display_name("h05") == "O‘rmon yuragi", "h05 display name")
