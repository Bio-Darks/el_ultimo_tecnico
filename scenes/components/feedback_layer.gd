class_name FeedbackLayer
extends Control

## Capa de feedback CRT: sellos, texto flotante, flashes y glitches de
## scanlines. Todo es no interactivo para no bloquear el ratón.

var _flash: ColorRect
var _stamp_layer: Control
var _float_layer: Control
var _rng := RandomNumberGenerator.new()
var _stamp_slot := 0
var _glitch_time := 0.0
var _glitch_strength := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.seed = 20261130
	_flash = ColorRect.new()
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color(0, 0, 0, 0)
	_flash.visible = false
	add_child(_flash)
	_stamp_layer = Control.new()
	_stamp_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stamp_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stamp_layer)
	_float_layer = Control.new()
	_float_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_float_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_float_layer)
	set_process(true)


func _process(delta: float) -> void:
	if _glitch_time <= 0.0:
		return
	_glitch_time = maxf(0.0, _glitch_time - delta)
	queue_redraw()


func _draw() -> void:
	if _glitch_time <= 0.0:
		return
	var energy := _glitch_strength * clampf(_glitch_time / 0.28, 0.0, 1.0)
	for _i in 22:
		var y := _rng.randf_range(0.0, size.y)
		var height := _rng.randf_range(1.0, 4.0)
		var alpha := _rng.randf_range(0.03, 0.16) * energy
		var color := UiTheme.GREEN if _rng.randf() < 0.75 else UiTheme.RED
		color.a = alpha
		draw_rect(Rect2(0.0, y, size.x, height), color, true)
	if energy > 0.4:
		var tear_y := _rng.randf_range(0.0, size.y - 20.0)
		draw_rect(
			Rect2(_rng.randf_range(-30.0, 30.0), tear_y, size.x, 3.0),
			UiTheme.with_alpha(UiTheme.GREEN, 0.10),
			true
		)


func stamp(text: String, color: Color, subtitle: String = "", y_ratio: float = 0.28) -> void:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size = Vector2(460, 0)
	panel.add_theme_stylebox_override(
		"panel", UiTheme.stylebox(Color(0.01, 0.03, 0.015, 0.94), color, 3, 6, 12)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	panel.add_child(box)
	var title := UiTheme.title(text, 34, color)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	if subtitle != "":
		var sub := UiTheme.label(subtitle, 12, UiTheme.INK_SOFT)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(sub)
	var slot := _stamp_slot
	_stamp_slot = (_stamp_slot + 1) % 3
	panel.size = Vector2(460, 88)
	panel.position = Vector2(size.x * 0.5 - 230.0, size.y * y_ratio + float(slot) * 96.0 - 44.0)
	panel.rotation_degrees = _rng.randf_range(-3.5, 3.5)
	panel.pivot_offset = panel.size * 0.5
	panel.modulate.a = 0.0
	panel.scale = Vector2(1.38, 1.38)
	_stamp_layer.add_child(panel)
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.10)
	(
		tween
		. parallel()
		. tween_property(panel, "scale", Vector2.ONE, 0.20)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)
	tween.tween_interval(0.72)
	tween.tween_property(panel, "modulate:a", 0.0, 0.24)
	tween.parallel().tween_property(panel, "position:y", panel.position.y - 18.0, 0.24)
	tween.tween_callback(panel.queue_free)


func float_text(text: String, color: Color, y_ratio: float = 0.56) -> void:
	var label := UiTheme.title(text, 24, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.size = Vector2(520, 40)
	label.position = Vector2(size.x * 0.5 - 260.0, size.y * y_ratio + _rng.randf_range(-24.0, 24.0))
	label.modulate.a = 0.0
	_float_layer.add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.12)
	tween.tween_interval(0.55)
	tween.tween_property(label, "modulate:a", 0.0, 0.45)
	tween.parallel().tween_property(label, "position:y", label.position.y - 56.0, 0.45)
	tween.tween_callback(label.queue_free)


func flash(color: Color, alpha: float = 0.14, duration: float = 0.35) -> void:
	_flash.color = Color(color.r, color.g, color.b, alpha)
	_flash.visible = true
	_flash.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(_flash, "modulate:a", 0.0, duration)
	tween.tween_callback(_flash.hide)


func glitch(strength: float = 1.0, duration: float = 0.28) -> void:
	_glitch_strength = clampf(strength, 0.2, 2.0)
	_glitch_time = maxf(_glitch_time, duration)
	queue_redraw()


func boot(duration: float = 1.0) -> void:
	var black := ColorRect.new()
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black.color = Color(0.0, 0.0, 0.0, 1.0)
	add_child(black)
	glitch(0.9, duration)
	var tween := create_tween()
	tween.tween_interval(0.12)
	tween.tween_property(black, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(
		Tween.EASE_IN
	)
	tween.tween_callback(black.queue_free)
