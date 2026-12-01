class_name DayEndScreen
extends Control

signal continue_requested

var _content_box: VBoxContainer
var _title_label: Label
var _summary_label: Label
var _continue_button: Button
var _stats_box: HBoxContainer
var _stat_values: Dictionary = {}
var _stat_tweens: Array[Tween] = []
var _stats_animated := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	refresh()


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
	panel.custom_minimum_size = Vector2(860, 600)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UiTheme.kicker("CIERRE DE JORNADA"))
	_title_label = UiTheme.title("FIN DEL DÍA 1", 32)
	box.add_child(_title_label)
	_summary_label = UiTheme.muted("")
	box.add_child(_summary_label)
	_stats_box = HBoxContainer.new()
	_stats_box.add_theme_constant_override("separation", 8)
	box.add_child(_stats_box)
	_build_stats()
	box.add_child(UiTheme.separator())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_content_box)

	_continue_button = UiTheme.primary_button("CONTINUAR", 50)
	_continue_button.pressed.connect(func() -> void: continue_requested.emit())
	box.add_child(_continue_button)


func refresh() -> void:
	var state := GameSession.state
	if state == null:
		return
	_title_label.text = "SEMANA %d · FIN DEL DÍA %d" % [state.week, state.day]
	_summary_label.text = (
		"Caja $%d · Reputación %d · Encargos completados %d · Gastos diarios $%d · Alquiler $%d"
		% [
			state.cash,
			state.reputation,
			state.completed_cases.size(),
			Economy.daily_expenses(),
			state.current_rent(),
		]
	)
	_refresh_stats()
	_clear(_content_box)
	var event := GameSession.get_pending_event()
	if event != null:
		_continue_button.disabled = true
		_continue_button.text = "RESUELVE EL EVENTO"
		_content_box.add_child(_event_card(event))
		return

	_continue_button.disabled = false
	_continue_button.text = "CONTINUAR AL DÍA %d" % (state.day + 1)
	var result_text := GameSession.get_event_result()
	if result_text != "":
		_content_box.add_child(_result_panel(result_text))
	if not state.last_review.is_empty() and int(state.last_review.get("day", -1)) == state.day:
		_content_box.add_child(_review_panel(state.last_review))
	_content_box.add_child(_campaign_panel())
	if state.upgrades.has("agenda") and state.day < GameData.MAX_DAYS:
		_content_box.add_child(_agenda_panel())
	_content_box.add_child(UiTheme.kicker("TIENDA DEL TALLER"))
	(
		_content_box
		. add_child(
			(
				UiTheme
				. muted(
					"Invierte en herramientas o guarda caja para el alquiler. Las mejoras son para esta run."
				)
			)
		)
	)
	for tool in GameSession.content.shop_tools():
		_content_box.add_child(_tool_card(tool))


func _build_stats() -> void:
	_add_stat("CAJA FINAL", "cash", UiTheme.GREEN)
	_add_stat("PROPINAS", "tips", UiTheme.GOLD)
	_add_stat("PERFECTAS", "perfect", UiTheme.GOLD)
	_add_stat("RACHA", "streak", UiTheme.GREEN)
	_add_stat("MEJOR REPARACIÓN", "best", UiTheme.INK)


func _add_stat(caption: String, key: String, color: Color) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.01, 0.03, 0.015, 0.72), UiTheme.LINE, 1, 3, 7)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	card.add_child(box)
	box.add_child(UiTheme.label(caption, 9, UiTheme.BROWN))
	var value := UiTheme.title("—", 22, color)
	box.add_child(value)
	_stats_box.add_child(card)
	_stat_values[key] = value


func _refresh_stats() -> void:
	var state := GameSession.state
	if state == null:
		return
	for tween in _stat_tweens:
		if tween != null and tween.is_valid():
			tween.kill()
	_stat_tweens.clear()
	var stats: Dictionary = state.day_stats
	var values := {
		"cash": state.cash,
		"tips": int(stats.get("tips", 0)),
		"perfect": int(stats.get("perfect", 0)),
		"streak": state.streak,
		"best": int(round(float(stats.get("best_score", 0.0)))),
	}
	if _stats_animated:
		for key in values:
			var label := _stat_values.get(key) as Label
			if label != null:
				label.text = _format_stat(key, int(values[key]))
		return
	_stats_animated = true
	var delay := 0.0
	for key in values:
		var label := _stat_values.get(key) as Label
		if label == null:
			continue
		label.text = _format_stat(key, 0)
		var tween := create_tween()
		_stat_tweens.append(tween)
		tween.tween_interval(delay)
		(
			tween
			. tween_method(_apply_stat.bind(key, label), 0.0, float(values[key]), 0.55)
			. set_trans(Tween.TRANS_QUAD)
			. set_ease(Tween.EASE_OUT)
		)
		delay += 0.06


func _apply_stat(value: float, key: String, label: Label) -> void:
	label.text = _format_stat(key, int(round(value)))


func _format_stat(key: String, value: int) -> String:
	match key:
		"cash":
			return "$%d" % value
		"tips":
			return "+$%d" % value
		"streak":
			return "x%d" % value
		"best":
			return "%d%%" % value
	return "%d" % value


func _review_panel(review: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.04, 0.055, 0.03, 0.92), UiTheme.GOLD, 1, 4, 10)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	panel.add_child(box)
	box.add_child(UiTheme.kicker("ÚLTIMA RESEÑA · %s" % str(review.get("client_name", ""))))
	box.add_child(UiTheme.label(UiTheme.stars_text(int(review.get("stars", 3))), 18, UiTheme.GOLD))
	box.add_child(UiTheme.label("«%s»" % str(review.get("quote", "")), 12, UiTheme.INK))
	var detail := "Propina $%d" % int(review.get("tip", 0))
	if bool(review.get("perfect", false)):
		detail += " · reparación perfecta"
	if bool(review.get("claim", false)):
		detail += " · reclamación por diagnóstico incompleto"
	box.add_child(UiTheme.label(detail, 11, UiTheme.BROWN))
	return panel


func _campaign_panel() -> Control:
	var info := GameSession.get_campaign_info()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.015, 0.035, 0.022, 0.82), UiTheme.LINE, 1, 3, 8)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	panel.add_child(box)
	box.add_child(
		UiTheme.kicker(
			(
				"CAMPAÑA · SEMANA %d/%d · FAMA %d"
				% [int(info.get("week", 1)), GameData.CAMPAIGN_WEEKS, int(info.get("fame", 0))]
			)
		)
	)
	var contract: Dictionary = info.get("contract", {})
	if not contract.is_empty():
		(
			box
			. add_child(
				(
					UiTheme
					. label(
						(
							"CONTRATO: %s · %d/%d"
							% [
								str(contract.get("title", "")),
								int(contract.get("current", 0)),
								int(contract.get("target", 0)),
							]
						),
						11,
						UiTheme.GREEN if bool(contract.get("complete", false)) else UiTheme.GOLD
					)
				)
			)
		)
		box.add_child(UiTheme.label(str(contract.get("text", "")), 10, UiTheme.INK_SOFT))
	var progress: Dictionary = info.get("unlock_progress", {})
	var next: Dictionary = progress.get("next", {})
	if not next.is_empty():
		box.add_child(
			UiTheme.label(
				(
					"SIGUIENTE HITO: %s · %d/%d"
					% [
						str(next.get("name", "")),
						int(progress.get("fame", 0)),
						int(progress.get("required", 0))
					]
				),
				10,
				UiTheme.BROWN
			)
		)
	return panel


func _agenda_panel() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.015, 0.035, 0.022, 0.82), UiTheme.GREEN, 1, 3, 8)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	panel.add_child(box)
	box.add_child(UiTheme.kicker("AGENDA DEL TALLER · MAÑANA"))
	var ids := GameSession.get_next_day_preview()
	if ids.is_empty():
		box.add_child(UiTheme.muted("No hay encargos confirmados para mañana."))
	else:
		for case_id in ids:
			var case_model := GameSession.content.get_case(case_id)
			if case_model == null:
				continue
			var client := GameSession.content.get_client(case_model.client_id)
			var name := "?" if client == null else client.name
			box.add_child(UiTheme.label("• %s · %s" % [name, case_model.title], 11, UiTheme.INK))
	box.add_child(
		UiTheme.label("Puedes rechazar un encargo por día desde la cola.", 10, UiTheme.INK_SOFT)
	)
	return panel


func _event_card(event: EventModel) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color(0.04, 0.055, 0.03, 0.92), UiTheme.GOLD, 1, 3, 14)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	box.add_child(UiTheme.kicker("EVENTO DE LA NOCHE"))
	box.add_child(UiTheme.title(event.title, 24))
	box.add_child(UiTheme.label(event.text, 15, UiTheme.INK))
	box.add_child(UiTheme.muted("Elige una opción. Las consecuencias se aplican al día siguiente."))
	for index in event.options.size():
		var option: Dictionary = event.options[index]
		var effects: Dictionary = option.get("effects", {})
		var cash_cost := -int(effects.get("cash", 0))
		var text := str(option.get("label", "Opción"))
		if cash_cost > 0:
			text += " · $%d" % cash_cost
		var button := UiTheme.button(text, 46)
		if cash_cost > 0 and GameSession.state.cash < cash_cost:
			button.disabled = true
			button.text += " (sin caja)"
		button.pressed.connect(func() -> void: GameSession.resolve_event(index))
		box.add_child(button)
		var effect_text := _effects_text(effects)
		if effect_text != "":
			box.add_child(UiTheme.label(effect_text, 10, UiTheme.INK_SOFT))
	return card


func _effects_text(effects: Dictionary) -> String:
	var parts: Array[String] = []
	var cash := int(effects.get("cash", 0))
	if cash != 0:
		parts.append("Caja %+d$" % cash)
	var rep := int(effects.get("reputation", 0))
	if rep != 0:
		parts.append("Reputación %+d" % rep)
	var time_penalty := int(effects.get("time_penalty", 0))
	if time_penalty != 0:
		parts.append("Mañana abres %d min tarde" % time_penalty)
	var fame := int(effects.get("fame", 0))
	if fame != 0:
		parts.append("Fama +%d" % fame)
	var rent := int(effects.get("rent_modifier", 0))
	if rent != 0:
		parts.append("Alquiler %+d$" % rent)
	var extra := int(effects.get("next_day_extra_case", 0))
	if extra != 0:
		parts.append("Cola %+d encargo" % extra)
	var discount := float(effects.get("part_discount", 0.0))
	if discount > 0.0:
		parts.append("Piezas -%d%%" % int(round(discount * 100.0)))
	if parts.is_empty():
		return ""
	return " · ".join(parts)


func _result_panel(text: String) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel", UiTheme.stylebox(UiTheme.with_alpha(UiTheme.GREEN, 0.10), UiTheme.GREEN, 1, 8, 12)
	)
	panel.add_child(UiTheme.label(text, 14, UiTheme.GREEN))
	return panel


func _tool_card(tool: ToolModel) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(UiTheme.PAPER_LIGHT, UiTheme.LINE, 1, 8, 12)
	)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	card.add_child(row)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 3)
	info.add_child(UiTheme.label(tool.name, 16, UiTheme.INK))
	info.add_child(UiTheme.label(tool.description, 12, UiTheme.BROWN))
	row.add_child(info)
	var owned := GameSession.state.owned_tools.has(tool.id)
	var button := UiTheme.button("INSTALADA" if owned else "COMPRAR · $%d" % tool.cost, 40)
	button.disabled = owned or GameSession.state.cash < tool.cost
	if not owned:
		button.pressed.connect(func() -> void: GameSession.buy_tool(tool.id))
	row.add_child(button)
	return card


func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
