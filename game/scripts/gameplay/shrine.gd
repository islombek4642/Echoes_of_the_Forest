extends Area3D

@export var ability: String = "double_jump"
var _player_inside: Node = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = body


func _on_body_exited(body: Node) -> void:
	if body == _player_inside:
		_player_inside = null


func _unhandled_input(event: InputEvent) -> void:
	if _player_inside != null and event.is_action_pressed("interact"):
		var vp := get_viewport()
		if vp != null:
			vp.set_input_as_handled()
		interact(_player_inside)


const ABILITY_LABELS := {
	"double_jump": "Ikki marta sakrash",
	"dash": "Dash",
	"wall_climb": "Devorga tirmanish",
	"special_attack": "Maxsus hujum",
}


func interact(player: Node) -> void:
	var sm := get_node_or_null("/root/SaveManager")
	var gs := get_node_or_null("/root/GameState")
	var owned: Array = sm.current_save.get("abilities", []) if sm != null else []
	if not AbilityRules.can_unlock(owned, ability):
		if gs != null:
			gs.show_hint("Avval oldingi ziyoratgohni oching")
		return
	if player != null and player.has_method("grant_ability"):
		player.grant_ability(ability)
	elif sm != null:
		owned.append(ability)
		sm.current_save["abilities"] = owned
	var qm := get_node_or_null("/root/QuestManager")
	if qm != null:
		qm.notify("ability_gained", {"ability": ability})
	if gs != null:
		gs.show_hint("Qobiliyat ochildi: " + str(ABILITY_LABELS.get(ability, ability)))
