extends Area3D

@export var kind: String = "shard"
@export var pickup_id: String = ""

var _t: float = 0.0
@onready var visual: Node3D = $Visual


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var sm := get_node_or_null("/root/SaveManager") if is_inside_tree() else null
	if sm != null:
		var list_key := "shards" if kind == "shard" else "lore"
		if sm.current_save.get(list_key, []).has(pickup_id):
			queue_free()


func _process(delta: float) -> void:
	_t += delta
	if visual != null:
		visual.rotation.y += 2.2 * delta
		visual.position.y = 0.65 + sin(_t * 3.0) * 0.14


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		collect()


func collect() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	var gs := get_node_or_null("/root/GameState")
	var state: Dictionary = sm.current_save if sm != null else {}
	if kind == "shard":
		var req: Dictionary = WorldGraph.shard_gate(pickup_id)
		if not DoorRules.can_pass(req, state):
			if gs != null:
				gs.show_hint(DoorRules.deny_reason(req, state))
			return
		var shards: Array = state.get("shards", [])
		if not shards.has(pickup_id):
			shards.append(pickup_id)
			if sm != null:
				sm.current_save["shards"] = shards
	elif kind == "lore":
		var lore: Array = state.get("lore", [])
		if not lore.has(pickup_id):
			lore.append(pickup_id)
			if sm != null:
				sm.current_save["lore"] = lore
			var qm := get_node_or_null("/root/QuestManager")
			if qm != null:
				qm.notify("lore_changed", {"lore": lore})
		var dlg := get_tree().root.find_child("DialogueBox", true, false)
		if dlg != null and dlg.has_method("open_entry"):
			dlg.open_entry(pickup_id)
	queue_free()
