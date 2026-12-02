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
var _streak_label: Label
var _tips_label: Label
var _close_button: Button
var _sound_button: Button
var _abandon_dialog: ConfirmationDialog
var _close_dialog: ConfirmationDialog
var _top_bar: Control
var _left_panel: Control
var _center_column: Control
var _right_panel: Control
var _cash_shown := -9999
var _cash_tween: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	refresh()
	_animate_in()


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
	_top_bar = bar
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
	_streak_label = UiTheme.single_label("RACHA —", 12, UiTheme.INK_SOFT)
	_streak_label.custom_minimum_size.x = 94
	row.add_child(_streak_label)
	_tips_label = UiTheme.single_label("PROPINAS $0", 12, UiTheme.INK_SOFT)
	_tips_label.custom_minimum_size.x = 104
	row.add_child(_tips_label)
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
	_left_panel = panel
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
	_center_column = center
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
	clue_stack.add_child(UiTheme.kicker("LECTURAS Y PISTAS"))
	var clue_scroll := ScrollContainer.new()
	clue_scroll.custom_minimum_size = Vector2(0, 188)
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
	_right_panel = panel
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
	_day_label.text = (
		"SEM %d/%d · DÍA %d/%d"
		% [
			state.week,
			GameData.CAMPAIGN_WEEKS,
			state.day,
			GameData.MAX_DAYS,
		]
	)
	_time_label.text = state.formatted_time()
	_time_label.add_theme_color_override(
		"font_color",
		UiTheme.RED if state.time_minutes > GameData.DAY_CLOSE_MINUTES else UiTheme.INK
	)
	_animate_cash(state.cash)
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
	_streak_label.text = "RACHA x%d" % state.streak if state.streak > 0 else "RACHA —"
	_streak_label.add_theme_color_override(
		"font_color", UiTheme.GOLD if state.streak >= 2 else UiTheme.INK_SOFT
	)
	_tips_label.text = "PROPINAS $%d" % state.tips_earned
	_tips_label.add_theme_color_override(
		"font_color", UiTheme.GOLD if state.tips_earned > 0 else UiTheme.INK_SOFT
	)
	_rent_label.text = "ALQUILER $%d" % state.current_rent()
	_close_button.disabled = state.day_closed or state.run_over
	_sound_button.text = "SILENCIO" if Sfx.muted else "SONIDO"
	_build_left()
	_build_center()
	_build_right()


func _animate_cash(target: int) -> void:
	if _cash_shown == -9999:
		_cash_shown = target
		_set_cash_text(target)
		return
	if _cash_shown == target:
		return
	if _cash_tween != null and _cash_tween.is_valid():
		_cash_tween.kill()
	_cash_tween = create_tween()
	(
		_cash_tween
		. tween_method(_set_cash_value, float(_cash_shown), float(target), 0.55)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_OUT)
	)


func _set_cash_value(value: float) -> void:
	_cash_shown = int(round(value))
	_set_cash_text(_cash_shown)


func _set_cash_text(value: int) -> void:
	_cash_label.text = "CAJA $%d" % value
	_cash_label.add_theme_color_override("font_color", UiTheme.RED if value < 0 else UiTheme.INK)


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
	if not state.last_review.is_empty():
		_left_box.add_child(_review_card(state.last_review))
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
	if GameSession.state.upgrades.has("agenda") and GameSession.state.rejections_left > 0:
		var reject := UiTheme.danger_button(
			"RECHAZAR · AGENDA (%d)" % GameSession.state.rejections_left, 32
		)
		reject.pressed.connect(func() -> void: GameSession.reject_case(case_model.id))
		box.add_child(reject)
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
	var state := GameSession.state
	var patience := int(state.active_case.get("patience", 0))
	var patience_max := maxi(1, int(state.active_case.get("patience_max", 100)))
	var patience_color := UiTheme.GREEN
	if Patience.is_warning(patience, patience_max):
		patience_color = UiTheme.RED
	elif patience <= patience_max / 2:
		patience_color = UiTheme.GOLD
	var patience_row := HBoxContainer.new()
	patience_row.add_theme_constant_override("separation", 6)
	var patience_label := UiTheme.single_label(
		"PACIENCIA: %s" % Patience.mood(patience, patience_max), 10, patience_color
	)
	patience_label.custom_minimum_size.x = 124
	patience_row.add_child(patience_label)
	var patience_bar := UiTheme.progress_bar(patience, patience_max, patience_color)
	patience_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	patience_bar.custom_minimum_size = Vector2(0, 7)
	patience_row.add_child(patience_bar)
	box.add_child(patience_row)
	if bool(state.active_case.get("patience_lost", false)):
		box.add_child(UiTheme.label("SE HA CANSADO · SIN PROPINA", 10, UiTheme.RED))
	if client.archetype != "normal":
		box.add_child(
			UiTheme.label("ARQUETIPO: %s" % client.archetype.to_upper(), 10, UiTheme.BROWN)
		)
	var complication_known := bool(state.active_case.get("complication_known", false))
	var complication_id := str(state.active_case.get("complication_id", ""))
	if complication_known and complication_id != "":
		box.add_child(
			UiTheme.label(
				"CAUSA SECUNDARIA: %s" % str(state.active_case.get("complication_name", "")),
				10,
				UiTheme.GOLD
			)
		)
	elif fault.complication_hint != "" and not complication_known:
		box.add_child(UiTheme.label("PISTA: %s" % fault.complication_hint, 10, UiTheme.INK_SOFT))
	if case_model.demanding:
		box.add_child(
			UiTheme.label(
				"CLIENTE EXIGENTE · confirma con 2 pruebas o sustitución.", 11, UiTheme.GOLD
			)
		)
	box.add_child(UiTheme.separator())
	box.add_child(UiTheme.label("Cobras al entregar: $%d" % case_model.budget, 12, UiTheme.GREEN))
	return card


func _review_card(review: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.04, 0.055, 0.03, 0.92), UiTheme.GOLD, 1, 3, 10)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	box.add_child(UiTheme.kicker("RESEÑA DEL CLIENTE"))
	var stars := int(review.get("stars", 3))
	box.add_child(UiTheme.label(UiTheme.stars_text(stars), 20, UiTheme.GOLD))
	box.add_child(UiTheme.label(str(review.get("quote", "")), 12, UiTheme.INK))
	if bool(review.get("claim", false)):
		box.add_child(UiTheme.label("Reclamación por diagnóstico incompleto.", 11, UiTheme.RED))
	var tip := int(review.get("tip", 0))
	if tip > 0:
		box.add_child(UiTheme.label("Propina: +$%d" % tip, 12, UiTheme.GOLD))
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
		"EVIDENCIA %d%%" % confidence, 12, UiTheme.INK_SOFT
	)
	confidence_label.custom_minimum_size.x = 132
	row.add_child(confidence_label)
	var bar := UiTheme.progress_bar(confidence, 100, UiTheme.INK_SOFT)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size = Vector2(80, 8)
	row.add_child(bar)
	_clue_box.add_child(row)
	var results := state.test_results()
	if results.is_empty():
		var clues := state.clues()
		if clues.is_empty():
			_clue_box.add_child(
				UiTheme.muted("Sin lecturas. La intuición es gratis; equivocarse, no.")
			)
		else:
			for clue in clues:
				_clue_box.add_child(UiTheme.label("• %s" % clue, 12, UiTheme.INK))
	else:
		var shown_readings := 0
		for result in results:
			if str(result.get("test_id", "")) == "wrong_guess":
				continue
			_clue_box.add_child(_reading_card(result))
			shown_readings += 1
		if shown_readings == 0:
			_clue_box.add_child(
				UiTheme.muted("Sin lecturas todavía. Una hipótesis descartada no es evidencia.")
			)
	if int(state.active_case.get("wrong_attempts", 0)) > 0:
		_clue_box.add_child(
			UiTheme.label(
				"Hipótesis descartadas: %d" % int(state.active_case.get("wrong_attempts", 0)),
				12,
				UiTheme.RED
			)
		)


func _reading_card(result: Dictionary) -> Control:
	var test_id := str(result.get("test_id", ""))
	var test_def: Dictionary = GameData.TESTS.get(test_id, {})
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.008, 0.02, 0.012, 0.82), UiTheme.LINE, 1, 2, 6)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	panel.add_child(box)
	box.add_child(
		UiTheme.single_label(
			"✓ %s" % str(test_def.get("name", test_id)).to_upper(), 11, UiTheme.GREEN
		)
	)
	box.add_child(UiTheme.label(str(result.get("summary", "")), 12, UiTheme.INK))
	for reading in result.get("readings", []):
		if not reading is Dictionary:
			continue
		box.add_child(
			UiTheme.label(
				"· %s: %s" % [str(reading.get("label", "")), str(reading.get("value", ""))],
				11,
				UiTheme.INK_SOFT
			)
		)
	return panel


func _build_right() -> void:
	_clear(_actions_box)
	var state := GameSession.state
	if not state.has_active_case():
		_actions_box.add_child(UiTheme.label("Sin encargo activo.", 16, UiTheme.INK))
		_actions_box.add_child(
			UiTheme.muted(
				"1. Acepta un encargo. 2. Diagnostica. 3. Elige ruta y pieza. 4. Repara y cobra."
			)
		)
		return

	var case_model := GameSession.active_case_model()
	var fault := GameSession.active_fault()
	var client := GameSession.active_client()
	if case_model == null or fault == null:
		return

	var diagnosis_correct := bool(state.active_case.get("diagnosis_correct", false))
	var part_quality := str(state.active_case.get("part_quality", ""))
	var route_id := str(state.active_case.get("route_id", ""))
	var repair_done := bool(state.active_case.get("repair_done", false))
	var repair_failed := bool(state.active_case.get("repair_failed", false))

	_build_client_actions(client)
	if bool(state.active_case.get("patience_lost", false)):
		_actions_box.add_child(
			_status_panel("EL CLIENTE HA PERDIDO LA PACIENCIA · SIN PROPINA", UiTheme.RED)
		)

	if not diagnosis_correct:
		_section_header("1 · LECTURAS")
		var confidence := Diagnosis.confidence(state.tested_tests())
		var evidence_text := "Evidencia %d%% · %s" % [confidence, state.formatted_time()]
		if Diagnosis.evidence_complete(state.tested_tests()):
			evidence_text += " · suficiente"
		_actions_box.add_child(UiTheme.label(evidence_text, 12, UiTheme.BROWN))
		for test_def in Diagnosis.available_tests(state):
			var test_id := str(test_def["id"])
			var tested := state.has_test(test_id)
			var cash_cost := int(test_def["cash_cost"])
			var text := ""
			if tested:
				text = "✓ %s" % str(test_def["name"])
			else:
				var patience_cost := Patience.drain(
					test_id, str(state.active_case.get("client_archetype", "normal"))
				)
				text = (
					"%s · %d min · paciencia -%d"
					% [
						str(test_def["name"]),
						int(test_def["cost"]),
						patience_cost,
					]
				)
				if cash_cost > 0:
					text += " · $%d" % cash_cost
			var button := UiTheme.button(text, 42)
			button.disabled = tested or (cash_cost > 0 and state.cash < cash_cost)
			button.pressed.connect(func() -> void: GameSession.run_test(test_id))
			_actions_box.add_child(button)
		_actions_box.add_child(UiTheme.muted("Las pruebas dan datos. La hipótesis la eliges tú."))

		_section_header("2 · TABLERO DE HIPÓTESIS")
		_actions_box.add_child(UiTheme.muted("Elegir mal cuesta 20 minutos y 3 de reputación."))
		if case_model.demanding:
			_actions_box.add_child(
				UiTheme.label(
					(
						"Cliente exigente: exige 2 pruebas o sustitución."
						if not Diagnosis.evidence_complete(state.tested_tests())
						else "Cliente exigente: evidencia suficiente."
					),
					11,
					UiTheme.GOLD
				)
			)
		for candidate in GameSession.content.all_faults():
			_actions_box.add_child(_hypothesis_card(candidate))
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

	var inspected := bool(state.active_case.get("complication_inspected", false))
	var known := bool(state.active_case.get("complication_known", false))
	var complication_id := str(state.active_case.get("complication_id", ""))
	if not known and not inspected and not state.upgrades.has("microscope"):
		_actions_box.add_child(UiTheme.label("CAUSA SECUNDARIA SIN REVELAR", 11, UiTheme.GOLD))
		var inspect := UiTheme.button("INSPECCIONAR · %d min" % GameData.INSPECT_COST, 38)
		inspect.pressed.connect(func() -> void: GameSession.inspect_repair())
		_actions_box.add_child(inspect)
	elif complication_id != "":
		_actions_box.add_child(_complication_card())
	else:
		_actions_box.add_child(UiTheme.muted("Sin causa secundaria: la avería es la que ves."))

	if route_id == "":
		_section_header("3 · RUTA DE REPARACIÓN")
		_actions_box.add_child(UiTheme.muted("Cada ruta cambia coste, tiempo, riesgo y precisión."))
		for route in GameSession.content.get_routes(fault.id):
			_actions_box.add_child(_route_card(route))
		var abandon_route := UiTheme.danger_button("ABANDONAR ENCARGO", 38)
		abandon_route.pressed.connect(_abandon_dialog.popup_centered)
		_actions_box.add_child(abandon_route)
		return

	(
		_actions_box
		. add_child(
			(
				UiTheme
				. label(
					(
						"RUTA: %s · $%d · %d min"
						% [
							str(state.active_case.get("route_name", "")),
							int(state.active_case.get("route_cost_paid", 0)),
							int(state.active_case.get("route_time", 0)),
						]
					),
					12,
					UiTheme.BROWN
				)
			)
		)
	)

	if part_quality == "":
		if repair_failed:
			_actions_box.add_child(
				UiTheme.label(
					"La pieza se ha perdido. Compra otra e inténtalo de nuevo.", 13, UiTheme.RED
				)
			)
		_section_header("4 · PIEZA")
		var part_patience := Patience.drain(
			"part", str(state.active_case.get("client_archetype", "normal"))
		)
		_actions_box.add_child(
			UiTheme.muted("Precio · fiabilidad · margen tras ruta · paciencia -%d" % part_patience)
		)
		for part in GameSession.content.get_part_options(fault.part_id):
			var cost := Economy.part_cost(part, state)
			var profit := Economy.case_profit(case_model, part, state)
			var reliability := int(round(part.reliability * 100.0))
			var text := "%s · $%d · %d%% · margen $%d" % [part.name, cost, reliability, profit]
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
		_section_header("5 · REPARACIÓN")
		var repair_patience := Patience.drain(
			"repair", str(state.active_case.get("client_archetype", "normal"))
		)
		var start := UiTheme.primary_button(
			"EMPEZAR REPARACIÓN · paciencia -%d" % repair_patience, 52
		)
		start.pressed.connect(func() -> void: GameSession.start_repair())
		_actions_box.add_child(start)
		_actions_box.add_child(UiTheme.muted("El minijuego no avanza el reloj hasta que termina."))

	var abandon := UiTheme.danger_button("ABANDONAR ENCARGO", 38)
	if not repair_done:
		abandon.pressed.connect(_abandon_dialog.popup_centered)
		_actions_box.add_child(abandon)


func _build_client_actions(client: ClientModel) -> void:
	var state := GameSession.state
	if client == null:
		return
	var calm_used := bool(state.active_case.get("calm_used", false))
	var patience := int(state.active_case.get("patience", 0))
	if not calm_used and patience > 0:
		var calm_text := "CALMAR · $%d · %d MIN" % [GameData.CALM_CASH, GameData.CALM_COST]
		var calm := UiTheme.button(calm_text, 36)
		calm.disabled = not state.can_afford(GameData.CALM_CASH)
		calm.pressed.connect(func() -> void: GameSession.calm_client())
		_actions_box.add_child(calm)
	if client.archetype == "influencer":
		var decided := bool(state.active_case.get("recording_decided", false))
		if not decided:
			var recording := UiTheme.label("VANE QUIERE GRABAR", 11, UiTheme.GOLD)
			_actions_box.add_child(recording)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			var allow := UiTheme.button("PERMITIR · REP +1", 34)
			allow.pressed.connect(func() -> void: GameSession.set_recording(true))
			row.add_child(allow)
			var deny := UiTheme.button("PROHIBIR · PACIENCIA -", 34)
			deny.pressed.connect(func() -> void: GameSession.set_recording(false))
			row.add_child(deny)
			_actions_box.add_child(row)
		else:
			var allowed := bool(state.active_case.get("recording", false))
			_actions_box.add_child(
				UiTheme.label(
					"CÁMARA: %s" % ("PERMITIDA" if allowed else "PROHIBIDA"),
					11,
					UiTheme.GOLD if allowed else UiTheme.BROWN
				)
			)
	if client.archetype == "rival" and bool(state.active_case.get("complication_known", false)):
		if (
			str(state.active_case.get("complication_id", "")) != ""
			and str(state.active_case.get("rival_choice", "")) == ""
		):
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			var denounce := UiTheme.button("DENUNCIAR SABOTAJE · REP +3", 34)
			denounce.pressed.connect(func() -> void: GameSession.resolve_rival("denounce"))
			row.add_child(denounce)
			var silence := UiTheme.danger_button("COBRAR $15 Y CALLAR", 34)
			silence.pressed.connect(func() -> void: GameSession.resolve_rival("silence"))
			row.add_child(silence)
			_actions_box.add_child(row)


func _route_card(route: RepairRouteModel) -> Control:
	var state := GameSession.state
	var available := RepairPlan.route_is_available(route, state)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.01, 0.03, 0.015, 0.72), UiTheme.LINE, 1, 3, 6)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	box.add_child(UiTheme.single_label(route.name.to_upper(), 12, UiTheme.INK))
	box.add_child(UiTheme.label(route.description, 10, UiTheme.BROWN))
	var patience_cost := Patience.drain(
		"route", str(state.active_case.get("client_archetype", "normal"))
	)
	var detail := (
		"$%d · %d min · paciencia -%d · riesgo %d%% · precisión %+d"
		% [
			route.cost,
			route.time,
			patience_cost,
			int(round(route.risk * 100.0)),
			int(round(route.precision * 100.0)),
		]
	)
	box.add_child(UiTheme.label(detail, 10, UiTheme.INK_SOFT))
	if not available:
		box.add_child(
			UiTheme.label(
				"BLOQUEADA · necesitas %s" % _upgrade_name(route.requires_upgrade), 10, UiTheme.RED
			)
		)
	var button := UiTheme.button("ELEGIR · %s" % route.name, 32)
	button.disabled = not available or state.cash < route.cost
	button.pressed.connect(func() -> void: GameSession.select_route(route.id))
	box.add_child(button)
	return card


func _complication_card() -> Control:
	var state := GameSession.state
	var known := bool(state.active_case.get("complication_known", false))
	if not known:
		return UiTheme.label(
			"CAUSA SECUNDARIA OCULTA · inspecciona antes de arriesgar.", 11, UiTheme.GOLD
		)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.04, 0.055, 0.03, 0.82), UiTheme.GOLD, 1, 3, 6)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	box.add_child(
		UiTheme.single_label(
			"CAUSA SECUNDARIA: %s" % str(state.active_case.get("complication_name", "")).to_upper(),
			11,
			UiTheme.GOLD
		)
	)
	box.add_child(
		UiTheme.label(str(state.active_case.get("complication_text", "")), 10, UiTheme.INK)
	)
	(
		box
		. add_child(
			(
				UiTheme
				. label(
					(
						"+%d min · dificultad +%d%% · riesgo +%d%%"
						% [
							int(state.active_case.get("complication_extra_time", 0)),
							int(
								round(
									(
										float(state.active_case.get("complication_difficulty", 0.0))
										* 100.0
									)
								)
							),
							int(
								round(
									float(state.active_case.get("complication_risk", 0.0)) * 100.0
								)
							),
						]
					),
					10,
					UiTheme.INK_SOFT
				)
			)
		)
	)
	return card


func _upgrade_name(upgrade_id: String) -> String:
	for unlock in GameData.UNLOCKS:
		if str(unlock.get("id", "")) == upgrade_id:
			return str(unlock.get("name", upgrade_id))
	return upgrade_id


func _hypothesis_card(candidate: FaultModel) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.01, 0.03, 0.015, 0.72), UiTheme.LINE, 1, 3, 7)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	box.add_child(UiTheme.single_label(candidate.name.to_upper(), 13, UiTheme.INK))
	var button := UiTheme.button("%s · CONFIRMAR" % candidate.name.to_upper(), 34)
	button.pressed.connect(func() -> void: GameSession.make_diagnosis(candidate.id))
	box.add_child(button)
	return card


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


func _animate_in() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var entries := [
		{"node": _top_bar, "delay": 0.0},
		{"node": _left_panel, "delay": 0.05},
		{"node": _center_column, "delay": 0.10},
		{"node": _right_panel, "delay": 0.15},
	]
	for entry in entries:
		var panel := entry["node"] as Control
		if panel == null or not is_instance_valid(panel):
			continue
		panel.pivot_offset = panel.size * 0.5
		panel.modulate.a = 0.0
		panel.scale = Vector2(0.985, 0.985)
		var tween := create_tween()
		tween.tween_interval(float(entry["delay"]))
		tween.tween_property(panel, "modulate:a", 1.0, 0.22)
		(
			tween
			. parallel()
			. tween_property(panel, "scale", Vector2.ONE, 0.24)
			. set_trans(Tween.TRANS_CUBIC)
			. set_ease(Tween.EASE_OUT)
		)


func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
