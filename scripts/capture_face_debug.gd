extends SceneTree

## Temporal: aísla una cara con luz neutra para revisar geometría y materiales.

var _face: ClientFace
var _camera: Camera3D


func _initialize() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.18, 0.18, 0.17)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.9, 0.9, 0.88)
	environment.ambient_light_energy = 0.8
	env.environment = environment
	world.add_child(env)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-28, 18, 0)
	light.light_energy = 1.2
	light.shadow_enabled = false
	world.add_child(light)
	_camera = Camera3D.new()
	_camera.fov = 28.0
	world.add_child(_camera)
	_camera.look_at_from_position(Vector3(0.0, 0.14, 0.62), Vector3(0.0, 0.14, 0.0), Vector3.UP)
	_camera.current = true

	_face = ClientFace.new()
	world.add_child(_face)
	_face.build(ClientLooks.for_client("teo"))
	await _wait_frames(10)
	_face.update(0.016, _camera.global_position)
	await _wait_frames(5)
	_save("res://screenshots/debug_face_neutral.png")

	var jaw := _face.get_node_or_null("Head/Jaw")
	var quad := _face.get_node_or_null("Head/FaceQuad")
	if jaw != null:
		jaw.visible = false
		await _wait_frames(4)
		_save("res://screenshots/debug_face_no_jaw.png")
		jaw.visible = true
	if quad != null:
		quad.visible = false
		await _wait_frames(4)
		_save("res://screenshots/debug_face_no_quad.png")
		quad.visible = true
	if jaw != null:
		jaw.visible = true
	_face.play_horror(5.0)
	for _i in 8:
		_face.update(0.2, _camera.global_position)
		await process_frame
	_save("res://screenshots/debug_face_horror.png")

	quit()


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
