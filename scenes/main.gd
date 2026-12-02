extends Node3D

const MINIGAME_TITLES := {
	"heat_pry": "DESPEGAR PANTALLA",
	"screws_connector": "SOLTAR BATERÍA / PUERTO",
	"cleaning": "LIMPIAR PLACA",
	"solder_joint": "RESOLDAR PAD",
}

const MINIGAME_INSTRUCTIONS := {
	"heat_pry":
	(
		"Mantén pulsada la junta para calentar y arrastra la púa hacia la derecha. "
		+ "Si el calor sale del verde, suelta y deja enfriar."
	),
	"screws_connector":
	(
		"Toca los tornillos para girarlos. El rojo está atascado: mantén pulsado. "
		+ "Cuando salgan todos, arrastra el conector hacia la derecha."
	),
	"cleaning":
	(
		"Arrastra el algodón por la placa. Limpia el óxido y evita el chip rojo: "
		+ "si lo rascas, dañas el circuito."
	),
	"solder_joint":
	(
		"Calienta el pad, mantén el verde y arrastra el estaño por la unión. "
		+ "Si el calor sube demasiado, quemas el componente."
	),
}

const MINIGAME_TIMER_LIMITS := {
	"heat_pry": 42.0,
	"screws_connector": 40.0,
	"cleaning": 42.0,
	"solder_joint": 38.0,
}

var _bench: BenchWorld
var _camera: Camera3D
var _ui_root: Control
var _screen_host: Control
var _modal_host: Control
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _current_screen: Control
var _fx: FeedbackLayer
var _minigame_hud: MinigameHud
var _minigame_active := false
var _minigame_using_3d := false
var _minigame_node: Node = null
var _ui_base_position := Vector2.ZERO
var _ui_shake_tween: Tween
var _focus_tween: Tween
var _last_case_id := ""
var _bench_handles_repair := false
var _crt_menu: CrtMenu
var _crt_menu_active := false
var _crt_pointer_down := false
var _patience_warned := false
var _post_material: ShaderMaterial
var _terminal_post_active := false
var _client_beat_token := 0
var _horror_stage_played := false
var _building_manifested := false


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
	GameSession.celebration.connect(_on_celebration)
	GameSession.review_ready.connect(_on_review_ready)
	_show_menu()
	_fx.boot(0.7)


func _process(_delta: float) -> void:
	if _crt_menu_active and _bench != null and _bench.crt_display != null:
		var mouse := get_viewport().get_mouse_position()
		var mapped: Variant = _bench.crt_display.screen_uv_from_screen(mouse)
		Input.set_default_cursor_shape(
			Input.CURSOR_POINTING_HAND if mapped != null else Input.CURSOR_ARROW
		)
	if not _minigame_active or not _minigame_using_3d:
		return
	if not is_instance_valid(_minigame_node):
		return
	if _minigame_node.has_method("get_status"):
		_minigame_hud.update_status(_minigame_node.get_status())


func _unhandled_input(event: InputEvent) -> void:
	if not _crt_menu_active or _bench == null or _bench.crt_display == null:
		return
	var crt := _bench.crt_display
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed:
			if crt.push_pointer(button):
				_crt_pointer_down = true
				get_viewport().set_input_as_handled()
		else:
			if _crt_pointer_down:
				crt.push_pointer_release(button.button_index)
				_crt_pointer_down = false
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if crt.push_pointer(event):
			get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		crt.push_key(event as InputEventKey)
		get_viewport().set_input_as_handled()


func _build_bench() -> void:
	_bench = BenchWorld.new()
	add_child(_bench)
	if _bench.has_signal("minigame_finished"):
		_bench.connect("minigame_finished", _on_minigame_finished)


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
	_post_material = ShaderMaterial.new()
	_post_material.shader = load("res://scenes/3d/shaders/ps1_post.gdshader")
	post_rect.material = _post_material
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
	_ui_base_position = _ui_root.position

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

	_minigame_hud = MinigameHud.new()
	_minigame_hud.z_index = 110
	_minigame_hud.visible = false
	_ui_root.add_child(_minigame_hud)

	_build_fx()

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


func _build_fx() -> void:
	_fx = FeedbackLayer.new()
	_fx.z_index = 150
	_ui_root.add_child(_fx)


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
	screen.visible = true
	screen.modulate.a = 0.0
	screen.scale = Vector2(0.992, 0.992)
	screen.pivot_offset = get_viewport().get_visible_rect().size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(screen, "modulate:a", 1.0, 0.18)
	tween.tween_property(screen, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(
		Tween.EASE_OUT
	)


func _show_menu() -> void:
	_sync_bench()
	_last_case_id = ""
	_cancel_focus_sequence()
	_clear_screen_host()
	_focus_crt()
	_set_crt(
		[
			"TALLER 07 // TERMINAL",
			"--------------------",
			"REG 041  NOVA 7",
			"ESTADO: EN ESPERA",
			"CLIENTE --: --",
			"PIEZA: --",
			"--------------------",
		]
	)
	_show_crt_menu()


func _show_crt_menu() -> void:
	if _bench == null or _bench.crt_display == null:
		var fallback := MenuScreen.new()
		fallback.new_run_requested.connect(_on_new_run)
		fallback.continue_requested.connect(_on_continue_run)
		fallback.quit_requested.connect(func() -> void: get_tree().quit())
		_set_screen(fallback)
		return
	_crt_menu = CrtMenu.new()
	_crt_menu.new_run_requested.connect(_on_new_run)
	_crt_menu.continue_requested.connect(_on_continue_run)
	_crt_menu.quit_requested.connect(func() -> void: get_tree().quit())
	_bench.crt_display.show_terminal_ui(_crt_menu)
	_crt_menu_active = true
	_crt_pointer_down = false
	_set_terminal_postprocess(true)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)


func _hide_crt_menu() -> void:
	_crt_menu_active = false
	_crt_pointer_down = false
	_crt_menu = null
	if _bench != null and _bench.crt_display != null:
		_bench.crt_display.clear_terminal_ui()
	_set_terminal_postprocess(false)
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _set_terminal_postprocess(active: bool) -> void:
	if _post_material == null or active == _terminal_post_active:
		return
	_terminal_post_active = active
	if active:
		_post_material.set_shader_parameter("virtual_resolution", Vector2(1280.0, 720.0))
		_post_material.set_shader_parameter("color_levels", 32.0)
		_post_material.set_shader_parameter("dither_strength", 0.10)
		_post_material.set_shader_parameter("scanline_strength", 0.035)
		_post_material.set_shader_parameter("noise_strength", 0.008)
		_post_material.set_shader_parameter("vignette_strength", 0.16)
		_post_material.set_shader_parameter("aberration", 0.0004)
	else:
		_post_material.set_shader_parameter("virtual_resolution", Vector2(640.0, 360.0))
		_post_material.set_shader_parameter("color_levels", 20.0)
		_post_material.set_shader_parameter("dither_strength", 0.42)
		_post_material.set_shader_parameter("scanline_strength", 0.08)
		_post_material.set_shader_parameter("noise_strength", 0.020)
		_post_material.set_shader_parameter("vignette_strength", 0.26)
		_post_material.set_shader_parameter("aberration", 0.0011)


func _clear_screen_host() -> void:
	if _current_screen != null and is_instance_valid(_current_screen):
		_screen_host.remove_child(_current_screen)
		_current_screen.queue_free()
	_current_screen = null


func _on_new_run() -> void:
	_hide_crt_menu()
	_building_manifested = false
	_horror_stage_played = false
	GameSession.new_run()


func _on_continue_run() -> void:
	_hide_crt_menu()
	GameSession.continue_run()


func _on_game_started() -> void:
	if GameSession.state == null:
		return
	_hide_crt_menu()
	_sync_bench()
	_update_crt_for_state()
	if _current_screen is GameScreen:
		_current_screen.refresh()
	else:
		var screen := GameScreen.new()
		screen.exit_to_menu.connect(_on_exit_to_menu)
		_set_screen(screen)
	_focus_crt_then_bench()


func _on_exit_to_menu() -> void:
	GameSession.return_to_menu()


func _on_day_ended() -> void:
	_hide_crt_menu()
	_sync_bench()
	_set_crt(
		[
			"CIERRE DE JORNADA",
			"--------------------",
			(
				"SEMANA %d/%d · DIA %d/%d"
				% [
					GameSession.state.week,
					GameData.CAMPAIGN_WEEKS,
					GameSession.state.day,
					GameData.MAX_DAYS,
				]
			),
			"CAJA $%d" % GameSession.state.cash,
			"REPUTACION %d" % GameSession.state.reputation,
			"PROPINAS $%d" % GameSession.state.tips_earned,
			"--------------------",
		]
	)
	var screen := DayEndScreen.new()
	screen.continue_requested.connect(_on_continue_day)
	_set_screen(screen)
	_focus_crt()


func _on_continue_day() -> void:
	GameSession.start_next_day()


func _on_run_ended() -> void:
	_hide_crt_menu()
	_sync_bench()
	_update_crt_for_state()
	var screen := RunEndScreen.new()
	screen.new_run_requested.connect(_on_new_run)
	screen.menu_requested.connect(_show_menu)
	_set_screen(screen)
	_cancel_focus_sequence()
	_focus_bench()


func _on_state_changed() -> void:
	var active_now := "" if GameSession.state == null else GameSession.state.active_case_id()
	if active_now == "" and _last_case_id != "" and not _crt_menu_active:
		if _bench != null and _bench.has_method("play_client_departure"):
			_bench.play_client_departure()
	_sync_bench()
	_update_crt_for_state()
	if _crt_menu_active:
		return
	if GameSession.state != null:
		var active_id := GameSession.state.active_case_id()
		if active_id != _last_case_id:
			_last_case_id = active_id
			_patience_warned = false
			_horror_stage_played = false
			if active_id != "":
				var client := GameSession.active_client()
				if client != null and _bench.has_method("play_client_arrival"):
					_bench.play_client_arrival(client)
					_play_client_beat()
				else:
					_focus_phone()
			else:
				if _bench.has_method("play_client_departure"):
					_bench.play_client_departure()
				_focus_bench()
		if active_id != "":
			var patience := int(GameSession.state.active_case.get("patience", 0))
			var patience_max := maxi(1, int(GameSession.state.active_case.get("patience_max", 100)))
			var client := GameSession.active_client()
			var archetype := "normal" if client == null else client.archetype
			var pressure := ClientPresence.building_pressure(GameSession.state.flags)
			var tension := ClientPresence.tension(patience, patience_max, pressure)
			if _bench.has_method("set_client_tension"):
				_bench.set_client_tension(tension)
			if ClientPresence.stage(tension, archetype) == "horror" and not _horror_stage_played:
				_horror_stage_played = true
				_play_client_horror_beat()
			if GameSession.state.flags.has("building_arc") and not _building_manifested:
				_building_manifested = true
				_play_client_horror_beat()
			if Patience.is_warning(patience, patience_max) and not _patience_warned:
				_patience_warned = true
				var bark := "El cliente mira el reloj."
				if client != null and not client.barks.is_empty():
					bark = client.barks[randi_range(0, client.barks.size() - 1)]
				_show_toast(bark, "warning")
				if _bench.has_method("play_client_bark"):
					_bench.play_client_bark(bark)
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
		_bench.set_upgrades([])
		_bench.set_waiting_client(null)
		return
	_bench.set_case(GameSession.active_case_model(), GameSession.active_fault())
	_bench.set_upgrades(GameSession.state.upgrades)
	_bench.set_waiting_client(GameSession.active_client())


func _update_crt_for_state() -> void:
	var state := GameSession.state
	if state == null:
		return
	var lines: Array[String] = []
	if state.run_over:
		lines = [
			"TALLER 07 // TERMINAL",
			"--------------------",
			"FIN DE LA SEMANA",
			"VICTORIA" if state.victory else "CIERRE FORZADO",
			"CAJA $%d" % state.cash,
			"REP %d" % state.reputation,
			"--------------------",
		]
	elif state.day_closed:
		lines = [
			"TALLER 07 // TERMINAL",
			"--------------------",
			"JORNADA CERRADA",
			"DIA %d/3" % state.day,
			"CAJA $%d" % state.cash,
			"PROPINAS $%d" % state.tips_earned,
			"--------------------",
		]
	elif state.has_active_case():
		var case_model := GameSession.active_case_model()
		var client := GameSession.active_client()
		var confidence := Diagnosis.confidence(state.tested_tests())
		var status := "ESTADO: EN DIAGNOSTICO"
		if bool(state.active_case.get("repair_done", false)):
			status = "ESTADO: LISTO PARA ENTREGA"
		elif bool(state.active_case.get("repair_failed", false)):
			status = "ESTADO: REPARACION FALLIDA"
		var patience := int(state.active_case.get("patience", 0))
		var patience_max := maxi(1, int(state.active_case.get("patience_max", 100)))
		lines = [
			"TICKET ABIERTO",
			"--------------------",
			"CLIENTE: %s" % _shorten("?" if client == null else client.name, 18).to_upper(),
			"CASO: %s" % _shorten("" if case_model == null else case_model.title, 20).to_upper(),
			status,
			"PRUEBAS: %d/3  EVID: %d%%" % [state.tested_tests().size(), confidence],
			(
				"PACIENCIA: %s %d%%"
				% [
					Patience.mood(patience, patience_max),
					int(round(Patience.ratio(patience, patience_max) * 100.0))
				]
			),
			"--------------------",
		]
	else:
		var contract := Campaign.contract_progress(state)
		lines = [
			"TALLER 07 // TERMINAL",
			"--------------------",
			(
				"SEMANA %d/%d  DIA %d/%d  %s"
				% [
					state.week,
					GameData.CAMPAIGN_WEEKS,
					state.day,
					GameData.MAX_DAYS,
					state.formatted_time(),
				]
			),
			"CAJA $%d  REP %d" % [state.cash, state.reputation],
			(
				"ENCARGOS: %d  CONTRATO: %d/%d"
				% [
					state.queue.size(),
					int(contract.get("current", 0)),
					int(contract.get("target", 0)),
				]
			),
			"RACHA x%d  PROPINAS $%d" % [state.streak, state.tips_earned],
			"--------------------",
		]
	_set_crt(lines)


func _shorten(text: String, max_length: int) -> String:
	if text.length() <= max_length:
		return text
	return text.substr(0, maxi(1, max_length - 3)) + "..."


func _set_crt(lines: Array[String]) -> void:
	if _bench == null:
		return
	var crt: Variant = _bench.get("crt_display")
	if crt == null or not is_instance_valid(crt):
		return
	var crt_node := crt as Node
	if crt_node == null or not crt_node.has_method("set_terminal_lines"):
		return
	crt_node.call("set_terminal_lines", lines)


func _play_client_beat() -> void:
	_client_beat_token += 1
	var token := _client_beat_token
	if _current_screen != null and is_instance_valid(_current_screen):
		_current_screen.visible = false
	_cancel_focus_sequence()
	if _bench.has_method("focus_client_beat"):
		_bench.focus_client_beat(true)
	await get_tree().create_timer(2.9).timeout
	if token != _client_beat_token:
		return
	if _current_screen != null and is_instance_valid(_current_screen):
		_current_screen.visible = true
	_focus_phone()


func _play_client_horror_beat() -> void:
	_client_beat_token += 1
	var token := _client_beat_token
	if _current_screen != null and is_instance_valid(_current_screen):
		_current_screen.visible = false
	_cancel_focus_sequence()
	if _bench.has_method("focus_client_face"):
		_bench.focus_client_face(true)
	if _bench.has_method("play_client_horror"):
		_bench.play_client_horror(1.25)
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.play("glitch")
	await get_tree().create_timer(1.65).timeout
	if token != _client_beat_token:
		return
	if _current_screen != null and is_instance_valid(_current_screen):
		_current_screen.visible = true
	_focus_phone()


func _focus_crt_then_bench() -> void:
	if _focus_tween != null and _focus_tween.is_valid():
		_focus_tween.kill()
	if _bench != null and _bench.has_method("focus_crt"):
		_bench.focus_crt(true)
	_focus_tween = create_tween()
	_focus_tween.tween_interval(0.65)
	_focus_tween.tween_callback(_focus_bench)


func _focus_crt() -> void:
	_cancel_focus_sequence()
	if _bench != null and _bench.has_method("focus_crt"):
		_bench.focus_crt(true)


func _focus_bench() -> void:
	if _bench != null and _bench.has_method("focus_bench"):
		_bench.focus_bench(true)


func _focus_phone() -> void:
	_cancel_focus_sequence()
	if _bench != null and _bench.has_method("focus_phone"):
		_bench.focus_phone(true)


func _cancel_focus_sequence() -> void:
	if _focus_tween != null and _focus_tween.is_valid():
		_focus_tween.kill()
	_focus_tween = null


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
	_toast_panel.scale = Vector2(0.96, 0.96)
	_toast_panel.pivot_offset = Vector2(240, 20)
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.set_parallel(true)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, 0.14)
	_toast_tween.tween_property(_toast_panel, "scale", Vector2.ONE, 0.16)
	_toast_tween.chain().tween_interval(2.4)
	_toast_tween.chain().tween_property(_toast_panel, "modulate:a", 0.0, 0.28)
	_toast_tween.chain().tween_callback(_toast_panel.hide)


func _show_minigame(
	minigame_id: String, difficulty: float, tool_bonus: float, modifiers: Dictionary = {}
) -> void:
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_panel.visible = false
	_set_crt(
		[
			"REPARACION EN CURSO",
			"--------------------",
			str(MINIGAME_TITLES.get(minigame_id, "REPARACION")),
			"NO FUERCES EL FLEX",
			"TIEMPO LIMITE",
			"SIGUE LAS MARCAS",
			"--------------------",
		]
	)
	if _start_3d_minigame(minigame_id, difficulty, tool_bonus, modifiers):
		return
	_show_2d_minigame(minigame_id, difficulty, tool_bonus)


func _start_3d_minigame(
	minigame_id: String, difficulty: float, tool_bonus: float, modifiers: Dictionary = {}
) -> bool:
	if _bench == null or not _bench.has_method("start_minigame"):
		return false
	if _current_screen != null:
		_current_screen.visible = false
	_cancel_focus_sequence()
	var node: Node = _bench.start_minigame(minigame_id, difficulty, tool_bonus, modifiers)
	if node == null:
		if _current_screen != null:
			_current_screen.visible = true
		return false
	_minigame_node = node
	_minigame_active = true
	_minigame_using_3d = true
	if node.has_signal("finished"):
		var finished_callable := Callable(self, "_on_minigame_finished")
		if not node.is_connected("finished", finished_callable):
			node.connect("finished", finished_callable)
	var extra := ""
	if not modifiers.is_empty():
		var route_name := str(modifiers.get("route_name", ""))
		var complication_name := str(modifiers.get("complication_name", ""))
		var target_label := str(modifiers.get("target_label", ""))
		if route_name != "":
			extra += " RUTA: %s." % route_name.to_upper()
		if target_label != "":
			extra += " OBJETIVO: %s." % target_label.to_upper()
		if complication_name != "":
			extra += " CAUSA SECUNDARIA: %s." % complication_name.to_upper()
	_minigame_hud.setup(
		str(MINIGAME_TITLES.get(minigame_id, "REPARACIÓN")),
		str(MINIGAME_INSTRUCTIONS.get(minigame_id, "")) + extra,
		float(MINIGAME_TIMER_LIMITS.get(minigame_id, 42.0))
	)
	_minigame_hud.visible = true
	Sfx.play("pop")
	return true


func _show_2d_minigame(minigame_id: String, difficulty: float, tool_bonus: float) -> void:
	if _current_screen != null:
		_current_screen.visible = false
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
	box.add_child(UiTheme.kicker("MINIJUEGO DE REPARACIÓN · MODO COMPATIBILIDAD"))
	box.add_child(UiTheme.title(str(MINIGAME_TITLES.get(minigame_id, "REPARACIÓN")), 26))
	box.add_child(UiTheme.muted(str(MINIGAME_INSTRUCTIONS.get(minigame_id, ""))))
	var game: RepairMinigame
	match minigame_id:
		"screws_connector":
			game = ScrewsConnectorMinigame.new()
		"cleaning":
			game = CleaningMinigame.new()
		_:
			game = HeatPryMinigame.new()
	game.custom_minimum_size = Vector2(880, 470)
	game.size_flags_vertical = Control.SIZE_EXPAND_FILL
	game.setup(difficulty, tool_bonus)
	game.finished.connect(_on_minigame_finished)
	box.add_child(game)
	game.start()
	_minigame_node = game
	_minigame_active = true
	_minigame_using_3d = false


func _on_minigame_finished(score: float, _detail: String) -> void:
	if not _minigame_active:
		return
	var was_3d := _minigame_using_3d
	_minigame_active = false
	_minigame_hud.visible = false
	if was_3d:
		if _bench != null and _bench.has_method("stop_minigame"):
			_bench.stop_minigame()
		_cancel_focus_sequence()
		_focus_bench()
	else:
		_modal_host.visible = false
		_clear(_modal_host)
	_minigame_using_3d = false
	_minigame_node = null
	if _current_screen != null:
		_current_screen.visible = true
	_bench_handles_repair = was_3d
	GameSession.finish_repair(clampf(score, 0.0, 100.0))
	_bench_handles_repair = false


func _force_finish_minigame(score: float) -> void:
	if _minigame_active and _minigame_using_3d:
		_on_minigame_finished(score, "forzado")


func _cancel_minigame() -> void:
	_minigame_active = false
	_minigame_hud.visible = false
	if _minigame_using_3d:
		if _bench != null and _bench.has_method("stop_minigame"):
			_bench.stop_minigame()
	else:
		_modal_host.visible = false
		_clear(_modal_host)
	_minigame_using_3d = false
	_minigame_node = null
	if _current_screen != null:
		_current_screen.visible = true
	_cancel_focus_sequence()
	_focus_bench()


func _on_celebration(kind: String, title: String, amount: int) -> void:
	match kind:
		"perfect":
			_fx.stamp("PERFECTO", UiTheme.GOLD, "sin marcas · sin retrabajo")
			_fx.flash(UiTheme.GOLD, 0.10, 0.30)
			_fx.glitch(0.45, 0.18)
			Sfx.play("stamp")
			if not _bench_handles_repair:
				_bench_repair_feedback(true)
		"repair_success":
			_fx.float_text("LIMPIO", UiTheme.GREEN)
			if not _bench_handles_repair:
				_bench_repair_feedback(false)
		"repair_failure":
			_fx.stamp("FALLO", UiTheme.RED, title)
			_fx.glitch(1.0, 0.40)
			_fx.flash(UiTheme.RED, 0.10, 0.30)
			_shake_ui(8.0)
			Sfx.play("glitch")
			_bench_delivery_feedback("failure", 0)
		"tip":
			_fx.stamp("PROPINA +$%d" % amount, UiTheme.GOLD, "caja registradora")
			_fx.float_text(title, UiTheme.GOLD)
			_bench_delivery_feedback("tip", amount)
		"streak":
			_fx.stamp("RACHA x%d" % amount, UiTheme.GREEN, "el barrio empieza a hablar")
			_fx.float_text(title, UiTheme.GREEN)
			Sfx.play("combo")
			_bench_delivery_feedback("streak", amount)
		"claim":
			_fx.stamp("RECLAMACIÓN", UiTheme.RED, "diagnóstico incompleto")
			_fx.glitch(1.2, 0.45)
			_fx.flash(UiTheme.RED, 0.12, 0.35)
			_shake_ui(9.0)
			Sfx.play("glitch")
			_bench_delivery_feedback("claim", amount)
		"delivery":
			_fx.float_text("ENTREGADO", UiTheme.GREEN)
			_bench_delivery_feedback("delivery", amount)


func _on_review_ready(review: Dictionary) -> void:
	var stars := int(review.get("stars", 3))
	var quote := str(review.get("quote", ""))
	var kind := "success" if stars >= 4 else ("warning" if stars == 3 else "error")
	_show_toast("%s  %s" % [UiTheme.stars_text(stars), quote], kind)
	var color := UiTheme.GREEN if stars >= 4 else (UiTheme.GOLD if stars == 3 else UiTheme.RED)
	_fx.float_text("RESEÑA %d/5" % stars, color)
	if stars <= 2:
		_shake_ui(4.0)
	_set_crt(
		[
			"RESENA DEL CLIENTE",
			"--------------------",
			"CLIENTE: %s" % _shorten(str(review.get("client_name", "?")), 18).to_upper(),
			"PUNTOS: %s" % UiTheme.stars_text(stars),
			"PROPINA: $%d" % int(review.get("tip", 0)),
			"CAJA: $%d" % GameSession.state.cash,
			"--------------------",
		]
	)


func _bench_repair_feedback(perfect: bool) -> void:
	if _bench != null and _bench.has_method("play_repair_success"):
		_bench.play_repair_success(perfect)


func _bench_delivery_feedback(kind: String, amount: int) -> void:
	if _bench == null or not _bench.has_method("play_delivery_feedback"):
		return
	if kind == "streak":
		return
	var bench_kind := kind
	if kind == "tip" or kind == "delivery":
		bench_kind = "cash"
	elif kind == "claim":
		bench_kind = "failure"
	_bench.play_delivery_feedback(bench_kind, amount)


func _shake_ui(strength: float) -> void:
	if _ui_root == null:
		return
	if _ui_shake_tween != null and _ui_shake_tween.is_valid():
		_ui_shake_tween.kill()
	_ui_root.position = _ui_base_position
	_ui_shake_tween = create_tween()
	for _i in 4:
		var offset := Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		_ui_shake_tween.tween_property(_ui_root, "position", _ui_base_position + offset, 0.035)
	_ui_shake_tween.tween_property(_ui_root, "position", _ui_base_position, 0.08)


func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
