extends Control

var _screen_host: Control
var _modal_host: Control
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _current_screen: Control


func _ready() -> void:
	theme = UiTheme.make_theme()
	_build_layout()
	GameSession.state_changed.connect(_on_state_changed)
	GameSession.game_started.connect(_on_game_started)
	GameSession.day_started.connect(_on_game_started)
	GameSession.day_ended.connect(_on_day_ended)
	GameSession.run_ended.connect(_on_run_ended)
	GameSession.menu_requested.connect(_show_menu)
	GameSession.toast_requested.connect(_show_toast)
	GameSession.minigame_requested.connect(_show_minigame)
	_show_menu()


func _build_layout() -> void:
	var background := ColorRect.new()
	background.color = UiTheme.PAPER
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	_screen_host = Control.new()
	_screen_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_screen_host)

	_modal_host = Control.new()
	_modal_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_host.z_index = 100
	_modal_host.visible = false
	_modal_host.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_modal_host)

	_build_toast()


func _build_toast() -> void:
	var layer := Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 200
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 0)
	layer.add_child(column)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(spacer)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(center)
	_toast_panel = PanelContainer.new()
	_toast_panel.custom_minimum_size = Vector2(480, 0)
	_toast_panel.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(UiTheme.PAPER_LIGHT, UiTheme.INK, 2, 8, 14)
	)
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_toast_panel)
	_toast_label = UiTheme.label("", 15, UiTheme.INK)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.custom_minimum_size = Vector2(420, 0)
	_toast_panel.add_child(_toast_label)
	var bottom := Control.new()
	bottom.custom_minimum_size = Vector2(0, 22)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(bottom)


func _set_screen(screen: Control) -> void:
	if _current_screen != null and is_instance_valid(_current_screen):
		_screen_host.remove_child(_current_screen)
		_current_screen.queue_free()
	_current_screen = screen
	_screen_host.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _show_menu() -> void:
	var menu := MenuScreen.new()
	menu.new_run_requested.connect(_on_new_run)
	menu.continue_requested.connect(_on_continue_run)
	menu.quit_requested.connect(func() -> void: get_tree().quit())
	_set_screen(menu)


func _on_new_run() -> void:
	GameSession.new_run()


func _on_continue_run() -> void:
	GameSession.continue_run()


func _on_game_started() -> void:
	if GameSession.state == null:
		return
	if _current_screen is GameScreen:
		_current_screen.refresh()
		return
	var screen := GameScreen.new()
	screen.exit_to_menu.connect(_on_exit_to_menu)
	_set_screen(screen)


func _on_exit_to_menu() -> void:
	GameSession.return_to_menu()


func _on_day_ended() -> void:
	var screen := DayEndScreen.new()
	screen.continue_requested.connect(_on_continue_day)
	_set_screen(screen)


func _on_continue_day() -> void:
	GameSession.start_next_day()


func _on_run_ended() -> void:
	var screen := RunEndScreen.new()
	screen.new_run_requested.connect(_on_new_run)
	screen.menu_requested.connect(_show_menu)
	_set_screen(screen)


func _on_state_changed() -> void:
	if _current_screen == null or not is_instance_valid(_current_screen):
		return
	if _current_screen is GameScreen:
		_current_screen.refresh()
	elif _current_screen is DayEndScreen:
		_current_screen.refresh()


func _show_toast(message: String, kind: String) -> void:
	var color := UiTheme.INK
	if kind == "success":
		color = UiTheme.GREEN
	elif kind == "error":
		color = UiTheme.RED
	elif kind == "warning":
		color = UiTheme.GOLD
	_toast_label.text = message
	_toast_label.add_theme_color_override("font_color", color)
	_toast_panel.visible = true
	_toast_panel.modulate.a = 0.0
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, 0.14)
	_toast_tween.tween_interval(2.4)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.28)
	_toast_tween.tween_callback(_toast_panel.hide)


func _show_minigame(minigame_id: String, difficulty: float, tool_bonus: float) -> void:
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_panel.visible = false
	_clear(_modal_host)
	_modal_host.visible = true
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_host.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_host.add_child(center)
	var panel := UiTheme.panel(UiTheme.PAPER_LIGHT, UiTheme.INK, 2, 12, 18)
	panel.custom_minimum_size = Vector2(940, 620)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(UiTheme.kicker("MINIJUEGO DE REPARACIÓN"))
	var title := ""
	var instructions := ""
	var game: RepairMinigame
	match minigame_id:
		"screws_connector":
			title = "SOLTAR BATERÍA / PUERTO"
			instructions = (
				"Toca los tornillos para girarlos. El rojo está atascado: mantén pulsado. "
				+ "Cuando salgan todos, arrastra el conector hacia la derecha."
			)
			game = ScrewsConnectorMinigame.new()
		"cleaning":
			title = "LIMPIAR PLACA"
			instructions = (
				"Arrastra el algodón por la placa. Limpia el óxido y evita el chip rojo: "
				+ "si lo rascas, dañas el circuito."
			)
			game = CleaningMinigame.new()
		_:
			title = "DESPEGAR PANTALLA"
			instructions = (
				"Mantén pulsada la junta para calentar y arrastra la púa hacia la derecha. "
				+ "Si el calor sale del verde, suelta y deja enfriar."
			)
			game = HeatPryMinigame.new()
	box.add_child(UiTheme.title(title, 26))
	box.add_child(UiTheme.muted(instructions))
	game.custom_minimum_size = Vector2(880, 470)
	game.size_flags_vertical = Control.SIZE_EXPAND_FILL
	game.setup(difficulty, tool_bonus)
	game.finished.connect(_on_minigame_finished)
	box.add_child(game)
	game.start()


func _on_minigame_finished(score: float, _detail: String) -> void:
	_modal_host.visible = false
	_clear(_modal_host)
	GameSession.finish_repair(score)


func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
