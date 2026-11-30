class_name CleaningMinigame
extends RepairMinigame

const COLS := 12
const ROWS := 9

var _dirt: Array[float] = []
var _fragile: Array[bool] = []
var _damage := 0.0
var _brush_radius := 32.0
var _scrubbing := false
var _last_brush_pos := Vector2.ZERO
var _damage_cooldown := 0.0
var _completed := false
var _initial_dirt := 0.0
var _total_dirty := 0
var _clean_sound_cooldown := 0.0


func _ready() -> void:
	super._ready()
	time_limit = 40.0
	_brush_radius = 30.0 + tool_bonus * 18.0
	_dirt.resize(COLS * ROWS)
	_fragile.resize(COLS * ROWS)
	for i in COLS * ROWS:
		_dirt[i] = 0.0
		_fragile[i] = false
	for y in range(3, 6):
		for x in range(5, 7):
			_fragile[y * COLS + x] = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 9102
	var chance := 0.45 + difficulty * 0.25
	for i in COLS * ROWS:
		if _fragile[i]:
			continue
		if rng.randf() < chance:
			_dirt[i] = rng.randf_range(0.45, 1.0)
			_initial_dirt += _dirt[i]
			_total_dirty += 1
	if _initial_dirt <= 0.0:
		_dirt[0] = 1.0
		_initial_dirt = 1.0
		_total_dirty = 1


func _tick(delta: float) -> void:
	if _damage_cooldown > 0.0:
		_damage_cooldown = maxf(0.0, _damage_cooldown - delta)
	if _clean_sound_cooldown > 0.0:
		_clean_sound_cooldown = maxf(0.0, _clean_sound_cooldown - delta)


func _gui_input(event: InputEvent) -> void:
	if _finished:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _board_rect().has_point(event.position):
				_scrubbing = true
				_scrub(event.position)
				accept_event()
		else:
			_scrubbing = false
			accept_event()
	elif event is InputEventMouseMotion and _scrubbing:
		_scrub(event.position)
		accept_event()


func _scrub(pos: Vector2) -> void:
	var board := _board_rect()
	if not board.has_point(pos):
		return
	_last_brush_pos = pos
	var cell := board.size / Vector2(COLS, ROWS)
	var cx := int((pos.x - board.position.x) / cell.x)
	var cy := int((pos.y - board.position.y) / cell.y)
	for y in range(maxi(0, cy - 2), mini(ROWS, cy + 3)):
		for x in range(maxi(0, cx - 2), mini(COLS, cx + 3)):
			var index := y * COLS + x
			var center := board.position + Vector2((x + 0.5) * cell.x, (y + 0.5) * cell.y)
			if center.distance_to(pos) > _brush_radius:
				continue
			if _fragile[index]:
				_damage_component()
			elif _dirt[index] > 0.0:
				_dirt[index] = maxf(0.0, _dirt[index] - 0.40)
				if _clean_sound_cooldown <= 0.0:
					_clean_sound_cooldown = 0.14
					_play_sound("clean")
	_check_complete()


func _damage_component() -> void:
	if _damage_cooldown > 0.0:
		return
	_damage_cooldown = 0.3
	_damage += 0.18
	_play_sound("error")
	if _damage >= 1.0:
		_finish(0.0, "Has arrancado un componente de la placa.")


func _check_complete() -> void:
	var remaining := 0.0
	for i in COLS * ROWS:
		if not _fragile[i]:
			remaining += _dirt[i]
	if remaining <= 0.35:
		_complete()


func _complete() -> void:
	if _completed or _finished:
		return
	_completed = true
	var score := 100.0 - _damage * 32.0
	score = Repair.score_for_time(score, elapsed, time_limit, 0.7)
	_play_sound("success")
	_finish(score, "Placa limpia sin arrancar componentes.")


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiTheme.PAPER_LIGHT, true)
	var board := _board_rect()
	draw_rect(board, Color("dfe7dc"), true)
	draw_rect(board, UiTheme.INK, false, 2.0)
	var cell := board.size / Vector2(COLS, ROWS)
	for y in ROWS:
		for x in COLS:
			var index := y * COLS + x
			var rect := Rect2(
				board.position + Vector2(x * cell.x, y * cell.y) + Vector2(2, 2),
				cell - Vector2(4, 4)
			)
			if _fragile[index]:
				draw_rect(rect, UiTheme.with_alpha(UiTheme.RED, 0.18), true)
			elif _dirt[index] > 0.0:
				var dirt_color := Color("7d6b3d")
				dirt_color.a = 0.25 + _dirt[index] * 0.55
				draw_rect(rect, dirt_color, true)
	for i in 6:
		var x := board.position.x + 20 + i * (board.size.x - 40) / 5.0
		draw_line(
			Vector2(x, board.position.y + 10),
			Vector2(x, board.end.y - 10),
			UiTheme.with_alpha(UiTheme.INK, 0.12),
			1.0
		)
	for i in 4:
		var y := board.position.y + 20 + i * (board.size.y - 40) / 3.0
		draw_line(
			Vector2(board.position.x + 10, y),
			Vector2(board.end.x - 10, y),
			UiTheme.with_alpha(UiTheme.INK, 0.12),
			1.0
		)
	var chip := Rect2(
		board.position + Vector2(5 * cell.x, 3 * cell.y), Vector2(2 * cell.x, 3 * cell.y)
	)
	draw_rect(chip, UiTheme.with_alpha(UiTheme.RED, 0.10), true)
	draw_rect(chip, UiTheme.RED, false, 2.0)
	draw_string(
		_font,
		chip.position + Vector2(6, 18),
		"CHIP FRÁGIL",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		10,
		UiTheme.RED
	)
	if _scrubbing:
		draw_circle(
			_last_brush_pos, _brush_radius, UiTheme.with_alpha(UiTheme.PAPER_LIGHT, 0.35), true
		)
		draw_circle(_last_brush_pos, _brush_radius, UiTheme.INK_SOFT, false, 1.5)
	var cleaned := 0.0
	var remaining_cells := 0
	for i in COLS * ROWS:
		if not _fragile[i] and _dirt[i] > 0.05:
			remaining_cells += 1
	cleaned = float(_total_dirty - remaining_cells)
	var progress := cleaned / maxf(1.0, float(_total_dirty))
	draw_string(
		_font,
		Vector2(board.position.x, board.position.y - 12),
		"LIMPIEZA %d%% · DAÑO %d%%" % [int(round(progress * 100.0)), int(round(_damage * 100.0))],
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		12,
		UiTheme.INK
	)
	_draw_timer_bar()


func _board_rect() -> Rect2:
	return Rect2(40, 82, size.x - 80, size.y - 150)
