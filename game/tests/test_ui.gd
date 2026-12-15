extends RefCounted


func run(runner: TestRunner) -> void:
	var raw := FileAccess.get_file_as_string("res://data/dialogue/lines.json")
	runner.check(raw != "", "lines.json exists and is non-empty")
	var parsed: Variant = JSON.parse_string(raw) if raw != "" else null
	runner.check(typeof(parsed) == TYPE_DICTIONARY, "lines.json parses as Dictionary")
	if typeof(parsed) == TYPE_DICTIONARY:
		var h04: Dictionary = parsed.get("h04", {})
		var choices: Array = h04.get("choices", [])
		var ids: Array = []
		for c in choices:
			ids.append(str(c.get("id", "")))
		runner.check(ids.has("seal") and ids.has("release"), "h04 dialogue has seal and release choices")

	runner.check(EndingScreen.text_for("seal") == "Yurak muhrlandi. O‘rmon saqlanadi.", "seal ending text")
	runner.check(EndingScreen.text_for("release") == "Aks-sado erkin. O‘rmon jonlandi.", "release ending text")
	runner.check(MapView.revealed_count(["g01"]) == 1, "MapView.revealed_count(['g01']) is 1")

	var end_scene: PackedScene = load("res://scenes/main/ending.tscn")
	runner.check(end_scene != null, "ending.tscn loads")
	if end_scene != null:
		var inst := end_scene.instantiate()
		runner.check(inst.find_child("ToTitle", true, false) != null, "ending.tscn has ToTitle button")
		inst.free()
