class_name ScrewsConnectorMinigame
extends RepairMinigame

var _screws: Array[Dictionary] = []
var _held_index := -1
var _hold_time := 0.0
var _connector := 0.0
var _connector_dragging := false
var _all_removed := false
var _completed := false
var _stuck_hint := 0.0


func _ready() -> void:
	super._ready()
	time_limit = 40.0
	var count := 4 + int(round(difficulty * 2.0))
	if tool_bonus > 0.0:
		count -= 1
	count = clampi(count, 3, 6)
	var positions := [
		Vector2(0.30, 0.24),
		Vector2(0.70, 0.24),
		Vector2(0.30, 0.76),
		Vector2(0.70, 0.76),
		Vector2(0.16, 0.50),
		Vector2(0.84, 0.50),
	]
	for i in count:
		(
			_screws
			. append(
				{
					"pos": positions[i],
					"turns": 0,
					"removed": false,
					"stuck": i == 2 and difficulty > 0.5,
					"hold": 0.0,
				}
			)
		)


func _tick(delta: float) -> void:
	if _stuck_hint > 0.0:
		_stuck_hint = maxf(0.0, _stuck_hint - delta)
	if _held_index >= 0 and _held_index < _screws.size():
		var screw: Dictionary = _screws[_held_index]
		if not bool(screw["removed"]) and bool(screw["stuck"]):
			screw["hold"] = float(screw["hold"]) + delta
			if float(screw["hold"]) >= 0.8:
				screw["hold"] = 0.0
				_turn_screw(_held_index, 1)
	if _all_removed and _connector >= 0.8:
		_complete()


func _gui_input(event: InputEvent) -> void:
	if _finished:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _all_removed and _connector_tab_rect().has_point(event.position):
				_connector_dragging = true
				accept_event()
				return
			var index := _screw_at(event.position)
			if index >= 0:
				var screw: Dictionary = _screws[index]
				if bool(screw["stuck"]):
					_held_index = index
					_hold_time = 0.0
					_stuck_hint = 2.0
				else:
					_turn_screw(index, 1)
				accept_event()
		else:
			if _held_index >= 0 and _held_index < _screws.size():
				_screws[_held_index]["hold"] = 0.0
			_held_index = -1
			_connector_dragging = false
	elif event is InputEventMouseMotion and _connector_dragging:
		var board := _board_rect()
		var start := board.position.x + board.size.x * 0.32
		var width := board.size.x * 0.36
		_connector = clampf((event.position.x - start) / width, 0.0, 1.0)
		accept_event()


func _turn_screw(index: int, amount: int) -> void:
	var screw: Dictionary = _screws[index]
	if bool(screw["removed"]):
		return
	screw["turns"] = int(screw["turns"]) + amount
	_play_sound("screw")
	if int(screw["turns"]) >= 3:
		screw["removed"] = true
		_play_sound("pop")
		_check_all_removed()


func _check_all_removed() -> void:
	for screw in _screws:
		if not bool(screw["removed"]):
			return
	_all_removed = true
	_play_sound("success")


func _complete() -> void:
	if _completed or _finished:
		return
	_completed = true
	var score := 100.0 - maxf(0.0, elapsed - 18.0) * 1.2
	score = Repair.score_for_time(score, elapsed, time_limit, 0.7)
	_play_sound("success")
	_finish(score, "Pieza liberada sin dañar los pines.")


func _screw_at(pos: Vector2) -> int:
	for i in _screws.size():
		var screw: Dictionary = _screws[i]
		if bool(screw["removed"]):
			continue
		if _screw_position(screw).distance_to(pos) <= 42.0:
			return i
	return -1


func _screw_position(screw: Dictionary) -> Vector2:
	var board := _board_rect()
	var normalized: Vector2 = screw["pos"]
	return board.position + Vector2(board.size.x * normalized.x, board.size.y * normalized.y)


func _board_rect() -> Rect2:
	return Rect2(34, 78, size.x - 68, size.y - 132)


func _connector_tab_rect() -> Rect2:
	var board := _board_rect()
	var start := board.position.x + board.size.x * 0.32
	var width := board.size.x * 0.36
	var y := board.end.y - 38
	return Rect2(start + width * _connector, y, 62, 26)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiTheme.PAPER_LIGHT, true)
	var board := _board_rect()
	draw_rect(board, Color("e9dfcd"), true)
	draw_rect(board, UiTheme.LINE, false, 1.0)
	draw_string(
		_font,
		board.position + Vector2(14, 22),
		"BATERÍA / PUERTO · TORNILLOS",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		13,
		UiTheme.BROWN
	)
	var module := Rect2(
		board.position.x + board.size.x * 0.24,
		board.position.y + board.size.y * 0.18,
		board.size.x * 0.52,
		board.size.y * 0.56
	)
	draw_rect(module, Color("dfe7dc"), true)
	draw_rect(module, UiTheme.INK, false, 2.0)
	var battery := Rect2(
		module.position + Vector2(module.size.x * 0.20, module.size.y * 0.32),
		Vector2(module.size.x * 0.60, module.size.y * 0.36)
	)
	draw_rect(battery, Color("efe3ca"), true)
	draw_rect(battery, UiTheme.INK, false, 2.0)
	draw_rect(
		Rect2(
			battery.position + Vector2(battery.size.x * 0.42, -6), Vector2(battery.size.x * 0.16, 6)
		),
		UiTheme.INK,
		true
	)
	draw_string(
		_font,
		battery.position + Vector2(10, 22),
		"+",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		16,
		UiTheme.INK
	)
	draw_string(
		_font, battery.end - Vector2(24, 10), "−", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UiTheme.INK
	)
	for i in 6:
		var x := module.position.x + 22 + i * 22
		draw_line(
			Vector2(x, module.position.y + 18),
			Vector2(x, module.end.y - 18),
			UiTheme.with_alpha(UiTheme.INK, 0.16),
			1.0
		)
	draw_string(
		_font,
		module.position + Vector2(module.size.x * 0.5 - 28, 18),
		"NOVA 7",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		11,
		UiTheme.INK_SOFT
	)
	for i in _screws.size():
		_draw_screw(i, _screws[i])
	var removed_count := 0
	for screw in _screws:
		if bool(screw["removed"]):
			removed_count += 1
	draw_string(
		_font,
		Vector2(board.end.x - 150, board.position.y + 22),
		"TORNILLOS %d/%d" % [removed_count, _screws.size()],
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		12,
		UiTheme.INK
	)
	if _all_removed:
		_draw_connector(board)
	else:
		draw_string(
			_font,
			Vector2(board.position.x + 14, board.end.y - 18),
			"QUITA TODOS LOS TORNILLOS",
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			12,
			UiTheme.BROWN
		)
	_draw_timer_bar()


func _draw_screw(index: int, screw: Dictionary) -> void:
	var pos := _screw_position(screw)
	var removed := bool(screw["removed"])
	var stuck := bool(screw["stuck"])
	if removed:
		draw_circle(pos, 12.0, UiTheme.with_alpha(UiTheme.INK, 0.10), true)
		draw_circle(pos, 12.0, UiTheme.with_alpha(UiTheme.INK, 0.35), false, 1.0)
		draw_string(
			_font, pos + Vector2(-5, 5), "✓", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiTheme.GREEN
		)
		return
	draw_circle(pos, 14.0, UiTheme.PAPER_LIGHT, true)
	draw_circle(pos, 14.0, UiTheme.RED if stuck else UiTheme.INK, false, 2.0)
	var angle := float(screw["turns"]) * 0.6
	var slot := Vector2(8, 0).rotated(angle)
	draw_line(pos - slot, pos + slot, UiTheme.INK, 3.0)
	if stuck:
		draw_string(
			_font, pos + Vector2(-24, 34), "MANTÉN", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UiTheme.RED
		)
		var hold_ratio := clampf(float(screw["hold"]) / 0.8, 0.0, 1.0)
		draw_rect(Rect2(pos.x - 20, pos.y + 38, 40, 4), UiTheme.with_alpha(UiTheme.INK, 0.2), true)
		draw_rect(Rect2(pos.x - 20, pos.y + 38, 40 * hold_ratio, 4), UiTheme.RED, true)
	if _held_index == index:
		draw_string(
			_font,
			pos + Vector2(-20, -24),
			"Aflojando...",
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			10,
			UiTheme.GOLD
		)


func _draw_connector(board: Rect2) -> void:
	var y := board.end.y - 38
	var start := board.position.x + board.size.x * 0.32
	var width := board.size.x * 0.36
	draw_line(Vector2(start, y + 13), Vector2(start + width, y + 13), UiTheme.LINE, 2.0)
	var tab := _connector_tab_rect()
	draw_rect(tab, Color("d8cfc0"), true)
	draw_rect(tab, UiTheme.INK, false, 2.0)
	draw_string(
		_font,
		Vector2(tab.position.x + 8, tab.position.y + 17),
		"FLEX",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		11,
		UiTheme.INK
	)
	draw_string(
		_font,
		Vector2(board.position.x + 14, board.end.y - 18),
		"TIRA DEL CONECTOR HACIA LA DERECHA →",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		11,
		UiTheme.BROWN
	)
	draw_rect(Rect2(start, y + 24, width, 5), UiTheme.with_alpha(UiTheme.INK, 0.15), true)
	draw_rect(Rect2(start, y + 24, width * _connector, 5), UiTheme.GREEN, true)
