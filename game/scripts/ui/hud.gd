extends CanvasLayer

const ABILITY_LABELS := {
	"double_jump": "Ikki marta sakrash",
	"dash": "Dash",
	"wall_climb": "Devorga tirmanish",
	"special_attack": "Maxsus hujum",
}

@onready var root_control: Control = $Root
@onready var health_label: Label = $Root/TopBar/HealthPanel/HealthLabel
@onready var room_label: Label = $Root/TopBar/RoomLabel
@onready var abilities_label: Label = $Root/TopBar/AbilitiesPanel/AbilitiesLabel
@onready var hint_panel: PanelContainer = $Root/HintPanel
@onready var hint_label: Label = $Root/HintPanel/HintLabel
@onready var boss_bar: ProgressBar = $Root/BossBar
@onready var menu_button: Button = $Root/TopBar/MenuButton

var _hint_timer: float = 0.0


func _ready() -> void:
	if root_control != null:
		root_control.theme = ModernTheme.build()
	if is_inside_tree():
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			gs.hint_requested.connect(_on_hint_requested)
		var player := get_tree().get_first_node_in_group("player")
		if player != null:
			if player.has_signal("health_changed"):
				player.health_changed.connect(func(_h: int) -> void: _refresh())
			if player.has_signal("abilities_changed"):
				player.abilities_changed.connect(func(_a: Array) -> void: _refresh())
		var boss := get_tree().get_first_node_in_group("boss")
		if boss != null and boss.has_signal("health_changed"):
			boss.health_changed.connect(func(_h: int, _m: int) -> void: _refresh())
			if boss.has_signal("defeated"):
				boss.defeated.connect(func(_id: String) -> void: _refresh())
	if hint_panel != null:
		hint_panel.visible = false
	if boss_bar != null:
		boss_bar.visible = false
	if menu_button != null:
		menu_button.pressed.connect(_on_menu_pressed)
	_refresh()


func _on_menu_pressed() -> void:
	var pm := find_child("PauseMenu", true, false)
	if pm != null and pm.has_method("open_pause"):
		pm.open_pause()


func _process(delta: float) -> void:
	if _hint_timer > 0.0:
		_hint_timer -= delta
		if _hint_timer <= 0.0 and hint_panel != null:
			hint_panel.visible = false


func _refresh() -> void:
	if not is_inside_tree():
		return
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		var hp := int(sm.current_save.get("health", 5))
		if health_label != null:
			health_label.text = "Jon: %d/%d" % [hp, SaveRules.MAX_HEALTH]
		if room_label != null:
			var rid := str(sm.current_save.get("room_id", "g01"))
			room_label.text = WorldGraph.display_name(rid)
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
	if hint_label != null and hint_panel != null:
		hint_label.text = text
		hint_panel.visible = true
		ModernTheme.pop_in(hint_panel)
		_hint_timer = 3.5
