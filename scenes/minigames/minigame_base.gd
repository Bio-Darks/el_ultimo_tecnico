class_name RepairMinigame
extends Control

signal finished(score: float, detail: String)

var difficulty: float = 0.35
var tool_bonus: float = 0.0
var elapsed: float = 0.0
var time_limit: float = 42.0
var running: bool = false

var _finished := false
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)
	_font = get_theme_default_font()
	if _font == null:
		_font = ThemeDB.fallback_font


func setup(p_difficulty: float, p_tool_bonus: float) -> void:
	difficulty = clampf(p_difficulty, 0.0, 1.0)
	tool_bonus = clampf(p_tool_bonus, 0.0, 1.0)
	queue_redraw()


func start() -> void:
	running = true
	elapsed = 0.0
	_finished = false
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	if not running or _finished:
		return
	elapsed += delta
	if elapsed >= time_limit:
		_finish(0.0, "Se acabó el tiempo.")
		return
	_tick(delta)
	queue_redraw()


func _tick(_delta: float) -> void:
	pass


func _finish(score: float, detail: String) -> void:
	if _finished:
		return
	_finished = true
	running = false
	set_process(false)
	finished.emit(clampf(score, 0.0, 100.0), detail)


func _play_sound(sound_name: String) -> void:
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.play(sound_name)


func _draw_timer_bar() -> void:
	var ratio := clampf(1.0 - elapsed / time_limit, 0.0, 1.0)
	var rect := Rect2(28, size.y - 30, size.x - 56, 9)
	draw_rect(rect, Color("e6dcc9"), true)
	draw_rect(rect, UiTheme.LINE, false, 1.0)
	draw_rect(
		Rect2(rect.position, Vector2(rect.size.x * ratio, rect.size.y)),
		UiTheme.GREEN if ratio > 0.3 else UiTheme.RED,
		true
	)
	draw_string(
		_font, Vector2(28, size.y - 38), "TIEMPO", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiTheme.BROWN
	)
