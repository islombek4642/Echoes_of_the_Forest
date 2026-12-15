class_name DoorRules
extends RefCounted


static func can_pass(req: Dictionary, state: Dictionary) -> bool:
	return deny_reason(req, state) == ""


static func deny_reason(req: Dictionary, state: Dictionary) -> String:
	if req.is_empty():
		return ""
	if req.has("ability"):
		var ability_id: String = str(req["ability"])
		var abilities: Array = state.get("abilities", [])
		if not abilities.has(ability_id):
			return "Bu yo‘l uchun qobiliyat kerak: " + ability_id
	if req.has("boss"):
		var boss_id: String = str(req["boss"])
		var bosses: Array = state.get("bosses_defeated", [])
		if not bosses.has(boss_id):
			return "Avval bossni yengish kerak"
	if req.has("lore"):
		var required_lore: Array = req["lore"]
		var owned_lore: Array = state.get("lore", [])
		for lore_id in required_lore:
			if not owned_lore.has(lore_id):
				return "To‘rtta yozuv yig‘ilishi kerak"
	if req.get("ending_set", false):
		var ending: Variant = state.get("ending", null)
		if ending != "seal" and ending != "release":
			return "Avval tanlov qilish kerak"
	return ""
