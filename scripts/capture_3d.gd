extends SceneTree

## Herramienta de desarrollo: captura el prototipo 3D PS1.
## Uso: godot --path . -s scripts/capture_3d.gd


func _initialize() -> void:
	var packed := load("res://scenes/3d/prototype.tscn") as PackedScene
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	await _wait_frames(30)
	_save("res://screenshots/3d_prototype.png")
	root.remove_child(scene)
	scene.queue_free()
	await _wait_frames(3)
	quit()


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
