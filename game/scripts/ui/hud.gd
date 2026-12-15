extends CanvasLayer

@onready var health_label: Label = $TopBar/HealthLabel
@onready var abilities_label: Label = $TopBar/AbilitiesLabel
@onready var hint_label: Label = $HintLabel
@onready var boss_bar: ProgressBar = $BossBar

var _hint_timer: float = 0.0


func _ready() -> void:
	if is_inside_tree():
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			gs.hint_requested.connect(_on_hint_requested)
	if hint_label != null:
		hint_label.text = ""
	if boss_bar != null:
		boss_bar.visible = false
	_refresh()


func _process(delta: float) -> void:
	if _hint_timer > 0.0:
		_hint_timer -= delta
		if _hint_timer <= 0.0 and hint_label != null:
			hint_label.text = ""
	_refresh()


const ABILITY_LABELS := {
	"double_jump": "Ikki marta sakrash",
	"dash": "Dash",
	"wall_climb": "Devorga tirmanish",
	"special_attack": "Maxsus hujum",
}


func _refresh() -> void:
	if not is_inside_tree():
		return
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		if health_label != null:
			health_label.text = "Jon: %d/%d" % [int(sm.current_save.get("health", 5)), SaveRules.MAX_HEALTH]
		if abilities_label != null:
			var ab: Array = sm.current_save.get("abilities", [])
			var names: Array[String] = []
			for a in ab:
				names.append(str(ABILITY_LABELS.get(a, a)))
			abilities_label.text = "Qobiliyat: " + (", ".join(names) if names.size() > 0 else "yo‘q")
	var boss := get_tree().get_first_node_in_group("boss")
	if boss_bar != null:
		if boss != null and is_instance_valid(boss):
			boss_bar.visible = true
			boss_bar.max_value = int(boss.get("max_health"))
			boss_bar.value = int(boss.get("health"))
		else:
			boss_bar.visible = false


func _on_hint_requested(text: String) -> void:
	if hint_label != null:
		hint_label.text = text
		_hint_timer = 3.0
