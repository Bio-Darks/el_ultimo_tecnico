class_name CrtMenu
extends Control

## Menú principal dentro del SubViewport del monitor CRT. Es la pantalla real
## del taller: no hay un menú 2D flotante encima del mundo.

signal new_run_requested
signal continue_requested
signal quit_requested

const GREEN := Color(0.45, 1.0, 0.56)
const DIM := Color(0.22, 0.62, 0.31)
const AMBER := Color(1.0, 0.72, 0.28)
const RED := Color(1.0, 0.32, 0.22)

var _main_panel: Control
var _help_panel: Control
var _confirm_panel: Control
var _continue_button: Button
var _week_label: Label
var _fame_label: Label
var _unlock_label: Label
var _unlock_bar: ProgressBar
var _contract_label: Label
var _status_label: Label
var _blink := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	_build()
	refresh()
	set_process(true)


func _process(delta: float) -> void:
	_blink += delta
	if _status_label != null:
		_status_label.modulate.a = 1.0 if fmod(_blink, 1.15) < 0.62 else 0.18


func refresh() -> void:
	var info := GameSession.get_campaign_info()
	_week_label.text = "SEMANA %d/%d" % [int(info.get("week", 1)), GameData.CAMPAIGN_WEEKS]
	_fame_label.text = "FAMA %d" % int(info.get("fame", 0))
	_continue_button.disabled = not GameSession.has_save()
	var progress: Dictionary = info.get("unlock_progress", {})
	var next: Dictionary = progress.get("next", {})
	if next.is_empty():
		_unlock_label.text = "CAMPAÑA COMPLETA · TODOS LOS HITOS"
		_unlock_bar.value = 100.0
	else:
		var required := int(progress.get("required", 0))
		var fame := int(progress.get("fame", 0))
		if required <= 0:
			_unlock_label.text = "SIGUIENTE: %s · 1ª VICTORIA" % str(next.get("name", "?"))
		else:
			_unlock_label.text = (
				"SIGUIENTE: %s  %d/%d"
				% [
					str(next.get("name", "?")),
					fame,
					required,
				]
			)
		_unlock_bar.value = float(progress.get("percent", 0.0))
	var contract: Dictionary = info.get("contract", {})
	if contract.is_empty():
		_contract_label.text = "CONTRATO: --"
	else:
		var state := "OK" if bool(contract.get("complete", false)) else "EN CURSO"
		_contract_label.text = (
			"CONTRATO: %s · %d/%d · %s"
			% [
				str(contract.get("title", "")),
				int(contract.get("current", 0)),
				int(contract.get("target", 0)),
				state,
			]
		)
	_status_label.text = "> LISTO. EL BARRIO ESPERA."
	if bool(info.get("campaign_complete", false)):
		_status_label.text = "> CAMPAÑA COMPLETADA. EL TALLER SIGUE ABIERTO."


func _build() -> void:
	var background := ColorRect.new()
	background.color = Color(0.002, 0.012, 0.006)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	column.add_child(header)
	var terminal := _label("TALLER 07 // TERMINAL", 14, GREEN)
	terminal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(terminal)
	_week_label = _label("SEMANA 1/4", 12, DIM)
	header.add_child(_week_label)
	header.add_child(_label("v0.4", 10, DIM))

	var separator := HSeparator.new()
	separator.add_theme_stylebox_override("separator", _line_style(DIM))
	column.add_child(separator)

	var title := _label("EL ÚLTIMO TÉCNICO", 30, GREEN)
	column.add_child(title)
	column.add_child(_label("EL BARRIO NO REPARA. TÚ SÍ.", 11, DIM))

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	column.add_child(body)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	body.add_child(left)

	left.add_child(_label("> NUEVA PARTIDA", 12, AMBER))
	var new_button := _button("EMPEZAR LA SEMANA", 36, true)
	new_button.pressed.connect(_on_new_run)
	left.add_child(new_button)

	_continue_button = _button("CONTINUAR", 32, false)
	_continue_button.pressed.connect(_on_continue)
	left.add_child(_continue_button)

	var help_button := _button("CÓMO JUGAR", 30, false)
	help_button.pressed.connect(_on_help)
	left.add_child(help_button)

	var quit_button := _button("SALIR", 28, false)
	quit_button.pressed.connect(_on_quit)
	left.add_child(quit_button)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(spacer)
	left.add_child(_label("RATÓN: APUNTAR AL MONITOR Y PULSAR", 9, DIM))

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(286, 0)
	right.add_theme_constant_override("separation", 4)
	body.add_child(right)
	right.add_child(_label("CAMPAÑA", 11, RED))
	_fame_label = _label("FAMA 0", 18, AMBER)
	right.add_child(_fame_label)
	_unlock_label = _label("SIGUIENTE: --", 10, GREEN)
	right.add_child(_unlock_label)
	_unlock_bar = UiTheme.progress_bar(0.0, 100.0, GREEN)
	_unlock_bar.custom_minimum_size = Vector2(0, 7)
	right.add_child(_unlock_bar)
	right.add_child(_spacer(4))
	_contract_label = _label("CONTRATO: --", 10, DIM)
	right.add_child(_contract_label)
	right.add_child(_spacer(5))
	right.add_child(_label("HERRAMIENTAS Y MEJORAS", 10, RED))
	var upgrades := _label(_upgrade_summary(), 10, DIM)
	upgrades.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(upgrades)
	right.add_child(_spacer(4))
	right.add_child(
		_label(
			(
				"3 días por semana. 4 semanas de campaña.\n"
				+ "La fama desbloquea mejoras; no se farmea."
			),
			9,
			DIM
		)
	)

	var footer := HSeparator.new()
	footer.add_theme_stylebox_override("separator", _line_style(DIM))
	column.add_child(footer)
	_status_label = _label("> LISTO. EL BARRIO ESPERA.", 10, GREEN)
	column.add_child(_status_label)

	_build_help()
	_build_confirm()


func _build_help() -> void:
	_help_panel = _overlay_panel()
	add_child(_help_panel)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_bottom", 20)
	_help_panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	margin.add_child(column)
	column.add_child(_label("MANUAL DE SERVICIO", 11, RED))
	column.add_child(_label("CÓMO JUGAR", 24, GREEN))
	column.add_child(_line())
	column.add_child(
		_label(
			(
				"1. Acepta un encargo. Solo puedes llevar uno a la vez.\n"
				+ "2. Haz pruebas: cada una cuesta minutos y devuelve datos.\n"
				+ "3. Elige hipótesis, ruta de reparación y pieza.\n"
				+ "4. Repara en el minijuego 3D y entrega antes de que el cliente se canse.\n"
				+ "5. Paga el alquiler al final de la semana. La fama abre mejoras."
			),
			10,
			GREEN
		)
	)
	column.add_child(_line())
	column.add_child(
		_label(
			(
				"Las amenazas de los clientes son teatro. Puedes calmarlos,\n"
				+ "prohibir la cámara o denunciar un sabotaje. El reloj avanza por acción."
			),
			9,
			DIM
		)
	)
	var close := _button("VOLVER AL TERMINAL", 32, true)
	close.pressed.connect(_hide_help)
	column.add_child(close)


func _build_confirm() -> void:
	_confirm_panel = _overlay_panel()
	add_child(_confirm_panel)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_panel.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 0)
	panel.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.01, 0.03, 0.015, 0.98), DIM, 1, 2, 14)
	)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	column.add_child(_label("HAY UNA PARTIDA GUARDADA", 11, RED))
	column.add_child(_label("¿Empezar una semana nueva y sobrescribirla?", 14, GREEN))
	column.add_child(_line())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	var cancel := _button("CANCELAR", 30, false)
	cancel.pressed.connect(_hide_confirm)
	row.add_child(cancel)
	var confirm := _button("EMPEZAR DE CERO", 30, true)
	confirm.pressed.connect(_confirm_new_run)
	row.add_child(confirm)


func _overlay_panel() -> Control:
	var panel := Control.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.visible = false
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.z_index = 20
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_child(dim)
	return panel


func _label(text: String, size: int, color: Color) -> Label:
	var result := Label.new()
	result.text = text
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.add_theme_font_size_override("font_size", size)
	result.add_theme_color_override("font_color", color)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


func _spacer(height: float) -> Control:
	var result := Control.new()
	result.custom_minimum_size = Vector2(0, height)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


func _button(text: String, height: int, primary: bool) -> Button:
	var result := UiTheme.button(text, height)
	result.add_theme_font_size_override("font_size", 11)
	if primary:
		result.add_theme_stylebox_override(
			"normal", UiTheme.stylebox(Color(0.12, 0.34, 0.18), GREEN, 1, 1, 4)
		)
		result.add_theme_stylebox_override(
			"hover", UiTheme.stylebox(Color(0.20, 0.52, 0.28), GREEN, 1, 1, 4)
		)
		result.add_theme_color_override("font_color", Color(0.92, 1.0, 0.94))
		result.add_theme_color_override("font_hover_color", Color.WHITE)
	return result


func _line() -> HSeparator:
	var result := HSeparator.new()
	result.add_theme_stylebox_override("separator", _line_style(DIM))
	return result


func _line_style(color: Color) -> StyleBoxFlat:
	return UiTheme.stylebox(color, Color.TRANSPARENT, 0, 0, 0)


func _upgrade_summary() -> String:
	var names: Array[String] = []
	for tool_id in GameSession.meta.get("unlocked_tools", []):
		var tool := GameSession.content.get_tool(str(tool_id))
		if tool != null:
			names.append(tool.name)
	for upgrade_id in GameSession.meta.get("unlocked_upgrades", []):
		names.append(_upgrade_name(str(upgrade_id)))
	if names.is_empty():
		return "NINGUNA TODAVÍA"
	return " · ".join(names)


func _upgrade_name(upgrade_id: String) -> String:
	for unlock in GameData.UNLOCKS:
		if str(unlock.get("id", "")) == upgrade_id:
			return str(unlock.get("name", upgrade_id))
	return upgrade_id


func _on_new_run() -> void:
	Sfx.play("click")
	if GameSession.has_save():
		_confirm_panel.visible = true
	else:
		new_run_requested.emit()


func _confirm_new_run() -> void:
	Sfx.play("click")
	_hide_confirm()
	new_run_requested.emit()


func _on_continue() -> void:
	if not GameSession.has_save():
		return
	Sfx.play("click")
	continue_requested.emit()


func _on_help() -> void:
	Sfx.play("click")
	_help_panel.visible = true


func _hide_help() -> void:
	Sfx.play("click")
	_help_panel.visible = false


func _hide_confirm() -> void:
	_confirm_panel.visible = false


func _on_quit() -> void:
	Sfx.play("click")
	quit_requested.emit()
