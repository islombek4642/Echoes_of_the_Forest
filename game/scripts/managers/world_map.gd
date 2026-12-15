class_name WorldMapState
extends Node

signal map_updated(revealed: Array, current_room: String)


func reveal(room_id: String) -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm == null:
		return
	var rooms: Array = sm.current_save.get("map_rooms", [])
	if not rooms.has(room_id):
		rooms.append(room_id)
		sm.current_save["map_rooms"] = rooms
	map_updated.emit(rooms, room_id)


func current() -> String:
	var sm := get_node_or_null("/root/SaveManager")
	if sm == null:
		return "g01"
	return str(sm.current_save.get("room_id", "g01"))


func revealed_rooms() -> Array:
	var sm := get_node_or_null("/root/SaveManager")
	if sm == null:
		return ["g01"]
	return sm.current_save.get("map_rooms", ["g01"])
