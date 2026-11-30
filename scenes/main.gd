extends Node3D

var _bench: BenchWorld
var _camera: Camera3D
var _ui_root: Control
var _screen_host: Control
var _modal_host: Control
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _current_screen: Control


func _ready() -> void:
	_build_bench()
	_build_camera()
	_build_post_process()
	_build_ui()
	GameSession.state_changed.connect(_on_state_changed)
	GameSession.game_started.connect(_on_game_started)
	GameSession.day_started.connect(_on_game_started)
	GameSession.day_ended.connect(_on_day_ended)
	GameSession.run_ended.connect(_on_run_ended)
	GameSession.menu_requested.connect(_show_menu)
	GameSession.toast_requested.connect(_show_toast)
	GameSession.minigame_requested.connect(_show_minigame)
	_show_menu()


func _build_bench() -> void:
	_bench = BenchWorld.new()
	add_child(_bench)


func _build_camera() -> void:
	_camera = Camera3D.new()
	_camera.position = Vector3(0, 1.3, 0.3)
	_camera.fov = 58.0
	_camera.near = 0.01
	_camera.far = 30.0
	add_child(_camera)
	_camera.look_at(Vector3(0, 0.84, -0.32), Vector3.UP)
	_camera.current = true


func _build_post_process() -> void:
	var post_layer := CanvasLayer.new()
	post_layer.layer = 10
	add_child(post_layer)
	var post_rect := ColorRect.new()
	post_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	post_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://scenes/3d/shaders/ps1_post.gdshader")
	post_rect.material = material
	post_layer.add_child(post_rect)


func _build_ui() -> void:
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 20
	add_child(ui_layer)
	_ui_root = Control.new()
	_ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.theme = UiTheme.make_theme()
	ui_layer.add_child(_ui_root)

	_screen_host = Control.new()
	_screen_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(_screen_host)

	_modal_host = Control.new()
	_modal_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_host.z_index = 100
	_modal_host.visible = false
	_modal_host.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui_root.add_child(_modal_host)

	_build_toast()

	var crt_layer := CanvasLayer.new()
	crt_layer.layer = 30
	add_child(crt_layer)
	var crt_rect := ColorRect.new()
	crt_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	crt_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var crt_material := ShaderMaterial.new()
	crt_material.shader = load("res://scenes/3d/shaders/crt_overlay.gdshader")
	crt_rect.material = crt_material
	crt_layer.add_child(crt_rect)


func _build_toast() -> void:
	var layer := Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 200
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(layer)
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
		"panel", UiTheme.panel_style(UiTheme.PAPER_LIGHT, UiTheme.INK, 1, 2, 12)
	)
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_toast_panel)
	_toast_label = UiTheme.label("", 14, UiTheme.INK)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.custom_minimum_size = Vector2(440, 0)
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
	_sync_bench()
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
	_sync_bench()
	if _current_screen is GameScreen:
		_current_screen.refresh()
		return
	var screen := GameScreen.new()
	screen.exit_to_menu.connect(_on_exit_to_menu)
	_set_screen(screen)


func _on_exit_to_menu() -> void:
	GameSession.return_to_menu()


func _on_day_ended() -> void:
	_sync_bench()
	var screen := DayEndScreen.new()
	screen.continue_requested.connect(_on_continue_day)
	_set_screen(screen)


func _on_continue_day() -> void:
	GameSession.start_next_day()


func _on_run_ended() -> void:
	_sync_bench()
	var screen := RunEndScreen.new()
	screen.new_run_requested.connect(_on_new_run)
	screen.menu_requested.connect(_show_menu)
	_set_screen(screen)


func _on_state_changed() -> void:
	_sync_bench()
	if _current_screen == null or not is_instance_valid(_current_screen):
		return
	if _current_screen is GameScreen:
		_current_screen.refresh()
	elif _current_screen is DayEndScreen:
		_current_screen.refresh()


func _sync_bench() -> void:
	if _bench == null:
		return
	if GameSession.state == null:
		_bench.set_case(null, null)
		return
	_bench.set_case(GameSession.active_case_model(), GameSession.active_fault())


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
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_host.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_host.add_child(center)
	var panel := UiTheme.panel(UiTheme.PAPER_LIGHT, UiTheme.INK, 1, 3, 16)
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
