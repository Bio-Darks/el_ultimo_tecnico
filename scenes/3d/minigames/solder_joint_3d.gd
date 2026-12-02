class_name SolderJoint3D
extends RepairMinigame3D

## Resoldar un pad: calienta la zona verde, mantén el estaño y arrastra por la
## unión sin quemar el componente vecino.

var heat := 0.0
var green_min := 44.0
var green_max := 82.0
var burns := 0

var _holding := false
var _overheat_cooldown := 0.0
var _pad_z := 0.035
var _pad_start := -0.075
var _pad_end := 0.075
var _chip_center := Vector2(0.115, -0.06)
var _chip_half := Vector2(0.05, 0.042)
var _tool: Node3D
var _tip: MeshInstance3D
var _tip_material: StandardMaterial3D
var _solder_wire: MeshInstance3D
var _pad_material: StandardMaterial3D
var _progress_segments: Array[MeshInstance3D] = []
var _heat_leds: Array[MeshInstance3D] = []
var _led_materials: Array[StandardMaterial3D] = []
var _smoke: CPUParticles3D
var _sparks: CPUParticles3D
var _damage_light: OmniLight3D
var _result_label: Label3D
var _warning_label: Label3D


func _ready() -> void:
	super._ready()
	time_limit = 38.0
	_build_board()
	_build_tool()
	_build_gauges()
	_build_effects()
	_set_title("RESOLDAR PAD", "MANTEN PULSADO, CALIENTA LA ZONA VERDE Y ARRASTRA EL ESTAÑO")
	_apply_difficulty()


func _on_setup() -> void:
	_apply_difficulty()


func get_status() -> Dictionary:
	var status := super.get_status()
	status["heat"] = clampf(heat / 110.0, 0.0, 1.0)
	status["damage"] = clampf(damage, 0.0, 1.0)
	status["burns"] = burns
	return status


func _apply_difficulty() -> void:
	green_min = clampf(42.0 + difficulty * 16.0 - tool_bonus * 10.0 + precision * 12.0, 30.0, 72.0)
	green_max = clampf(
		84.0 - difficulty * 8.0 + tool_bonus * 8.0 - precision * 10.0, green_min + 12.0, 94.0
	)
	time_limit = maxf(26.0, 38.0 - precision * 10.0)


func _build_board() -> void:
	var frame := ProcTextures.make_color_material(Color(0.045, 0.05, 0.045))
	var pcb := ProcTextures.make_color_material(Color(0.014, 0.038, 0.022))
	var gold := ProcTextures.make_color_material(Color(0.20, 0.15, 0.05))
	var tin := ProcTextures.make_color_material(Color(0.20, 0.21, 0.20))
	var black := ProcTextures.make_color_material(Color(0.025, 0.028, 0.025))
	PropKit.box(self, Vector3(0.56, 0.032, 0.34), Vector3(0, 0.016, 0), frame)
	PropKit.box(self, Vector3(0.5, 0.005, 0.27), Vector3(0, 0.0335, 0), pcb)
	PropKit.box(self, Vector3(0.54, 0.005, 0.012), Vector3(0, 0.034, -0.158), tin)
	PropKit.box(self, Vector3(0.54, 0.005, 0.012), Vector3(0, 0.034, 0.158), tin)
	PropKit.box(self, Vector3(0.012, 0.005, 0.326), Vector3(-0.264, 0.034, 0), tin)
	PropKit.box(self, Vector3(0.012, 0.005, 0.326), Vector3(0.264, 0.034, 0), tin)
	for index in 5:
		PropKit.box(
			self, Vector3(0.042, 0.002, 0.042), Vector3(-0.12 + index * 0.06, 0.0365, _pad_z), gold
		)
	_pad_material = StandardMaterial3D.new()
	_pad_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_pad_material.albedo_color = Color(0.32, 0.35, 0.34)
	_pad_material.emission_enabled = true
	_pad_material.emission = Color(0.25, 0.3, 0.28)
	_pad_material.emission_energy_multiplier = 0.5
	for index in 3:
		PropKit.box(
			self,
			Vector3(0.035, 0.0025, 0.032),
			Vector3(-0.06 + index * 0.06, 0.0385, _pad_z),
			_pad_material
		)
	var chip := Node3D.new()
	chip.name = "Chip"
	chip.position = Vector3(_chip_center.x, 0.0, _chip_center.y)
	add_child(chip)
	PropKit.box(chip, Vector3(0.1, 0.014, 0.075), Vector3(0, 0.044, 0), black)
	var chip_outline := StandardMaterial3D.new()
	chip_outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	chip_outline.albedo_color = Color(1.0, 0.14, 0.04)
	chip_outline.emission_enabled = true
	chip_outline.emission = Color(1.0, 0.1, 0.02)
	chip_outline.emission_energy_multiplier = 1.6
	PropKit.box(chip, Vector3(0.11, 0.002, 0.004), Vector3(0, 0.038, -0.047), chip_outline)
	PropKit.box(chip, Vector3(0.11, 0.002, 0.004), Vector3(0, 0.038, 0.047), chip_outline)
	PropKit.box(chip, Vector3(0.004, 0.002, 0.098), Vector3(-0.055, 0.038, 0), chip_outline)
	PropKit.box(chip, Vector3(0.004, 0.002, 0.098), Vector3(0.055, 0.038, 0), chip_outline)
	_warning_label = PropKit.billboard_label(
		chip, "NO TOCAR", Vector3(0, 0.062, 0.03), 9, Color(1.0, 0.35, 0.2), 0.0009, 2
	)
	_warning_label.no_depth_test = true


func _build_tool() -> void:
	var metal := ProcTextures.make_color_material(Color(0.55, 0.55, 0.5))
	var dark := ProcTextures.make_color_material(Color(0.055, 0.055, 0.05))
	var copper := ProcTextures.make_color_material(Color(0.40, 0.25, 0.12))
	_tool = Node3D.new()
	_tool.name = "SolderIron"
	_tool.position = Vector3(-0.1, 0.08, 0.12)
	add_child(_tool)
	PropKit.cylinder(_tool, 0.013, 0.14, Vector3(0, 0.005, -0.02), dark, Vector3(90, 0, 0), 8)
	PropKit.cylinder(_tool, 0.014, 0.03, Vector3(0, 0.005, -0.08), copper, Vector3(90, 0, 0), 8)
	PropKit.cylinder(_tool, 0.006, 0.1, Vector3(0, -0.002, 0.06), metal, Vector3(90, 0, 0), 6)
	_tip_material = StandardMaterial3D.new()
	_tip_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tip_material.albedo_color = Color(0.6, 0.18, 0.04)
	_tip_material.emission_enabled = true
	_tip_material.emission = Color(1.0, 0.25, 0.03)
	_tip_material.emission_energy_multiplier = 1.6
	_tip = PropKit.cone(
		_tool, 0.007, 0.002, 0.035, Vector3(0, -0.012, 0.11), _tip_material, Vector3(90, 0, 0), 8
	)
	_solder_wire = PropKit.cylinder(
		_tool,
		0.002,
		0.12,
		Vector3(0.012, -0.012, 0.1),
		ProcTextures.make_color_material(Color(0.65, 0.62, 0.48)),
		Vector3(90, 0, 20),
		5
	)
	PropKit.box(_tool, Vector3(0.02, 0.002, 0.012), Vector3(0, 0.016, -0.05), dark)
	PropKit.label(
		_tool,
		"FX-9",
		Vector3(0.0, 0.016, -0.05),
		7,
		Color(0.8, 0.7, 0.52),
		Vector3(-90, 0, 0),
		0.001
	)


func _build_gauges() -> void:
	var count := 10
	for index in count:
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(0.03, 0.04, 0.035)
		material.emission_enabled = true
		material.emission = Color(0.05, 0.08, 0.06)
		material.emission_energy_multiplier = 0.2
		var led := PropKit.box(
			self, Vector3(0.035, 0.005, 0.01), Vector3(-0.21 + index * 0.0467, 0.008, 0.2), material
		)
		_heat_leds.append(led)
		_led_materials.append(material)
	PropKit.box(
		self,
		Vector3(0.48, 0.002, 0.024),
		Vector3(0, 0.0055, 0.2),
		ProcTextures.make_color_material(Color(0.05, 0.06, 0.05))
	)
	var progress_material := StandardMaterial3D.new()
	progress_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	progress_material.albedo_color = Color(0.86, 1.0, 0.88)
	progress_material.emission_enabled = true
	progress_material.emission = Color(0.78, 1.0, 0.86)
	progress_material.emission_energy_multiplier = 2.4
	for index in 8:
		var segment := PropKit.box(
			self,
			Vector3(0.026, 0.002, 0.004),
			Vector3(-0.1 + index * 0.028, 0.0405, 0.11),
			progress_material
		)
		segment.visible = false
		_progress_segments.append(segment)
	_result_label = PropKit.billboard_label(
		self, "", Vector3(0.0, 0.1, -0.02), 17, Color(0.45, 1.0, 0.55), 0.0013, 2
	)
	_result_label.no_depth_test = true
	_result_label.visible = false


func _build_effects() -> void:
	_smoke = _make_particles(24, 1.5, 0.025, Color(0.38, 0.38, 0.34, 0.45))
	_smoke.one_shot = true
	_smoke.position = Vector3(0, 0.05, 0.08)
	_smoke.direction = Vector3(0, 1, 0)
	_smoke.spread = 30.0
	_smoke.gravity = Vector3(0, 0.14, 0)
	_smoke.initial_velocity_min = 0.02
	_smoke.initial_velocity_max = 0.09
	_sparks = _make_particles(20, 0.5, 0.005, Color(1.0, 0.55, 0.15, 1.0), true)
	_sparks.one_shot = true
	_sparks.position = Vector3(0, 0.05, 0.04)
	_sparks.direction = Vector3(0, 0.4, 0.2)
	_sparks.spread = 50.0
	_sparks.gravity = Vector3(0, -0.6, 0)
	_sparks.initial_velocity_min = 0.04
	_sparks.initial_velocity_max = 0.22
	_damage_light = OmniLight3D.new()
	_damage_light.position = Vector3(0.05, 0.14, 0.02)
	_damage_light.light_color = Color(1.0, 0.12, 0.03)
	_damage_light.light_energy = 0.0
	_damage_light.omni_range = 0.8
	_damage_light.shadow_enabled = false
	add_child(_damage_light)


func _tick(delta: float) -> void:
	_overheat_cooldown = maxf(0.0, _overheat_cooldown - delta)
	var heating := (
		_holding
		and _pointer_down
		and _has_pointer
		and absf(_pointer_position.z - _pad_z) < 0.075
		and _pointer_position.x > _pad_start - 0.04
		and _pointer_position.x < _pad_end + 0.04
	)
	if heating:
		heat = minf(112.0, heat + (40.0 + difficulty * 18.0) * delta)
		_sparks.emitting = true
	else:
		heat = maxf(0.0, heat - (30.0 + tool_bonus * 6.0) * delta)
		_sparks.emitting = false
	if heat > 98.0 and _overheat_cooldown <= 0.0:
		_apply_overheat()
	if heating and heat >= green_min and heat <= green_max:
		if (
			_pointer_position.x >= _pad_start
			and _pointer_position.x <= _pad_end
			and absf(_pointer_position.z - _pad_z) < 0.055
		):
			progress = clampf(progress + delta * (0.28 + tool_bonus * 0.08), 0.0, 1.0)
			if _solder_wire != null:
				_solder_wire.visible = true
	if _has_pointer:
		var in_chip := (
			absf(_pointer_position.x - _chip_center.x) < _chip_half.x + 0.01
			and absf(_pointer_position.z - _chip_center.y) < _chip_half.y + 0.01
		)
		if in_chip:
			_apply_damage(delta)
	_update_tool(delta)
	_update_gauges(heating, delta)
	if progress >= 1.0:
		_complete()


func _update_tool(delta: float) -> void:
	var target := Vector3(-0.06, 0.075, 0.12)
	if _has_pointer:
		target = Vector3(
			clampf(_pointer_position.x, -0.24, 0.24),
			0.075,
			clampf(_pointer_position.z, -0.14, 0.14)
		)
	_tool.position = _tool.position.lerp(target, minf(1.0, delta * 18.0))
	_tool.rotation_degrees.z = lerpf(_tool.rotation_degrees.z, -18.0, minf(1.0, delta * 10.0))
	if _tip != null:
		_tip.position.y = -0.012 + sin(Time.get_ticks_msec() / 180.0) * 0.0012


func _update_gauges(heating: bool, delta: float) -> void:
	var color := Color(0.25, 0.55, 0.72)
	if heat >= green_min and heat <= green_max:
		color = Color(0.32, 1.0, 0.42)
	elif heat > green_max:
		color = Color(1.0, 0.32, 0.08)
	_tip_material.albedo_color = color
	_tip_material.emission = color
	_tip_material.emission_energy_multiplier = 1.2 + heat / 110.0 * 2.0
	_pad_material.albedo_color = color
	_pad_material.emission = color
	_pad_material.emission_energy_multiplier = 0.8 + heat / 110.0 * 2.0
	var count := _led_materials.size()
	for index in count:
		var lower := float(index) / float(count) * 110.0
		var upper := float(index + 1) / float(count) * 110.0
		var in_zone := upper > green_min and lower < green_max
		var lit := heat > lower
		var led_color := Color(0.04, 0.055, 0.05)
		var energy := 0.22
		if lit and heat > 98.0:
			led_color = Color(1.0, 0.12, 0.04)
			energy = 3.0
		elif lit and in_zone:
			led_color = Color(0.35, 1.0, 0.42)
			energy = 2.4
		elif lit and heat > green_max:
			led_color = Color(1.0, 0.45, 0.08)
			energy = 2.0
		elif lit:
			led_color = Color(0.7, 0.55, 0.2)
			energy = 1.0
		elif in_zone:
			led_color = Color(0.08, 0.28, 0.12)
			energy = 0.7
		var material := _led_materials[index]
		material.albedo_color = led_color
		material.emission = led_color
		material.emission_energy_multiplier = energy
		if heating and in_zone:
			material.emission_energy_multiplier += 0.4
	for index in _progress_segments.size():
		_progress_segments[index].visible = (
			float(index) / float(_progress_segments.size()) < progress
		)
	_damage_light.light_energy = maxf(0.0, _damage_light.light_energy - delta * 9.0)


func _on_pointer_press(local: Vector3) -> void:
	if (
		absf(local.z - _pad_z) < 0.08
		and local.x >= _pad_start - 0.04
		and local.x <= _pad_end + 0.04
	):
		_holding = true
		_play_sound("click")
		_warning_label.text = ""
	else:
		_warning_label.text = "CALIENTA EL PAD"
		_play_sound("error")


func _on_pointer_release(_local: Vector3) -> void:
	_holding = false


func _apply_overheat() -> void:
	_overheat_cooldown = 1.3
	burns += 1
	heat = 58.0
	damage = clampf(damage + 0.16, 0.0, 1.0)
	_damage_light.light_energy = 3.0
	_smoke.position = _tool.position + Vector3(0, 0.02, 0.06)
	_smoke.emitting = false
	_smoke.emitting = true
	_warning_label.text = "QUEMADO"
	_play_sound("error")
	if burns >= 3:
		_finish(0.0, "Has quemado el pad y el componente vecino.")


func _apply_damage(delta: float) -> void:
	if delta <= 0.0:
		return
	damage = clampf(damage + delta * 0.7, 0.0, 1.0)
	_damage_light.light_energy = 2.2
	_warning_label.text = "COMPONENTE FRAGIL"
	_play_sound("error")
	if damage >= 1.0:
		_finish(0.0, "El componente vecino se ha desprendido.")


func _complete() -> void:
	if completing:
		return
	completing = true
	_holding = false
	_sparks.emitting = false
	_solder_wire.visible = false
	_warning_label.text = ""
	_result_label.text = "PAD RESOLDADO"
	_result_label.visible = true
	_result_label.scale = Vector3.ONE * 0.65
	_play_sound("success")
	_smoke.position = _tool.position + Vector3(0, 0.02, 0.06)
	_smoke.emitting = false
	_smoke.emitting = true
	var score := 100.0 - burns * 16.0 - damage * 28.0
	score = Repair.score_for_time(score, elapsed, time_limit, 0.8)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_result_label, "scale", Vector3.ONE, 0.3)
	tween.tween_property(_pad_material, "emission_energy_multiplier", 4.0, 0.4)
	tween.set_parallel(false)
	tween.tween_interval(0.35)
	tween.tween_callback(func() -> void: _finish(score, "Pad resoldado sin dañar el componente."))


func debug_preview() -> void:
	heat = (green_min + green_max) * 0.5
	progress = 0.5
	_has_pointer = true
	_pointer_down = true
	_holding = true
	_pointer_position = Vector3(0.0, 0.0, _pad_z)
	_tool.position = Vector3(0.0, 0.075, 0.12)
	_warning_label.text = ""
	_update_gauges(true, 0.016)
	set_process(false)
