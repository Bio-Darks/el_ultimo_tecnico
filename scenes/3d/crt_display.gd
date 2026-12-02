class_name CrtDisplay
extends Node3D

## Monitor de tubo con terminal procedural.
## La pantalla usa un SubViewport con texto real y un shader que añade
## scanlines, ruido, curvatura y glitches. El integrador puede reutilizar
## `terminal_viewport` o `screen_material` si quiere mostrar la terminal.

const SCREEN_SHADER := preload("res://scenes/3d/shaders/crt_terminal.gdshader")
const SCREEN_SIZE := Vector2(0.385, 0.285)
const VIEWPORT_SIZE := Vector2i(1280, 960)
const TERMINAL_UI_SCALE := 2.0

var screen_material: ShaderMaterial
var terminal_viewport: SubViewport
var screen_mesh: MeshInstance3D
var terminal_ui_host: Control

var _glitch := 0.0
var _flicker := 0.0
var _blink := 0.0
var _cursor: Label
var _clock: Label
var _status: Label
var _screen_light: OmniLight3D
var _line_labels: Array[Label] = []
var _rng := RandomNumberGenerator.new()
var _pulse_timer := 0.0
var _terminal_root: Control
var _terminal_ui: Control
var _terminal_ui_wrapper: Control
var _last_uv := Vector2.ZERO


func _ready() -> void:
	_rng.seed = 707
	_build_terminal()
	_build_monitor()
	_build_light()
	call_deferred("_bind_screen_texture")


func _process(delta: float) -> void:
	_blink += delta
	if _cursor != null:
		_cursor.modulate.a = 1.0 if fmod(_blink, 1.0) < 0.52 else 0.0
	_pulse_timer -= delta
	if _pulse_timer <= 0.0:
		_pulse_timer = _rng.randf_range(0.7, 3.2)
		if _rng.randf() < 0.22:
			_glitch = maxf(_glitch, _rng.randf_range(0.18, 0.55))
		if _rng.randf() < 0.3:
			_flicker = maxf(_flicker, _rng.randf_range(0.06, 0.3))
	_flicker = maxf(0.0, _flicker - delta * 2.4)
	_glitch = maxf(0.0, _glitch - delta * 1.7)
	if screen_material != null:
		screen_material.set_shader_parameter("glitch", _glitch)
		screen_material.set_shader_parameter("flicker", _flicker)
	if _screen_light != null:
		_screen_light.light_energy = 0.9 + _rng.randf_range(-0.03, 0.05) - _flicker * 0.5
	if _clock != null and Engine.get_process_frames() % 30 == 0:
		_update_terminal_text()


func pulse_glitch(strength: float) -> void:
	_glitch = maxf(_glitch, strength)
	_flicker = maxf(_flicker, 0.65)


func set_terminal_lines(lines: Array[String]) -> void:
	for index in _line_labels.size():
		if index < lines.size():
			_line_labels[index].text = lines[index]


func show_terminal_ui(ui: Control) -> void:
	clear_terminal_ui()
	if ui == null:
		return
	_terminal_ui = ui
	_terminal_ui_wrapper = Control.new()
	_terminal_ui_wrapper.name = "TerminalUiScale"
	_terminal_ui_wrapper.size = Vector2(640, 480)
	_terminal_ui_wrapper.scale = Vector2(TERMINAL_UI_SCALE, TERMINAL_UI_SCALE)
	_terminal_ui_wrapper.mouse_filter = Control.MOUSE_FILTER_STOP
	terminal_ui_host.add_child(_terminal_ui_wrapper)
	_terminal_ui_wrapper.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.visible = true
	terminal_ui_host.mouse_filter = Control.MOUSE_FILTER_STOP
	_terminal_root.visible = false
	if ui is Control:
		(ui as Control).grab_focus()


func clear_terminal_ui() -> void:
	if _terminal_ui_wrapper != null and is_instance_valid(_terminal_ui_wrapper):
		if _terminal_ui_wrapper.get_parent() != null:
			_terminal_ui_wrapper.get_parent().remove_child(_terminal_ui_wrapper)
		_terminal_ui_wrapper.queue_free()
	_terminal_ui_wrapper = null
	_terminal_ui = null
	if terminal_ui_host != null:
		terminal_ui_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _terminal_root != null:
		_terminal_root.visible = true


func screen_uv_from_screen(screen_position: Vector2) -> Variant:
	if screen_mesh == null:
		return null
	var active_camera := get_viewport().get_camera_3d()
	if active_camera == null:
		return null
	var origin := active_camera.project_ray_origin(screen_position)
	var direction := active_camera.project_ray_normal(screen_position)
	var normal := screen_mesh.global_transform.basis.z.normalized()
	var plane := Plane(normal, normal.dot(screen_mesh.global_position))
	var hit: Variant = plane.intersects_ray(origin, direction)
	if hit == null:
		return null
	var local := screen_mesh.to_local(hit as Vector3)
	var half := SCREEN_SIZE * 0.5
	if absf(local.x) > half.x + 0.01 or absf(local.y) > half.y + 0.01:
		return null
	var u := local.x / SCREEN_SIZE.x + 0.5
	var v := 0.5 - local.y / SCREEN_SIZE.y
	var result := Vector2(
		clampf(u, 0.0, 1.0) * float(terminal_viewport.size.x),
		clampf(v, 0.0, 1.0) * float(terminal_viewport.size.y)
	)
	_last_uv = result
	return result


func push_pointer(event: InputEvent) -> bool:
	if terminal_viewport == null:
		return false
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		var mapped: Variant = screen_uv_from_screen(button.position)
		if mapped == null:
			return false
		var copy := InputEventMouseButton.new()
		copy.button_index = button.button_index
		copy.pressed = button.pressed
		copy.double_click = button.double_click
		copy.factor = button.factor
		copy.position = mapped
		copy.global_position = mapped
		copy.button_mask = button.button_mask
		copy.ctrl_pressed = button.ctrl_pressed
		copy.shift_pressed = button.shift_pressed
		copy.alt_pressed = button.alt_pressed
		copy.meta_pressed = button.meta_pressed
		terminal_viewport.push_input(copy)
		return true
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		var previous := _last_uv
		var mapped: Variant = screen_uv_from_screen(motion.position)
		if mapped == null:
			return false
		var copy := InputEventMouseMotion.new()
		copy.position = mapped
		copy.global_position = mapped
		copy.relative = mapped - previous
		copy.button_mask = motion.button_mask
		copy.ctrl_pressed = motion.ctrl_pressed
		copy.shift_pressed = motion.shift_pressed
		copy.alt_pressed = motion.alt_pressed
		copy.meta_pressed = motion.meta_pressed
		terminal_viewport.push_input(copy)
		return true
	return false


func push_pointer_release(button_index: MouseButton) -> void:
	if terminal_viewport == null:
		return
	var copy := InputEventMouseButton.new()
	copy.button_index = button_index
	copy.pressed = false
	copy.position = _last_uv
	copy.global_position = _last_uv
	terminal_viewport.push_input(copy)


func push_key(event: InputEventKey) -> void:
	if terminal_viewport != null:
		terminal_viewport.push_input(event)


func _build_terminal() -> void:
	terminal_viewport = SubViewport.new()
	terminal_viewport.name = "TerminalViewport"
	terminal_viewport.size = VIEWPORT_SIZE
	terminal_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	terminal_viewport.disable_3d = true
	terminal_viewport.transparent_bg = false
	add_child(terminal_viewport)

	var background := ColorRect.new()
	background.color = Color(0.002, 0.012, 0.006)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	terminal_viewport.add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	terminal_viewport.add_child(margin)
	_terminal_root = margin

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	margin.add_child(column)

	var green := Color(0.42, 1.0, 0.52)
	var dim := Color(0.20, 0.62, 0.27)
	var texts := [
		"TALLER 07 // TERMINAL",
		"--------------------",
		"REG 041  NOVA 7",
		"ESTADO: SIN SENAL",
		"CLIENTE 04: NO CARGA",
		"PIEZA: PUERTO",
		"--------------------",
	]
	for index in texts.size():
		var line := _make_label(texts[index], 46, green if index < 2 else dim)
		column.add_child(line)
		_line_labels.append(line)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 0)
	column.add_child(footer)
	_cursor = _make_label("> ", 46, green)
	footer.add_child(_cursor)
	_status = _make_label("_", 46, green)
	footer.add_child(_status)
	_clock = _make_label("", 30, dim)
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_clock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_clock)
	_update_terminal_text()

	terminal_ui_host = Control.new()
	terminal_ui_host.name = "TerminalUiHost"
	terminal_ui_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	terminal_ui_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	terminal_viewport.add_child(terminal_ui_host)


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _update_terminal_text() -> void:
	if _clock == null or _status == null:
		return
	var seconds := int(Time.get_ticks_msec() / 1000.0)
	var minutes := 3 + int(seconds / 60.0) % 50
	_clock.text = "%02d:%02d" % [minutes, seconds % 60]
	var states := ["> _", "> OK", "> 12V", "> ERR"]
	_status.text = states[seconds % states.size()]


func _build_monitor() -> void:
	var plastic := ProcTextures.make_color_material(Color(0.20, 0.19, 0.15))
	var dark_plastic := ProcTextures.make_color_material(Color(0.065, 0.065, 0.055))
	var metal := ProcTextures.make_color_material(Color(0.28, 0.27, 0.22))
	PropKit.box(self, Vector3(0.52, 0.42, 0.42), Vector3.ZERO, plastic)
	PropKit.box(self, Vector3(0.44, 0.36, 0.16), Vector3(0, 0.01, -0.26), dark_plastic)
	PropKit.box(self, Vector3(0.50, 0.40, 0.035), Vector3(0, 0.0, 0.212), dark_plastic)
	PropKit.box(self, Vector3(0.43, 0.33, 0.012), Vector3(0, 0.012, 0.231), dark_plastic)
	PropKit.box(
		self,
		Vector3(0.42, 0.015, 0.03),
		Vector3(0, 0.185, 0.225),
		ProcTextures.make_material("plastic", 219, Color(0.34, 0.33, 0.27))
	)
	PropKit.box(
		self,
		Vector3(0.42, 0.035, 0.03),
		Vector3(0, -0.175, 0.225),
		ProcTextures.make_color_material(Color(0.12, 0.115, 0.095))
	)

	screen_material = ShaderMaterial.new()
	screen_material.shader = SCREEN_SHADER
	screen_material.set_shader_parameter("scanline_strength", 0.16)
	screen_material.set_shader_parameter("phosphor_tint", Color(0.70, 1.0, 0.76))
	screen_mesh = PropKit.quad(self, SCREEN_SIZE, Vector3(0, 0.012, 0.239), screen_material)
	screen_mesh.name = "Screen"
	PropKit.sheen_quad(self, Vector2(0.372, 0.272), Vector3(0, 0.013, 0.241), Vector3.ZERO, 0.45)

	for index in 2:
		PropKit.cylinder(
			self,
			0.022,
			0.032,
			Vector3(-0.155 + index * 0.31, -0.176, 0.238),
			metal,
			Vector3(90, 0, 0),
			10
		)
	PropKit.cylinder(
		self,
		0.006,
		0.01,
		Vector3(0.205, -0.176, 0.24),
		ProcTextures.make_color_material(Color(0.12, 0.8, 0.22), Color(0.2, 1.0, 0.3), 2.2, true),
		Vector3(90, 0, 0),
		6
	)
	for index in 7:
		PropKit.box(
			self,
			Vector3(0.012, 0.003, 0.07),
			Vector3(-0.18 + index * 0.06, 0.205, -0.30),
			dark_plastic
		)
	for side in [-1, 1]:
		PropKit.box(
			self, Vector3(0.07, 0.022, 0.08), Vector3(side * 0.19, -0.218, 0.0), dark_plastic
		)
	PropKit.box(self, Vector3(0.46, 0.03, 0.03), Vector3(0, -0.20, 0.17), metal)
	PropKit.label(
		self,
		"TALLER 07",
		Vector3(0.0, -0.176, 0.242),
		14,
		Color(0.18, 0.22, 0.16),
		Vector3.ZERO,
		0.0018
	)
	PropKit.label(
		self,
		'PHILIPS 14"',
		Vector3(-0.155, -0.105, 0.242),
		9,
		Color(0.55, 0.52, 0.40),
		Vector3.ZERO,
		0.0015
	)
	PropKit.box(
		self,
		Vector3(0.11, 0.07, 0.001),
		Vector3(0.19, 0.06, 0.232),
		ProcTextures.make_material("poster", 223, Color(0.55, 0.5, 0.38))
	)


func _build_light() -> void:
	_screen_light = OmniLight3D.new()
	_screen_light.name = "ScreenGlow"
	_screen_light.position = Vector3(0.0, 0.02, 0.62)
	_screen_light.light_color = Color(0.35, 1.0, 0.48)
	_screen_light.light_energy = 0.9
	_screen_light.omni_range = 1.9
	_screen_light.shadow_enabled = false
	add_child(_screen_light)


func _bind_screen_texture() -> void:
	if screen_material == null or terminal_viewport == null:
		return
	screen_material.set_shader_parameter("terminal_texture", terminal_viewport.get_texture())
