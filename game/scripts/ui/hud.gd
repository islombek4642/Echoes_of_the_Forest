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
@onready var quest_panel: PanelContainer = $Root/QuestPanel
@onready var quest_label: Label = $Root/QuestPanel/QuestLabel
@onready var hint_panel: PanelContainer = $Root/HintPanel
@onready var hint_label: Label = $Root/HintPanel/HintLabel
@onready var boss_box: VBoxContainer = $Root/BossBox
@onready var boss_name_label: Label = $Root/BossBox/BossName
@onready var boss_bar: ProgressBar = $Root/BossBox/BossBar
@onready var menu_button: Button = $Root/TopBar/MenuButton

var _hint_timer: float = 0.0


func _ready() -> void:
	if root_control != null:
		root_control.theme = ModernTheme.build()
	if is_inside_tree():
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			gs.hint_requested.connect(_on_hint_requested)
		var qm := get_node_or_null("/root/QuestManager")
		if qm != null and qm.has_signal("quests_updated"):
			qm.quests_updated.connect(func(_q: Dictionary) -> void: _refresh())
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
	if boss_box != null:
		boss_box.visible = false
	if menu_button != null:
		menu_button.pressed.connect(_on_menu_pressed)
	_refresh()


func _on_menu_pressed() -> void:
	var am := get_node_or_null("/root/AudioManager") if is_inside_tree() else null
	if am != null:
		am.play_sfx("ui_click", 0.04)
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
			var hearts := ""
			for i in range(SaveRules.MAX_HEALTH):
				hearts += "♥ " if i < hp else "♡ "
			health_label.text = hearts.strip_edges()
		if room_label != null:
			var rid := str(sm.current_save.get("room_id", "g01"))
			room_label.text = WorldGraph.display_name(rid)
		if abilities_label != null:
			var ab: Array = sm.current_save.get("abilities", [])
			var names: Array[String] = []
			for a in ab:
				names.append(str(ABILITY_LABELS.get(a, a)))
			abilities_label.text = "Qobiliyat: " + (", ".join(names) if names.size() > 0 else "yo‘q")
		if quest_label != null and quest_panel != null:
			var quests: Dictionary = sm.current_save.get("quests", QuestRules.initial())
			var active_q := QuestRules.active_id(quests)
			quest_panel.visible = active_q != ""
			if active_q != "":
				quest_label.text = "Maqsad: " + str(QuestRules.QUEST_TITLES.get(active_q, active_q))

	var boss := get_tree().get_first_node_in_group("boss")
	if boss_box != null and boss_bar != null:
		if boss != null and is_instance_valid(boss):
			boss_box.visible = true
			var bid := str(boss.get("boss_id"))
			if boss_name_label != null:
				boss_name_label.text = str(EnemyCatalog.bosses().get(bid, {}).get("name", bid))
			boss_bar.max_value = int(boss.get("max_health"))
			boss_bar.value = int(boss.get("health"))
		else:
			boss_box.visible = false


func _on_hint_requested(text: String) -> void:
	if hint_label != null and hint_panel != null:
		hint_label.text = text
		hint_panel.visible = true
		ModernTheme.pop_in(hint_panel)
		_hint_timer = 3.5
