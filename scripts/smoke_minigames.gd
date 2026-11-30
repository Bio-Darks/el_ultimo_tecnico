extends SceneTree

## Herramienta de desarrollo: ejercita los tres minijuegos sin UI.
## Uso: godot --headless --path . -s scripts/smoke_minigames.gd


func _initialize() -> void:
	await process_frame
	var host := Control.new()
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(host)
	var results: Dictionary = {}
	await _test_heat(host, results)
	await _test_screws(host, results)
	await _test_cleaning(host, results)
	print("MINIGAMES=%s" % results)
	var failed := false
	for key in results:
		if not bool(results[key]["done"]):
			failed = true
			push_error("El minijuego %s no terminó." % key)
	quit(1 if failed else 0)


func _test_heat(host: Control, results: Dictionary) -> void:
	var game := HeatPryMinigame.new()
	_prepare(game, host, 0.4, 0.0)
	var state := {"done": false, "score": 0.0}
	game.finished.connect(
		func(score: float, _detail: String) -> void:
			state["done"] = true
			state["score"] = score
	)
	game.start()
	game._heat = 65.0
	var seam: Rect2 = game._seam_rect()
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(seam.position.x, seam.position.y)
	game._gui_input(press)
	for i in 30:
		var motion := InputEventMouseMotion.new()
		motion.position = Vector2(seam.position.x + (i + 1) * 30.0, seam.position.y)
		game._gui_input(motion)
	game._tick(0.0)
	results["heat_pry"] = state
	game.queue_free()
	await process_frame


func _test_screws(host: Control, results: Dictionary) -> void:
	var game := ScrewsConnectorMinigame.new()
	_prepare(game, host, 0.3, 0.0)
	var state := {"done": false, "score": 0.0}
	game.finished.connect(
		func(score: float, _detail: String) -> void:
			state["done"] = true
			state["score"] = score
	)
	game.start()
	for screw in game._screws:
		var pos: Vector2 = game._screw_position(screw)
		for _tap in 3:
			var press := InputEventMouseButton.new()
			press.button_index = MOUSE_BUTTON_LEFT
			press.pressed = true
			press.position = pos
			game._gui_input(press)
			var release := InputEventMouseButton.new()
			release.button_index = MOUSE_BUTTON_LEFT
			release.pressed = false
			release.position = pos
			game._gui_input(release)
	var tab: Rect2 = game._connector_tab_rect()
	var grab := InputEventMouseButton.new()
	grab.button_index = MOUSE_BUTTON_LEFT
	grab.pressed = true
	grab.position = tab.get_center()
	game._gui_input(grab)
	var drag := InputEventMouseMotion.new()
	drag.position = tab.get_center() + Vector2(500, 0)
	game._gui_input(drag)
	game._tick(0.0)
	results["screws_connector"] = state
	game.queue_free()
	await process_frame


func _test_cleaning(host: Control, results: Dictionary) -> void:
	var game := CleaningMinigame.new()
	_prepare(game, host, 0.3, 0.0)
	var state := {"done": false, "score": 0.0}
	game.finished.connect(
		func(score: float, _detail: String) -> void:
			state["done"] = true
			state["score"] = score
	)
	game.start()
	var board: Rect2 = game._board_rect()
	var cell := board.size / Vector2(CleaningMinigame.COLS, CleaningMinigame.ROWS)
	for _pass in 4:
		for y in CleaningMinigame.ROWS:
			for x in CleaningMinigame.COLS:
				var index := y * CleaningMinigame.COLS + x
				if game._fragile[index]:
					continue
				game._scrub(board.position + Vector2((x + 0.5) * cell.x, (y + 0.5) * cell.y))
	results["cleaning"] = state
	game.queue_free()
	await process_frame


func _prepare(game: RepairMinigame, host: Control, difficulty: float, bonus: float) -> void:
	game.custom_minimum_size = Vector2(880, 470)
	host.add_child(game)
	game.size = Vector2(880, 470)
	game.setup(difficulty, bonus)
