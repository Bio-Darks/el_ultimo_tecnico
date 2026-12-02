extends SceneTree

## Herramienta de desarrollo: arranca los minijuegos 3D con precisión extra
## y comprueba que cada avería construye su módulo contextual.
## Uso: godot --headless --path . -s scripts/smoke_minigames_3d.gd

const MODIFIERS := {
	"precision": 0.18,
	"route_name": "Ruta de prueba",
	"complication_name": "Causa de prueba",
}

const SCENARIOS := [
	{"id": "heat_pry", "fault": "screen", "target": "screen"},
	{"id": "screws_connector", "fault": "battery", "target": "battery"},
	{"id": "screws_connector", "fault": "port", "target": "charging_port"},
	{"id": "screws_connector", "fault": "camera", "target": "camera"},
	{"id": "screws_connector", "fault": "button", "target": "button"},
	{"id": "screws_connector", "fault": "speaker", "target": "speaker"},
	{"id": "cleaning", "fault": "oxidation", "target": "board"},
	{"id": "solder_joint", "fault": "solder", "target": "board"},
]


func _initialize() -> void:
	var packed := load("res://scenes/3d/prototype.tscn") as PackedScene
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	await _wait_frames(4)
	var bench := _find_bench(scene)
	if bench == null:
		_fail("No se encontró BenchWorld.")
		return
	var results := {}
	for scenario in SCENARIOS:
		var minigame_id := str(scenario["id"])
		var modifiers := MODIFIERS.duplicate(true)
		modifiers["fault_id"] = str(scenario["fault"])
		modifiers["target"] = str(scenario["target"])
		var game: Node3D = bench.start_minigame(minigame_id, 0.72, 0.2, modifiers)
		await _wait_frames(6)
		if game == null or not game.has_method("get_status"):
			_fail("El minijuego %s (%s) no arrancó." % [minigame_id, modifiers["target"]])
			return
		var status: Dictionary = game.get_status()
		if not status.has("timer") or not status.has("progress"):
			_fail("El minijuego %s (%s) no publica estado." % [minigame_id, modifiers["target"]])
			return
		results["%s_%s" % [minigame_id, modifiers["target"]]] = status.get("target", minigame_id)
		bench.stop_minigame()
		await _wait_frames(3)
	print("MINIGAMES_3D_OK=%s" % JSON.stringify(results))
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


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
