class_name ModernTheme
extends RefCounted


static func build() -> Theme:
	var t := Theme.new()

	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.04, 0.08, 0.07, 0.86)
	panel_sb.border_color = Color(0.28, 0.82, 0.58, 0.45)
	panel_sb.set_border_width_all(2)
	panel_sb.set_corner_radius_all(12)
	panel_sb.set_content_margin_all(16)
	t.set_stylebox("panel", "PanelContainer", panel_sb)

	var btn_normal := StyleBoxFlat.new()
	btn_normal.bg_color = Color(0.09, 0.16, 0.14, 0.9)
	btn_normal.border_color = Color(0.32, 0.78, 0.58, 0.45)
	btn_normal.set_border_width_all(1)
	btn_normal.set_corner_radius_all(8)
	btn_normal.set_content_margin_all(10)

	var btn_hover := btn_normal.duplicate() as StyleBoxFlat
	btn_hover.bg_color = Color(0.14, 0.28, 0.23, 0.96)
	btn_hover.border_color = Color(0.45, 0.95, 0.72, 0.9)

	var btn_pressed := btn_normal.duplicate() as StyleBoxFlat
	btn_pressed.bg_color = Color(0.06, 0.12, 0.1, 1.0)

	var btn_disabled := btn_normal.duplicate() as StyleBoxFlat
	btn_disabled.bg_color = Color(0.08, 0.1, 0.09, 0.45)
	btn_disabled.border_color = Color(0.3, 0.35, 0.33, 0.25)

	t.set_stylebox("normal", "Button", btn_normal)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("focus", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_pressed)
	t.set_stylebox("disabled", "Button", btn_disabled)
	t.set_color("font_color", "Button", Color(0.92, 0.97, 0.94))
	t.set_color("font_hover_color", "Button", Color(1.0, 1.0, 1.0))
	t.set_color("font_disabled_color", "Button", Color(0.5, 0.56, 0.53, 0.6))
	t.set_font_size("font_size", "Button", 18)
	t.set_font_size("font_size", "Label", 18)
	t.set_color("font_color", "Label", Color(0.92, 0.97, 0.94))

	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.08, 0.08, 0.11, 0.85)
	bar_bg.set_corner_radius_all(6)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.85, 0.22, 0.35, 0.95)
	bar_fill.set_corner_radius_all(6)
	t.set_stylebox("background", "ProgressBar", bar_bg)
	t.set_stylebox("fill", "ProgressBar", bar_fill)

	return t


static func pop_in(node: Control) -> void:
	if node == null or not node.is_inside_tree():
		return
	node.pivot_offset_ratio = Vector2(0.5, 0.5)
	node.scale = Vector2(0.92, 0.92)
	node.modulate.a = 0.0
	var tw := node.create_tween().set_parallel(true)
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(node, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "modulate:a", 1.0, 0.16)
