class_name AbilityRules
extends RefCounted

const UNLOCK_ORDER := [
	"double_jump",
	"dash",
	"wall_climb",
	"special_attack",
]


static func has_ability(abilities: Array, id: String) -> bool:
	return abilities.has(id)


static func can_unlock(abilities: Array, id: String) -> bool:
	for next_id in UNLOCK_ORDER:
		if not abilities.has(next_id):
			return next_id == id
	return false
