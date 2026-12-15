extends RefCounted


func run(runner: TestRunner) -> void:
	runner.check(FileAccess.file_exists("res://docs/GDD.md"), "GDD.md exists")
	runner.check(FileAccess.file_exists("res://docs/controls.md"), "controls.md exists")
	runner.check(FileAccess.file_exists("res://docs/changelog.md"), "changelog.md exists")
	runner.check(FileAccess.file_exists("res://docs/test-checklist.md"), "test-checklist.md exists")
	runner.check(FileAccess.file_exists("res://export_presets.cfg"), "export_presets.cfg exists")

	if FileAccess.file_exists("res://docs/GDD.md"):
		var gdd := FileAccess.get_file_as_string("res://docs/GDD.md")
		runner.check(gdd.contains("g01"), "GDD contains g01")
		runner.check(gdd.contains("forest_heart"), "GDD contains forest_heart")
