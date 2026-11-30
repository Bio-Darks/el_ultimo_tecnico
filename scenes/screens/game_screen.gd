class_name GameScreen
extends Control

signal exit_to_menu

var _left_box: VBoxContainer
var _clue_box: VBoxContainer
var _actions_box: VBoxContainer
var _day_label: Label
var _time_label: Label
var _cash_label: Label
var _rep_label: Label
var _rep_bar: ProgressBar
var _rent_label: Label
var _close_button: Button
var _sound_button: Button
var _abandon_dialog: ConfirmationDialog
var _close_dialog: ConfirmationDialog


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	refresh()


func _build() -> void:
	var background := ColorRect.new()
	background.color = Color(0, 0, 0, 0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	root.add_child(_build_top_bar())
	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	root.add_child(content)
	content.add_child(_build_left_panel())
	content.add_child(_build_center_panel())
	content.add_child(_build_right_panel())
	_build_dialogs()


func _build_top_bar() -> Control:
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override(
		"panel",
		UiTheme.panel_style(UiTheme.with_alpha(UiTheme.PAPER_LIGHT, 0.90), UiTheme.LINE, 1, 3, 10)
	)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	bar.add_child(row)
	_day_label = UiTheme.single_label("DÍA 1/3", 20, UiTheme.INK)
	_day_label.custom_minimum_size.x = 84
	row.add_child(_day_label)
	_time_label = UiTheme.single_label("09:00", 26, UiTheme.INK)
	_time_label.custom_minimum_size.x = 86
	row.add_child(_time_label)
	var separator := VSeparator.new()
	separator.custom_minimum_size = Vector2(2, 0)
	row.add_child(separator)
	_cash_label = UiTheme.single_label("CAJA $80", 16, UiTheme.INK)
	_cash_label.custom_minimum_size.x = 104
	row.add_child(_cash_label)
	var rep_box := VBoxContainer.new()
	rep_box.custom_minimum_size.x = 104
	rep_box.add_theme_constant_override("separation", 3)
	_rep_label = UiTheme.single_label("REP 50", 12, UiTheme.INK_SOFT)
	rep_box.add_child(_rep_label)
	_rep_bar = UiTheme.progress_bar(50, 100, UiTheme.GREEN)
	_rep_bar.custom_minimum_size = Vector2(100, 8)
	rep_box.add_child(_rep_bar)
	row.add_child(rep_box)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	_rent_label = UiTheme.single_label("ALQUILER $120", 13, UiTheme.BROWN)
	_rent_label.custom_minimum_size.x = 116
	row.add_child(_rent_label)
	_sound_button = UiTheme.button("SONIDO", 34)
	_sound_button.custom_minimum_size.x = 92
	_sound_button.pressed.connect(_on_sound_pressed)
	row.add_child(_sound_button)
	var menu_button := UiTheme.button("MENÚ", 34)
	menu_button.custom_minimum_size.x = 74
	menu_button.pressed.connect(_on_menu_pressed)
	row.add_child(menu_button)
	return bar


func _build_left_panel() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(314, 0)
	panel.add_theme_stylebox_override(
		"panel",
		UiTheme.panel_style(UiTheme.with_alpha(UiTheme.PAPER_LIGHT, 0.84), UiTheme.LINE, 1, 3, 12)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UiTheme.kicker("ENCARGOS DEL DÍA"))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_left_box = VBoxContainer.new()
	_left_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_left_box)
	_close_button = UiTheme.danger_button("CERRAR EL DÍA", 46)
	_close_button.pressed.connect(_on_close_day_pressed)
	box.add_child(_close_button)
	return panel


func _build_center_panel() -> Control:
	var center := VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("separation", 6)
	var header := PanelContainer.new()
	header.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0, 0, 0, 0.42), UiTheme.LINE, 1, 2, 6)
	)
	header.add_child(UiTheme.kicker("BANCO DE TRABAJO · MIRA EL DISPOSITIVO"))
	center.add_child(header)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(gap)
	var clue_panel := PanelContainer.new()
	clue_panel.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0, 0, 0, 0.72), UiTheme.LINE, 1, 2, 8)
	)
	var clue_stack := VBoxContainer.new()
	clue_stack.add_theme_constant_override("separation", 4)
	clue_panel.add_child(clue_stack)
	clue_stack.add_child(UiTheme.kicker("PISTAS"))
	var clue_scroll := ScrollContainer.new()
	clue_scroll.custom_minimum_size = Vector2(0, 104)
	clue_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	clue_stack.add_child(clue_scroll)
	_clue_box = VBoxContainer.new()
	_clue_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clue_box.add_theme_constant_override("separation", 4)
	clue_scroll.add_child(_clue_box)
	center.add_child(clue_panel)
	return center


func _build_right_panel() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(346, 0)
	panel.add_theme_stylebox_override(
		"panel",
		UiTheme.panel_style(UiTheme.with_alpha(UiTheme.PAPER_LIGHT, 0.84), UiTheme.LINE, 1, 3, 12)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(UiTheme.kicker("ACCIONES"))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_actions_box = VBoxContainer.new()
	_actions_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_actions_box.add_theme_constant_override("separation", 7)
	scroll.add_child(_actions_box)
	return panel


func _build_dialogs() -> void:
	_abandon_dialog = ConfirmationDialog.new()
	_abandon_dialog.title = "Abandonar encargo"
	_abandon_dialog.dialog_text = "Perderás el encargo y 5 puntos de reputación. ¿Seguro?"
	_abandon_dialog.get_ok_button().text = "ABANDONAR"
	_abandon_dialog.get_cancel_button().text = "SEGUIR"
	_abandon_dialog.confirmed.connect(_on_abandon_confirmed)
	add_child(_abandon_dialog)

	_close_dialog = ConfirmationDialog.new()
	_close_dialog.title = "Cerrar el día"
	_close_dialog.dialog_text = (
		"Queda un encargo abierto. Se perderá y perderás 5 de reputación. " + "¿Cerrar el día?"
	)
	_close_dialog.get_ok_button().text = "CERRAR"
	_close_dialog.get_cancel_button().text = "VOLVER"
	_close_dialog.confirmed.connect(_on_close_confirmed)
	add_child(_close_dialog)


func refresh() -> void:
	var state := GameSession.state
	if state == null:
		return
	_day_label.text = "DÍA %d/%d" % [state.day, GameData.MAX_DAYS]
	_time_label.text = state.formatted_time()
	_time_label.add_theme_color_override(
		"font_color",
		UiTheme.RED if state.time_minutes > GameData.DAY_CLOSE_MINUTES else UiTheme.INK
	)
	_cash_label.text = "CAJA $%d" % state.cash
	_cash_label.add_theme_color_override(
		"font_color", UiTheme.RED if state.cash < 0 else UiTheme.INK
	)
	_rep_label.text = "REP %d" % state.reputation
	_rep_bar.value = state.reputation
	_rep_bar.add_theme_stylebox_override(
		"fill",
		UiTheme.stylebox(
			UiTheme.RED if state.reputation < 30 else UiTheme.GREEN,
			UiTheme.RED if state.reputation < 30 else UiTheme.GREEN,
			0,
			4,
			0
		)
	)
	_rent_label.text = "ALQUILER $%d" % GameData.RENT
	_close_button.disabled = state.day_closed or state.run_over
	_sound_button.text = "SILENCIO" if Sfx.muted else "SONIDO"
	_build_left()
	_build_center()
	_build_right()


func _build_left() -> void:
	_clear(_left_box)
	var state := GameSession.state
	if state.has_active_case():
		var case_model := GameSession.active_case_model()
		var client := GameSession.active_client()
		var fault := GameSession.active_fault()
		if case_model != null and client != null and fault != null:
			_left_box.add_child(_ticket_panel(case_model, client, fault))
		var remaining_ids: Array[String] = []
		for case_id in state.queue:
			if case_id != state.active_case_id():
				remaining_ids.append(case_id)
		_left_box.add_child(UiTheme.muted("Cola de hoy: %d encargo(s)." % remaining_ids.size()))
		for case_id in remaining_ids:
			var other := GameSession.content.get_case(case_id)
			if other != null:
				var other_client := GameSession.content.get_client(other.client_id)
				var client_name := "?" if other_client == null else other_client.name
				_left_box.add_child(
					UiTheme.label("• %s · %s" % [client_name, other.title], 13, UiTheme.INK_SOFT)
				)
		var abandon := UiTheme.danger_button("ABANDONAR ENCARGO", 40)
		abandon.pressed.connect(_abandon_dialog.popup_centered)
		_left_box.add_child(abandon)
		return

	_left_box.add_child(
		UiTheme.muted("Elige un encargo. Puedes resolver 2-3 antes de cerrar el día.")
	)
	if state.queue.is_empty():
		_left_box.add_child(UiTheme.label("No quedan encargos. Cierra el día.", 15, UiTheme.RED))
		return
	for case_id in state.queue:
		var case_model := GameSession.content.get_case(case_id)
		if case_model != null:
			_left_box.add_child(_queue_card(case_model))


func _queue_card(case_model: CaseModel) -> Control:
	var client := GameSession.content.get_client(case_model.client_id)
	if client == null:
		return Control.new()
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel",
		UiTheme.panel_style(UiTheme.with_alpha(UiTheme.PAPER_LIGHT, 0.85), UiTheme.LINE, 1, 3, 8)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	box.add_child(header)
	header.add_child(UiTheme.avatar(client.initials, client.color))
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(UiTheme.label(client.name, 16, UiTheme.INK))
	names.add_child(UiTheme.label(client.tag, 11, UiTheme.BROWN))
	header.add_child(names)
	header.add_child(UiTheme.single_label("$%d" % case_model.budget, 16, UiTheme.GOLD))
	box.add_child(UiTheme.label(case_model.title, 14, UiTheme.INK))
	var accept := UiTheme.primary_button("ACEPTAR ENCARGO", 40)
	accept.pressed.connect(func() -> void: GameSession.select_case(case_model.id))
	box.add_child(accept)
	return card


func _ticket_panel(case_model: CaseModel, client: ClientModel, fault: FaultModel) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.04, 0.055, 0.03, 0.92), UiTheme.GOLD, 1, 3, 10)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	box.add_child(UiTheme.kicker("TICKET ABIERTO"))
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	box.add_child(header)
	header.add_child(UiTheme.avatar(client.initials, client.color))
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(UiTheme.label(client.name, 18, UiTheme.INK))
	names.add_child(UiTheme.label(client.tag, 11, UiTheme.BROWN))
	header.add_child(names)
	header.add_child(UiTheme.single_label("$%d" % case_model.budget, 18, UiTheme.GOLD))
	box.add_child(UiTheme.label(case_model.title, 16, UiTheme.INK))
	box.add_child(UiTheme.separator())
	box.add_child(UiTheme.kicker("SÍNTOMAS"))
	for symptom in fault.symptoms:
		box.add_child(UiTheme.label("• %s" % symptom, 12, UiTheme.INK_SOFT))
	box.add_child(UiTheme.label("«%s»" % client.quote, 12, UiTheme.BROWN))
	box.add_child(UiTheme.label(case_model.notes, 11, UiTheme.BROWN))
	box.add_child(UiTheme.separator())
	box.add_child(UiTheme.label("Cobras al entregar: $%d" % case_model.budget, 12, UiTheme.GREEN))
	return card


func _build_center() -> void:
	_clear(_clue_box)
	var state := GameSession.state
	if not state.has_active_case():
		var hint := (
			"Selecciona un encargo para inspeccionar el dispositivo. "
			+ "Cada prueba cuesta tiempo; equivocarse también."
		)
		_clue_box.add_child(UiTheme.muted(hint))
		return
	var case_model := GameSession.active_case_model()
	var fault := GameSession.active_fault()
	if case_model == null or fault == null:
		return
	var confidence := Diagnosis.confidence(state.tested_tests())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var confidence_label := UiTheme.single_label(
		"CONFIANZA %d%%" % confidence, 12, UiTheme.INK_SOFT
	)
	confidence_label.custom_minimum_size.x = 132
	row.add_child(confidence_label)
	var bar := UiTheme.progress_bar(confidence, 100, UiTheme.INK_SOFT)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size = Vector2(80, 8)
	row.add_child(bar)
	_clue_box.add_child(row)
	var clues := state.clues()
	if clues.is_empty():
		_clue_box.add_child(
			UiTheme.muted("Aún no has hecho pruebas. La intuición es gratis; equivocarse, no.")
		)
	else:
		for clue in clues:
			_clue_box.add_child(UiTheme.label("• %s" % clue, 13, UiTheme.INK))
	if int(state.active_case.get("wrong_attempts", 0)) > 0:
		_clue_box.add_child(
			UiTheme.label(
				"Hipótesis descartadas: %d" % int(state.active_case.get("wrong_attempts", 0)),
				12,
				UiTheme.RED
			)
		)


func _build_right() -> void:
	_clear(_actions_box)
	var state := GameSession.state
	if not state.has_active_case():
		_actions_box.add_child(UiTheme.label("Sin encargo activo.", 16, UiTheme.INK))
		_actions_box.add_child(
			UiTheme.muted(
				"1. Acepta un encargo. 2. Diagnostica. 3. Compra la pieza. 4. Repara y cobra."
			)
		)
		return

	var case_model := GameSession.active_case_model()
	var fault := GameSession.active_fault()
	if case_model == null or fault == null:
		return

	var diagnosis_correct := bool(state.active_case.get("diagnosis_correct", false))
	var part_quality := str(state.active_case.get("part_quality", ""))
	var repair_done := bool(state.active_case.get("repair_done", false))
	var repair_failed := bool(state.active_case.get("repair_failed", false))

	if not diagnosis_correct:
		_section_header("1 · DIAGNÓSTICO")
		var confidence := Diagnosis.confidence(state.tested_tests())
		_actions_box.add_child(
			UiTheme.label(
				"Confianza: %d%% · %s" % [confidence, state.formatted_time()], 12, UiTheme.BROWN
			)
		)
		for test_def in Diagnosis.available_tests(state):
			var test_id := str(test_def["id"])
			var tested := state.has_test(test_id)
			var cash_cost := int(test_def["cash_cost"])
			var text := ""
			if tested:
				text = "✓ %s" % str(test_def["name"])
			else:
				text = "%s · %d min" % [str(test_def["name"]), int(test_def["cost"])]
				if cash_cost > 0:
					text += " · $%d" % cash_cost
			var button := UiTheme.button(text, 42)
			button.disabled = tested or (cash_cost > 0 and state.cash < cash_cost)
			button.pressed.connect(func() -> void: GameSession.run_test(test_id))
			_actions_box.add_child(button)

		_section_header("2 · HIPÓTESIS")
		_actions_box.add_child(UiTheme.muted("Elegir mal cuesta 20 minutos y 3 de reputación."))
		for candidate in GameSession.content.all_faults():
			var candidate_button := UiTheme.button(candidate.name.to_upper(), 40)
			candidate_button.pressed.connect(
				func() -> void: GameSession.make_diagnosis(candidate.id)
			)
			_actions_box.add_child(candidate_button)
		if int(state.active_case.get("wrong_attempts", 0)) > 0:
			_actions_box.add_child(
				UiTheme.label(
					"Fallos de diagnóstico: %d" % int(state.active_case.get("wrong_attempts", 0)),
					12,
					UiTheme.RED
				)
			)
		return

	_actions_box.add_child(
		_status_panel("✓ DIAGNÓSTICO: %s" % fault.name.to_upper(), UiTheme.GREEN)
	)

	if part_quality == "":
		if repair_failed:
			_actions_box.add_child(
				UiTheme.label(
					"La pieza se ha perdido. Compra otra e inténtalo de nuevo.", 13, UiTheme.RED
				)
			)
		_section_header("3 · PIEZA")
		_actions_box.add_child(UiTheme.muted("Precio · fiabilidad · margen"))
		for part in GameSession.content.get_part_options(fault.part_id):
			var cost := Economy.part_cost(part, state)
			var profit := Economy.case_profit(case_model, part, state)
			var reliability := int(round(part.reliability * 100.0))
			var text := "%s · $%d · %d%% · +$%d" % [part.name, cost, reliability, profit]
			var button := UiTheme.button(text, 42)
			button.disabled = state.cash < cost
			button.pressed.connect(func() -> void: GameSession.select_part(part.quality))
			_actions_box.add_child(button)
		var abandon_part := UiTheme.danger_button("ABANDONAR ENCARGO", 38)
		abandon_part.pressed.connect(_abandon_dialog.popup_centered)
		_actions_box.add_child(abandon_part)
		return

	_actions_box.add_child(
		UiTheme.label(
			(
				"PIEZA: %s · $%d"
				% [
					str(state.active_case.get("part_name", "")),
					int(state.active_case.get("part_cost_paid", 0))
				]
			),
			13,
			UiTheme.BROWN
		)
	)

	if repair_done:
		_actions_box.add_child(_status_panel("✓ REPARACIÓN COMPLETADA", UiTheme.GREEN))
		var deliver := UiTheme.primary_button("ENTREGAR · +$%d" % case_model.budget, 52)
		deliver.pressed.connect(func() -> void: GameSession.deliver_case())
		_actions_box.add_child(deliver)
	elif repair_failed:
		_actions_box.add_child(_status_panel("✗ REPARACIÓN FALLIDA", UiTheme.RED))
	else:
		_section_header("4 · REPARACIÓN")
		var start := UiTheme.primary_button("EMPEZAR REPARACIÓN", 52)
		start.pressed.connect(func() -> void: GameSession.start_repair())
		_actions_box.add_child(start)
		_actions_box.add_child(UiTheme.muted("El minijuego no avanza el reloj hasta que termina."))

	var abandon := UiTheme.danger_button("ABANDONAR ENCARGO", 38)
	if not repair_done:
		abandon.pressed.connect(_abandon_dialog.popup_centered)
		_actions_box.add_child(abandon)


func _section_header(text: String) -> void:
	var label := UiTheme.label(text, 14, UiTheme.INK)
	label.add_theme_constant_override("line_spacing", 0)
	_actions_box.add_child(UiTheme.spacer(4))
	_actions_box.add_child(label)


func _status_panel(text: String, color: Color) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel", UiTheme.stylebox(UiTheme.with_alpha(color, 0.10), color, 1, 6, 8)
	)
	panel.add_child(UiTheme.label(text, 13, color))
	return panel


func _on_close_day_pressed() -> void:
	if GameSession.state.has_active_case():
		_close_dialog.popup_centered()
	else:
		GameSession.close_day()


func _on_abandon_confirmed() -> void:
	GameSession.abandon_case()


func _on_close_confirmed() -> void:
	GameSession.close_day()


func _on_menu_pressed() -> void:
	exit_to_menu.emit()


func _on_sound_pressed() -> void:
	Sfx.toggle_muted()
	_sound_button.text = "SILENCIO" if Sfx.muted else "SONIDO"


func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
