class_name DayEndScreen
extends Control

signal continue_requested

var _content_box: VBoxContainer
var _title_label: Label
var _summary_label: Label
var _continue_button: Button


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

	var panel := UiTheme.panel(UiTheme.PAPER_LIGHT, UiTheme.INK, 2, 12, 24)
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
	_title_label.text = "FIN DEL DÍA %d" % state.day
	_summary_label.text = (
		"Caja $%d · Reputación %d · Encargos completados %d · Gastos diarios $%d · Alquiler $%d"
		% [
			state.cash,
			state.reputation,
			state.completed_cases.size(),
			Economy.daily_expenses(),
			Economy.rent(),
		]
	)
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


func _event_card(event: EventModel) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", UiTheme.panel_style(Color("f7eeda"), UiTheme.GOLD, 2, 10, 16)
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
	return card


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
