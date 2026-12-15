class_name QuestRules
extends RefCounted

const QUEST_ORDER := [
	"q01", "q02", "q03", "q04", "q05",
	"q06", "q07", "q08", "q09", "q10",
]

const QUEST_TITLES := {
	"q01": "O‘rmon chetiga yet",
	"q02": "Ikki marta sakrashni ol",
	"q03": "Ildiz qo‘riqchisini yeng",
	"q04": "Dashni ol",
	"q05": "Aks-sadoni yeng",
	"q06": "Devorga tirmanishni ol",
	"q07": "Shox qirolni yeng",
	"q08": "Maxsus hujumni ol",
	"q09": "To‘rtta yozuvni yig‘",
	"q10": "Yurak oldida tanlov",
}

const LORE_IDS := ["lore_1", "lore_2", "lore_3", "lore_4"]


static func initial() -> Dictionary:
	var result := {}
	for i in range(QUEST_ORDER.size()):
		var qid: String = QUEST_ORDER[i]
		result[qid] = "active" if i == 0 else "locked"
	return result


static func active_id(quests: Dictionary) -> String:
	for qid in QUEST_ORDER:
		if quests.get(qid, "locked") == "active":
			return qid
	return ""


static func on_event(quests: Dictionary, event: String, payload: Dictionary, progress: Dictionary) -> Dictionary:
	var next := quests.duplicate(true)
	for qid in QUEST_ORDER:
		if not next.has(qid):
			next[qid] = "locked"

	while true:
		var curr := active_id(next)
		if curr == "":
			break
		if not _is_completed(curr, event, payload, progress):
			break
		next[curr] = "done"
		var idx := QUEST_ORDER.find(curr)
		if idx >= 0 and idx + 1 < QUEST_ORDER.size():
			var upcoming: String = QUEST_ORDER[idx + 1]
			if next.get(upcoming, "locked") == "locked":
				next[upcoming] = "active"
		else:
			break
	return next


static func _is_completed(qid: String, event: String, payload: Dictionary, progress: Dictionary) -> bool:
	var abilities: Array = progress.get("abilities", [])
	var bosses: Array = progress.get("bosses_defeated", [])
	var lore: Array = progress.get("lore", [])
	var map_rooms: Array = progress.get("map_rooms", [])
	var ending: Variant = progress.get("ending", null)

	match qid:
		"q01":
			return (event == "enter_room" and payload.get("room_id", "") == "g03") or map_rooms.has("g03")
		"q02":
			return (event == "ability_gained" and payload.get("ability", "") == "double_jump") or abilities.has("double_jump")
		"q03":
			return (event == "boss_defeated" and payload.get("boss", "") == "root_warden") or bosses.has("root_warden")
		"q04":
			return (event == "ability_gained" and payload.get("ability", "") == "dash") or abilities.has("dash")
		"q05":
			return (event == "boss_defeated" and payload.get("boss", "") == "echo") or bosses.has("echo")
		"q06":
			return (event == "ability_gained" and payload.get("ability", "") == "wall_climb") or abilities.has("wall_climb")
		"q07":
			return (event == "boss_defeated" and payload.get("boss", "") == "branch_king") or bosses.has("branch_king")
		"q08":
			return (event == "ability_gained" and payload.get("ability", "") == "special_attack") or abilities.has("special_attack")
		"q09":
			var effective_lore: Array = payload.get("lore", lore) if event == "lore_changed" and payload.has("lore") else lore
			for lid in LORE_IDS:
				if not effective_lore.has(lid):
					return false
			return true
		"q10":
			var effective_ending: Variant = payload.get("ending", ending) if event == "ending_chosen" else ending
			return effective_ending == "seal" or effective_ending == "release"
	return false
