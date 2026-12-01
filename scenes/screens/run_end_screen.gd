class_name RunEndScreen
extends Control

signal new_run_requested
signal menu_requested

var _title_label: Label
var _reason_label: Label
var _stats_label: Label
var _unlock_label: Label
var _quote_label: Label
var _new_run_button: Button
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
	box.add_child(UiTheme.spacer(96))
	_quote_label = UiTheme.muted("")
	box.add_child(_quote_label)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	_new_run_button = UiTheme.primary_button("NUEVA PARTIDA", 50)
	_new_run_button.pressed.connect(func() -> void: new_run_requested.emit())
	box.add_child(_new_run_button)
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
	var info := GameSession.get_campaign_info()
	var campaign_complete := bool(info.get("campaign_complete", false))
	if campaign_complete:
		_title_label.text = "CAMPAÑA COMPLETADA"
	elif state.victory:
		_title_label.text = "SEMANA %d COMPLETADA" % state.week
	else:
		_title_label.text = "EL TALLER CIERRA"
	_title_label.add_theme_color_override(
		"font_color", UiTheme.GREEN if state.victory or campaign_complete else UiTheme.RED
	)
	_reason_label.text = state.end_reason
	var stats_format := (
		"Semana: %d/%d · Días: %d/%d · Encargos: %d · Caja final: $%d · Reputación: %d\n"
		+ "Propinas: $%d · Perfectas: %d · Racha final: x%d · Reclamaciones: %d\n"
		+ "Nota: %s · Fama ganada: %d · Fama total: %d · Mejor nota: %s"
	)
	_stats_label.text = (
		stats_format
		% [
			state.week,
			GameData.CAMPAIGN_WEEKS,
			state.day,
			GameData.MAX_DAYS,
			state.completed_cases.size(),
			state.cash,
			state.reputation,
			state.tips_earned,
			state.perfect_repairs,
			state.streak,
			state.claims,
			str(info.get("last_grade", "C")),
			int(info.get("last_fame", 0)),
			int(info.get("fame", 0)),
			str(info.get("best_grade", "C")),
		]
	)
	var unlocked := _display_unlocks(GameSession.get_new_unlock())
	if unlocked != "":
		_unlock_label.text = "Desbloqueado: %s." % unlocked
	elif bool(info.get("campaign_complete", false)):
		_unlock_label.text = "Todos los hitos de la campaña están completos."
	else:
		var progress: Dictionary = info.get("unlock_progress", {})
		var next: Dictionary = progress.get("next", {})
		if next.is_empty():
			_unlock_label.text = "No quedan hitos por desbloquear."
		else:
			_unlock_label.text = (
				"Próximo hito: %s · %d/%d de fama."
				% [
					str(next.get("name", "")),
					int(progress.get("fame", 0)),
					int(progress.get("required", 0)),
				]
			)
	if state.victory:
		_quote_label.text = "El café se ha enfriado. El taller sigue abierto."
	else:
		_quote_label.text = "Mañana será otro día. Otra semana, otro taller."
	if _new_run_button != null:
		if state.victory and not bool(info.get("campaign_complete", false)):
			_new_run_button.text = "SIGUIENTE SEMANA"
		elif bool(info.get("campaign_complete", false)):
			_new_run_button.text = "EMPEZAR OTRA CAMPAÑA"
		else:
			_new_run_button.text = "REINTENTAR LA SEMANA"


func _display_unlocks(raw: String) -> String:
	if raw == "":
		return ""
	var names: Array[String] = []
	for item in raw.split(",", false):
		var cleaned := item.strip_edges()
		if cleaned == "":
			continue
		var display := cleaned
		for unlock in GameData.UNLOCKS:
			if str(unlock.get("id", "")) == cleaned:
				display = str(unlock.get("name", cleaned))
				break
		names.append(display)
	return ", ".join(names)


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
	var info := GameSession.get_campaign_info()
	var detail := "nuevo hito de campaña"
	if bool(info.get("campaign_complete", false)):
		detail = "el edificio sigue en pie"
	elif GameSession.get_new_unlock() != "":
		detail = _display_unlocks(GameSession.get_new_unlock())
	_fx.stamp("SEMANA COMPLETADA", UiTheme.GOLD, detail, 0.52)
	_unlock_label.modulate.a = 0.35
	var tween := create_tween()
	tween.tween_property(_unlock_label, "modulate:a", 1.0, 0.55)
	tween.parallel().tween_property(_unlock_label, "scale", Vector2(1.04, 1.04), 0.25)
	tween.tween_property(_unlock_label, "scale", Vector2.ONE, 0.25)


func _defeat_stamp() -> void:
	_fx.stamp("TALLER CERRADO", UiTheme.RED, "otra semana será", 0.52)
