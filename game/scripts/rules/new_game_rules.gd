class_name NewGameRules
extends RefCounted


static func needs_confirm(save_exists: bool) -> bool:
	return save_exists


static func may_replace(save_exists: bool, confirmed: bool) -> bool:
	if not save_exists:
		return true
	return confirmed
