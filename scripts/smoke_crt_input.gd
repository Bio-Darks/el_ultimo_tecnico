extends SceneTree

## Herramienta de desarrollo: comprueba que el ratón del mundo 3D llega al
## SubViewport del CRT. Simula un clic real sobre el botón CÓMO JUGAR.
## Uso: godot --headless --path . -s scripts/smoke_crt_input.gd

var _main: Node
var _session: Node


func _initialize() -> void:
	_session = root.get_node_or_null("GameSession")
	if _session == null:
		_fail("GameSession no está cargado.")
		return
	await _wait_frames(2)
	_session.save_service.delete_run()
	var packed := load("res://scenes/main.tscn") as PackedScene
	_main = packed.instantiate()
	root.add_child(_main)
	await _wait_frames(5)
	if not _main._crt_menu_active:
		_fail("El menú CRT no está activo.")
		return
	var button := _find_button(_main._crt_menu, "CÓMO JUGAR")
	if button == null:
		_fail("No se encontró el botón CÓMO JUGAR.")
		return
	if not _click_button(button):
		_fail("No se pudo proyectar el botón al mundo 3D.")
		return
	await _wait_frames(2)
	if not _main._crt_menu._help_panel.visible:
		_fail("El clic no abrió el panel de ayuda del CRT.")
		return
	var close_button := _find_button(_main._crt_menu._help_panel, "VOLVER AL TERMINAL")
	if close_button == null or not _click_button(close_button):
		_fail("No se pudo cerrar la ayuda del CRT.")
		return
	await _wait_frames(2)
	var start_button := _find_button(_main._crt_menu, "EMPEZAR LA SEMANA")
	if start_button == null or not _click_button(start_button):
		_fail("No se pudo pulsar EMPEZAR LA SEMANA.")
		return
	await _wait_frames(3)
	if _session.state == null or _main._crt_menu_active:
		_fail("El clic de inicio no arrancó la run.")
		return
	print("CRT_INPUT_OK")
	_session.save_service.delete_run()
	root.remove_child(_main)
	_main.queue_free()
	await _wait_frames(2)
	quit()


func _click_button(button: Button) -> bool:
	var crt: CrtDisplay = _main._bench.crt_display
	var viewport: SubViewport = crt.terminal_viewport
	var center := button.get_global_rect().get_center()
	var uv := center / Vector2(viewport.size)
	var local := Vector3(
		(uv.x - 0.5) * CrtDisplay.SCREEN_SIZE.x, (0.5 - uv.y) * CrtDisplay.SCREEN_SIZE.y, 0.0
	)
	var world := crt.screen_mesh.to_global(local)
	var camera: Camera3D = _main._camera
	var screen_position := camera.unproject_position(world)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = screen_position
	_main._unhandled_input(press)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = screen_position
	_main._unhandled_input(release)
	return true


func _find_button(node: Node, prefix: String) -> Button:
	if node == null:
		return null
	for child in node.get_children():
		if child is Button and (child as Button).text.begins_with(prefix):
			return child
		var found := _find_button(child, prefix)
		if found != null:
			return found
	return null


func _wait_frames(count: int) -> void:
	for _i in count:
		await process_frame


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
