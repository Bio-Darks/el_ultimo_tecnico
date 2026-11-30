class_name RunEndScreen
extends Control

signal new_run_requested
signal menu_requested

var _title_label: Label
var _reason_label: Label
var _stats_label: Label
var _unlock_label: Label
var _quote_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	refresh()


func _build() -> void:
	var background := ColorRect.new()
	background.color = UiTheme.PAPER
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := UiTheme.panel(UiTheme.PAPER_LIGHT, UiTheme.INK, 2, 12, 28)
	panel.custom_minimum_size = Vector2(800, 540)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(UiTheme.kicker("EL ÚLTIMO TÉCNICO · FIN DE LA RUN"))
	_title_label = UiTheme.title("SEMANA COMPLETADA", 38)
	box.add_child(_title_label)
	_reason_label = UiTheme.label("", 17, UiTheme.INK)
	box.add_child(_reason_label)
	box.add_child(UiTheme.separator())
	_stats_label = UiTheme.label("", 15, UiTheme.INK_SOFT)
	box.add_child(_stats_label)
	box.add_child(UiTheme.spacer(8))
	_unlock_label = UiTheme.label("", 16, UiTheme.GREEN)
	box.add_child(_unlock_label)
	box.add_child(UiTheme.spacer(8))
	_quote_label = UiTheme.muted("")
	box.add_child(_quote_label)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var new_button := UiTheme.primary_button("NUEVA PARTIDA", 50)
	new_button.pressed.connect(func() -> void: new_run_requested.emit())
	box.add_child(new_button)
	var menu_button := UiTheme.button("VOLVER AL MENÚ", 44)
	menu_button.pressed.connect(func() -> void: menu_requested.emit())
	box.add_child(menu_button)


func refresh() -> void:
	var state := GameSession.state
	if state == null:
		return
	_title_label.text = "SEMANA COMPLETADA" if state.victory else "EL TALLER CIERRA"
	_title_label.add_theme_color_override(
		"font_color", UiTheme.GREEN if state.victory else UiTheme.RED
	)
	_reason_label.text = state.end_reason
	var stats_format := (
		"Días: %d/%d · Encargos completados: %d · Caja final: $%d · Reputación: %d\n"
		+ "Mejor caja: $%d · Runs completadas: %d"
	)
	_stats_label.text = (
		stats_format
		% [
			state.day,
			GameData.MAX_DAYS,
			state.completed_cases.size(),
			state.cash,
			state.reputation,
			GameSession.get_meta_best_cash(),
			GameSession.get_meta_runs(),
		]
	)
	if state.victory:
		if GameSession.get_new_unlock() == "ultrasonic":
			_unlock_label.text = (
				"Desbloqueado: Limpiador ultrasónico. " + "Empezarás con ella en la próxima run."
			)
		else:
			_unlock_label.text = "Ya tenías el limpiador ultrasónico. El taller sigue en pie."
		_quote_label.text = "El café se ha enfriado. El taller sigue abierto."
	else:
		_unlock_label.text = "No se desbloquea nada esta vez."
		_quote_label.text = "Mañana será otro día. Otra semana, otro taller."
