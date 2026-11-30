class_name MinigameHud
extends Control

## HUD compacta que se superpone al minijuego 3D. No captura el ratón:
## solo informa del estado que publica el minijuego con get_status().

var _title_label: Label
var _instructions_label: Label
var _timer_label: Label
var _timer_bar: ProgressBar
var _progress_row: Control
var _progress_label: Label
var _progress_bar: ProgressBar
var _damage_row: Control
var _damage_label: Label
var _damage_bar: ProgressBar
var _heat_row: Control
var _heat_label: Label
var _heat_bar: ProgressBar
var _timer_limit := 42.0
var _last_timer := 42.0
var _timer_fill_safe: StyleBoxFlat
var _timer_fill_danger: StyleBoxFlat
var _timer_danger := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	_set_ignore(self)


func _build() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 16)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)

	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(top_row)
	var top_panel := UiTheme.panel(Color(0.01, 0.03, 0.015, 0.92), UiTheme.LINE, 1, 4, 12)
	top_panel.custom_minimum_size = Vector2(470, 0)
	top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(top_panel)
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 3)
	top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_panel.add_child(top_box)
	top_box.add_child(UiTheme.kicker("MÓDULO DE REPARACIÓN · EN CURSO"))
	_title_label = UiTheme.title("REPARACIÓN", 24)
	top_box.add_child(_title_label)
	_instructions_label = UiTheme.label("", 12, UiTheme.INK_SOFT)
	top_box.add_child(_instructions_label)
	top_box.add_child(UiTheme.label("RATÓN · MANTÉN Y ARRASTRA", 10, UiTheme.BROWN))
	var top_spacer := Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(top_spacer)

	var vertical_spacer := Control.new()
	vertical_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vertical_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(vertical_spacer)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(center)
	var bottom_panel := UiTheme.panel(Color(0.01, 0.03, 0.015, 0.92), UiTheme.LINE, 1, 4, 12)
	bottom_panel.custom_minimum_size = Vector2(600, 0)
	bottom_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(bottom_panel)
	var bottom_box := VBoxContainer.new()
	bottom_box.add_theme_constant_override("separation", 5)
	bottom_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_panel.add_child(bottom_box)

	var timer_row := HBoxContainer.new()
	timer_row.add_theme_constant_override("separation", 8)
	timer_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_box.add_child(timer_row)
	_timer_label = UiTheme.single_label("TIEMPO 42.0 s", 13, UiTheme.INK)
	_timer_label.custom_minimum_size.x = 138
	timer_row.add_child(_timer_label)
	_timer_bar = UiTheme.progress_bar(100.0, 100.0, UiTheme.GREEN)
	_timer_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_timer_bar.custom_minimum_size = Vector2(0, 10)
	timer_row.add_child(_timer_bar)
	_timer_fill_safe = UiTheme.stylebox(UiTheme.GREEN, UiTheme.GREEN, 0, 1, 0)
	_timer_fill_danger = UiTheme.stylebox(UiTheme.RED, UiTheme.RED, 0, 1, 0)

	var progress := _make_row(bottom_box, "PROGRESO", UiTheme.GREEN)
	_progress_row = progress["row"] as Control
	_progress_label = progress["label"] as Label
	_progress_bar = progress["bar"] as ProgressBar
	var damage := _make_row(bottom_box, "DAÑO", UiTheme.RED)
	_damage_row = damage["row"] as Control
	_damage_label = damage["label"] as Label
	_damage_bar = damage["bar"] as ProgressBar
	var heat := _make_row(bottom_box, "CALOR", UiTheme.GOLD)
	_heat_row = heat["row"] as Control
	_heat_label = heat["label"] as Label
	_heat_bar = heat["bar"] as ProgressBar
	_progress_row.visible = false
	_damage_row.visible = false
	_heat_row.visible = false


func _make_row(parent: Control, title: String, color: Color) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	var label := UiTheme.single_label("%s 0%%" % title, 12, color)
	label.custom_minimum_size.x = 138
	row.add_child(label)
	var bar := UiTheme.progress_bar(0.0, 100.0, color)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size = Vector2(0, 8)
	row.add_child(bar)
	return {"row": row, "label": label, "bar": bar}


func setup(title: String, instructions: String, timer_limit: float) -> void:
	_timer_limit = maxf(1.0, timer_limit)
	_last_timer = _timer_limit
	_title_label.text = title
	_instructions_label.text = instructions
	_timer_label.text = "TIEMPO %.1f s" % _timer_limit
	_timer_bar.value = 100.0
	_progress_bar.value = 0.0
	_progress_label.text = "PROGRESO 0%"
	_damage_bar.value = 0.0
	_damage_label.text = "DAÑO 0%"
	_heat_bar.value = 0.0
	_heat_label.text = "CALOR 0%"
	_progress_row.visible = false
	_damage_row.visible = false
	_heat_row.visible = false


func update_status(status: Dictionary) -> void:
	var timer := float(status.get("timer", _last_timer))
	_last_timer = timer
	var ratio := 0.0
	if status.has("timer_ratio"):
		ratio = clampf(float(status["timer_ratio"]), 0.0, 1.0)
	elif timer <= 1.0 and _timer_limit > 1.0:
		ratio = clampf(timer, 0.0, 1.0)
	else:
		ratio = clampf(timer / _timer_limit, 0.0, 1.0)
	_timer_bar.value = ratio * 100.0
	var danger := ratio < 0.25
	if danger != _timer_danger:
		_timer_danger = danger
		_timer_bar.add_theme_stylebox_override(
			"fill", _timer_fill_danger if danger else _timer_fill_safe
		)
	if timer > 1.5:
		_timer_label.text = "TIEMPO %.1f s" % timer
	else:
		_timer_label.text = "TIEMPO %d%%" % int(round(ratio * 100.0))
	if status.has("progress"):
		_progress_row.visible = true
		var progress := clampf(float(status["progress"]), 0.0, 1.0)
		_progress_bar.value = progress * 100.0
		_progress_label.text = "PROGRESO %d%%" % int(round(progress * 100.0))
	if status.has("damage"):
		_damage_row.visible = true
		var damage := clampf(float(status["damage"]), 0.0, 1.0)
		_damage_bar.value = damage * 100.0
		_damage_label.text = "DAÑO %d%%" % int(round(damage * 100.0))
	if status.has("heat"):
		_heat_row.visible = true
		var heat := clampf(float(status["heat"]), 0.0, 1.0)
		_heat_bar.value = heat * 100.0
		_heat_label.text = "CALOR %d%%" % int(round(heat * 100.0))


func _set_ignore(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_set_ignore(child)
