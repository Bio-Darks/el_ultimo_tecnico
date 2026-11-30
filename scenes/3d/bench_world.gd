class_name BenchWorld
extends Node3D

var phone_screen: Node3D
var phone_back: Node3D
var back_cover: MeshInstance3D
var screws: Array[MeshInstance3D] = []
var battery: MeshInstance3D
var board: MeshInstance3D
var charging_port: MeshInstance3D
var target_screen: Node3D
var target_battery: Node3D
var target_port: Node3D
var target_board: Node3D

var _fluorescent: OmniLight3D
var _flicker_timer := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 20261129
	_build_environment()
	_build_room()
	_build_bench()
	_build_crt()
	_build_phone_screen()
	_build_phone_back()
	_build_tools()
	_build_lights()
	_build_decor()
	set_case(null, null)


func _process(delta: float) -> void:
	if _fluorescent == null:
		return
	_flicker_timer -= delta
	if _flicker_timer > 0.0:
		return
	_flicker_timer = _rng.randf_range(0.35, 2.8)
	if _rng.randf() < 0.22:
		_fluorescent.light_energy = _rng.randf_range(0.08, 0.45)
	else:
		_fluorescent.light_energy = _rng.randf_range(1.3, 1.8)


func set_case(_case_model: CaseModel, fault: FaultModel) -> void:
	var is_screen := fault != null and fault.part_id == "screen"
	phone_screen.visible = is_screen
	phone_back.visible = not is_screen
	target_screen.visible = is_screen
	target_battery.visible = fault != null and fault.id == "battery"
	target_port.visible = fault != null and fault.id == "port"
	target_board.visible = fault != null and fault.id == "oxidation"
	if fault != null and fault.id == "oxidation":
		back_cover.visible = false
		battery.visible = true
		board.visible = true
		charging_port.visible = true
		_set_screws_visible(false)
	elif fault != null and fault.id == "battery":
		back_cover.visible = true
		battery.visible = false
		board.visible = false
		charging_port.visible = true
		_set_screws_visible(true)
	elif fault != null and fault.id == "port":
		back_cover.visible = true
		battery.visible = false
		board.visible = false
		charging_port.visible = true
		_set_screws_visible(true)
	else:
		back_cover.visible = true
		battery.visible = false
		board.visible = false
		charging_port.visible = true
		_set_screws_visible(true)


func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.004, 0.005, 0.004)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.18, 0.22, 0.18)
	environment.ambient_light_energy = 1.15
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.055, 0.08, 0.06)
	environment.fog_light_energy = 0.45
	environment.fog_density = 0.032
	world_environment.environment = environment
	add_child(world_environment)


func _build_room() -> void:
	var plaster := ProcTextures.make_material("plaster", 3, Color(0.78, 0.74, 0.66), Vector2(2, 2))
	var tile := ProcTextures.make_material("tile", 7, Color(0.72, 0.76, 0.68), Vector2(5, 4))
	var concrete := ProcTextures.make_material("concrete", 11, Color(0.7, 0.7, 0.66), Vector2(2, 2))
	_plane(Vector2(5.0, 4.2), Vector3(0, 0.001, -0.7), tile)
	_box(Vector3(5.0, 0.1, 4.2), Vector3(0, 2.72, -0.7), plaster)
	_box(Vector3(5.0, 2.7, 0.12), Vector3(0, 1.35, -2.78), plaster)
	_box(Vector3(0.12, 2.7, 4.2), Vector3(-2.5, 1.35, -0.7), plaster)
	_box(Vector3(0.12, 2.7, 4.2), Vector3(2.5, 1.35, -0.7), plaster)
	_box(Vector3(5.0, 2.7, 0.12), Vector3(0, 1.35, 1.4), concrete)
	_box(Vector3(5.0, 0.12, 0.04), Vector3(0, 0.08, -2.7), concrete)
	_box(Vector3(0.04, 0.12, 4.2), Vector3(-2.43, 0.08, -0.7), concrete)
	_box(Vector3(0.04, 0.12, 4.2), Vector3(2.43, 0.08, -0.7), concrete)

	var door := Node3D.new()
	door.position = Vector3(1.55, 0.0, -2.7)
	add_child(door)
	_box(
		Vector3(1.0, 2.2, 0.08),
		Vector3(0, 1.1, 0.02),
		ProcTextures.make_color_material(Color(0.10, 0.12, 0.10)),
		door
	)
	_box(
		Vector3(0.86, 2.05, 0.03),
		Vector3(0, 1.02, 0.07),
		ProcTextures.make_material("metal", 5, Color(0.32, 0.34, 0.31)),
		door
	)
	_cylinder(
		0.04,
		0.15,
		Vector3(0.32, 1.0, 0.12),
		ProcTextures.make_color_material(Color(0.30, 0.24, 0.12)),
		Vector3(90, 0, 0),
		door
	)
	_label("SALIDA", Vector3(0, 2.35, 0.08), 44, Color(0.55, 0.08, 0.05), Vector3.ZERO, door, 0.008)

	var window := Node3D.new()
	window.position = Vector3(-2.43, 1.55, -0.7)
	window.rotation_degrees = Vector3(0, 90, 0)
	add_child(window)
	_box(
		Vector3(1.4, 1.0, 0.05),
		Vector3(0, 0, 0),
		ProcTextures.make_color_material(Color(0.02, 0.03, 0.05)),
		window
	)
	_box(
		Vector3(0.04, 1.0, 0.06),
		Vector3(0, 0, 0.03),
		ProcTextures.make_color_material(Color(0.12, 0.12, 0.10)),
		window
	)
	_box(
		Vector3(1.4, 0.04, 0.06),
		Vector3(0, 0, 0.03),
		ProcTextures.make_color_material(Color(0.12, 0.12, 0.10)),
		window
	)

	var pipe_mat := ProcTextures.make_material("metal", 13, Color(0.5, 0.5, 0.45))
	_cylinder(0.035, 4.6, Vector3(-0.2, 2.58, -1.2), pipe_mat, Vector3(0, 0, 90))
	_cylinder(0.025, 3.8, Vector3(2.44, 2.2, -0.8), pipe_mat, Vector3(90, 0, 0))


func _build_bench() -> void:
	var wood := ProcTextures.make_material("wood", 17, Color(0.7, 0.55, 0.42), Vector2(2, 1))
	var dark_wood := ProcTextures.make_material("wood", 19, Color(0.4, 0.32, 0.24), Vector2(1, 1))
	_box(Vector3(2.4, 0.09, 1.0), Vector3(0, 0.78, -0.55), wood)
	_box(Vector3(2.4, 0.08, 0.05), Vector3(0, 0.74, -0.06), dark_wood)
	_box(Vector3(0.1, 0.74, 0.9), Vector3(-1.14, 0.39, -0.55), dark_wood)
	_box(Vector3(0.1, 0.74, 0.9), Vector3(1.14, 0.39, -0.55), dark_wood)
	_box(Vector3(2.4, 0.45, 0.05), Vector3(0, 1.0, -1.05), dark_wood)
	_box(Vector3(2.4, 0.06, 0.35), Vector3(0, 1.45, -1.05), dark_wood)
	_box(
		Vector3(2.3, 0.04, 0.04),
		Vector3(0, 1.58, -0.86),
		ProcTextures.make_material("metal", 23, Color(0.5, 0.5, 0.45))
	)
	for i in 4:
		_box(
			Vector3(0.12, 0.09, 0.14),
			Vector3(-0.85 + i * 0.42, 1.52, -1.05),
			ProcTextures.make_material("plastic", 113 + i, Color(0.35, 0.38, 0.34))
		)
	var mat := ProcTextures.make_material("metal", 29, Color(0.42, 0.55, 0.44), Vector2(2, 1))
	_box(Vector3(0.62, 0.006, 0.44), Vector3(0, 0.828, -0.32), mat)
	_box(
		Vector3(0.28, 0.035, 0.18),
		Vector3(0.48, 0.84, -0.67),
		ProcTextures.make_material("metal", 31, Color(0.45, 0.48, 0.42))
	)
	var cable_mat := ProcTextures.make_color_material(Color(0.015, 0.018, 0.015))
	for i in 3:
		_cylinder(0.008, 0.55, Vector3(-0.2 + i * 0.08, 0.79, -0.72), cable_mat, Vector3(0, 0, 70))


func _build_crt() -> void:
	var crt := Node3D.new()
	crt.position = Vector3(-0.92, 1.0, -0.78)
	crt.rotation_degrees = Vector3(0, 22, 0)
	crt.scale = Vector3(0.82, 0.82, 0.82)
	add_child(crt)
	var plastic := ProcTextures.make_material("plastic", 37, Color(0.55, 0.56, 0.5))
	_box(Vector3(0.5, 0.4, 0.4), Vector3.ZERO, plastic, crt)
	_box(
		Vector3(0.44, 0.34, 0.02),
		Vector3(0, 0.01, 0.205),
		ProcTextures.make_material("plastic", 41, Color(0.3, 0.31, 0.27)),
		crt
	)
	var screen := _box(
		Vector3(0.36, 0.27, 0.012),
		Vector3(0, 0.015, 0.215),
		ProcTextures.make_material(
			"crt", 43, Color(0.5, 1.0, 0.55), Vector2.ONE, Color(0.1, 0.8, 0.25), 2.2
		),
		crt
	)
	screen.material_override = ProcTextures.make_material(
		"crt", 43, Color(0.45, 0.9, 0.5), Vector2.ONE, Color(0.08, 0.65, 0.2), 1.5
	)
	_label(
		"NO SIGNAL", Vector3(0, 0.055, 0.226), 18, Color(0.35, 1.0, 0.45), Vector3.ZERO, crt, 0.0022
	)
	_label(
		"TALLER 07", Vector3(0, -0.065, 0.226), 12, Color(0.2, 0.6, 0.28), Vector3.ZERO, crt, 0.0022
	)
	for i in 2:
		_cylinder(
			0.025,
			0.03,
			Vector3(-0.18 + i * 0.09, -0.16, 0.215),
			ProcTextures.make_color_material(Color(0.10, 0.10, 0.08)),
			Vector3(90, 0, 0),
			crt
		)
	var crt_light := OmniLight3D.new()
	crt_light.position = Vector3(-0.68, 1.08, -0.5)
	crt_light.light_color = Color(0.25, 1.0, 0.4)
	crt_light.light_energy = 0.45
	crt_light.omni_range = 1.3
	crt_light.shadow_enabled = false
	add_child(crt_light)


func _build_phone_screen() -> void:
	phone_screen = Node3D.new()
	phone_screen.position = Vector3(0, 0.833, -0.32)
	add_child(phone_screen)
	var body := ProcTextures.make_material("metal", 47, Color(0.75, 0.78, 0.72))
	var glass := ProcTextures.make_material(
		"screen", 53, Color(0.80, 0.90, 1.0), Vector2.ONE, Color(0.05, 0.15, 0.25), 0.5
	)
	_box(Vector3(0.145, 0.018, 0.28), Vector3.ZERO, body, phone_screen)
	_box(Vector3(0.125, 0.003, 0.235), Vector3(0, 0.0105, 0), glass, phone_screen)
	_box(
		Vector3(0.018, 0.004, 0.018),
		Vector3(0, 0.012, -0.105),
		ProcTextures.make_color_material(Color(0.02, 0.02, 0.02)),
		phone_screen
	)
	_cylinder(
		0.012,
		0.004,
		Vector3(0, 0.012, 0.12),
		ProcTextures.make_color_material(Color(0.08, 0.08, 0.07)),
		Vector3.ZERO,
		phone_screen
	)
	target_screen = Node3D.new()
	target_screen.position = Vector3(0, 0.016, 0)
	phone_screen.add_child(target_screen)
	var red := ProcTextures.make_color_material(
		Color(0.8, 0.05, 0.02), Color(1.0, 0.05, 0.01), 1.4, true
	)
	_box(Vector3(0.135, 0.002, 0.006), Vector3(0, 0, -0.122), red, target_screen)
	_box(Vector3(0.135, 0.002, 0.006), Vector3(0, 0, 0.122), red, target_screen)
	_box(Vector3(0.006, 0.002, 0.25), Vector3(-0.067, 0, 0), red, target_screen)
	_box(Vector3(0.006, 0.002, 0.25), Vector3(0.067, 0, 0), red, target_screen)
	target_screen.visible = false


func _build_phone_back() -> void:
	phone_back = Node3D.new()
	phone_back.position = Vector3(0, 0.833, -0.32)
	add_child(phone_back)
	var body := ProcTextures.make_material("metal", 59, Color(0.62, 0.66, 0.60))
	var cover_mat := ProcTextures.make_material("metal", 61, Color(0.72, 0.75, 0.68))
	var metal := ProcTextures.make_material("metal", 67, Color(0.8, 0.8, 0.74))
	_box(Vector3(0.145, 0.018, 0.28), Vector3.ZERO, body, phone_back)
	back_cover = _box(Vector3(0.132, 0.004, 0.255), Vector3(0, 0.011, 0), cover_mat, phone_back)
	_box(Vector3(0.04, 0.012, 0.05), Vector3(-0.035, 0.019, -0.09), metal, phone_back)
	_box(
		Vector3(0.015, 0.004, 0.015),
		Vector3(0.035, 0.019, -0.095),
		ProcTextures.make_color_material(Color(0.01, 0.01, 0.01)),
		phone_back
	)
	charging_port = _box(
		Vector3(0.035, 0.006, 0.012),
		Vector3(0, 0.012, 0.137),
		ProcTextures.make_color_material(Color(0.02, 0.02, 0.02)),
		phone_back
	)
	var screw_positions := [
		Vector3(-0.052, 0.014, -0.108),
		Vector3(0.052, 0.014, -0.108),
		Vector3(-0.052, 0.014, 0.108),
		Vector3(0.052, 0.014, 0.108),
	]
	for position in screw_positions:
		var screw := _cylinder(0.006, 0.004, position, metal, Vector3.ZERO, phone_back, 6)
		screws.append(screw)
	battery = _box(
		Vector3(0.085, 0.007, 0.115),
		Vector3(0, 0.007, 0.02),
		ProcTextures.make_material("plastic", 71, Color(0.4, 0.42, 0.38)),
		phone_back
	)
	battery.visible = false
	board = _box(
		Vector3(0.12, 0.002, 0.22),
		Vector3(0, 0.004, 0),
		ProcTextures.make_material(
			"board", 73, Color(0.8, 1.0, 0.8), Vector2.ONE, Color(0.03, 0.25, 0.05), 0.4
		),
		phone_back
	)
	board.visible = false
	target_battery = _target_box(Vector3(0.095, 0.012, 0.13), Vector3(0, 0.028, 0.02), phone_back)
	target_port = _target_box(Vector3(0.05, 0.012, 0.02), Vector3(0, 0.028, 0.13), phone_back)
	target_board = _target_box(Vector3(0.13, 0.012, 0.23), Vector3(0, 0.024, 0), phone_back)
	target_battery.visible = false
	target_port.visible = false
	target_board.visible = false
	phone_back.visible = false


func _set_screws_visible(value: bool) -> void:
	for screw in screws:
		screw.visible = value


func _target_box(size: Vector3, position: Vector3, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.position = position
	parent.add_child(root)
	var red := ProcTextures.make_color_material(
		Color(0.8, 0.05, 0.02), Color(1.0, 0.05, 0.01), 1.4, true
	)
	_box(Vector3(size.x, 0.002, 0.004), Vector3(0, 0, -size.z * 0.5), red, root)
	_box(Vector3(size.x, 0.002, 0.004), Vector3(0, 0, size.z * 0.5), red, root)
	_box(Vector3(0.004, 0.002, size.z), Vector3(-size.x * 0.5, 0, 0), red, root)
	_box(Vector3(0.004, 0.002, size.z), Vector3(size.x * 0.5, 0, 0), red, root)
	return root


func _build_tools() -> void:
	var metal := ProcTextures.make_material("metal", 79, Color(0.7, 0.72, 0.66))
	var dark := ProcTextures.make_material("plastic", 83, Color(0.3, 0.3, 0.28))
	var rust := ProcTextures.make_material("metal", 89, Color(0.55, 0.32, 0.18))

	var heat_gun := Node3D.new()
	heat_gun.position = Vector3(0.54, 0.86, -0.6)
	heat_gun.rotation_degrees = Vector3(0, -25, 0)
	add_child(heat_gun)
	_box(Vector3(0.14, 0.055, 0.06), Vector3.ZERO, rust, heat_gun)
	_box(Vector3(0.035, 0.11, 0.035), Vector3(-0.03, -0.07, 0), dark, heat_gun)
	_cylinder(0.018, 0.08, Vector3(0.09, 0, 0), metal, Vector3(0, 0, 90), heat_gun)
	_cylinder(
		0.012,
		0.02,
		Vector3(0.13, 0, 0),
		ProcTextures.make_color_material(Color(0.6, 0.2, 0.05), Color(1.0, 0.2, 0.02), 1.0, true),
		Vector3(0, 0, 90),
		heat_gun
	)

	var screwdriver := Node3D.new()
	screwdriver.position = Vector3(0.38, 0.845, -0.17)
	screwdriver.rotation_degrees = Vector3(0, 15, 90)
	add_child(screwdriver)
	_cylinder(0.02, 0.09, Vector3.ZERO, dark, Vector3.ZERO, screwdriver)
	_cylinder(0.004, 0.12, Vector3(0, 0.1, 0), metal, Vector3.ZERO, screwdriver)

	var brush := Node3D.new()
	brush.position = Vector3(0.7, 0.845, -0.2)
	brush.rotation_degrees = Vector3(0, 35, 90)
	add_child(brush)
	_cylinder(0.012, 0.1, Vector3.ZERO, dark, Vector3.ZERO, brush)
	_box(
		Vector3(0.04, 0.02, 0.02),
		Vector3(0, 0.06, 0),
		ProcTextures.make_color_material(Color(0.45, 0.35, 0.2)),
		brush
	)

	var multimeter := Node3D.new()
	multimeter.position = Vector3(0.66, 0.855, -0.58)
	multimeter.rotation_degrees = Vector3(0, -10, 0)
	add_child(multimeter)
	_box(Vector3(0.11, 0.035, 0.16), Vector3.ZERO, dark, multimeter)
	_box(
		Vector3(0.07, 0.002, 0.06),
		Vector3(0, 0.019, -0.02),
		ProcTextures.make_color_material(Color(0.02, 0.12, 0.04), Color(0.1, 0.8, 0.25), 1.0, true),
		multimeter
	)


func _build_lights() -> void:
	var tube := _box(
		Vector3(1.1, 0.035, 0.08),
		Vector3(0, 2.56, -0.7),
		ProcTextures.make_color_material(Color(0.75, 0.9, 0.7), Color(0.8, 1.0, 0.75), 2.0, true)
	)
	tube.rotation_degrees = Vector3(0, 0, 0)
	_fluorescent = OmniLight3D.new()
	_fluorescent.position = Vector3(0, 2.25, -0.7)
	_fluorescent.light_color = Color(0.72, 0.88, 0.7)
	_fluorescent.light_energy = 2.2
	_fluorescent.omni_range = 6.0
	_fluorescent.shadow_enabled = true
	_fluorescent.shadow_bias = 0.08
	add_child(_fluorescent)

	var door_light := OmniLight3D.new()
	door_light.position = Vector3(1.4, 2.15, -2.2)
	door_light.light_color = Color(0.9, 0.08, 0.04)
	door_light.light_energy = 0.65
	door_light.omni_range = 2.2
	door_light.shadow_enabled = false
	add_child(door_light)

	var window_light := OmniLight3D.new()
	window_light.position = Vector3(-2.2, 1.6, -0.7)
	window_light.light_color = Color(0.05, 0.12, 0.2)
	window_light.light_energy = 0.75
	window_light.omni_range = 2.5
	window_light.shadow_enabled = false
	add_child(window_light)
	_build_lamp()


func _build_lamp() -> void:
	var metal := ProcTextures.make_material("metal", 107, Color(0.55, 0.52, 0.42))
	var shade_mat := ProcTextures.make_material("metal", 109, Color(0.38, 0.35, 0.28))
	_cylinder(0.09, 0.04, Vector3(0.58, 0.81, -0.72), metal)
	_cylinder(0.015, 0.8, Vector3(0.58, 1.2, -0.72), metal)
	var shade := MeshInstance3D.new()
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.035
	shade_mesh.bottom_radius = 0.16
	shade_mesh.height = 0.16
	shade_mesh.radial_segments = 10
	shade_mesh.rings = 1
	shade.mesh = shade_mesh
	shade.material_override = shade_mat
	shade.position = Vector3(0.58, 1.58, -0.52)
	add_child(shade)
	_cylinder(
		0.025,
		0.05,
		Vector3(0.58, 1.5, -0.52),
		ProcTextures.make_color_material(Color(1.0, 0.8, 0.5), Color(1.0, 0.65, 0.3), 3.0, true)
	)
	var lamp_light := SpotLight3D.new()
	lamp_light.position = Vector3(0.58, 1.5, -0.52)
	lamp_light.light_color = Color(1.0, 0.86, 0.66)
	lamp_light.light_energy = 4.0
	lamp_light.spot_range = 3.0
	lamp_light.spot_angle = 38.0
	lamp_light.shadow_enabled = true
	lamp_light.shadow_bias = 0.06
	add_child(lamp_light)
	lamp_light.look_at(Vector3(0, 0.84, -0.32), Vector3.UP)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 1.7, 0.7)
	fill.light_color = Color(0.18, 0.28, 0.22)
	fill.light_energy = 0.6
	fill.omni_range = 5.0
	fill.shadow_enabled = false
	add_child(fill)
	var room_fill := OmniLight3D.new()
	room_fill.position = Vector3(0, 2.25, -1.5)
	room_fill.light_color = Color(0.22, 0.34, 0.25)
	room_fill.light_energy = 0.75
	room_fill.omni_range = 5.5
	room_fill.shadow_enabled = false
	add_child(room_fill)


func _build_decor() -> void:
	var poster_mat := ProcTextures.make_material("poster", 97, Color(0.8, 0.8, 0.7))
	_plane(Vector2(0.55, 0.7), Vector3(-1.3, 1.75, -2.71), poster_mat, self, Vector3(90, 0, 0))
	_label(
		"AFRAID", Vector3(0.8, 1.95, -2.71), 64, Color(0.55, 0.06, 0.04), Vector3.ZERO, self, 0.01
	)
	_label(
		"REPARA O MUERE",
		Vector3(-1.3, 1.77, -2.7),
		22,
		Color(0.65, 0.58, 0.45),
		Vector3.ZERO,
		self,
		0.004
	)
	_label(
		"NO SIGNAL",
		Vector3(2.42, 1.8, -0.6),
		40,
		Color(0.5, 0.08, 0.05),
		Vector3(0, -90, 0),
		self,
		0.008
	)

	var shelf_mat := ProcTextures.make_material("metal", 101, Color(0.55, 0.55, 0.5))
	for i in 3:
		_box(Vector3(0.7, 0.03, 0.25), Vector3(-1.9, 0.55 + i * 0.55, -2.55), shelf_mat)
		for j in 3:
			_box(
				Vector3(0.12, 0.08, 0.18),
				Vector3(-2.1 + j * 0.18, 0.62 + i * 0.55, -2.55),
				ProcTextures.make_material("plastic", 103 + i * 3 + j, Color(0.3, 0.32, 0.3))
			)

	var cable := ProcTextures.make_color_material(Color(0.012, 0.014, 0.012))
	for i in 4:
		_cylinder(0.006, 0.7, Vector3(-0.4 + i * 0.06, 0.8, -0.7), cable, Vector3(0, 0, 65 + i * 8))


func _box(
	size: Vector3,
	position: Vector3,
	material: Material,
	parent: Node3D = null,
	rotation: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation_degrees = rotation
	(parent if parent != null else self).add_child(instance)
	return instance


func _plane(
	size: Vector2,
	position: Vector3,
	material: Material,
	parent: Node3D = null,
	rotation: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation_degrees = rotation
	(parent if parent != null else self).add_child(instance)
	return instance


func _cylinder(
	radius: float,
	height: float,
	position: Vector3,
	material: Material,
	rotation: Vector3 = Vector3.ZERO,
	parent: Node3D = null,
	sides: int = 8
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation_degrees = rotation
	(parent if parent != null else self).add_child(instance)
	return instance


func _label(
	text: String,
	position: Vector3,
	font_size: int,
	color: Color,
	rotation: Vector3,
	parent: Node3D,
	pixel_size: float = 0.006
) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = font_size
	label.pixel_size = pixel_size
	label.modulate = color
	label.outline_size = 0
	label.position = position
	label.rotation_degrees = rotation
	label.no_depth_test = false
	parent.add_child(label)
	return label
