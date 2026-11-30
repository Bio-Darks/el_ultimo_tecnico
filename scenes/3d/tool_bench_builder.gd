class_name ToolBenchBuilder
extends RefCounted

## Construye el banco de trabajo, las herramientas y la lámpara de trabajo.
## Mantenerlo separado deja BenchWorld centrado en estado, cámara y minijuegos.


static func build(parent: Node3D) -> void:
	_bench(parent)
	_tools(parent)


static func _bench(parent: Node3D) -> void:
	var wood := ProcTextures.make_material("wood", 61, Color(0.32, 0.25, 0.18), Vector2(2.4, 1.2))
	var dark_wood := ProcTextures.make_material(
		"wood", 67, Color(0.24, 0.17, 0.12), Vector2(1.2, 1.0)
	)
	var metal := ProcTextures.make_material("metal", 71, Color(0.38, 0.40, 0.35))
	PropKit.box(parent, Vector3(2.95, 0.07, 1.55), Vector3(0.0, 0.785, -0.78), wood)
	PropKit.box(parent, Vector3(2.95, 0.05, 0.05), Vector3(0.0, 0.79, -0.01), dark_wood)
	for x in [-1.38, 1.38]:
		for z in [-1.46, -0.08]:
			PropKit.box(parent, Vector3(0.09, 0.78, 0.09), Vector3(x, 0.39, z), dark_wood)
	PropKit.box(parent, Vector3(0.55, 0.5, 0.62), Vector3(1.16, 0.5, -0.9), dark_wood)
	for index in 3:
		PropKit.box(
			parent, Vector3(0.5, 0.13, 0.02), Vector3(1.16, 0.33 + index * 0.16, -0.58), wood
		)
		PropKit.box(
			parent, Vector3(0.1, 0.018, 0.02), Vector3(1.16, 0.33 + index * 0.16, -0.56), metal
		)
	PropKit.box(parent, Vector3(2.7, 0.05, 0.4), Vector3(0.0, 0.84, -1.38), wood)
	PropKit.box(parent, Vector3(2.7, 0.04, 0.04), Vector3(0.0, 0.92, -1.57), dark_wood)
	PropKit.box(parent, Vector3(2.7, 0.03, 0.34), Vector3(0.0, 0.93, -1.42), dark_wood)

	var mat := ProcTextures.make_material("mat", 73, Color(0.24, 0.31, 0.33), Vector2(1.4, 0.9))
	PropKit.box(parent, Vector3(1.12, 0.007, 0.7), Vector3(0.0, 0.823, -0.66), mat)
	PropKit.box(
		parent,
		Vector3(1.14, 0.005, 0.02),
		Vector3(0.0, 0.826, -0.31),
		ProcTextures.make_color_material(Color(0.12, 0.10, 0.07))
	)
	PropKit.label(
		parent,
		"ESTACION 07",
		Vector3(0.0, 0.829, -0.99),
		13,
		Color(0.16, 0.26, 0.21),
		Vector3(-90, 0, 0),
		0.0018
	)
	# Regla y piezas sueltas: vida de banco.
	PropKit.box(
		parent,
		Vector3(0.28, 0.002, 0.016),
		Vector3(-0.42, 0.829, -0.86),
		ProcTextures.make_color_material(Color(0.16, 0.16, 0.13))
	)
	for index in 7:
		PropKit.box(
			parent,
			Vector3(0.002, 0.001, 0.008),
			Vector3(-0.54 + index * 0.04, 0.831, -0.86),
			ProcTextures.make_color_material(Color(0.10, 0.10, 0.08))
		)
	(
		PropKit
		. cable(
			parent,
			PackedVector3Array(
				[
					Vector3(-0.15, 0.83, -0.25),
					Vector3(-0.32, 0.832, -0.16),
					Vector3(-0.1, 0.832, -0.12),
					Vector3(0.05, 0.83, -0.22),
				]
			),
			0.005,
			ProcTextures.make_color_material(Color(0.01, 0.014, 0.012)),
			5
		)
	)
	var work_order := Node3D.new()
	work_order.position = Vector3(0.34, 0.832, -0.28)
	work_order.rotation_degrees = Vector3(0, 12, 0)
	parent.add_child(work_order)
	PropKit.box(
		work_order,
		Vector3(0.17, 0.003, 0.11),
		Vector3.ZERO,
		ProcTextures.make_color_material(Color(0.20, 0.19, 0.16))
	)
	var ink := ProcTextures.make_color_material(Color(0.055, 0.06, 0.05))
	for index in 3:
		PropKit.box(
			work_order,
			Vector3(0.1 - index * 0.012, 0.001, 0.002),
			Vector3(-0.015, 0.002, -0.03 + index * 0.02),
			ink
		)
	PropKit.box(
		work_order,
		Vector3(0.032, 0.001, 0.028),
		Vector3(0.05, 0.002, 0.022),
		ProcTextures.make_color_material(Color(0.4, 0.035, 0.025), Color(0.7, 0.03, 0.015), 0.5)
	)


static func _tools(parent: Node3D) -> void:
	var metal := ProcTextures.make_material("metal", 171, Color(0.66, 0.68, 0.6))
	var dark := ProcTextures.make_material("plastic", 173, Color(0.10, 0.11, 0.10))
	var plastic := ProcTextures.make_material("plastic", 179, Color(0.30, 0.32, 0.27))
	var copper := ProcTextures.make_material("rust", 181, Color(0.30, 0.21, 0.13))
	var red := ProcTextures.make_material("plastic", 191, Color(0.45, 0.12, 0.08))
	_solder_station(parent, metal, dark, plastic, copper)
	_multimeter(parent, metal, dark, plastic)
	_screwdriver_cup(parent, metal, plastic, red, copper)
	_heat_gun(parent, metal, dark, copper)
	_spool(parent, metal, copper)
	_mug(parent, metal, plastic)

	var spudger := Node3D.new()
	spudger.position = Vector3(0.34, 0.835, -0.56)
	spudger.rotation_degrees = Vector3(0, 28, 0)
	parent.add_child(spudger)
	var spudger_plastic := ProcTextures.make_color_material(Color(0.08, 0.09, 0.075))
	var spudger_tip := ProcTextures.make_color_material(Color(0.30, 0.26, 0.12))
	PropKit.box(spudger, Vector3(0.014, 0.004, 0.12), Vector3(0, 0, -0.03), spudger_plastic)
	PropKit.box(spudger, Vector3(0.006, 0.002, 0.03), Vector3(0, 0, -0.1), spudger_tip)


static func _solder_station(
	parent: Node3D, metal: Material, dark: Material, plastic: Material, copper: Material
) -> void:
	var station := Node3D.new()
	station.name = "SolderStation"
	station.position = Vector3(0.47, 0.85, -1.12)
	station.rotation_degrees = Vector3(0, -18, 0)
	parent.add_child(station)
	PropKit.box(station, Vector3(0.24, 0.045, 0.16), Vector3.ZERO, plastic)
	PropKit.box(station, Vector3(0.13, 0.018, 0.08), Vector3(0.02, 0.03, -0.02), dark)
	PropKit.box(
		station,
		Vector3(0.07, 0.002, 0.045),
		Vector3(0.02, 0.041, -0.02),
		ProcTextures.make_color_material(Color(0.03, 0.18, 0.06), Color(0.1, 0.8, 0.25), 1.3, true)
	)
	for index in 3:
		PropKit.cylinder(
			station,
			0.018,
			0.03,
			Vector3(-0.08 + index * 0.035, 0.025, 0.04),
			metal,
			Vector3.ZERO,
			8
		)
	var stand := Node3D.new()
	stand.position = Vector3(-0.13, 0.06, 0.02)
	station.add_child(stand)
	PropKit.box(stand, Vector3(0.1, 0.012, 0.08), Vector3.ZERO, metal)
	PropKit.cylinder(stand, 0.002, 0.18, Vector3(0.0, 0.1, 0.0), metal, Vector3(0, 0, -14), 5)
	for index in 5:
		PropKit.torus(
			stand, 0.018, 0.024, Vector3(0.02, 0.06 + index * 0.014, 0.0), metal, Vector3(90, 0, 0)
		)
	var iron := Node3D.new()
	iron.position = Vector3(0.02, 0.15, 0.0)
	iron.rotation_degrees = Vector3(0, 0, 24)
	stand.add_child(iron)
	PropKit.cylinder(iron, 0.014, 0.12, Vector3.ZERO, dark, Vector3.ZERO, 8)
	PropKit.cylinder(iron, 0.003, 0.13, Vector3(0, 0.12, 0), metal, Vector3.ZERO, 5)
	PropKit.cylinder(
		iron,
		0.0025,
		0.02,
		Vector3(0, 0.19, 0),
		ProcTextures.make_color_material(Color(0.8, 0.3, 0.06), Color(1.0, 0.25, 0.02), 2.0, true),
		Vector3.ZERO,
		5
	)
	_smoke(iron, Vector3(0.0, 0.21, 0.0), 7, 0.012, Color(0.35, 0.36, 0.33, 0.18))
	PropKit.torus(station, 0.028, 0.045, Vector3(0.09, 0.052, 0.05), copper, Vector3(90, 0, 0))
	(
		PropKit
		. cable(
			station,
			PackedVector3Array(
				[
					Vector3(0.13, 0.83, -0.93),
					Vector3(0.28, 0.838, -0.86),
					Vector3(0.4, 0.835, -0.78),
				]
			),
			0.005,
			copper,
			5
		)
	)


static func _multimeter(parent: Node3D, metal: Material, dark: Material, plastic: Material) -> void:
	var meter := Node3D.new()
	meter.name = "Multimeter"
	meter.position = Vector3(0.40, 0.852, -0.97)
	meter.rotation_degrees = Vector3(0, -24, 0)
	parent.add_child(meter)
	PropKit.box(meter, Vector3(0.15, 0.038, 0.105), Vector3.ZERO, plastic)
	PropKit.box(meter, Vector3(0.13, 0.004, 0.085), Vector3(0, 0.022, 0), dark)
	PropKit.box(
		meter,
		Vector3(0.075, 0.002, 0.035),
		Vector3(0, 0.025, -0.015),
		ProcTextures.make_color_material(Color(0.02, 0.13, 0.05), Color(0.12, 0.9, 0.28), 1.6, true)
	)
	PropKit.label(
		meter,
		"12.4",
		Vector3(0.0, 0.027, -0.015),
		18,
		Color(0.55, 1.0, 0.62),
		Vector3(-90, 0, 0),
		0.0012
	)
	PropKit.cylinder(meter, 0.019, 0.006, Vector3(0.0, 0.024, 0.018), metal, Vector3.ZERO, 10)
	(
		PropKit
		. cable(
			meter,
			PackedVector3Array(
				[
					Vector3(0.40, 0.86, -1.03),
					Vector3(0.30, 0.838, -0.99),
					Vector3(0.24, 0.833, -1.05),
				]
			),
			0.004,
			ProcTextures.make_color_material(Color(0.6, 0.08, 0.04)),
			5
		)
	)
	(
		PropKit
		. cable(
			meter,
			PackedVector3Array(
				[
					Vector3(0.43, 0.86, -0.91),
					Vector3(0.55, 0.835, -0.82),
					Vector3(0.5, 0.831, -0.7),
				]
			),
			0.004,
			ProcTextures.make_color_material(Color(0.04, 0.07, 0.5)),
			5
		)
	)


static func _screwdriver_cup(
	parent: Node3D, metal: Material, plastic: Material, red: Material, _copper: Material
) -> void:
	var cup := Node3D.new()
	cup.name = "ScrewdriverCup"
	cup.position = Vector3(0.35, 0.86, -1.19)
	parent.add_child(cup)
	PropKit.cylinder(cup, 0.052, 0.11, Vector3.ZERO, plastic, Vector3.ZERO, 10)
	for index in 5:
		var driver := Node3D.new()
		driver.position = Vector3(-0.025 + index * 0.012, 0.07, -0.015 + index * 0.008)
		driver.rotation_degrees = Vector3(0, index * 7.0, -8.0 + index * 4.0)
		cup.add_child(driver)
		PropKit.cylinder(driver, 0.009, 0.11, Vector3.ZERO, red, Vector3.ZERO, 8)
		PropKit.cylinder(driver, 0.0025, 0.1, Vector3(0, 0.1, 0), metal, Vector3.ZERO, 5)
		PropKit.box(driver, Vector3(0.006, 0.014, 0.002), Vector3(0, 0.155, 0), metal)


static func _heat_gun(parent: Node3D, metal: Material, dark: Material, copper: Material) -> void:
	var gun := Node3D.new()
	gun.name = "HeatGun"
	gun.position = Vector3(0.52, 0.89, -0.34)
	gun.rotation_degrees = Vector3(0, 18, 0)
	parent.add_child(gun)
	PropKit.box(gun, Vector3(0.16, 0.06, 0.07), Vector3.ZERO, copper)
	PropKit.box(gun, Vector3(0.04, 0.12, 0.045), Vector3(-0.03, -0.08, 0.0), dark)
	PropKit.cylinder(gun, 0.022, 0.08, Vector3(0.1, 0, 0), metal, Vector3(0, 0, 90), 8)
	PropKit.cylinder(
		gun,
		0.014,
		0.022,
		Vector3(0.148, 0, 0),
		ProcTextures.make_color_material(
			Color(0.55, 0.18, 0.04), Color(1.0, 0.22, 0.02), 1.4, true
		),
		Vector3(0, 0, 90),
		8
	)
	for index in 4:
		PropKit.box(gun, Vector3(0.005, 0.018, 0.06), Vector3(0.03 + index * 0.022, 0.036, 0), dark)
	(
		PropKit
		. cable(
			gun,
			PackedVector3Array(
				[
					Vector3(0.58, 0.89, -0.38),
					Vector3(0.72, 0.838, -0.52),
					Vector3(0.64, 0.832, -0.72),
					Vector3(0.42, 0.832, -0.84),
				]
			),
			0.008,
			dark,
			6
		)
	)


static func _spool(parent: Node3D, _metal: Material, copper: Material) -> void:
	var spool := Node3D.new()
	spool.name = "SolderSpool"
	spool.position = Vector3(0.29, 0.846, -0.82)
	spool.rotation_degrees = Vector3(0, 18, 0)
	spool.scale = Vector3(0.8, 0.8, 0.8)
	parent.add_child(spool)
	var spool_metal := ProcTextures.make_color_material(Color(0.16, 0.16, 0.14))
	PropKit.cylinder(spool, 0.045, 0.028, Vector3.ZERO, spool_metal, Vector3.ZERO, 10)
	PropKit.cylinder(spool, 0.03, 0.032, Vector3(0, 0.001, 0), copper, Vector3.ZERO, 10)
	PropKit.cylinder(
		spool,
		0.012,
		0.036,
		Vector3(0, 0.002, 0),
		ProcTextures.make_color_material(Color(0.12, 0.12, 0.10)),
		Vector3.ZERO,
		8
	)
	(
		PropKit
		. cable(
			spool,
			PackedVector3Array(
				[
					Vector3(0.33, 0.006, 0.0),
					Vector3(0.38, 0.003, 0.03),
					Vector3(0.35, 0.002, 0.08),
				]
			),
			0.0015,
			copper,
			4
		)
	)


static func _mug(parent: Node3D, metal: Material, plastic: Material) -> void:
	var mug := Node3D.new()
	mug.name = "Mug"
	mug.position = Vector3(-0.40, 0.862, -0.52)
	mug.rotation_degrees = Vector3(0, 32, 0)
	parent.add_child(mug)
	PropKit.cylinder(mug, 0.042, 0.095, Vector3.ZERO, plastic, Vector3.ZERO, 10)
	PropKit.cylinder(
		mug,
		0.036,
		0.006,
		Vector3(0, 0.048, 0),
		ProcTextures.make_color_material(Color(0.055, 0.03, 0.015)),
		Vector3.ZERO,
		10
	)
	PropKit.torus(mug, 0.033, 0.043, Vector3(0.045, 0.0, 0.0), plastic, Vector3(90, 0, 0))
	PropKit.torus(mug, 0.039, 0.042, Vector3(0.0, 0.048, 0.0), metal, Vector3.ZERO)
	PropKit.label(
		mug, "#1 TECNICO", Vector3(0, 0.0, 0.043), 9, Color(0.16, 0.12, 0.08), Vector3.ZERO, 0.0012
	)
	_smoke(mug, Vector3(0.0, 0.06, 0.0), 10, 0.02, Color(0.55, 0.55, 0.5, 0.15))


static func _smoke(
	parent: Node3D, position: Vector3, amount: int, size: float, color: Color
) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.amount = amount
	particles.lifetime = 2.8
	particles.preprocess = 1.0
	particles.position = position
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 0.008
	particles.direction = Vector3(0, 1, 0)
	particles.spread = 20.0
	particles.initial_velocity_min = 0.008
	particles.initial_velocity_max = 0.025
	particles.gravity = Vector3(0.0, 0.012, 0.0)
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.2
	particles.color = color
	var quad := QuadMesh.new()
	quad.size = Vector2(size * 2.0, size * 2.0)
	particles.mesh = quad
	particles.material_override = PropKit.particle_material(Color.WHITE)
	parent.add_child(particles)
	return particles


static func build_lamp(parent: Node3D, target: Vector3) -> SpotLight3D:
	var metal := ProcTextures.make_material("metal", 201, Color(0.42, 0.40, 0.32))
	var shade_mat := ProcTextures.make_material("metal", 203, Color(0.30, 0.28, 0.22))
	var base := Vector3(0.72, 0.84, -1.42)
	PropKit.cylinder(parent, 0.1, 0.03, base, metal, Vector3.ZERO, 12)
	PropKit.cylinder(parent, 0.015, 1.1, base + Vector3(0.0, 0.55, 0.0), metal, Vector3.ZERO, 8)
	(
		PropKit
		. cable(
			parent,
			PackedVector3Array(
				[
					base + Vector3(0.0, 1.08, 0.0),
					base + Vector3(-0.22, 1.2, -0.12),
					Vector3(0.62, 1.42, -1.14),
				]
			),
			0.012,
			metal,
			6
		)
	)
	var shade := Node3D.new()
	shade.position = Vector3(0.62, 1.46, -1.12)
	shade.rotation_degrees = Vector3(16, -20, 0)
	parent.add_child(shade)
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.035
	shade_mesh.bottom_radius = 0.15
	shade_mesh.height = 0.16
	shade_mesh.radial_segments = 10
	shade_mesh.rings = 1
	var shade_instance := PropKit.mesh_instance(shade, shade_mesh, Vector3.ZERO, shade_mat)
	shade_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bulb := PropKit.cylinder(
		shade,
		0.026,
		0.05,
		Vector3(0, -0.09, 0),
		ProcTextures.make_color_material(Color(1.0, 0.78, 0.46), Color(1.0, 0.62, 0.28), 3.2, true),
		Vector3.ZERO,
		8
	)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var work_light := SpotLight3D.new()
	work_light.name = "WorkLamp"
	work_light.position = Vector3(0.62, 1.39, -1.12)
	work_light.light_color = Color(1.0, 0.80, 0.54)
	work_light.light_energy = 2.2
	work_light.spot_range = 3.4
	work_light.spot_angle = 38.0
	work_light.spot_attenuation = 1.0
	work_light.shadow_enabled = true
	work_light.shadow_bias = 0.05
	parent.add_child(work_light)
	work_light.look_at(target, Vector3.UP)
	var glow := OmniLight3D.new()
	glow.name = "LampFill"
	glow.position = Vector3(0.62, 1.3, -1.12)
	glow.light_color = Color(1.0, 0.74, 0.45)
	glow.light_energy = 0.25
	glow.omni_range = 1.5
	glow.shadow_enabled = false
	parent.add_child(glow)
	return work_light
