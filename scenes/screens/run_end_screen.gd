class_name RunEndScreen
extends Control

signal new_run_requested
signal menu_requested

var _title_label: Label
var _reason_label: Label
var _stats_label: Label
var _unlock_label: Label
var _quote_label: Label
var _fx: FeedbackLayer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	refresh()
	_play_ceremony()


func _build() -> void:
	var background := ColorRect.new()
	background.color = Color(0, 0, 0, 0.62)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := UiTheme.panel()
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
	_fx = FeedbackLayer.new()
	_fx.z_index = 50
	add_child(_fx)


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
		+ "Propinas: $%d · Reparaciones perfectas: %d · Racha final: x%d\n"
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
			state.tips_earned,
			state.perfect_repairs,
			state.streak,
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


func _play_ceremony() -> void:
	var state := GameSession.state
	if state == null:
		return
	_title_label.modulate.a = 0.0
	_title_label.scale = Vector2(0.96, 0.96)
	_title_label.pivot_offset = Vector2(400, 24)
	var title_tween := create_tween()
	title_tween.tween_property(_title_label, "modulate:a", 1.0, 0.28)
	(
		title_tween
		. parallel()
		. tween_property(_title_label, "scale", Vector2.ONE, 0.32)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)
	if state.victory:
		_fx.flash(UiTheme.GREEN, 0.14, 0.5)
		_fx.glitch(0.7, 0.4)
		var tween := create_tween()
		tween.tween_interval(0.25)
		tween.tween_callback(_victory_stamp)
		Sfx.play("combo")
	else:
		_fx.flash(UiTheme.RED, 0.10, 0.4)
		_fx.glitch(1.1, 0.5)
		var tween := create_tween()
		tween.tween_interval(0.25)
		tween.tween_callback(_defeat_stamp)
		Sfx.play("glitch")


func _victory_stamp() -> void:
	_fx.stamp("DESBLOQUEADO", UiTheme.GOLD, "Limpiador ultrasónico", 0.52)
	_unlock_label.modulate.a = 0.35
	var tween := create_tween()
	tween.tween_property(_unlock_label, "modulate:a", 1.0, 0.55)
	tween.parallel().tween_property(_unlock_label, "scale", Vector2(1.04, 1.04), 0.25)
	tween.tween_property(_unlock_label, "scale", Vector2.ONE, 0.25)


func _defeat_stamp() -> void:
	_fx.stamp("TALLER CERRADO", UiTheme.RED, "otra semana será", 0.52)
