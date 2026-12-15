class_name GameFlow
extends RefCounted


static func pauses_simulation(mode: String) -> bool:
	return mode in ["menu", "paused", "dialogue", "ending"]
