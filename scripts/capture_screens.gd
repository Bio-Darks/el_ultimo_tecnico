extends SceneTree

## Herramienta de desarrollo: captura las pantallas principales en PNG.
## Uso: godot --path . -s scripts/capture_screens.gd


func _initialize() -> void:
	var session := root.get_node_or_null("GameSession")
	if session == null:
		push_error("GameSession no está cargado.")
		quit(1)
		return
	var packed := load("res://scenes/main.tscn") as PackedScene
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	var main: Node = scene
	await _wait_frames(3)
	await _wait_seconds(1.0)
	_save("res://screenshots/menu.png")

	session.new_run()
	await _wait_frames(3)
	_save("res://screenshots/game_empty.png")
	if not session.state.queue.is_empty():
		session.select_case(session.state.queue[0])
		await _wait_frames(3)
		await _wait_seconds(0.9)
		_save("res://screenshots/client_arrival.png")
		await _wait_seconds(1.2)
		_save("res://screenshots/client_device.png")
		await _wait_seconds(1.2)
		_save("res://screenshots/game_ticket.png")

	session.close_day()
	await _wait_frames(3)
	await _wait_seconds(0.7)
	_save("res://screenshots/day_end_event.png")
	session.resolve_event(0)
	await _wait_frames(3)
	_save("res://screenshots/day_end_shop.png")
	session.start_next_day()
	await _wait_frames(3)
	_save("res://screenshots/day2.png")

	if not session.state.queue.is_empty():
		session.select_case(session.state.queue[0])
		await _wait_frames(2)
		var case_model = session.active_case_model()
		session.run_test("visual")
		await _wait_frames(1)
		session.make_diagnosis(case_model.fault_id)
		await _wait_frames(2)
		_save("res://screenshots/game_diagnosis.png")
		var fault = session.content.get_fault(case_model.fault_id)
		var routes = session.content.get_routes(fault.id)
		var safe_route = null
		for route in routes:
			if session.state.cash < route.cost:
				continue
			if safe_route == null or route.risk < safe_route.risk:
				safe_route = route
		if safe_route != null:
			session.select_route(safe_route.id)
		await _wait_frames(2)
		_save("res://screenshots/game_route.png")
		var quality := ""
		for part in session.content.get_part_options(fault.part_id):
			if session.state.cash >= Economy.part_cost(part, session.state):
				quality = part.quality
				break
		if quality == "":
			quality = "standard"
		session.select_part(quality)
		await _wait_frames(1)
		session.start_repair()
		await _wait_frames(3)
		await _wait_seconds(0.85)
		_save("res://screenshots/minigame_actual.png")
		if main._minigame_active and main._minigame_using_3d:
			main._force_finish_minigame(85.0)
			await _wait_frames(3)
			_save("res://screenshots/after_repair.png")
			session.deliver_case()
			await _wait_frames(3)
			await _wait_seconds(0.8)
			_save("res://screenshots/delivered.png")
		else:
			var active_game := _find_minigame(main._modal_host)
			if active_game != null:
				active_game._finish(85.0, "captura")
				await _wait_frames(3)
				_save("res://screenshots/after_repair.png")
				session.deliver_case()
				await _wait_frames(3)
				await _wait_seconds(0.8)
				_save("res://screenshots/delivered.png")

	if main != null:
		for minigame_id in ["heat_pry", "screws_connector", "cleaning"]:
			main._show_minigame(minigame_id, 0.5, 0.3)
			await _wait_frames(3)
			await _wait_seconds(0.85)
			_save("res://screenshots/minigame_%s.png" % minigame_id)
			main._cancel_minigame()
		session.meta["new_unlock"] = "ultrasonic"
		session.state.run_over = true
		session.state.victory = true
		session.state.day = 3
		session.state.cash = 200
		session.state.reputation = 70
		session.state.end_reason = "Has pagado el alquiler. El barrio sigue teniendo un técnico."
		session.emit_signal("run_ended")
		await _wait_frames(3)
		await _wait_seconds(0.6)
		_save("res://screenshots/run_end_victory.png")
		session.state.cash = 40
		session.state.reputation = 20
		session.state.victory = false
		session.state.end_reason = "No has podido pagar el alquiler. El taller cierra."
		session.emit_signal("run_ended")
		await _wait_frames(3)
		await _wait_seconds(0.6)
		_save("res://screenshots/run_end_defeat.png")
	root.remove_child(scene)
	scene.queue_free()
	await _wait_frames(3)
	quit()


func _wait_frames(count: int) -> void:
	for _i in count:
		await process_frame


func _wait_seconds(seconds: float) -> void:
	await create_timer(seconds).timeout


func _find_minigame(node: Node) -> Node:
	for child in node.get_children():
		if child.has_signal("finished") and child.has_method("_finish"):
			return child
		var found := _find_minigame(child)
		if found != null:
			return found
	return null


func _save(path: String) -> void:
	var image := root.get_texture().get_image()
	var error := image.save_png(path)
	if error != OK:
		push_error("No se pudo guardar la captura %s: %s" % [path, error_string(error)])
	else:
		print("Captura guardada: %s" % path)
