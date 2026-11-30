class_name HeatPryMinigame
extends RepairMinigame

var _heat := 0.0
var _pick := 0.1
var _damage := 0
var _slips := 0
var _holding := false
var _completed := false
var _green_min := 50.0
var _green_max := 80.0
var _penalty_cooldown := 0.0


func _ready() -> void:
	super._ready()
	time_limit = 42.0
	_green_min = 45.0 + difficulty * 20.0 - tool_bonus * 14.0
	_green_max = 88.0 - difficulty * 10.0 + tool_bonus * 10.0
	_green_min = clampf(_green_min, 34.0, 70.0)
	_green_max = clampf(_green_max, _green_min + 14.0, 86.0)


func _tick(delta: float) -> void:
	if _penalty_cooldown > 0.0:
		_penalty_cooldown = maxf(0.0, _penalty_cooldown - delta)
	if _holding:
		_heat = minf(110.0, _heat + (52.0 + difficulty * 16.0) * delta)
		if _heat > 92.0:
			_heat = 68.0
			_damage += 1
			_play_sound("error")
			if _damage >= 3:
				_finish(0.0, "Demasiado calor: el panel está quemado.")
				return
	else:
		_heat = maxf(0.0, _heat - 36.0 * delta)
	if _pick >= 0.899:
		_complete()


func _gui_input(event: InputEvent) -> void:
	if _finished:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _in_seam(event.position):
				_holding = true
				_move_pick(event.position.x)
				accept_event()
		else:
			if _holding:
				_holding = false
				accept_event()
	elif event is InputEventMouseMotion and _holding:
		_move_pick(event.position.x)
		accept_event()


func _in_seam(pos: Vector2) -> bool:
	var seam := _seam_rect()
	return (
		pos.x >= seam.position.x - 20.0
		and pos.x <= seam.end.x + 20.0
		and absf(pos.y - seam.get_center().y) <= 72.0
	)


func _move_pick(x: float) -> void:
	var target := clampf(x / size.x, 0.1, 0.9)
	var advance := clampf(target - _pick, 0.0, 0.045)
	if advance <= 0.0:
		return
	if _heat >= _green_min and _heat <= _green_max:
		_pick = minf(0.9, _pick + advance)
	elif _heat > 92.0:
		_penalize_too_hot()
	elif _penalty_cooldown <= 0.0:
		_penalize_cold()


func _penalize_cold() -> void:
	if _penalty_cooldown > 0.0:
		return
	_penalty_cooldown = 0.8
	_slips += 1
	_heat = maxf(0.0, _heat - 6.0)
	_play_sound("error")
	if _slips >= 4:
		_finish(0.0, "El adhesivo está frío y la púa resbala.")


func _penalize_too_hot() -> void:
	if _penalty_cooldown > 0.0:
		return
	_penalty_cooldown = 0.8
	_damage += 1
	_heat = 68.0
	_play_sound("error")
	if _damage >= 3:
		_finish(0.0, "Demasiado calor: el panel está quemado.")


func _complete() -> void:
	if _completed or _finished:
		return
	_completed = true
	var score := 100.0 - _damage * 18.0 - _slips * 8.0
	score = Repair.score_for_time(score, elapsed, time_limit, 0.8)
	_play_sound("success")
	_finish(score, "Junta despegada sin daños graves.")


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiTheme.PAPER_LIGHT, true)
	_draw_heat_bar()
	var board := Rect2(28, 66, size.x - 56, size.y - 122)
	draw_rect(board, Color("efe5d3"), true)
	draw_rect(board, UiTheme.LINE, false, 1.0)
	draw_string(
		_font,
		board.position + Vector2(14, 22),
		"DESPEGUE DE PANTALLA",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		13,
		UiTheme.BROWN
	)
	var phone := Rect2(
		board.position.x + board.size.x * 0.08,
		board.position.y + 34,
		board.size.x * 0.84,
		board.size.y - 58
	)
	draw_rect(phone, Color("e9dfcd"), true)
	draw_rect(phone, UiTheme.INK, false, 2.0)
	var camera := Rect2(phone.position + Vector2(26, 24), Vector2(72, 44))
	draw_rect(camera, Color("d8cfc0"), true)
	draw_rect(camera, UiTheme.INK, false, 2.0)
	draw_circle(camera.position + Vector2(22, 22), 9.0, UiTheme.INK_SOFT, true)
	draw_circle(camera.position + Vector2(50, 22), 9.0, UiTheme.INK_SOFT, true)
	draw_string(
		_font,
		phone.position + Vector2(phone.size.x * 0.5 - 34, 46),
		"NOVA 7",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		14,
		UiTheme.INK_SOFT
	)
	var screen := phone.grow(-18.0)
	draw_rect(screen, UiTheme.with_alpha(Color("9fb6c9"), 0.20), true)
	draw_rect(screen, UiTheme.with_alpha(UiTheme.INK, 0.4), false, 1.0)
	var seam := _seam_rect()
	draw_line(seam.position, seam.end, UiTheme.INK, 5.0)
	for i in 9:
		var t := float(i) / 8.0
		var dot := seam.position.lerp(seam.end, t)
		draw_circle(dot, 2.5, UiTheme.GOLD, true)
	var pick_x := seam.position.x + (seam.end.x - seam.position.x) * ((_pick - 0.1) / 0.8)
	var pick_color := UiTheme.GREEN if _heat >= _green_min and _heat <= _green_max else UiTheme.RED
	draw_line(
		Vector2(pick_x, seam.position.y - 46),
		Vector2(pick_x, seam.position.y + 12),
		UiTheme.INK,
		3.0
	)
	draw_circle(Vector2(pick_x, seam.position.y), 10.0, pick_color, true)
	draw_circle(Vector2(pick_x, seam.position.y), 10.0, UiTheme.INK, false, 1.5)
	draw_string(
		_font,
		Vector2(pick_x - 8, seam.position.y - 56),
		"PÚA",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		11,
		UiTheme.INK
	)
	var progress := clampf((_pick - 0.1) / 0.8, 0.0, 1.0)
	draw_string(
		_font,
		Vector2(phone.position.x, phone.end.y + 20),
		"PROGRESO %d%%" % int(round(progress * 100.0)),
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		12,
		UiTheme.INK
	)
	draw_string(
		_font,
		Vector2(phone.end.x - 140, phone.end.y + 20),
		"DAÑO %d · RESBALONES %d" % [_damage, _slips],
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		11,
		UiTheme.RED if _damage > 0 or _slips > 0 else UiTheme.BROWN
	)
	_draw_timer_bar()


func _seam_rect() -> Rect2:
	var board := Rect2(28, 66, size.x - 56, size.y - 122)
	var phone := Rect2(
		board.position.x + board.size.x * 0.08,
		board.position.y + 34,
		board.size.x * 0.84,
		board.size.y - 58
	)
	var y := phone.position.y + phone.size.y * 0.78
	return Rect2(phone.position.x + 22, y, phone.size.x - 44, 1)


func _draw_heat_bar() -> void:
	var rect := Rect2(76, 18, size.x - 104, 24)
	draw_rect(rect, Color("e6dcc9"), true)
	draw_rect(rect, UiTheme.LINE, false, 1.0)
	var min_x := rect.position.x + rect.size.x * (_green_min / 110.0)
	var max_x := rect.position.x + rect.size.x * (_green_max / 110.0)
	draw_rect(
		Rect2(min_x, rect.position.y, max_x - min_x, rect.size.y),
		UiTheme.with_alpha(UiTheme.GREEN, 0.45),
		true
	)
	var red_x := rect.position.x + rect.size.x * (92.0 / 110.0)
	draw_rect(
		Rect2(red_x, rect.position.y, rect.end.x - red_x, rect.size.y),
		UiTheme.with_alpha(UiTheme.RED, 0.35),
		true
	)
	var fill_width := rect.size.x * clampf(_heat / 110.0, 0.0, 1.0)
	var fill_color := UiTheme.GREEN
	if _heat > 92.0:
		fill_color = UiTheme.RED
	elif _heat < _green_min or _heat > _green_max:
		fill_color = UiTheme.GOLD
	draw_rect(Rect2(rect.position, Vector2(fill_width, rect.size.y)), fill_color, true)
	draw_rect(rect, UiTheme.LINE, false, 1.0)
	draw_string(_font, Vector2(28, 35), "CALOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiTheme.INK)
