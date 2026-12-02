extends SceneTree

## Herramienta de desarrollo: comprueba los sustos de reparación (foto,
## apagón y susurro) sin depender de la probabilidad.
## Uso: godot --headless --path . -s scripts/smoke_horror.gd


func _initialize() -> void:
	var packed := load("res://scenes/3d/prototype.tscn") as PackedScene
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	await _wait_frames(4)
	var bench := _find_bench(scene)
	if bench == null:
		_fail("No se encontró BenchWorld.")
		return
	var game: Node3D = bench.start_minigame("heat_pry", 0.5, 0.2, {"fault_id": "screen"})
	if game == null:
		_fail("No se pudo iniciar el minijuego.")
		return
	await _wait_frames(5)
	bench.call("_play_horror_event", "photo")
	await _wait_frames(12)
	bench.call("_play_horror_event", "blackout")
	await _wait_seconds(1.5)
	bench.call("_play_horror_event", "whisper")
	await _wait_frames(12)
	print("HORROR_OK")
	bench.stop_minigame()
	root.remove_child(scene)
	scene.queue_free()
	await _wait_frames(2)
	quit()


func _find_bench(node: Node) -> BenchWorld:
	if node is BenchWorld:
		return node as BenchWorld
	for child in node.get_children():
		var found := _find_bench(child)
		if found != null:
			return found
	return null


func _wait_frames(count: int) -> void:
	for _i in count:
		await process_frame


func _wait_seconds(seconds: float) -> void:
	await create_timer(seconds).timeout


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
