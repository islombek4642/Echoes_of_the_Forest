class_name EndingRules
extends RefCounted


static func choose(current: Variant, choice: String) -> Variant:
	if current == "seal" or current == "release":
		return current
	if choice == "seal" or choice == "release":
		return choice
	return current
