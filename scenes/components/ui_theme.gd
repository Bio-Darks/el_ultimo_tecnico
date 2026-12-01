class_name UiTheme
extends RefCounted

const PAPER := Color(0.010, 0.020, 0.014)
const PAPER_LIGHT := Color(0.022, 0.048, 0.031)
const INK := Color(0.55, 1.0, 0.65)
const INK_SOFT := Color(0.30, 0.68, 0.42)
const RED := Color(1.0, 0.27, 0.20)
const GREEN := Color(0.25, 0.95, 0.50)
const BROWN := Color(0.58, 0.72, 0.42)
const GRAPHITE := Color(0.015, 0.020, 0.016)
const LINE := Color(0.08, 0.32, 0.16)
const GOLD := Color(1.0, 0.68, 0.22)


static func with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, alpha)


static func make_theme() -> Theme:
	var theme := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Consolas", "Courier New", "monospace"])
	theme.default_font = font
	theme.default_font_size = 16

	theme.set_color("font_color", "Label", INK)
	theme.set_font_size("font_size", "Label", 16)
	theme.set_color("font_color", "RichTextLabel", INK)
	theme.set_color("font_color", "Button", INK)
	theme.set_color("font_hover_color", "Button", GREEN)
	theme.set_color("font_pressed_color", "Button", GRAPHITE)
	theme.set_color("font_disabled_color", "Button", with_alpha(INK, 0.28))
	theme.set_font_size("font_size", "Button", 14)
	theme.set_stylebox("normal", "Button", stylebox(PAPER_LIGHT, LINE, 1, 2, 9))
	theme.set_stylebox("hover", "Button", stylebox(Color(0.035, 0.08, 0.045), GREEN, 1, 2, 9))
	theme.set_stylebox("pressed", "Button", stylebox(GREEN, GREEN, 1, 2, 9))
	theme.set_stylebox(
		"disabled", "Button", stylebox(Color(0.02, 0.03, 0.022), with_alpha(LINE, 0.5), 1, 2, 9)
	)
	theme.set_stylebox("focus", "Button", stylebox(Color(0, 0, 0, 0), GREEN, 1, 2, 0))

	theme.set_stylebox("panel", "PanelContainer", panel_style())
	theme.set_stylebox("panel", "Panel", panel_style())
	theme.set_stylebox("panel", "PopupPanel", panel_style())
	theme.set_stylebox("panel", "AcceptDialog", panel_style(PAPER_LIGHT, LINE, 1, 3, 16))
	theme.set_stylebox("panel", "ConfirmationDialog", panel_style(PAPER_LIGHT, LINE, 1, 3, 16))

	theme.set_stylebox("separator", "HSeparator", stylebox(LINE, Color(0, 0, 0, 0), 0, 0, 0))
	theme.set_constant("separation", "HSeparator", 1)
	theme.set_stylebox(
		"separator", "VSeparator", stylebox(with_alpha(LINE, 0.7), Color(0, 0, 0, 0), 0, 0, 0)
	)

	theme.set_stylebox(
		"background", "ProgressBar", stylebox(Color(0.008, 0.02, 0.012), LINE, 1, 1, 0)
	)
	theme.set_stylebox("fill", "ProgressBar", stylebox(GREEN, GREEN, 0, 1, 0))
	theme.set_color("font_color", "ProgressBar", INK)
	theme.set_font_size("font_size", "ProgressBar", 11)

	theme.set_constant("separation", "BoxContainer", 8)
	theme.set_constant("separation", "VBoxContainer", 8)
	theme.set_constant("separation", "HBoxContainer", 10)
	theme.set_constant("separation", "GridContainer", 8)

	theme.set_stylebox("scroll", "VScrollBar", stylebox(Color(0.008, 0.02, 0.012), LINE, 1, 1, 0))
	theme.set_stylebox("grabber", "VScrollBar", stylebox(LINE, LINE, 0, 1, 0))
	theme.set_stylebox("grabber_highlight", "VScrollBar", stylebox(INK_SOFT, INK_SOFT, 0, 1, 0))
	theme.set_stylebox("grabber_pressed", "VScrollBar", stylebox(GREEN, GREEN, 0, 1, 0))

	return theme


static func stylebox(
	bg: Color,
	border: Color = Color.TRANSPARENT,
	border_width: int = 0,
	radius: int = 2,
	margin: int = 10
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_right = radius
	style.corner_radius_bottom_left = radius
	style.content_margin_left = margin
	style.content_margin_top = margin
	style.content_margin_right = margin
	style.content_margin_bottom = margin
	return style


static func panel_style(
	bg: Color = Color(0.015, 0.035, 0.022, 0.92),
	border: Color = LINE,
	border_width: int = 1,
	radius: int = 3,
	margin: int = 12
) -> StyleBoxFlat:
	return stylebox(bg, border, border_width, radius, margin)


static func label(text: String, font_size: int = 16, color: Color = INK) -> Label:
	var result := Label.new()
	result.text = text
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	return result


static func single_label(text: String, font_size: int = 16, color: Color = INK) -> Label:
	var result := label(text, font_size, color)
	result.autowrap_mode = TextServer.AUTOWRAP_OFF
	return result


static func title(text: String, font_size: int = 32, color: Color = INK) -> Label:
	return label(text, font_size, color)


static func kicker(text: String) -> Label:
	return label(text.to_upper(), 11, RED)


static func muted(text: String) -> Label:
	return label(text, 13, INK_SOFT)


static func button(text: String, height: int = 40) -> Button:
	var result := Button.new()
	result.text = text
	result.custom_minimum_size = Vector2(0, height)
	result.autowrap_mode = TextServer.AUTOWRAP_OFF
	result.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	result.focus_mode = Control.FOCUS_ALL
	result.resized.connect(func() -> void: result.pivot_offset = result.size * 0.5)
	result.mouse_entered.connect(func() -> void: _button_tint(result, 1.08))
	result.mouse_exited.connect(func() -> void: _button_tint(result, 1.0))
	result.button_down.connect(func() -> void: _button_scale(result, Vector2(0.975, 0.975)))
	result.button_up.connect(func() -> void: _button_scale(result, Vector2.ONE))
	return result


static func stars_text(stars: int) -> String:
	var filled := clampi(stars, 0, 5)
	return "★".repeat(filled) + "☆".repeat(5 - filled)


static func _button_tint(button: Button, value: float) -> void:
	_tween_button(button, "modulate", Color(value, value, value, 1.0), 0.09)


static func _button_scale(button: Button, value: Vector2) -> void:
	_tween_button(button, "scale", value, 0.07)


static func _tween_button(
	button: Button, property: String, value: Variant, duration: float
) -> void:
	if not button.is_inside_tree():
		return
	var previous: Variant = null
	if button.has_meta("ui_feedback_tween"):
		previous = button.get_meta("ui_feedback_tween")
	if previous is Tween:
		var previous_tween: Tween = previous
		if previous_tween.is_valid():
			previous_tween.kill()
	var tween := button.create_tween()
	button.set_meta("ui_feedback_tween", tween)
	tween.tween_property(button, property, value, duration)


static func primary_button(text: String, height: int = 46) -> Button:
	var result := button(text, height)
	result.add_theme_stylebox_override("normal", stylebox(GREEN, GREEN, 1, 2, 9))
	result.add_theme_stylebox_override(
		"hover", stylebox(Color(0.45, 1.0, 0.58), Color(0.45, 1.0, 0.58), 1, 2, 9)
	)
	result.add_theme_stylebox_override("pressed", stylebox(Color(0.10, 0.55, 0.24), GREEN, 1, 2, 9))
	result.add_theme_stylebox_override("focus", stylebox(Color(0, 0, 0, 0), GREEN, 1, 2, 0))
	result.add_theme_stylebox_override(
		"disabled", stylebox(Color(0.02, 0.04, 0.025), with_alpha(LINE, 0.6), 1, 2, 9)
	)
	result.add_theme_color_override("font_color", GRAPHITE)
	result.add_theme_color_override("font_hover_color", GRAPHITE)
	result.add_theme_color_override("font_pressed_color", GRAPHITE)
	result.add_theme_color_override("font_disabled_color", with_alpha(INK, 0.35))
	return result


static func danger_button(text: String, height: int = 40) -> Button:
	var result := button(text, height)
	result.add_theme_color_override("font_color", RED)
	result.add_theme_color_override("font_hover_color", GRAPHITE)
	result.add_theme_stylebox_override("normal", stylebox(PAPER_LIGHT, RED, 1, 2, 9))
	result.add_theme_stylebox_override("hover", stylebox(RED, RED, 1, 2, 9))
	result.add_theme_stylebox_override("pressed", stylebox(Color(0.55, 0.10, 0.08), RED, 1, 2, 9))
	result.add_theme_color_override("font_pressed_color", GRAPHITE)
	return result


static func panel(
	bg: Color = Color(0.015, 0.035, 0.022, 0.92),
	border: Color = LINE,
	border_width: int = 1,
	radius: int = 3,
	margin: int = 12
) -> PanelContainer:
	var result := PanelContainer.new()
	result.add_theme_stylebox_override(
		"panel", panel_style(bg, border, border_width, radius, margin)
	)
	return result


static func separator() -> HSeparator:
	var result := HSeparator.new()
	result.add_theme_stylebox_override("separator", stylebox(LINE, Color(0, 0, 0, 0), 0, 0, 0))
	return result


static func spacer(height: float = 10.0) -> Control:
	var result := Control.new()
	result.custom_minimum_size = Vector2(0, height)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


static func progress_bar(
	value: float, max_value: float = 100.0, fill_color: Color = GREEN
) -> ProgressBar:
	var result := ProgressBar.new()
	result.min_value = 0.0
	result.max_value = max_value
	result.value = value
	result.show_percentage = false
	result.custom_minimum_size = Vector2(0, 8)
	result.add_theme_stylebox_override(
		"background", stylebox(Color(0.008, 0.02, 0.012), LINE, 1, 1, 0)
	)
	result.add_theme_stylebox_override("fill", stylebox(fill_color, fill_color, 0, 1, 0))
	return result


static func avatar(initials: String, color: Color) -> PanelContainer:
	var result := PanelContainer.new()
	result.custom_minimum_size = Vector2(40, 40)
	result.add_theme_stylebox_override("panel", stylebox(with_alpha(color, 0.75), color, 1, 20, 0))
	var label_node := label(initials, 16, GRAPHITE)
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result.add_child(label_node)
	return result
