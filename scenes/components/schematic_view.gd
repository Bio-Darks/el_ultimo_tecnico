class_name SchematicView
extends Control

const LOGICAL_SIZE := Vector2(660.0, 720.0)

var _device: DeviceModel
var _case_model: CaseModel
var _fault: FaultModel
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	_font = get_theme_default_font()
	if _font == null:
		_font = ThemeDB.fallback_font


func setup(device: DeviceModel) -> void:
	_device = device
	queue_redraw()


func set_case(case_model: CaseModel, fault: FaultModel) -> void:
	_case_model = case_model
	_fault = fault
	queue_redraw()


func clear_case() -> void:
	_case_model = null
	_fault = null
	queue_redraw()


func _draw() -> void:
	if size.x < 20.0 or size.y < 20.0:
		return
	if _device == null:
		return
	var scale_factor := minf(size.x / LOGICAL_SIZE.x, size.y / LOGICAL_SIZE.y) * 0.94
	var offset := (size - LOGICAL_SIZE * scale_factor) * 0.5
	draw_set_transform(offset, 0.0, Vector2.ONE * scale_factor)
	_draw_sheet()
	_draw_device()
	_draw_stamp(offset, scale_factor)
	_draw_footer()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_sheet() -> void:
	draw_rect(Rect2(Vector2.ZERO, LOGICAL_SIZE), UiTheme.PAPER_LIGHT, true)
	draw_rect(Rect2(Vector2.ZERO, LOGICAL_SIZE), UiTheme.INK, false, 2.0)
	var grid_color := UiTheme.with_alpha(UiTheme.INK, 0.045)
	for x in range(40, 660, 40):
		draw_line(Vector2(x, 0), Vector2(x, 720), grid_color, 1.0)
	for y in range(40, 720, 40):
		draw_line(Vector2(0, y), Vector2(660, y), grid_color, 1.0)
	draw_string(
		_font, Vector2(36, 42), "NOVA 7 / DESPIECE", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UiTheme.INK
	)
	draw_string(
		_font,
		Vector2(36, 66),
		"HOJA 01 · NOVA SERVICE MANUAL",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		12,
		UiTheme.BROWN
	)
	draw_line(Vector2(36, 82), Vector2(624, 82), UiTheme.INK, 1.5)
	draw_rect(Rect2(560, 26, 64, 36), UiTheme.INK, true)
	draw_string(
		_font, Vector2(574, 51), "N7", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UiTheme.PAPER_LIGHT
	)


func _draw_device() -> void:
	var chassis := _component_rect("chassis")
	var board := _component_rect("board")
	var battery := _component_rect("battery")
	var screen := _component_rect("screen")
	var port := _component_rect("charging_port")

	var chassis_fill := Color("e9dfcd")
	if _is_target("chassis"):
		chassis_fill = Color("f4d8cc")
	draw_rect(chassis, chassis_fill, true)
	draw_rect(chassis, UiTheme.INK, false, 3.0)
	draw_rect(chassis.grow(-12.0), UiTheme.with_alpha(UiTheme.INK, 0.16), false, 1.0)

	var board_fill := Color("dfe7dc")
	if _is_target("board"):
		board_fill = Color("f4d8cc")
	draw_rect(board, board_fill, true)
	draw_rect(board, UiTheme.INK, false, 2.0)
	for i in 7:
		var y := board.position.y + 30.0 + i * 42.0
		draw_line(
			Vector2(board.position.x + 16.0, y),
			Vector2(board.end.x - 16.0, y),
			UiTheme.with_alpha(UiTheme.INK, 0.18),
			1.0
		)
	for i in 4:
		var x := board.position.x + 34.0 + i * 52.0
		draw_line(
			Vector2(x, board.position.y + 18.0),
			Vector2(x, board.end.y - 18.0),
			UiTheme.with_alpha(UiTheme.INK, 0.14),
			1.0
		)
	draw_rect(Rect2(board.position + Vector2(28, 26), Vector2(54, 34)), Color("263b4a"), true)
	draw_rect(Rect2(board.position + Vector2(28, 26), Vector2(54, 34)), UiTheme.INK, false, 1.0)
	draw_rect(Rect2(board.position + Vector2(138, 42), Vector2(44, 26)), Color("263b4a"), true)
	draw_rect(Rect2(board.position + Vector2(138, 42), Vector2(44, 26)), UiTheme.INK, false, 1.0)

	var battery_fill := Color("efe3ca")
	if _is_target("battery"):
		battery_fill = Color("f4c8b8")
	draw_rect(battery, battery_fill, true)
	draw_rect(battery, UiTheme.INK, false, 2.0)
	draw_rect(Rect2(battery.position + Vector2(62, -6), Vector2(56, 6)), UiTheme.INK, true)
	draw_string(
		_font,
		battery.position + Vector2(16, 28),
		"+",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		18,
		UiTheme.INK
	)
	draw_string(
		_font, battery.end - Vector2(28, 14), "−", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiTheme.INK
	)
	draw_line(
		battery.position + Vector2(18, 60),
		battery.end - Vector2(18, 60),
		UiTheme.with_alpha(UiTheme.INK, 0.25),
		1.0
	)

	var port_fill := Color("d8cfc0")
	if _is_target("charging_port"):
		port_fill = Color("f4c8b8")
	draw_rect(port, port_fill, true)
	draw_rect(port, UiTheme.INK, false, 2.0)
	for i in 7:
		var pin_x := port.position.x + 12.0 + i * 10.0
		draw_line(
			Vector2(pin_x, port.position.y + 7.0),
			Vector2(pin_x, port.end.y - 7.0),
			UiTheme.INK,
			1.5
		)

	var screen_fill := UiTheme.with_alpha(Color("9fb6c9"), 0.18)
	if _is_target("screen"):
		screen_fill = UiTheme.with_alpha(UiTheme.RED, 0.12)
	draw_rect(screen, screen_fill, true)
	draw_rect(screen, UiTheme.INK, false, 2.0)
	draw_circle(
		Vector2(screen.get_center().x, screen.end.y - 18.0),
		9.0,
		UiTheme.with_alpha(UiTheme.INK, 0.3),
		false,
		2.0
	)
	var crack := PackedVector2Array(
		[
			screen.position + Vector2(54, 44),
			screen.position + Vector2(128, 160),
			screen.position + Vector2(92, 300),
			screen.position + Vector2(150, 430),
		]
	)
	draw_polyline(crack, UiTheme.with_alpha(UiTheme.INK, 0.55), 2.0, true)
	draw_line(
		crack[1], screen.position + Vector2(40, 210), UiTheme.with_alpha(UiTheme.INK, 0.45), 1.2
	)
	draw_line(
		crack[2], screen.position + Vector2(220, 360), UiTheme.with_alpha(UiTheme.INK, 0.45), 1.2
	)

	for screw_pos in _device.screws:
		draw_circle(screw_pos, 7.0, UiTheme.PAPER_LIGHT, true)
		draw_circle(screw_pos, 7.0, UiTheme.INK, false, 1.5)
		draw_line(screw_pos - Vector2(4, 2), screw_pos + Vector2(4, 2), UiTheme.INK, 1.5)

	for connector in _device.connectors:
		var pos := Vector2(float(connector["pos"][0]), float(connector["pos"][1]))
		draw_rect(Rect2(pos - Vector2(10, 5), Vector2(20, 10)), UiTheme.PAPER_LIGHT, true)
		draw_rect(Rect2(pos - Vector2(10, 5), Vector2(20, 10)), UiTheme.INK, false, 1.5)

	_draw_callout(
		Vector2(screen.position.x + 34, screen.position.y + 50), Vector2(34, 126), "PANTALLA"
	)
	_draw_callout(Vector2(board.position.x + 30, board.position.y + 46), Vector2(34, 300), "PLACA")
	_draw_callout(
		Vector2(battery.position.x + 20, battery.position.y + 30), Vector2(510, 396), "BATERÍA"
	)
	_draw_callout(Vector2(port.position.x + 12, port.position.y + 13), Vector2(34, 662), "PUERTO")

	if _fault != null:
		var target := _component_rect(_fault.target)
		_draw_dashed_rect(target.grow(8.0), UiTheme.RED, 2.2, 9.0, 5.0)


func _draw_callout(anchor: Vector2, label_pos: Vector2, text: String) -> void:
	draw_line(anchor, label_pos + Vector2(0, -4), UiTheme.with_alpha(UiTheme.INK, 0.55), 1.0)
	draw_circle(anchor, 3.5, UiTheme.RED, true)
	draw_string(_font, label_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiTheme.INK_SOFT)


func _draw_stamp(offset: Vector2, scale_factor: float) -> void:
	var stamp_pos := Vector2(398, 610)
	draw_set_transform(offset + stamp_pos * scale_factor, -0.14, Vector2.ONE * scale_factor)
	draw_rect(Rect2(0, 0, 150, 40), UiTheme.with_alpha(UiTheme.RED, 0.85), false, 2.0)
	draw_string(_font, Vector2(16, 27), "EN TALLER", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiTheme.RED)
	draw_set_transform(offset, 0.0, Vector2.ONE * scale_factor)


func _draw_footer() -> void:
	if _fault != null:
		draw_string(
			_font,
			Vector2(36, 700),
			"REVISAR: %s" % _fault.name.to_upper(),
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			16,
			UiTheme.RED
		)
	else:
		draw_string(
			_font,
			Vector2(36, 700),
			"SIN ENCARGO · ELIGE UN TICKET",
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			16,
			UiTheme.BROWN
		)


func _component_rect(component_id: String) -> Rect2:
	var component := _device.get_component(component_id)
	if component.is_empty():
		return Rect2()
	var values: Array = component.get("rect", [0, 0, 1, 1])
	return Rect2(float(values[0]), float(values[1]), float(values[2]), float(values[3]))


func _is_target(component_id: String) -> bool:
	return _fault != null and _fault.target == component_id


func _draw_dashed_rect(rect: Rect2, color: Color, width: float, dash: float, gap: float) -> void:
	var top_left := rect.position
	var top_right := Vector2(rect.end.x, rect.position.y)
	var bottom_right := rect.end
	var bottom_left := Vector2(rect.position.x, rect.end.y)
	_draw_dashed_line(top_left, top_right, color, width, dash, gap)
	_draw_dashed_line(top_right, bottom_right, color, width, dash, gap)
	_draw_dashed_line(bottom_right, bottom_left, color, width, dash, gap)
	_draw_dashed_line(bottom_left, top_left, color, width, dash, gap)


func _draw_dashed_line(
	from: Vector2, to: Vector2, color: Color, width: float, dash: float, gap: float
) -> void:
	var total := from.distance_to(to)
	if total <= 0.0:
		return
	var direction := (to - from) / total
	var distance := 0.0
	while distance < total:
		var start := from + direction * distance
		var end := from + direction * minf(distance + dash, total)
		draw_line(start, end, color, width, true)
		distance += dash + gap
