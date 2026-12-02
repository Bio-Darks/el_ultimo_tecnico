extends SceneTree

## Herramienta de desarrollo: recorre el flujo principal pulsando botones reales.
## Uso: godot --headless --path . -s scripts/smoke_ui.gd

var _main: Node
var _session: Node


func _initialize() -> void:
	_session = root.get_node_or_null("GameSession")
	if _session == null:
		push_error("GameSession no está cargado.")
		quit(1)
		return
	await _wait_frames(2)
	_session.save_service.delete_run()
	var packed := load("res://scenes/main.tscn") as PackedScene
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	_main = scene
	await _wait_frames(3)
	if not await _start_game():
		return
	if not await _open_case():
		return
	if not await _diagnose():
		return
	if not await _repair():
		return
	if not await _deliver():
		return
	if not await _close_day():
		return
	if not await _next_day():
		return
	print(
		(
			"UI_SMOKE_OK DAY=%d CASH=%d REP=%d COMPLETED=%d TIPS=%d PERFECT=%d STREAK=%d"
			% [
				_session.state.day,
				_session.state.cash,
				_session.state.reputation,
				_session.state.completed_cases.size(),
				_session.state.tips_earned,
				_session.state.perfect_repairs,
				_session.state.streak,
			]
		)
	)
	_session.save_service.delete_run()
	root.remove_child(scene)
	scene.queue_free()
	await _wait_frames(2)
	quit()


func _start_game() -> bool:
	var button := _find_button(_main._crt_menu, "EMPEZAR")
	if button == null:
		return _fail("No se encontró el botón EMPEZAR en el CRT.")
	button.pressed.emit()
	await _wait_frames(3)
	if _session.state == null:
		return _fail("La nueva partida no creó estado.")
	return true


func _open_case() -> bool:
	var button := _find_button(_main._current_screen, "ACEPTAR ENCARGO")
	if button == null:
		return _fail("No se encontró ACEPTAR ENCARGO.")
	button.pressed.emit()
	await _wait_frames(3)
	await _wait_seconds(3.2)
	if _session.active_case_model() == null:
		return _fail("El encargo no se abrió.")
	return true


func _diagnose() -> bool:
	var test_button := _find_button(_main._current_screen, "Inspección visual")
	if test_button == null:
		return _fail("No se encontró la prueba visual.")
	test_button.pressed.emit()
	await _wait_frames(3)
	if not _session.state.active_case.get("tested", []).has("visual"):
		return _fail("La prueba visual no se registró.")
	var multimeter_button := _find_button(_main._current_screen, "Multímetro")
	if multimeter_button != null:
		multimeter_button.pressed.emit()
		await _wait_frames(3)
	var case_model = _session.active_case_model()
	var fault = _session.content.get_fault(case_model.fault_id)
	var diagnosis_button := _find_button(_main._current_screen, fault.name.to_upper())
	if diagnosis_button == null:
		return _fail("No se encontró el botón de diagnóstico.")
	diagnosis_button.pressed.emit()
	await _wait_frames(3)
	if not bool(_session.state.active_case.get("diagnosis_correct", false)):
		return _fail("El diagnóstico correcto no se confirmó.")
	return true


func _repair() -> bool:
	var case_model = _session.active_case_model()
	var fault = _session.content.get_fault(case_model.fault_id)
	var safe_route = null
	for route in _session.content.get_routes(fault.id):
		if _session.state.cash < route.cost:
			continue
		if safe_route == null or route.risk < safe_route.risk:
			safe_route = route
	if safe_route == null:
		return _fail("No hay una ruta asequible.")
	var route_button := _find_button(_main._current_screen, "ELEGIR · %s" % safe_route.name)
	if route_button == null:
		return _fail("No se encontró el botón de ruta.")
	route_button.pressed.emit()
	await _wait_frames(3)
	if str(_session.state.active_case.get("route_id", "")) == "":
		return _fail("La ruta no se seleccionó.")
	var part = _session.content.get_part_options(fault.part_id)[0]
	var part_button := _find_button(_main._current_screen, part.name)
	if part_button == null:
		return _fail("No se encontró el botón de pieza.")
	part_button.pressed.emit()
	await _wait_frames(3)
	if str(_session.state.active_case.get("part_quality", "")) == "":
		return _fail("La pieza no se compró.")
	var repair_button := _find_button(_main._current_screen, "EMPEZAR REPARACIÓN")
	if repair_button == null:
		return _fail("No se encontró EMPEZAR REPARACIÓN.")
	repair_button.pressed.emit()
	await _wait_frames(3)
	if _main._minigame_active and _main._minigame_using_3d:
		_session.rng.seed = 1
		_main._force_finish_minigame(94.0)
		await _wait_frames(3)
		if not bool(_session.state.active_case.get("repair_done", false)):
			return _fail("La reparación 3D no se completó.")
		return true
	if not _main._modal_host.visible:
		return _fail("El minijuego no se abrió.")
	var game := _find_minigame(_main._modal_host)
	if game == null:
		return _fail("No se encontró el nodo del minijuego.")
	_session.rng.seed = 1
	game._finish(94.0, "smoke")
	await _wait_frames(3)
	if not bool(_session.state.active_case.get("repair_done", false)):
		return _fail("La reparación no se completó.")
	return true


func _deliver() -> bool:
	var button := _find_button(_main._current_screen, "ENTREGAR")
	if button == null:
		return _fail("No se encontró ENTREGAR.")
	button.pressed.emit()
	await _wait_frames(3)
	if _session.state.has_active_case():
		return _fail("El encargo no se entregó.")
	return true


func _close_day() -> bool:
	var button := _find_button(_main._current_screen, "CERRAR EL DÍA")
	if button == null:
		return _fail("No se encontró CERRAR EL DÍA.")
	button.pressed.emit()
	await _wait_frames(3)
	if not _session.state.day_closed:
		return _fail("El día no se cerró.")
	var event = _session.get_pending_event()
	if event == null:
		return _fail("No hay evento pendiente.")
	var option_label: String = str(event.options[0]["label"])
	var event_button := _find_button(_main._current_screen, option_label)
	if event_button == null:
		return _fail("No se encontró el botón del evento.")
	event_button.pressed.emit()
	await _wait_frames(3)
	if _session.state.pending_event_id != "":
		return _fail("El evento no se resolvió.")
	return true


func _next_day() -> bool:
	var button := _find_button(_main._current_screen, "CONTINUAR AL DÍA")
	if button == null:
		return _fail("No se encontró CONTINUAR AL DÍA.")
	button.pressed.emit()
	await _wait_frames(3)
	if _session.state.day != 2 or _session.state.day_closed:
		return _fail("No se avanzó al día 2.")
	return true


func _find_button(node: Node, prefix: String) -> Button:
	if node == null:
		return null
	for child in node.get_children():
		if (
			child is Button
			and child.is_visible_in_tree()
			and not child.disabled
			and child.text.begins_with(prefix)
		):
			return child
		var found := _find_button(child, prefix)
		if found != null:
			return found
	return null


func _find_minigame(node: Node) -> Node:
	for child in node.get_children():
		if child.has_signal("finished") and child.has_method("_finish"):
			return child
		var found := _find_minigame(child)
		if found != null:
			return found
	return null


func _wait_frames(count: int) -> void:
	for _i in count:
		await process_frame


func _wait_seconds(seconds: float) -> void:
	await create_timer(seconds).timeout


func _fail(message: String) -> bool:
	push_error(message)
	quit(1)
	return false
