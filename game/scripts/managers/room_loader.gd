class_name RoomLoader
extends RefCounted


static func change_room(from_id: String, direction: String, state: Dictionary, tree: SceneTree = null) -> Dictionary:
	var next_id: String = WorldGraph.neighbor(from_id, direction)
	if next_id == "":
		return {"ok": false, "room_id": from_id, "reason": "Bu tomonda yo‘l yo‘q"}
	var req: Dictionary = WorldGraph.requirement(from_id, direction)
	if not DoorRules.can_pass(req, state):
		return {"ok": false, "room_id": from_id, "reason": DoorRules.deny_reason(req, state)}
	if tree != null:
		var wm := tree.root.get_node_or_null("WorldMap")
		if wm != null:
			wm.reveal(next_id)
	return {"ok": true, "room_id": next_id, "reason": ""}
