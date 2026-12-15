extends RefCounted


func run(runner: TestRunner) -> void:
	runner.check(1 == 1, "smoke")
