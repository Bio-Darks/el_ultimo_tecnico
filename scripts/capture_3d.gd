extends SceneTree

## Herramienta de desarrollo: captura el taller y los minijuegos 3D.
## Uso: godot --path . -s scripts/capture_3d.gd


func _initialize() -> void:
	var packed := load("res://scenes/3d/prototype.tscn") as PackedScene
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	await _wait_frames(45)
	var bench := scene.get_node_or_null("BenchWorld") as BenchWorld
	if bench == null:
		for child in scene.get_children():
			if child is BenchWorld:
				bench = child
				break
	_save("res://screenshots/3d_prototype.png")
	if bench != null:
		bench.focus_phone(true)
		await _wait_frames(50)
		_save("res://screenshots/3d_phone_focus.png")
		var battery_fault := FaultModel.new(
			{"id": "battery", "part_id": "battery", "minigame": "screws_connector"}
		)
		bench.set_case(null, battery_fault)
		await _wait_frames(10)
		_save("res://screenshots/3d_phone_back.png")
		bench.set_case(null, null)
		bench.focus_crt(true)
		await _wait_frames(50)
		_save("res://screenshots/3d_crt_focus.png")
		await _capture_minigame(bench, "heat_pry", "res://screenshots/3d_minigame_heat.png")
		await _capture_minigame(
			bench, "screws_connector", "res://screenshots/3d_minigame_screws.png"
		)
		await _capture_minigame(
			bench,
			"screws_connector",
			"res://screenshots/3d_minigame_camera.png",
			{"fault_id": "camera", "target": "camera", "target_label": "Cámara"}
		)
		await _capture_minigame(bench, "cleaning", "res://screenshots/3d_minigame_cleaning.png")
		await _capture_minigame(bench, "solder_joint", "res://screenshots/3d_minigame_solder.png")
	root.remove_child(scene)
	scene.queue_free()
	await _wait_frames(3)
	quit()


func _capture_minigame(
	bench: BenchWorld, minigame_id: String, path: String, modifiers: Dictionary = {}
) -> void:
	var game: Node3D = bench.start_minigame(minigame_id, 0.45, 0.3, modifiers)
	await _wait_frames(55)
	if game != null and game.has_method("debug_preview"):
		game.call("debug_preview")
		await _wait_frames(8)
	print("%s status: %s" % [minigame_id, game.get_status()])
	_save(path)
	if minigame_id == "heat_pry":
		bench.call("_play_horror_event", "photo")
		await _wait_frames(8)
		_save("res://screenshots/3d_horror_photo.png")
	bench.stop_minigame()
	await _wait_frames(12)


func _wait_frames(count: int) -> void:
	for _i in count:
		await process_frame


func _save(path: String) -> void:
	var image := root.get_texture().get_image()
	var error := image.save_png(path)
	if error != OK:
		push_error("No se pudo guardar la captura %s: %s" % [path, error_string(error)])
	else:
		print("Captura guardada: %s" % path)
