class_name ScrewsConnector3D
extends RepairMinigame3D

## Abrir la tapa: gira los tornillos, mantén el atascado y tira del flex
## cuando la tapa esté fuera. Todo el feedback es 3D (chispas, anillo, barra).

var _screws: Array[Dictionary] = []
var _cover_root: Node3D
var _cover_mesh: MeshInstance3D
var _internals: Node3D
var _connector: Node3D
var _connector_label: Label3D
var _ribbon: MeshInstance3D
var _battery_mesh: MeshInstance3D
var _screw_leds: Array[MeshInstance3D] = []
var _screw_led_materials: Array[StandardMaterial3D] = []
var _hold_bar: Node3D
var _hold_fill: MeshInstance3D
var _hold_label: Label3D
var _sparks: CPUParticles3D
var _result_label: Label3D
var _warning_label: Label3D
var _screwdriver: Node3D
var _screwdriver_tween: Tween
var _tool_busy := false
var _target_module: Node3D
var _target_built := ""
var _stuck_ring_material: StandardMaterial3D
var _held_screw := -1
var _hold := 0.0
var _dragging := false
var _cover_open := false
var _connector_done := false
var _connector_start := -0.145
var _connector_end := 0.045
var _connector_x := -0.145
var _connector_required := 3
var _stuck_required := 1.3
var _mistakes := 0


func _ready() -> void:
	super._ready()
	time_limit = 40.0
	_build_phone()
	_build_cover()
	_build_internals()
	_build_screwdriver()
	_build_gauges()
	_build_effects()
	_set_title("ABRIR TAPA · TORNILLOS", "CLIC EN LOS TORNILLOS · EL ROJO SE ATASCA")
	_apply_difficulty()


func _on_setup() -> void:
	_apply_difficulty()
	if _target_built != target_id:
		if _internals != null and is_instance_valid(_internals):
			remove_child(_internals)
			_internals.queue_free()
		_connector = null
		_ribbon = null
		_connector_label = null
		_connector_x = _connector_start
		_build_internals()


func get_status() -> Dictionary:
	var status := super.get_status()
	var removed := _removed_count()
	var connector_progress := 0.0
	if _cover_open:
		connector_progress = (_connector_x - _connector_start) / (_connector_end - _connector_start)
	progress = clampf(
		(
			float(removed) / maxf(1.0, float(_screws.size())) * 0.75
			+ clampf(connector_progress, 0.0, 1.0) * 0.25
		),
		0.0,
		1.0
	)
	status["progress"] = progress
	status["damage"] = clampf(float(_mistakes) / 4.0, 0.0, 1.0)
	status["screws_removed"] = removed
	status["screws_total"] = _screws.size()
	status["connector"] = clampf(connector_progress, 0.0, 1.0)
	status["cover_open"] = _cover_open
	status["target"] = _target_flex_label()
	return status


func _apply_difficulty() -> void:
	_connector_required = 3
	if difficulty > 0.62:
		_connector_required = 4
	if precision > 0.08:
		_connector_required += 1
	if tool_bonus >= 0.25:
		_connector_required = maxi(2, _connector_required - 1)
	_stuck_required = clampf(
		1.15 + difficulty * 0.65 - tool_bonus * 0.35 + precision * 0.9, 0.8, 2.4
	)
	time_limit = maxf(26.0, 40.0 - precision * 10.0)


func _build_phone() -> void:
	var body := ProcTextures.make_color_material(Color(0.035, 0.04, 0.035))
	var dark := ProcTextures.make_color_material(Color(0.025, 0.03, 0.025))
	PropKit.box(self, Vector3(0.52, 0.03, 0.3), Vector3(0, 0.015, 0), body)
	PropKit.box(self, Vector3(0.5, 0.002, 0.28), Vector3(0, 0.031, 0), dark)
	PropKit.box(
		self,
		Vector3(0.53, 0.002, 0.012),
		Vector3(0, 0.02, 0.15),
		ProcTextures.make_color_material(Color(0.16, 0.14, 0.10))
	)
	for side in [-1.0, 1.0]:
		PropKit.box(self, Vector3(0.008, 0.014, 0.06), Vector3(side * 0.264, 0.017, -0.05), dark)
	PropKit.box(
		self,
		Vector3(0.06, 0.007, 0.022),
		Vector3(0, 0.018, 0.155),
		ProcTextures.make_color_material(Color(0.015, 0.015, 0.014))
	)
	PropKit.box(
		self,
		Vector3(0.006, 0.012, 0.032),
		Vector3(0.266, 0.022, -0.055),
		ProcTextures.make_color_material(Color(0.24, 0.25, 0.22))
	)


func _build_cover() -> void:
	var cover_material := ProcTextures.make_color_material(Color(0.075, 0.085, 0.08))
	var metal := ProcTextures.make_color_material(Color(0.22, 0.22, 0.19))
	var dark := ProcTextures.make_color_material(Color(0.04, 0.045, 0.04))
	var camera_mat := ProcTextures.make_color_material(Color(0.06, 0.07, 0.065))
	var bumper := ProcTextures.make_color_material(Color(0.015, 0.017, 0.015))
	PropKit.box(self, Vector3(0.54, 0.006, 0.01), Vector3(0, 0.029, -0.148), bumper)
	PropKit.box(self, Vector3(0.54, 0.006, 0.01), Vector3(0, 0.029, 0.148), bumper)
	PropKit.box(self, Vector3(0.01, 0.006, 0.296), Vector3(-0.267, 0.029, 0), bumper)
	PropKit.box(self, Vector3(0.01, 0.006, 0.296), Vector3(0.267, 0.029, 0), bumper)
	_cover_root = Node3D.new()
	_cover_root.name = "BackCover"
	add_child(_cover_root)
	_cover_mesh = PropKit.box(
		_cover_root, Vector3(0.494, 0.006, 0.284), Vector3(0, 0.034, 0), cover_material
	)
	PropKit.box(
		_cover_root,
		Vector3(0.50, 0.002, 0.012),
		Vector3(0, 0.0375, -0.135),
		ProcTextures.make_color_material(Color(0.22, 0.22, 0.18))
	)
	var seam := ProcTextures.make_color_material(Color(0.16, 0.17, 0.15))
	PropKit.box(_cover_root, Vector3(0.496, 0.0015, 0.002), Vector3(0, 0.0374, -0.142), seam)
	PropKit.box(_cover_root, Vector3(0.496, 0.0015, 0.002), Vector3(0, 0.0374, 0.142), seam)
	PropKit.box(_cover_root, Vector3(0.002, 0.0015, 0.284), Vector3(-0.246, 0.0374, 0), seam)
	PropKit.box(_cover_root, Vector3(0.002, 0.0015, 0.284), Vector3(0.246, 0.0374, 0), seam)
	PropKit.box(_cover_root, Vector3(0.075, 0.008, 0.085), Vector3(-0.165, 0.04, -0.09), camera_mat)
	var camera_rim := ProcTextures.make_color_material(Color(0.22, 0.22, 0.19))
	PropKit.box(
		_cover_root, Vector3(0.085, 0.003, 0.01), Vector3(-0.165, 0.043, -0.135), camera_rim
	)
	PropKit.box(
		_cover_root, Vector3(0.085, 0.003, 0.01), Vector3(-0.165, 0.043, -0.045), camera_rim
	)
	PropKit.box(_cover_root, Vector3(0.01, 0.003, 0.1), Vector3(-0.212, 0.043, -0.09), camera_rim)
	PropKit.box(_cover_root, Vector3(0.01, 0.003, 0.1), Vector3(-0.118, 0.043, -0.09), camera_rim)
	for index in 2:
		PropKit.cylinder(
			_cover_root,
			0.013,
			0.005,
			Vector3(-0.175 + index * 0.024, 0.045, -0.098),
			dark,
			Vector3.ZERO,
			8
		)
		PropKit.torus(
			_cover_root,
			0.012,
			0.015,
			Vector3(-0.175 + index * 0.024, 0.046, -0.098),
			camera_rim,
			Vector3.ZERO
		)
	PropKit.box(
		_cover_root,
		Vector3(0.016, 0.002, 0.016),
		Vector3(-0.14, 0.045, -0.078),
		ProcTextures.make_color_material(Color(0.85, 0.76, 0.52), Color(1.0, 0.82, 0.5), 1.2, true)
	)
	PropKit.label(
		_cover_root,
		"NOVA 7",
		Vector3(0.07, 0.039, 0.08),
		14,
		Color(0.42, 0.45, 0.40),
		Vector3(-90, 0, 0),
		0.0016
	)

	PropKit.box(
		_cover_root,
		Vector3(0.08, 0.0015, 0.05),
		Vector3(0.08, 0.0385, 0.03),
		ProcTextures.make_material("poster", 619, Color(0.78, 0.75, 0.62))
	)
	for index in 5:
		PropKit.box(
			_cover_root,
			Vector3(0.0015, 0.0015, 0.04),
			Vector3(0.05 + index * 0.015, 0.0392, 0.03),
			dark
		)
	var positions := [
		Vector3(-0.208, 0.039, -0.112),
		Vector3(0.208, 0.039, -0.112),
		Vector3(-0.208, 0.039, 0.112),
		Vector3(0.208, 0.039, 0.112),
		Vector3(0.0, 0.039, 0.118),
	]
	var stuck_material := StandardMaterial3D.new()
	stuck_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stuck_material.albedo_color = Color(0.9, 0.1, 0.04)
	stuck_material.emission_enabled = true
	stuck_material.emission = Color(1.0, 0.1, 0.03)
	stuck_material.emission_energy_multiplier = 2.0
	_stuck_ring_material = stuck_material
	for index in positions.size():
		var node := Node3D.new()
		node.position = positions[index]
		node.name = "Screw%d" % index
		_cover_root.add_child(node)
		PropKit.cylinder(node, 0.016, 0.007, Vector3.ZERO, metal, Vector3.ZERO, 8)
		PropKit.box(node, Vector3(0.021, 0.002, 0.004), Vector3(0, 0.004, 0), dark)
		PropKit.box(node, Vector3(0.004, 0.002, 0.021), Vector3(0, 0.004, 0), dark)
		PropKit.cylinder(
			node,
			0.017,
			0.0015,
			Vector3(0, 0.003, 0),
			ProcTextures.make_color_material(Color(0.24, 0.24, 0.2)),
			Vector3.ZERO,
			8
		)
		var stuck := index == 2 and difficulty > 0.3
		var ring := PropKit.torus(node, 0.019, 0.026, Vector3(0, 0.0045, 0), _stuck_ring_material)
		ring.visible = stuck
		var label := PropKit.billboard_label(
			node, "MANTEN", Vector3(0, 0.038, 0), 10, Color(1.0, 0.4, 0.22), 0.0009, 2
		)
		label.no_depth_test = true
		label.visible = false
		(
			_screws
			. append(
				{
					"node": node,
					"position": positions[index],
					"turns": 0,
					"required": _connector_required,
					"removed": false,
					"stuck": stuck,
					"hold": 0.0,
					"ring": ring,
					"label": label,
					"animating": false,
				}
			)
		)
	_build_hold_bar()


func _build_hold_bar() -> void:
	_hold_bar = Node3D.new()
	_hold_bar.name = "StuckHoldBar"
	_hold_bar.visible = false
	add_child(_hold_bar)
	PropKit.box(
		_hold_bar,
		Vector3(0.08, 0.003, 0.012),
		Vector3.ZERO,
		ProcTextures.make_color_material(Color(0.05, 0.05, 0.04))
	)
	_hold_fill = PropKit.box(
		_hold_bar,
		Vector3(0.076, 0.004, 0.008),
		Vector3.ZERO,
		ProcTextures.make_color_material(Color(0.9, 0.12, 0.04), Color(1.0, 0.1, 0.02), 2.0, true)
	)
	_hold_label = PropKit.billboard_label(
		_hold_bar, "", Vector3(0, 0.038, 0), 10, Color(1.0, 0.55, 0.25), 0.0009, 2
	)
	_hold_label.visible = false


func _build_internals() -> void:
	var board_mat := ProcTextures.make_material(
		"board", 621, Color(0.7, 1.0, 0.75), Vector2(1.2, 1.6), Color(0.02, 0.1, 0.04), 0.2
	)
	_internals = Node3D.new()
	_internals.name = "Internals"
	_internals.visible = false
	add_child(_internals)
	PropKit.box(_internals, Vector3(0.46, 0.002, 0.25), Vector3(0, 0.0315, 0), board_mat)
	for index in 4:
		PropKit.box(
			_internals,
			Vector3(0.04, 0.004, 0.03),
			Vector3(-0.16 + index * 0.1, 0.034, -0.075),
			ProcTextures.make_material("metal", 625 + index, Color(0.4, 0.42, 0.38))
		)
	match target_id:
		"charging_port":
			_build_port_module()
		"camera":
			_build_camera_module()
		"button":
			_build_button_module()
		"speaker":
			_build_speaker_module()
		_:
			_build_battery_module()
	_build_connector()
	_target_built = target_id


func _build_battery_module() -> void:
	var battery_mat := ProcTextures.make_material("plastic", 623, Color(0.20, 0.22, 0.18))
	_battery_mesh = PropKit.box(
		_internals, Vector3(0.27, 0.008, 0.13), Vector3(-0.03, 0.037, -0.01), battery_mat
	)
	PropKit.label(
		_battery_mesh,
		"4.2V  3000mAh",
		Vector3(0, 0.005, 0),
		10,
		Color(0.5, 0.5, 0.4),
		Vector3(-90, 0, 0),
		0.0014
	)
	_target_module = _battery_mesh


func _build_port_module() -> void:
	var module := Node3D.new()
	module.name = "PortModule"
	module.position = Vector3(0.02, 0.034, 0.12)
	_internals.add_child(module)
	PropKit.box(
		module,
		Vector3(0.09, 0.004, 0.035),
		Vector3.ZERO,
		ProcTextures.make_color_material(Color(0.05, 0.05, 0.045))
	)
	PropKit.box(
		module,
		Vector3(0.04, 0.003, 0.018),
		Vector3(0, 0.003, 0.005),
		ProcTextures.make_material("metal", 641, Color(0.62, 0.58, 0.42))
	)
	for index in 5:
		PropKit.box(
			module,
			Vector3(0.003, 0.002, 0.012),
			Vector3(-0.012 + index * 0.006, 0.004, 0.01),
			ProcTextures.make_color_material(Color(0.8, 0.66, 0.28), Color(1.0, 0.78, 0.3), 0.5)
		)
	_target_module = module


func _build_camera_module() -> void:
	var module := Node3D.new()
	module.name = "CameraModule"
	module.position = Vector3(0.04, 0.035, 0.08)
	_internals.add_child(module)
	PropKit.box(
		module,
		Vector3(0.09, 0.008, 0.065),
		Vector3.ZERO,
		ProcTextures.make_color_material(Color(0.035, 0.04, 0.035))
	)
	PropKit.cylinder(
		module,
		0.018,
		0.006,
		Vector3(0, 0.009, 0),
		ProcTextures.make_color_material(Color(0.05, 0.1, 0.12), Color(0.15, 0.4, 0.5), 0.8, true),
		Vector3.ZERO,
		10
	)
	PropKit.torus(
		module,
		0.019,
		0.026,
		Vector3(0, 0.01, 0),
		ProcTextures.make_material("metal", 643, Color(0.55, 0.56, 0.5))
	)
	_target_module = module


func _build_button_module() -> void:
	var module := Node3D.new()
	module.name = "ButtonModule"
	module.position = Vector3(0.08, 0.034, 0.09)
	_internals.add_child(module)
	PropKit.box(
		module,
		Vector3(0.05, 0.004, 0.08),
		Vector3.ZERO,
		ProcTextures.make_color_material(Color(0.24, 0.17, 0.08))
	)
	PropKit.cylinder(
		module,
		0.012,
		0.006,
		Vector3(0, 0.005, 0.02),
		ProcTextures.make_material("metal", 645, Color(0.45, 0.45, 0.4)),
		Vector3.ZERO,
		8
	)
	for index in 4:
		PropKit.box(
			module,
			Vector3(0.003, 0.002, 0.025),
			Vector3(-0.012 + index * 0.008, 0.003, -0.02),
			ProcTextures.make_color_material(Color(0.75, 0.62, 0.25), Color(0.95, 0.75, 0.3), 0.4)
		)
	_target_module = module


func _build_speaker_module() -> void:
	var module := Node3D.new()
	module.name = "SpeakerModule"
	module.position = Vector3(0.0, 0.035, 0.09)
	_internals.add_child(module)
	PropKit.box(
		module,
		Vector3(0.1, 0.01, 0.08),
		Vector3.ZERO,
		ProcTextures.make_color_material(Color(0.06, 0.07, 0.06))
	)
	for index in 6:
		PropKit.box(
			module,
			Vector3(0.075, 0.002, 0.004),
			Vector3(0, 0.006, -0.03 + index * 0.012),
			ProcTextures.make_color_material(Color(0.02, 0.022, 0.02))
		)
	_target_module = module


func _build_connector() -> void:
	_connector = Node3D.new()
	_connector.name = "FlexConnector"
	_connector.position = Vector3(_connector_x, 0.041, 0.105)
	_connector.visible = false
	_internals.add_child(_connector)
	_ribbon = PropKit.box(
		_connector,
		Vector3(0.14, 0.0015, 0.024),
		Vector3(-0.075, -0.004, 0),
		ProcTextures.make_color_material(Color(0.28, 0.16, 0.05))
	)
	_ribbon.scale = Vector3.ONE
	PropKit.box(
		_connector,
		Vector3(0.05, 0.004, 0.034),
		Vector3.ZERO,
		ProcTextures.make_material("metal", 631, Color(0.68, 0.56, 0.25))
	)
	for index in 4:
		PropKit.box(
			_connector,
			Vector3(0.004, 0.003, 0.028),
			Vector3(-0.018 + index * 0.012, 0.003, 0),
			ProcTextures.make_color_material(Color(0.9, 0.76, 0.3), Color(1.0, 0.8, 0.3), 0.5)
		)
	_connector_label = PropKit.billboard_label(
		_connector, _target_flex_label(), Vector3(0, 0.035, 0), 9, Color(0.8, 1.0, 0.7), 0.001, 2
	)
	_connector_label.no_depth_test = true


func _target_flex_label() -> String:
	match target_id:
		"charging_port":
			return "PUERTO"
		"camera":
			return "CÁMARA"
		"button":
			return "BOTÓN"
		"speaker":
			return "ALTAVOZ"
	return "FLEX"


func _build_screwdriver() -> void:
	var handle_mat := ProcTextures.make_color_material(Color(0.28, 0.12, 0.06))
	var grip_mat := ProcTextures.make_color_material(Color(0.06, 0.06, 0.055))
	var metal := ProcTextures.make_color_material(
		Color(0.58, 0.60, 0.54), Color(0.2, 0.22, 0.2), 0.2
	)
	_screwdriver = Node3D.new()
	_screwdriver.name = "Screwdriver"
	_screwdriver.visible = false
	add_child(_screwdriver)
	PropKit.cylinder(_screwdriver, 0.018, 0.055, Vector3(0, 0.028, 0), handle_mat, Vector3.ZERO, 8)
	for index in 3:
		PropKit.cylinder(
			_screwdriver,
			0.019,
			0.005,
			Vector3(0, 0.01 + index * 0.016, 0),
			grip_mat,
			Vector3.ZERO,
			8
		)
	PropKit.cylinder(_screwdriver, 0.006, 0.085, Vector3(0, -0.03, 0), metal, Vector3.ZERO, 6)
	PropKit.cone(_screwdriver, 0.006, 0.0015, 0.025, Vector3(0, -0.085, 0), metal, Vector3.ZERO, 6)


func _build_gauges() -> void:
	var count := _screws.size()
	for index in count:
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(0.03, 0.04, 0.035)
		material.emission_enabled = true
		material.emission = Color(0.05, 0.07, 0.06)
		material.emission_energy_multiplier = 0.3
		var led := PropKit.box(
			self, Vector3(0.04, 0.006, 0.009), Vector3(-0.16 + index * 0.08, 0.009, 0.19), material
		)
		_screw_leds.append(led)
		_screw_led_materials.append(material)
	_warning_label = PropKit.billboard_label(
		self, "", Vector3(0.0, 0.065, 0.02), 11, Color(1.0, 0.42, 0.2), 0.0011, 2
	)
	_warning_label.no_depth_test = true
	_result_label = PropKit.billboard_label(
		self, "", Vector3(0.0, 0.09, -0.02), 17, Color(0.45, 1.0, 0.55), 0.0013, 2
	)
	_result_label.no_depth_test = true
	_result_label.visible = false


func _build_effects() -> void:
	_sparks = _make_particles(26, 0.7, 0.005, Color(1.0, 0.48, 0.1, 1.0), true)
	_sparks.one_shot = true
	_sparks.gravity = Vector3(0, -0.7, 0)
	_sparks.initial_velocity_min = 0.08
	_sparks.initial_velocity_max = 0.32
	_sparks.spread = 60.0


func _tick(delta: float) -> void:
	for index in _screws.size():
		var screw: Dictionary = _screws[index]
		if bool(screw["removed"]) or not bool(screw["stuck"]):
			continue
		var ring: MeshInstance3D = screw["ring"]
		if ring.visible:
			var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 120.0)
			_stuck_ring_material.emission_energy_multiplier = 1.4 + pulse * 2.2
	if _held_screw >= 0 and _held_screw < _screws.size():
		var held: Dictionary = _screws[_held_screw]
		if not bool(held["removed"]):
			var distance := (
				Vector2(
					_pointer_position.x - held["position"].x,
					_pointer_position.z - held["position"].z
				)
				. length()
			)
			if _pointer_down and distance < 0.05:
				_hold += delta
				_update_hold_bar(held, _hold / _stuck_required)
				if _hold >= _stuck_required:
					_release_stuck_screw(_held_screw)
					_held_screw = -1
					_hold_bar.visible = false
			else:
				_hold = maxf(0.0, _hold - delta * 2.0)
				_update_hold_bar(held, _hold / _stuck_required)
	_update_leds()
	if _cover_open and not _connector_done:
		_update_ribbon()
	_update_cover_screw_labels()
	var removed_ratio := float(_removed_count()) / maxf(1.0, float(_screws.size()))
	var connector_ratio := 0.0
	if _cover_open:
		connector_ratio = clampf(
			(_connector_x - _connector_start) / (_connector_end - _connector_start), 0.0, 1.0
		)
	progress = clampf(removed_ratio * 0.75 + connector_ratio * 0.25, 0.0, 1.0)


func _on_pointer_press(local: Vector3) -> void:
	if _cover_open:
		if not _connector_done and _is_near_connector(local):
			_dragging = true
			_play_sound("click")
		else:
			_warning_label.text = "TIRA DEL FLEX HACIA LA DERECHA"
		return
	var index := _screw_at(local)
	if index < 0:
		_warning_label.text = "TOCA UN TORNILLO"
		return
	var screw: Dictionary = _screws[index]
	if bool(screw["removed"]):
		return
	if bool(screw["stuck"]):
		_held_screw = index
		_hold = 0.0
		_hold_bar.visible = true
		_hold_bar.position = _screw_world_position(screw) + Vector3(0, 0.065, 0)
		_update_hold_bar(screw, 0.0)
		_play_sound("error")
	else:
		_turn_screw(index)


func _on_pointer_move(local: Vector3, pressed: bool) -> void:
	if _dragging and pressed and _cover_open and not _connector_done:
		var target := clampf(local.x, _connector_start, _connector_end)
		_connector_x = target
		_connector.position.x = target
		_update_ribbon()


func _on_pointer_release(_local: Vector3) -> void:
	if _held_screw >= 0:
		_held_screw = -1
		_hold = 0.0
		_hold_bar.visible = false
	if _dragging:
		_dragging = false
		var ratio := (_connector_x - _connector_start) / (_connector_end - _connector_start)
		if ratio >= 0.85:
			_complete_connector()
		else:
			_mistakes += 1
			_warning_label.text = "SIGUE TIRANDO"
			_play_sound("error")
			var tween := create_tween()
			tween.tween_property(_connector, "position:x", _connector_start, 0.25)
			_connector_x = _connector_start


func _screw_at(local: Vector3) -> int:
	for index in _screws.size():
		var screw: Dictionary = _screws[index]
		if bool(screw["removed"]):
			continue
		var position: Vector3 = screw["position"]
		if Vector2(local.x - position.x, local.z - position.z).length() < 0.036:
			return index
	return -1


func _turn_screw(index: int) -> void:
	var screw: Dictionary = _screws[index]
	if bool(screw["removed"]) or bool(screw["animating"]) or _tool_busy:
		return
	screw["turns"] = int(screw["turns"]) + 1
	screw["animating"] = true
	_tool_busy = true
	var node: Node3D = screw["node"]
	var position: Vector3 = screw["position"]
	_play_sound("screw")
	if _screwdriver_tween != null and _screwdriver_tween.is_valid():
		_screwdriver_tween.kill()
	_screwdriver.visible = true
	_screwdriver.position = Vector3(position.x, 0.15, position.z)
	_screwdriver.rotation_degrees.y = 0.0
	_screwdriver_tween = create_tween()
	_screwdriver_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_screwdriver_tween.tween_property(_screwdriver, "position:y", 0.135, 0.12)
	_screwdriver_tween.tween_property(_screwdriver, "rotation_degrees:y", -270.0, 0.38)
	_screwdriver_tween.parallel().tween_property(
		node, "rotation_degrees:y", node.rotation_degrees.y - 270.0, 0.38
	)
	_screwdriver_tween.chain().tween_property(_screwdriver, "position:y", 0.18, 0.12)
	_screwdriver_tween.chain().tween_callback(_on_screwdriver_done.bind(index))
	if int(screw["turns"]) >= int(screw["required"]):
		screw["pending_remove"] = true


func _on_screwdriver_done(index: int) -> void:
	_tool_busy = false
	_screwdriver.visible = false
	if index >= 0 and index < _screws.size():
		var screw: Dictionary = _screws[index]
		screw["animating"] = false
		if bool(screw.get("pending_remove", false)):
			screw["pending_remove"] = false
			_remove_screw(index)


func _remove_screw(index: int) -> void:
	var screw: Dictionary = _screws[index]
	if bool(screw["removed"]):
		return
	screw["removed"] = true
	var node: Node3D = screw["node"]
	var label: Label3D = screw["label"]
	if label != null:
		label.visible = false
	var ring: MeshInstance3D = screw["ring"]
	if ring != null:
		ring.visible = false
	_play_sound("pop")
	_spawn_sparks(screw["position"])
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "position:y", node.position.y + 0.045, 0.28)
	tween.tween_property(node, "rotation_degrees:x", node.rotation_degrees.x + 220.0, 0.28)
	tween.tween_property(node, "scale", Vector3.ONE * 0.2, 0.3)
	tween.set_parallel(false)
	tween.tween_callback(func() -> void: node.visible = false)
	_update_leds()
	if _removed_count() >= _screws.size():
		_open_cover()


func _release_stuck_screw(index: int) -> void:
	var screw: Dictionary = _screws[index]
	if bool(screw["removed"]):
		return
	screw["turns"] = int(screw["required"])
	_play_sound("pop")
	_remove_screw(index)


func _open_cover() -> void:
	if _cover_open:
		return
	_cover_open = true
	_warning_label.text = ""
	_internals.visible = true
	_connector.visible = true
	_connector_label.visible = true
	var flex_label := _target_flex_label()
	_set_title("TAPA FUERA · %s" % flex_label, "ARRASTRA EL CONECTOR HACIA LA DERECHA")
	_set_detail(flex_label, Color(0.55, 1.0, 0.6))
	_play_sound("success")
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_cover_root, "position", Vector3(0.36, 0.11, -0.08), 0.85).set_trans(
		Tween.TRANS_CUBIC
	)
	tween.tween_property(_cover_root, "rotation_degrees", Vector3(0, 0, -12), 0.85).set_trans(
		Tween.TRANS_CUBIC
	)
	tween.set_parallel(false)
	tween.tween_callback(func() -> void: _cover_root.visible = false)


func _complete_connector() -> void:
	if _connector_done:
		return
	_connector_done = true
	_play_sound("success")
	_spawn_sparks(Vector3(_connector_end, 0.041, 0.105))
	_warning_label.text = ""
	_result_label.text = "FLEX LIBERADO"
	_result_label.visible = true
	_result_label.scale = Vector3.ONE * 0.65
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_connector, "position", Vector3(_connector_end + 0.09, 0.07, 0.1), 0.5)
	tween.tween_property(_connector, "rotation_degrees", Vector3(0, 35, 8), 0.5)
	if _target_module != null:
		tween.tween_property(_target_module, "position:y", _target_module.position.y + 0.012, 0.6)
		tween.tween_property(_target_module, "rotation_degrees:z", 4.0, 0.6)
	tween.tween_property(_result_label, "scale", Vector3.ONE, 0.3)
	tween.set_parallel(false)
	tween.tween_interval(0.3)
	var score := 100.0 - maxf(0.0, elapsed - 20.0) * 1.2 - _mistakes * 8.0
	score = Repair.score_for_time(score, elapsed, time_limit, 0.7)
	tween.tween_callback(func() -> void: _finish(score, "Pieza liberada sin dañar los pines."))


func _update_ribbon() -> void:
	var start_x := -0.19
	var end_x := _connector_x - 0.02
	_ribbon.position.x = (start_x + end_x) * 0.5 - _connector_x
	_ribbon.scale.x = maxf(0.02, end_x - start_x)


func _is_near_connector(local: Vector3) -> bool:
	return (
		absf(local.z - 0.105) < 0.05
		and local.x > _connector_x - 0.06
		and local.x < _connector_x + 0.06
	)


func _screw_world_position(screw: Dictionary) -> Vector3:
	var position: Vector3 = screw["position"]
	return position + Vector3(0, 0.012, 0)


func _update_hold_bar(screw: Dictionary, ratio: float) -> void:
	if not _hold_bar.visible:
		return
	var position: Vector3 = screw["position"]
	_hold_bar.position = Vector3(position.x, 0.07, position.z)
	_hold_fill.scale.x = clampf(ratio, 0.02, 1.0)
	_hold_fill.position.x = -0.038 * (1.0 - clampf(ratio, 0.0, 1.0))


func _update_leds() -> void:
	for index in _screw_led_materials.size():
		var material := _screw_led_materials[index]
		var screw: Dictionary = _screws[index]
		var color := Color(0.04, 0.05, 0.045)
		var energy := 0.25
		if bool(screw["removed"]):
			color = Color(0.35, 1.0, 0.45)
			energy = 2.2
		elif bool(screw["stuck"]):
			color = Color(1.0, 0.18, 0.05)
			energy = 1.6
		material.albedo_color = color
		material.emission = color
		material.emission_energy_multiplier = energy


func _update_cover_screw_labels() -> void:
	for index in _screws.size():
		var screw: Dictionary = _screws[index]
		var label: Label3D = screw["label"]
		if label != null:
			label.visible = false


func _removed_count() -> int:
	var count := 0
	for screw in _screws:
		if bool(screw["removed"]):
			count += 1
	return count


func _spawn_sparks(position: Vector3) -> void:
	if _sparks == null:
		return
	_sparks.position = position + Vector3(0, 0.01, 0)
	_sparks.emitting = false
	_sparks.emitting = true


func debug_preview() -> void:
	for index in [0, 3]:
		var screw: Dictionary = _screws[index]
		screw["removed"] = true
		var node: Node3D = screw["node"]
		node.visible = false
		var ring: MeshInstance3D = screw["ring"]
		ring.visible = false
		var label: Label3D = screw["label"]
		label.visible = false
	_update_leds()
	_held_screw = 2
	_hold = 0.7
	_pointer_down = true
	_has_pointer = true
	var stuck_position: Vector3 = _screws[2]["position"]
	_pointer_position = stuck_position
	_hold_bar.visible = true
	_warning_label.text = ""
	_update_hold_bar(_screws[2], _hold / _stuck_required)
	_turn_screw(0)
	set_process(false)
