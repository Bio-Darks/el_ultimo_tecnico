class_name MenuScreen
extends Control

signal new_run_requested
signal continue_requested
signal quit_requested

var _help_overlay: Control
var _continue_button: Button
var _new_run_dialog: ConfirmationDialog


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()


func _build() -> void:
	var background := ColorRect.new()
	background.color = UiTheme.PAPER
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 56)
	margin.add_theme_constant_override("margin_top", 44)
	margin.add_theme_constant_override("margin_right", 56)
	margin.add_theme_constant_override("margin_bottom", 36)
	add_child(margin)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 36)
	margin.add_child(columns)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 14)
	columns.add_child(left)

	left.add_child(UiTheme.kicker("TALLER DE REPARACIONES · BARRIO SUR"))
	var title := UiTheme.title("EL ÚLTIMO TÉCNICO", 60)
	left.add_child(title)
	var subtitle_text := (
		"Un roguelite de reparaciones. Una semana, un alquiler y un barrio "
		+ "que aprendió a sustituir en vez de reparar."
	)
	var subtitle := UiTheme.label(subtitle_text, 19, UiTheme.INK_SOFT)
	subtitle.custom_minimum_size = Vector2(0, 64)
	left.add_child(subtitle)
	left.add_child(UiTheme.separator())
	left.add_child(UiTheme.spacer(8))

	var new_button := UiTheme.primary_button("NUEVA PARTIDA", 54)
	new_button.pressed.connect(_on_new_run)
	left.add_child(new_button)

	_continue_button = UiTheme.button("CONTINUAR", 48)
	_continue_button.disabled = not GameSession.has_save()
	_continue_button.pressed.connect(_on_continue)
	left.add_child(_continue_button)

	var help_button := UiTheme.button("CÓMO JUGAR", 44)
	help_button.pressed.connect(_on_help)
	left.add_child(help_button)

	var quit_button := UiTheme.button("SALIR", 40)
	quit_button.pressed.connect(_on_quit)
	left.add_child(quit_button)

	left.add_child(UiTheme.spacer(10))
	var meta_text := (
		"Runs completadas: %d · Mejor caja: $%d"
		% [GameSession.get_meta_runs(), GameSession.get_meta_best_cash()]
	)
	if GameSession.has_save():
		meta_text += "\nHay una partida guardada."
	var tool_names := ""
	for tool_id in GameSession.meta.get("unlocked_tools", []):
		var tool := GameSession.content.get_tool(str(tool_id))
		if tool != null:
			if tool_names != "":
				tool_names += ", "
			tool_names += tool.name
	if tool_names != "":
		meta_text += "\nHerramientas: %s" % tool_names
	left.add_child(UiTheme.muted(meta_text))
	left.add_child(UiTheme.spacer(4))
	var footer := UiTheme.label("v0.1 · Godot 4.7.2 · 1280x720 horizontal", 12, UiTheme.BROWN)
	left.add_child(footer)

	var right := PanelContainer.new()
	right.custom_minimum_size = Vector2(440, 0)
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(UiTheme.PAPER_LIGHT, UiTheme.INK, 2, 12, 18)
	)
	columns.add_child(right)

	var right_box := VBoxContainer.new()
	right_box.add_theme_constant_override("separation", 12)
	right.add_child(right_box)
	right_box.add_child(UiTheme.kicker("HOJA DE TALLER · NOVA 7"))

	var schematic := SchematicView.new()
	schematic.custom_minimum_size = Vector2(0, 500)
	schematic.size_flags_vertical = Control.SIZE_EXPAND_FILL
	schematic.setup(GameSession.content.device)
	right_box.add_child(schematic)

	var quote := PanelContainer.new()
	quote.add_theme_stylebox_override(
		"panel", UiTheme.stylebox(UiTheme.with_alpha(UiTheme.GOLD, 0.10), UiTheme.GOLD, 1, 8, 12)
	)
	var quote_label := UiTheme.label(
		"«Si no lo arreglas, mañana no curro.»\n— Mara, reparto nocturno", 14, UiTheme.BROWN
	)
	quote.add_child(quote_label)
	right_box.add_child(quote)

	_build_help_overlay()
	_build_new_run_dialog()


func _build_new_run_dialog() -> void:
	_new_run_dialog = ConfirmationDialog.new()
	_new_run_dialog.title = "Nueva partida"
	_new_run_dialog.dialog_text = (
		"Hay una partida guardada. Si empiezas de cero, se sobrescribirá. " + "¿Continuar?"
	)
	_new_run_dialog.get_ok_button().text = "EMPEZAR DE CERO"
	_new_run_dialog.get_cancel_button().text = "CANCELAR"
	_new_run_dialog.confirmed.connect(func() -> void: new_run_requested.emit())
	add_child(_new_run_dialog)


func _build_help_overlay() -> void:
	_help_overlay = Control.new()
	_help_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_help_overlay.visible = false
	_help_overlay.z_index = 50
	_help_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_help_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_help_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_help_overlay.add_child(center)

	var panel := UiTheme.panel(UiTheme.PAPER_LIGHT, UiTheme.INK, 2, 12, 24)
	panel.custom_minimum_size = Vector2(760, 0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(UiTheme.kicker("MANUAL DE SERVICIO"))
	box.add_child(UiTheme.title("CÓMO JUGAR", 34))
	box.add_child(UiTheme.separator())
	box.add_child(_help_line("1", "Acepta encargos de la cola. Solo puedes llevar uno a la vez."))
	box.add_child(
		_help_line("2", "Haz pruebas para reducir la incertidumbre. Cada prueba cuesta minutos.")
	)
	box.add_child(
		_help_line("3", "Elige una hipótesis. Fallar cuesta 20 minutos y 3 de reputación.")
	)
	box.add_child(
		_help_line("4", "Compra una pieza y repárala en el minijuego. La calidad importa.")
	)
	box.add_child(_help_line("5", "Entrega, cobra y paga el alquiler al final del día 3."))
	box.add_child(
		_help_line(
			"6", "Si la caja queda en negativo o la reputación llega a cero, el taller cierra."
		)
	)
	box.add_child(UiTheme.separator())
	var help_note := (
		"Tacto o ratón. En los minijuegos, mantén y arrastra. "
		+ "El reloj avanza por acción, no en tiempo real."
	)
	box.add_child(UiTheme.muted(help_note))
	var close_button := UiTheme.primary_button("ENTENDIDO", 46)
	close_button.pressed.connect(_on_help_close)
	box.add_child(close_button)


func _help_line(number: String, text: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var number_label := UiTheme.label(number, 20, UiTheme.RED)
	number_label.custom_minimum_size = Vector2(24, 0)
	row.add_child(number_label)
	var text_label := UiTheme.label(text, 15, UiTheme.INK)
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text_label)
	return row


func _on_new_run() -> void:
	Sfx.play("click")
	if GameSession.has_save():
		_new_run_dialog.popup_centered()
	else:
		new_run_requested.emit()


func _on_continue() -> void:
	if not GameSession.has_save():
		return
	Sfx.play("click")
	continue_requested.emit()


func _on_help() -> void:
	Sfx.play("click")
	_help_overlay.visible = true


func _on_help_close() -> void:
	Sfx.play("click")
	_help_overlay.visible = false


func _on_quit() -> void:
	Sfx.play("click")
	quit_requested.emit()
