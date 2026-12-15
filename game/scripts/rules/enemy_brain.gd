class_name EnemyBrain
extends RefCounted


static func next_state(current: String, event: String) -> String:
	if current == "dead":
		return "dead"
	if event == "die":
		return "dead"
	if event == "hurt":
		return "hurt"
	match current:
		"patrol":
			if event == "see":
				return "alert"
		"alert":
			if event == "windup_done":
				return "attack"
		"attack":
			if event == "recover":
				return "patrol"
			if event == "see":
				return "alert"
		"hurt":
			if event == "recover":
				return "patrol"
	return current
