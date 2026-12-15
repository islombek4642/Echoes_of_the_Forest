class_name InputBindings
extends RefCounted

const EXCLUSIVE := ["jump", "attack", "dash", "special", "interact"]


static func conflict(bindings: Dictionary, action: String, key: String) -> bool:
	if not EXCLUSIVE.has(action):
		return false
	for existing_action in EXCLUSIVE:
		if existing_action == action:
			continue
		if str(bindings.get(existing_action, "")) == key:
			return true
	return false
