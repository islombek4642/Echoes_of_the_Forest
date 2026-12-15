class_name SaveRules
extends RefCounted

const VERSION := 1
const MAX_HEALTH := 5


static func new_game() -> Dictionary:
	return {
		"version": VERSION,
		"room_id": "g01",
		"health": MAX_HEALTH,
		"abilities": [],
		"bosses_defeated": [],
		"lore": [],
		"shards": [],
		"map_rooms": ["g01"],
		"quests": QuestRules.initial(),
		"ending": null,
		"save_point": "g01",
		"tutorial_seen": false,
	}


static func validate(data: Variant) -> Dictionary:
	if typeof(data) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Saqlash fayli buzuq"}
	var d: Dictionary = data
	if int(d.get("version", -1)) != VERSION:
		return {"ok": false, "error": "Saqlash versiyasi mos emas"}
	if typeof(d.get("room_id", null)) != TYPE_STRING or str(d.get("room_id", "")) == "":
		return {"ok": false, "error": "Xona identifikatori noto‘g‘ri"}
	return {"ok": true, "error": ""}


static func apply_save_point(data: Dictionary, room_id: String) -> Dictionary:
	var next := data.duplicate(true)
	next["health"] = MAX_HEALTH
	next["save_point"] = room_id
	next["room_id"] = room_id
	return next


static func death_snapshot(data: Dictionary) -> Dictionary:
	var next := data.duplicate(true)
	next["room_id"] = str(next.get("save_point", "g01"))
	next["health"] = MAX_HEALTH
	return next


static func continue_target(data: Dictionary) -> String:
	var ending: Variant = data.get("ending", null)
	var bosses: Array = data.get("bosses_defeated", [])
	if (ending == "seal" or ending == "release") and bosses.has("forest_heart"):
		return "ending"
	return str(data.get("room_id", "g01"))
