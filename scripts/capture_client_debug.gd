extends SceneTree

## Temporal: capturas de verificación de los clientes nuevos.

var _bench: BenchWorld
var _camera: Camera3D


func _initialize() -> void:
	var packed := load("res://scenes/3d/prototype.tscn") as PackedScene
	var scene := packed.instantiate()
	root.add_child(scene)
	await _wait_frames(30)
	for child in scene.get_children():
		if child is BenchWorld:
			_bench = child
			break
	if _bench == null:
		push_error("Sin BenchWorld")
		quit()
		return
	_bench.set_process(false)
	_camera = Camera3D.new()
	_camera.near = 0.008
	_bench.add_child(_camera)
	_camera.current = true

	for client_id in ["teo", "rival", "dramatico", "influencer"]:
		var model := _client(client_id)
		_bench.set_waiting_client(model)
		_bench.set_client_tension(0.0)
		var visual = _bench.client_shadow.get_node_or_null("ClientBody")
		if visual != null:
			var coat = visual.get("_coat_material")
			var pants = visual.get("_pants_material")
			print(
				(
					"%s coat=%s pants=%s"
					% [
						client_id,
						coat.get_shader_parameter("albedo_color"),
						pants.get_shader_parameter("albedo_color")
					]
				)
			)
			var tex: ImageTexture = coat.get_shader_parameter("albedo_texture")
			print("  tex pixel: ", tex.get_image().get_pixel(32, 32))
		await _wait_frames(20)
		_close_up()
		await _wait_frames(5)
		_save("res://screenshots/debug_%s_front.png" % client_id)
		_three_quarter()
		await _wait_frames(5)
		_save("res://screenshots/debug_%s_three_quarter.png" % client_id)
		_full_body()
		await _wait_frames(5)
		_save("res://screenshots/debug_%s_body.png" % client_id)

	_bench.set_waiting_client(_client("teo"))
	_bench.set_client_tension(0.0)
	await _wait_frames(15)
	_bench.play_client_horror(3.0)
	_close_up()
	await _wait_frames(18)
	_save("res://screenshots/debug_teo_horror.png")

	_bench.play_client_arrival(_client("rival"))
	_bench.set_client_tension(0.0)
	_walk_view()
	await _wait_frames(28)
	_save("res://screenshots/debug_rival_walk.png")
	await _wait_frames(35)
	_save("res://screenshots/debug_rival_walk2.png")
	await _wait_frames(80)
	_save("res://screenshots/debug_rival_waiting.png")

	quit()


func _client(client_id: String) -> ClientModel:
	var data: Dictionary = GameData.CLIENTS[client_id].duplicate(true)
	return ClientModel.new(data)


func _close_up() -> void:
	_camera.fov = 22.0
	_camera.look_at_from_position(
		Vector3(0.35, 1.58, -0.48), Vector3(0.35, 1.56, -1.35), Vector3.UP
	)


func _three_quarter() -> void:
	_camera.fov = 30.0
	_camera.look_at_from_position(
		Vector3(0.95, 1.58, -0.55), Vector3(0.35, 1.48, -1.35), Vector3.UP
	)


func _full_body() -> void:
	_camera.fov = 42.0
	_camera.look_at_from_position(Vector3(1.15, 1.35, 0.25), Vector3(0.35, 0.95, -1.35), Vector3.UP)


func _walk_view() -> void:
	_camera.fov = 46.0
	_camera.look_at_from_position(Vector3(1.55, 1.55, 0.30), Vector3(0.80, 1.15, -1.55), Vector3.UP)


func _wait_frames(count: int) -> void:
	for _i in count:
		await process_frame


func _save(path: String) -> void:
	var image := root.get_texture().get_image()
	var error := image.save_png(path)
	if error != OK:
		push_error("No se pudo guardar %s: %s" % [path, error_string(error)])
	else:
		print("Captura: %s" % path)
