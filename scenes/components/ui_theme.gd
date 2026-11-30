class_name UiTheme
extends RefCounted

const PAPER := Color("f4ebd8")
const PAPER_LIGHT := Color("fbf6e8")
const INK := Color("1f3a5f")
const INK_SOFT := Color("405a78")
const RED := Color("c84b31")
const GREEN := Color("3f7d5a")
const BROWN := Color("7a6450")
const GRAPHITE := Color("2b2b2b")
const LINE := Color("8a9bb0")
const GOLD := Color("b8860b")


static func with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, alpha)


static func make_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 16

	theme.set_color("font_color", "Label", INK)
	theme.set_font_size("font_size", "Label", 16)
	theme.set_color("font_color", "RichTextLabel", INK)
	theme.set_color("font_color", "Button", INK)
	theme.set_color("font_hover_color", "Button", RED)
	theme.set_color("font_pressed_color", "Button", PAPER_LIGHT)
	theme.set_color("font_disabled_color", "Button", with_alpha(INK, 0.35))
	theme.set_font_size("font_size", "Button", 15)
	theme.set_stylebox("normal", "Button", stylebox(PAPER_LIGHT, LINE, 1, 6, 10))
	theme.set_stylebox("hover", "Button", stylebox(Color("f7eeda"), RED, 1, 6, 10))
	theme.set_stylebox("pressed", "Button", stylebox(INK, INK, 1, 6, 10))
	theme.set_stylebox(
		"disabled", "Button", stylebox(Color("e8dfcf"), with_alpha(LINE, 0.4), 1, 6, 10)
	)
	theme.set_stylebox("focus", "Button", stylebox(Color(0, 0, 0, 0), RED, 2, 6, 0))

	theme.set_stylebox("panel", "PanelContainer", panel_style())
	theme.set_stylebox("panel", "Panel", panel_style())
	theme.set_stylebox("panel", "PopupPanel", panel_style())
	theme.set_stylebox("panel", "AcceptDialog", panel_style(PAPER_LIGHT, INK, 2, 12, 20))
	theme.set_stylebox("panel", "ConfirmationDialog", panel_style(PAPER_LIGHT, INK, 2, 12, 20))

	theme.set_stylebox("separator", "HSeparator", stylebox(LINE, Color(0, 0, 0, 0), 0, 0, 0))
	theme.set_constant("separation", "HSeparator", 1)
	theme.set_stylebox(
		"separator", "VSeparator", stylebox(with_alpha(LINE, 0.5), Color(0, 0, 0, 0), 0, 0, 0)
	)

	theme.set_stylebox("background", "ProgressBar", stylebox(Color("e6dcc9"), LINE, 1, 4, 0))
	theme.set_stylebox("fill", "ProgressBar", stylebox(GREEN, GREEN, 0, 4, 0))
	theme.set_color("font_color", "ProgressBar", INK)
	theme.set_font_size("font_size", "ProgressBar", 12)

	theme.set_constant("separation", "BoxContainer", 10)
	theme.set_constant("separation", "VBoxContainer", 10)
	theme.set_constant("separation", "HBoxContainer", 12)
	theme.set_constant("separation", "GridContainer", 10)

	theme.set_stylebox("scroll", "VScrollBar", stylebox(Color("e6dcc9"), LINE, 1, 4, 0))
	theme.set_stylebox("grabber", "VScrollBar", stylebox(LINE, LINE, 0, 4, 0))
	theme.set_stylebox("grabber_highlight", "VScrollBar", stylebox(INK_SOFT, INK_SOFT, 0, 4, 0))
	theme.set_stylebox("grabber_pressed", "VScrollBar", stylebox(INK, INK, 0, 4, 0))

	return theme


static func stylebox(
	bg: Color,
	border: Color = Color.TRANSPARENT,
	border_width: int = 0,
	radius: int = 8,
	margin: int = 12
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
	bg: Color = PAPER_LIGHT,
	border: Color = INK,
	border_width: int = 2,
	radius: int = 10,
	margin: int = 16
) -> StyleBoxFlat:
	var style := stylebox(bg, border, border_width, radius, margin)
	style.shadow_color = Color(0, 0, 0, 0.10)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)
	return style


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
	var result := label(text, font_size, color)
	result.add_theme_constant_override("outline_size", 0)
	return result


static func kicker(text: String) -> Label:
	var result := label(text.to_upper(), 12, RED)
	result.add_theme_constant_override("line_spacing", 0)
	return result


static func muted(text: String) -> Label:
	return label(text, 14, BROWN)


static func button(text: String, height: int = 44) -> Button:
	var result := Button.new()
	result.text = text
	result.custom_minimum_size = Vector2(0, height)
	result.autowrap_mode = TextServer.AUTOWRAP_OFF
	result.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	result.focus_mode = Control.FOCUS_ALL
	return result


static func primary_button(text: String, height: int = 50) -> Button:
	var result := button(text, height)
	result.add_theme_stylebox_override("normal", stylebox(INK, INK, 1, 6, 10))
	result.add_theme_stylebox_override(
		"hover", stylebox(Color("2a4a73"), Color("2a4a73"), 1, 6, 10)
	)
	result.add_theme_stylebox_override("pressed", stylebox(RED, RED, 1, 6, 10))
	result.add_theme_stylebox_override("focus", stylebox(Color(0, 0, 0, 0), RED, 2, 6, 0))
	result.add_theme_stylebox_override(
		"disabled", stylebox(Color("e8dfcf"), with_alpha(INK, 0.30), 1, 6, 10)
	)
	result.add_theme_color_override("font_color", PAPER_LIGHT)
	result.add_theme_color_override("font_hover_color", PAPER_LIGHT)
	result.add_theme_color_override("font_pressed_color", PAPER_LIGHT)
	result.add_theme_color_override("font_disabled_color", with_alpha(INK, 0.75))
	return result


static func danger_button(text: String, height: int = 44) -> Button:
	var result := button(text, height)
	result.add_theme_color_override("font_color", RED)
	result.add_theme_color_override("font_hover_color", PAPER_LIGHT)
	result.add_theme_stylebox_override("normal", stylebox(PAPER_LIGHT, RED, 1, 6, 10))
	result.add_theme_stylebox_override("hover", stylebox(RED, RED, 1, 6, 10))
	result.add_theme_stylebox_override(
		"pressed", stylebox(Color("9d3520"), Color("9d3520"), 1, 6, 10)
	)
	result.add_theme_color_override("font_pressed_color", PAPER_LIGHT)
	return result


static func panel(
	bg: Color = PAPER_LIGHT,
	border: Color = INK,
	border_width: int = 2,
	radius: int = 10,
	margin: int = 16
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


static func spacer(height: float = 12.0) -> Control:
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
	result.custom_minimum_size = Vector2(0, 10)
	result.add_theme_stylebox_override("background", stylebox(Color("e6dcc9"), LINE, 1, 4, 0))
	result.add_theme_stylebox_override("fill", stylebox(fill_color, fill_color, 0, 4, 0))
	return result


static func avatar(initials: String, color: Color) -> PanelContainer:
	var result := PanelContainer.new()
	result.custom_minimum_size = Vector2(44, 44)
	result.add_theme_stylebox_override("panel", stylebox(color, color, 0, 22, 0))
	var label_node := label(initials, 18, PAPER_LIGHT)
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result.add_child(label_node)
	return result
