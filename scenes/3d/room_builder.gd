class_name RoomBuilder
extends RefCounted

## Construye la habitación del taller: paredes, puerta, ventana con lluvia,
## estanterías, tuberías y decoración de fondo.

const RAIN_SHADER := preload("res://scenes/3d/shaders/rain_window.gdshader")


static func build_environment(parent: Node3D) -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "WorkEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.004, 0.006, 0.005)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.20, 0.22, 0.20)
	environment.ambient_light_energy = 0.56
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.02
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.03, 0.042, 0.036)
	environment.fog_light_energy = 0.45
	environment.fog_density = 0.026
	environment.fog_aerial_perspective = 0.3
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.0
	environment.adjustment_contrast = 1.06
	environment.adjustment_saturation = 0.80
	world_environment.environment = environment
	parent.add_child(world_environment)


static func build(parent: Node3D) -> void:
	_room(parent)
	_door(parent)
	_window(parent)
	_wall_shelf(parent)
	_pipes(parent)
	_decor(parent)


static func _room(parent: Node3D) -> void:
	var plaster := ProcTextures.make_material(
		"plaster", 3, Color(0.52, 0.50, 0.43), Vector2(2.2, 1.5)
	)
	var plaster_dark := ProcTextures.make_material(
		"plaster", 5, Color(0.34, 0.34, 0.29), Vector2(1.8, 1.2)
	)
	var tile := ProcTextures.make_material("tile", 7, Color(0.48, 0.54, 0.46), Vector2(5, 4))
	var concrete := ProcTextures.make_material(
		"concrete", 11, Color(0.40, 0.40, 0.36), Vector2(2, 2)
	)
	PropKit.plane(parent, Vector2(5.4, 5.0), Vector3(0.0, 0.001, -0.4), tile)
	PropKit.box(parent, Vector3(5.4, 0.12, 5.0), Vector3(0.0, 2.72, -0.4), concrete)
	PropKit.box(parent, Vector3(5.4, 2.7, 0.12), Vector3(0.0, 1.35, -2.42), plaster)
	PropKit.box(parent, Vector3(0.12, 2.7, 5.0), Vector3(-2.66, 1.35, -0.4), plaster_dark)
	PropKit.box(parent, Vector3(0.12, 2.7, 5.0), Vector3(2.66, 1.35, -0.4), plaster)
	PropKit.box(parent, Vector3(5.4, 2.7, 0.12), Vector3(0.0, 1.35, 2.1), plaster_dark)
	PropKit.box(parent, Vector3(5.4, 0.12, 0.04), Vector3(0.0, 0.08, -2.34), concrete)
	PropKit.box(parent, Vector3(0.04, 0.12, 5.0), Vector3(-2.58, 0.08, -0.4), concrete)
	PropKit.box(parent, Vector3(0.04, 0.12, 5.0), Vector3(2.58, 0.08, -0.4), concrete)
	var skirt := ProcTextures.make_material("wood", 13, Color(0.28, 0.21, 0.15))
	PropKit.box(parent, Vector3(5.2, 0.16, 0.04), Vector3(0.0, 0.16, -2.35), skirt)


static func _door(parent: Node3D) -> void:
	var door := Node3D.new()
	door.name = "ExitDoor"
	door.position = Vector3(1.62, 0.0, -2.35)
	parent.add_child(door)
	var frame := ProcTextures.make_material("metal", 17, Color(0.22, 0.23, 0.20))
	var door_mat := ProcTextures.make_material("wood", 19, Color(0.22, 0.17, 0.12))
	var panel := ProcTextures.make_material("metal", 23, Color(0.30, 0.31, 0.27))
	PropKit.box(door, Vector3(1.02, 2.35, 0.06), Vector3(0.0, 1.17, 0.03), frame)
	PropKit.box(door, Vector3(0.9, 2.25, 0.09), Vector3(0.0, 1.12, 0.06), door_mat)
	PropKit.box(door, Vector3(0.78, 0.82, 0.02), Vector3(0.0, 1.68, 0.115), panel)
	PropKit.box(door, Vector3(0.78, 0.52, 0.02), Vector3(0.0, 0.58, 0.115), panel)
	PropKit.cylinder(door, 0.026, 0.1, Vector3(0.33, 1.05, 0.15), frame, Vector3(0, 0, 90), 6)
	PropKit.box(
		door,
		Vector3(0.55, 0.022, 0.012),
		Vector3(0.0, 1.2, 0.122),
		ProcTextures.make_material("rust", 27, Color(0.7, 0.45, 0.28))
	)
	var sign_mat := ProcTextures.make_color_material(
		Color(0.55, 0.04, 0.02), Color(1.0, 0.05, 0.01), 2.4, true
	)
	PropKit.box(door, Vector3(0.36, 0.12, 0.03), Vector3(0.0, 1.25, 0.15), sign_mat)
	PropKit.label(
		door,
		"SALIDA",
		Vector3(0.0, 1.25, 0.168),
		30,
		Color(1.0, 0.55, 0.42),
		Vector3.ZERO,
		0.0026,
		4
	)
	PropKit.label(
		door,
		"NO HAY SALIDA",
		Vector3(0.0, 0.9, 0.13),
		12,
		Color(0.42, 0.36, 0.28),
		Vector3.ZERO,
		0.0024
	)
	PropKit.box(
		door,
		Vector3(0.09, 0.02, 0.02),
		Vector3(-0.3, 0.98, 0.13),
		ProcTextures.make_material("rust", 31, Color(0.55, 0.4, 0.25))
	)


static func _window(parent: Node3D) -> void:
	var window := Node3D.new()
	window.name = "RainWindow"
	window.position = Vector3(-1.9, 1.03, -2.35)
	window.scale = Vector3(0.7, 0.7, 0.7)
	parent.add_child(window)
	var frame_mat := ProcTextures.make_material("metal", 33, Color(0.22, 0.22, 0.19))
	PropKit.box(window, Vector3(0.92, 0.78, 0.1), Vector3.ZERO, frame_mat)
	PropKit.box(
		window,
		Vector3(0.8, 0.66, 0.03),
		Vector3(0.0, 0.0, 0.02),
		ProcTextures.make_color_material(
			Color(0.035, 0.065, 0.11), Color(0.12, 0.24, 0.46), 1.6, true
		)
	)
	var rain_material := ShaderMaterial.new()
	rain_material.shader = RAIN_SHADER
	rain_material.set_shader_parameter("rain_color", Color(0.5, 0.66, 0.9))
	rain_material.set_shader_parameter("glow", 1.1)
	PropKit.quad(window, Vector2(0.78, 0.64), Vector3(0.0, 0.0, 0.042), rain_material)
	PropKit.box(window, Vector3(0.035, 0.66, 0.06), Vector3(0.0, 0.0, 0.055), frame_mat)
	PropKit.box(window, Vector3(0.8, 0.035, 0.06), Vector3(0.0, 0.0, 0.055), frame_mat)
	PropKit.box(window, Vector3(1.0, 0.06, 0.22), Vector3(0.0, -0.41, 0.07), frame_mat)
	PropKit.box(
		window,
		Vector3(0.9, 0.02, 0.18),
		Vector3(0.0, -0.44, 0.09),
		ProcTextures.make_material("concrete", 37, Color(0.45, 0.44, 0.4))
	)
	PropKit.label(
		window,
		"NO MIRES",
		Vector3(0.0, 0.29, 0.06),
		10,
		Color(0.20, 0.12, 0.10),
		Vector3.ZERO,
		0.0018
	)
	var drip_mat := ProcTextures.make_color_material(
		Color(0.26, 0.36, 0.46), Color(0.10, 0.16, 0.23), 0.7, true
	)
	for index in 6:
		var x := -0.32 + index * 0.13
		PropKit.box(
			window,
			Vector3(0.008, 0.05 + index * 0.01, 0.004),
			Vector3(x, 0.16 - index * 0.06, 0.048),
			drip_mat
		)


static func _wall_shelf(parent: Node3D) -> void:
	var shelf_mat := ProcTextures.make_material("wood", 41, Color(0.30, 0.24, 0.17))
	PropKit.box(parent, Vector3(1.3, 0.04, 0.24), Vector3(-1.85, 1.34, -2.28), shelf_mat)
	PropKit.box(parent, Vector3(0.04, 0.2, 0.2), Vector3(-2.44, 1.25, -2.28), shelf_mat)
	PropKit.box(parent, Vector3(0.04, 0.2, 0.2), Vector3(-1.26, 1.25, -2.28), shelf_mat)
	var plastic := ProcTextures.make_material("plastic", 43, Color(0.45, 0.42, 0.33))
	var plastic_dark := ProcTextures.make_material("plastic", 47, Color(0.2, 0.24, 0.2))
	for index in 4:
		var size := Vector3(0.14, 0.18 - index * 0.02, 0.14)
		PropKit.box(
			parent,
			size,
			Vector3(-2.15 + index * 0.22, 1.45 - index * 0.01, -2.26),
			plastic_dark if index % 2 == 0 else plastic
		)
	PropKit.cylinder(parent, 0.045, 0.16, Vector3(-1.08, 1.43, -2.26), plastic, Vector3.ZERO, 8)
	PropKit.box(
		parent,
		Vector3(0.22, 0.11, 0.1),
		Vector3(-1.48, 1.42, -2.25),
		ProcTextures.make_material("metal", 53, Color(0.4, 0.4, 0.36))
	)
	PropKit.box(
		parent,
		Vector3(0.12, 0.012, 0.02),
		Vector3(-1.48, 1.45, -2.19),
		ProcTextures.make_color_material(Color(0.03, 0.2, 0.05), Color(0.1, 0.7, 0.2), 1.4, true)
	)


static func _pipes(parent: Node3D) -> void:
	var pipe := ProcTextures.make_material("rust", 57, Color(0.38, 0.34, 0.28))
	PropKit.cylinder(parent, 0.045, 4.8, Vector3(-0.15, 2.5, -1.55), pipe, Vector3(0, 0, 90), 8)
	PropKit.cylinder(parent, 0.032, 2.5, Vector3(2.5, 1.35, -0.4), pipe, Vector3(90, 0, 0), 7)
	PropKit.cylinder(parent, 0.03, 1.2, Vector3(2.5, 2.2, -2.0), pipe, Vector3(0, 0, 70), 7)
	var cable_mat := ProcTextures.make_color_material(Color(0.015, 0.018, 0.015))
	(
		PropKit
		. cable(
			parent,
			PackedVector3Array(
				[
					Vector3(-2.3, 1.05, -2.33),
					Vector3(-1.4, 0.92, -2.3),
					Vector3(-0.7, 1.02, -2.31),
					Vector3(-0.55, 0.86, -1.55),
				]
			),
			0.012,
			cable_mat,
			6
		)
	)
	(
		PropKit
		. cable(
			parent,
			PackedVector3Array(
				[
					Vector3(1.4, 1.62, -2.3),
					Vector3(1.05, 1.35, -2.29),
					Vector3(0.9, 1.05, -2.2),
					Vector3(0.72, 0.88, -1.5),
				]
			),
			0.008,
			cable_mat,
			5
		)
	)


static func _decor(parent: Node3D) -> void:
	PropKit.label(
		parent,
		"AFRAID",
		Vector3(0.92, 1.2, -2.31),
		18,
		Color(0.48, 0.05, 0.035),
		Vector3.ZERO,
		0.0022,
		1
	)
	PropKit.label(
		parent,
		"NO SIGNAL",
		Vector3(0.62, 1.27, -2.31),
		20,
		Color(0.34, 0.06, 0.04),
		Vector3.ZERO,
		0.0024,
		1
	)
	var cork := ProcTextures.make_material("cork", 211, Color(0.65, 0.48, 0.34), Vector2(1.6, 1.0))
	PropKit.box(parent, Vector3(1.1, 0.62, 0.02), Vector3(0.55, 1.18, -2.33), cork)
	var tool_silhouette := ProcTextures.make_color_material(Color(0.12, 0.10, 0.08))
	for index in 5:
		PropKit.cylinder(
			parent,
			0.006,
			0.22,
			Vector3(0.2 + index * 0.15, 1.14 + (index % 2) * 0.08, -2.31),
			tool_silhouette,
			Vector3(0, 0, 8 - index * 4),
			5
		)
		PropKit.box(
			parent,
			Vector3(0.028, 0.012, 0.012),
			Vector3(0.2 + index * 0.15, 1.25 + (index % 2) * 0.08, -2.31),
			tool_silhouette
		)
	for index in 3:
		var note := PropKit.box(
			parent,
			Vector3(0.12, 0.14, 0.004),
			Vector3(0.22 + index * 0.28, 1.2, -2.31),
			ProcTextures.make_material("poster", 213 + index, Color(0.8, 0.78, 0.64)),
			Vector3(0, 0, -3 + index * 4)
		)
		note.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	PropKit.box(
		parent,
		Vector3(0.34, 0.4, 0.03),
		Vector3(1.13, 1.05, -2.34),
		ProcTextures.make_material("metal", 217, Color(0.28, 0.30, 0.26))
	)
	var tube_mat := ProcTextures.make_color_material(
		Color(0.45, 0.05, 0.03), Color(0.9, 0.06, 0.02), 1.5, true
	)
	PropKit.cylinder(parent, 0.018, 0.3, Vector3(1.13, 1.05, -2.32), tube_mat, Vector3(0, 0, 90), 6)
	var dead := ProcTextures.make_material("plastic", 229, Color(0.08, 0.09, 0.085))
	var dead_glass := ProcTextures.make_material(
		"crack", 231, Color(0.3, 0.34, 0.36), Vector2.ONE, Color(0.01, 0.02, 0.02), 0.2
	)
	for index in 3:
		PropKit.box(
			parent,
			Vector3(0.16, 0.018, 0.3),
			Vector3(-0.48 + index * 0.015, 0.838 + index * 0.02, -0.17 + index * 0.03),
			dead,
			Vector3(0, index * 14.0, 0)
		)
		PropKit.box(
			parent,
			Vector3(0.14, 0.002, 0.27),
			Vector3(-0.48 + index * 0.015, 0.848 + index * 0.02, -0.17 + index * 0.03),
			dead_glass,
			Vector3(0, index * 14.0, 0)
		)
	(
		PropKit
		. cable(
			parent,
			PackedVector3Array(
				[
					Vector3(0.66, 0.83, -0.2),
					Vector3(0.71, 0.72, -0.1),
					Vector3(0.7, 0.55, -0.02),
					Vector3(0.63, 0.4, -0.06),
				]
			),
			0.006,
			ProcTextures.make_color_material(Color(0.012, 0.015, 0.012)),
			5
		)
	)
