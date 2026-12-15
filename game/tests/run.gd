extends SceneTree


func _init() -> void:
	var runner := TestRunner.new()
	var dir := DirAccess.open("res://tests")
	if dir == null:
		push_error("Cannot open res://tests")
		quit(1)
		return
	var files: Array[String] = []
	dir.list_dir_begin()
	var fname := dir.get_next()
	while fname != "":
		if fname.begins_with("test_") and fname.ends_with(".gd"):
			files.append(fname)
		fname = dir.get_next()
	dir.list_dir_end()
	files.sort()
	for f in files:
		var script: GDScript = load("res://tests/" + f)
		if script == null:
			runner.check(false, "load " + f)
			continue
		var instance = script.new()
		instance.run(runner)
	print("Tests run: %d checks, %d failed" % [runner.total_count(), runner.fail_count()])
	quit(1 if runner.fail_count() > 0 else 0)
