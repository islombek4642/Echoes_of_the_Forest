class_name TestRunner
extends RefCounted

var _total: int = 0
var _failures: int = 0


func check(cond: bool, name: String) -> void:
	_total += 1
	if not cond:
		_failures += 1
		push_error("FAIL: " + name)


func fail_count() -> int:
	return _failures


func total_count() -> int:
	return _total
