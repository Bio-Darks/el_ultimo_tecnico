class_name HeatPry3D
extends RepairMinigame3D

## Despegar la pantalla: calienta la junta con la pistola, comprueba que el
## calor está en la zona verde y arrastra la púa de izquierda a derecha.

var heat := 0.0
var green_min := 45.0
var green_max := 84.0
var slips := 0
var burns := 0

var _holding := false
var _last_x := 0.0
var _overheat_cooldown := 0.0
var _slip_cooldown := 0.0
var _seam_z := 0.146
var _seam_start := -0.225
var _seam_end := 0.225
var _screen_group: Node3D
var _seam_material: StandardMaterial3D
var _progress_segments: Array[MeshInstance3D] = []
var _heat_leds: Array[MeshInstance3D] = []
var _led_materials: Array[StandardMaterial3D] = []
var _tool: Node3D
var _tool_tip: MeshInstance3D
var _tool_tip_material: StandardMaterial3D
var _heat_cone: MeshInstance3D
var _heat_cone_material: StandardMaterial3D
var _heat_sparks: CPUParticles3D
var _smoke: CPUParticles3D
var _steam: CPUParticles3D
var _damage_light: OmniLight3D
var _result_label: Label3D
var _warning_label: Label3D


func _ready() -> void:
	super._ready()
	time_limit = 42.0
	_build_phone()
	_build_heat_strip()
	_build_tool()
	_build_effects()
	_set_title("DESPEGAR PANTALLA", "MANTEN PULSADO EN LA JUNTA Y ARRASTRA HACIA LA DERECHA")
	_apply_difficulty()


func _on_setup() -> void:
	_apply_difficulty()


func _on_started() -> void:
	_position_tool_idle()


func get_status() -> Dictionary:
	var status := super.get_status()
	status["heat"] = clampf(heat / 110.0, 0.0, 1.0)
	status["damage"] = clampf(maxf(float(burns) / 3.0, float(slips) / 4.0), 0.0, 1.0)
	status["burns"] = burns
	status["slips"] = slips
	return status


func _apply_difficulty() -> void:
	green_min = clampf(42.0 + difficulty * 16.0 - tool_bonus * 12.0 + precision * 14.0, 28.0, 76.0)
	green_max = clampf(
		84.0 - difficulty * 8.0 + tool_bonus * 10.0 - precision * 12.0, green_min + 10.0, 94.0
	)
	time_limit = maxf(28.0, 42.0 - precision * 12.0)


func _build_phone() -> void:
	var body_mat := ProcTextures.make_material(
		"metal", 501, Color(0.40, 0.42, 0.38), Vector2(1.4, 1.8)
	)
	var bezel_mat := ProcTextures.make_material("plastic", 503, Color(0.055, 0.06, 0.055))
	var glass_mat := ProcTextures.make_color_material(
		Color(0.014, 0.019, 0.025), Color(0.012, 0.025, 0.035), 0.55, true
	)
	var inner_mat := ProcTextures.make_material("metal", 509, Color(0.30, 0.31, 0.28))
	var glue_mat := ProcTextures.make_color_material(
		Color(0.36, 0.27, 0.10), Color(0.5, 0.35, 0.08), 0.3
	)
	var crack_mat := ProcTextures.make_color_material(
		Color(0.34, 0.41, 0.46), Color.BLACK, 0.0, true
	)
	PropKit.box(self, Vector3(0.56, 0.03, 0.34), Vector3(0, 0.015, 0), body_mat)
	PropKit.box(self, Vector3(0.53, 0.003, 0.31), Vector3(0, 0.0265, 0), inner_mat)
	for index in 8:
		PropKit.box(
			self,
			Vector3(0.045, 0.0015, 0.008),
			Vector3(-0.19 + index * 0.054, 0.028, 0.146),
			glue_mat
		)
	for side in [-1.0, 1.0]:
		PropKit.box(
			self, Vector3(0.008, 0.012, 0.06), Vector3(side * 0.284, 0.018, -0.06), bezel_mat
		)
		PropKit.box(
			self, Vector3(0.006, 0.008, 0.028), Vector3(side * 0.284, 0.018, 0.045), bezel_mat
		)

	_screen_group = Node3D.new()
	_screen_group.name = "LiftedScreen"
	add_child(_screen_group)
	PropKit.box(_screen_group, Vector3(0.53, 0.006, 0.305), Vector3(0, 0.0275, 0), bezel_mat)
	PropKit.box(_screen_group, Vector3(0.478, 0.0025, 0.272), Vector3(0, 0.0305, 0), glass_mat)
	PropKit.sheen_quad(
		_screen_group, Vector2(0.468, 0.264), Vector3(0, 0.032, 0), Vector3(90, 0, 0), 1.6
	)
	var rim_mat := ProcTextures.make_color_material(Color(0.14, 0.15, 0.14))
	PropKit.box(_screen_group, Vector3(0.51, 0.004, 0.008), Vector3(0, 0.0315, -0.158), rim_mat)
	PropKit.box(_screen_group, Vector3(0.51, 0.004, 0.008), Vector3(0, 0.0315, 0.158), rim_mat)
	PropKit.box(_screen_group, Vector3(0.008, 0.004, 0.33), Vector3(-0.263, 0.0315, 0), rim_mat)
	PropKit.box(_screen_group, Vector3(0.008, 0.004, 0.33), Vector3(0.263, 0.0315, 0), rim_mat)
	PropKit.box(
		_screen_group,
		Vector3(0.09, 0.003, 0.022),
		Vector3(0.0, 0.032, -0.144),
		ProcTextures.make_color_material(Color(0.008, 0.009, 0.008))
	)
	PropKit.cylinder(
		_screen_group,
		0.0085,
		0.003,
		Vector3(-0.195, 0.032, -0.125),
		ProcTextures.make_color_material(Color(0.004, 0.004, 0.005)),
		Vector3.ZERO,
		8
	)
	PropKit.torus(
		_screen_group, 0.0085, 0.0115, Vector3(-0.195, 0.0325, -0.125), rim_mat, Vector3.ZERO
	)
	PropKit.box(
		_screen_group,
		Vector3(0.05, 0.002, 0.005),
		Vector3(0, 0.032, -0.155),
		ProcTextures.make_color_material(Color(0.008, 0.008, 0.008))
	)
	PropKit.box(
		_screen_group,
		Vector3(0.06, 0.0015, 0.002),
		Vector3(0.0, 0.032, 0.135),
		ProcTextures.make_color_material(Color(0.1, 0.24, 0.28), Color(0.15, 0.5, 0.58), 0.4, true)
	)
	var crack_origin := Vector3(-0.14, 0.0322, -0.065)
	for index in 5:
		var angle := -2.3 + index * 0.65
		var length := 0.035 + index * 0.007
		var crack := PropKit.box(
			_screen_group,
			Vector3(0.0011, 0.001, length),
			crack_origin + Vector3(-sin(angle) * length * 0.5, 0.0, cos(angle) * length * 0.5),
			crack_mat,
			Vector3(0, -rad_to_deg(angle), 0)
		)
		crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for index in 2:
		PropKit.box(
			_screen_group,
			Vector3(0.022 + index * 0.018, 0.001, 0.0012),
			crack_origin + Vector3(0.035 + index * 0.018, 0, 0.022 + index * 0.012),
			crack_mat,
			Vector3(0, -20 + index * 26, 0)
		)
	# Junta perimetral estática.
	var seam_dark := ProcTextures.make_color_material(Color(0.10, 0.08, 0.05))
	PropKit.box(self, Vector3(0.51, 0.0015, 0.006), Vector3(0, 0.0318, -0.146), seam_dark)
	PropKit.box(self, Vector3(0.006, 0.0015, 0.32), Vector3(-0.258, 0.0318, 0), seam_dark)
	PropKit.box(self, Vector3(0.006, 0.0015, 0.32), Vector3(0.258, 0.0318, 0), seam_dark)
	PropKit.box(self, Vector3(0.51, 0.0015, 0.006), Vector3(0, 0.0318, 0.146), seam_dark)
	PropKit.box(
		self,
		Vector3(0.018, 0.002, 0.028),
		Vector3(-0.245, 0.0318, 0.146),
		ProcTextures.make_color_material(Color(0.03, 0.03, 0.025))
	)
	_build_seam()
	_build_screen_warning()


func _build_seam() -> void:
	_seam_material = StandardMaterial3D.new()
	_seam_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_seam_material.albedo_color = Color(0.25, 0.45, 0.55)
	_seam_material.emission_enabled = true
	_seam_material.emission = Color(0.2, 0.6, 0.8)
	_seam_material.emission_energy_multiplier = 1.4
	_seam_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var count := 16
	var travel := _seam_end - _seam_start
	for index in count:
		var x := _seam_start + travel * (index + 0.5) / float(count)
		PropKit.box(
			self,
			Vector3(travel / float(count) - 0.001, 0.0025, 0.008),
			Vector3(x, 0.0322, 0.148),
			_seam_material
		)
	var progress_material := StandardMaterial3D.new()
	progress_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	progress_material.albedo_color = Color(0.86, 1.0, 0.88)
	progress_material.emission_enabled = true
	progress_material.emission = Color(0.78, 1.0, 0.86)
	progress_material.emission_energy_multiplier = 3.0
	for index in count:
		var x := _seam_start + travel * (index + 0.5) / float(count)
		var segment := PropKit.box(
			self,
			Vector3(travel / float(count) - 0.002, 0.002, 0.004),
			Vector3(x, 0.0335, 0.148),
			progress_material
		)
		segment.visible = false
		_progress_segments.append(segment)


func _build_screen_warning() -> void:
	_warning_label = PropKit.billboard_label(
		self, "", Vector3(0.0, 0.06, 0.02), 12, Color(1.0, 0.35, 0.2), 0.0011, 2
	)
	_warning_label.no_depth_test = true


func _build_heat_strip() -> void:
	var count := 10
	var led_start := -0.21
	var led_step := 0.0467
	for index in count:
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(0.03, 0.04, 0.035)
		material.emission_enabled = true
		material.emission = Color(0.05, 0.08, 0.06)
		material.emission_energy_multiplier = 0.2
		var led := PropKit.box(
			self,
			Vector3(0.035, 0.005, 0.010),
			Vector3(led_start + index * led_step, 0.008, 0.205),
			material
		)
		_heat_leds.append(led)
		_led_materials.append(material)
	PropKit.box(
		self,
		Vector3(0.48, 0.002, 0.024),
		Vector3(0.0, 0.0055, 0.205),
		ProcTextures.make_color_material(Color(0.05, 0.06, 0.05))
	)


func _build_tool() -> void:
	var metal := ProcTextures.make_color_material(Color(0.48, 0.48, 0.42))
	var dark := ProcTextures.make_color_material(Color(0.055, 0.055, 0.05))
	var red := ProcTextures.make_color_material(Color(0.46, 0.10, 0.055))
	var warning := ProcTextures.make_color_material(
		Color(0.72, 0.55, 0.12), Color(0.8, 0.58, 0.1), 0.2, true
	)
	_tool = Node3D.new()
	_tool.name = "HeatPryTool"
	_tool.position = Vector3(-0.205, 0.07, 0.05)
	add_child(_tool)
	PropKit.cylinder(_tool, 0.014, 0.12, Vector3(0, 0.005, -0.03), dark, Vector3(90, 0, 0), 8)
	PropKit.cylinder(_tool, 0.015, 0.018, Vector3(0, 0.005, -0.07), red, Vector3(90, 0, 0), 8)
	PropKit.cylinder(_tool, 0.015, 0.018, Vector3(0, 0.005, -0.03), red, Vector3(90, 0, 0), 8)
	PropKit.cylinder(_tool, 0.013, 0.016, Vector3(0, 0.005, -0.095), warning, Vector3(90, 0, 0), 8)
	PropKit.cylinder(_tool, 0.008, 0.07, Vector3(0, 0.002, 0.055), metal, Vector3(90, 0, 0), 6)
	PropKit.cone(_tool, 0.016, 0.006, 0.03, Vector3(0, -0.012, 0.095), metal, Vector3(90, 0, 0), 8)
	var nozzle_ring := PropKit.torus(
		_tool,
		0.014,
		0.018,
		Vector3(0, -0.012, 0.092),
		ProcTextures.make_color_material(
			Color(0.65, 0.22, 0.04), Color(1.0, 0.24, 0.02), 1.2, true
		),
		Vector3(90, 0, 0)
	)
	nozzle_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	PropKit.box(_tool, Vector3(0.011, 0.003, 0.07), Vector3(0, -0.028, 0.085), metal)
	PropKit.box(_tool, Vector3(0.014, 0.002, 0.014), Vector3(0, -0.029, 0.118), dark)
	PropKit.box(_tool, Vector3(0.03, 0.001, 0.012), Vector3(0, 0.014, -0.055), dark)
	PropKit.label(
		_tool,
		"PRY-9",
		Vector3(0.0, 0.015, -0.055),
		7,
		Color(0.8, 0.7, 0.52),
		Vector3(-90, 0, 0),
		0.001
	)
	_tool_tip_material = StandardMaterial3D.new()
	_tool_tip_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tool_tip_material.albedo_color = Color(0.55, 0.2, 0.05)
	_tool_tip_material.emission_enabled = true
	_tool_tip_material.emission = Color(1.0, 0.25, 0.03)
	_tool_tip_material.emission_energy_multiplier = 1.4
	_tool_tip = PropKit.cylinder(
		_tool, 0.006, 0.004, Vector3(0, -0.035, 0.105), _tool_tip_material, Vector3.ZERO, 8
	)
	_heat_cone_material = StandardMaterial3D.new()
	_heat_cone_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_heat_cone_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_heat_cone_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_heat_cone_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_heat_cone_material.albedo_color = Color(1.0, 0.35, 0.08, 0.22)
	_heat_cone_material.emission_enabled = true
	_heat_cone_material.emission = Color(1.0, 0.3, 0.04)
	_heat_cone_material.emission_energy_multiplier = 1.8
	_heat_cone = PropKit.cone(
		_tool, 0.035, 0.003, 0.05, Vector3(0, -0.02, 0.098), _heat_cone_material, Vector3.ZERO, 10
	)
	_heat_cone.visible = false


func _build_effects() -> void:
	_heat_sparks = _make_particles(12, 0.32, 0.004, Color(1.0, 0.45, 0.08, 1.0), true)
	_heat_sparks.position = _tool.position + Vector3(0, -0.03, 0.1)
	_heat_sparks.direction = Vector3(0, -0.2, 1)
	_heat_sparks.spread = 50.0
	_heat_sparks.gravity = Vector3(0, 0.08, 0)
	_heat_sparks.initial_velocity_min = 0.02
	_heat_sparks.initial_velocity_max = 0.12
	_smoke = _make_particles(20, 1.7, 0.028, Color(0.34, 0.34, 0.30, 0.5))
	_smoke.one_shot = true
	_smoke.position = _tool.position + Vector3(0, -0.04, 0.1)
	_smoke.direction = Vector3(0, 1, 0)
	_smoke.spread = 25.0
	_smoke.gravity = Vector3(0, 0.12, 0)
	_smoke.initial_velocity_min = 0.02
	_smoke.initial_velocity_max = 0.08
	_smoke.lifetime = 2.1
	_steam = _make_particles(36, 1.7, 0.035, Color(0.72, 0.72, 0.62, 0.45))
	_steam.one_shot = true
	_steam.position = Vector3(0, 0.06, 0.05)
	_steam.direction = Vector3(0, 1, 0)
	_steam.spread = 55.0
	_steam.gravity = Vector3(0, 0.16, 0)
	_steam.initial_velocity_min = 0.03
	_steam.initial_velocity_max = 0.18
	_steam.lifetime = 2.2
	_damage_light = OmniLight3D.new()
	_damage_light.position = Vector3(0.0, 0.14, 0.05)
	_damage_light.light_color = Color(1.0, 0.12, 0.03)
	_damage_light.light_energy = 0.0
	_damage_light.omni_range = 0.9
	_damage_light.shadow_enabled = false
	add_child(_damage_light)
	_result_label = PropKit.billboard_label(
		self, "", Vector3(0.0, 0.09, -0.02), 18, Color(0.45, 1.0, 0.55), 0.0014, 2
	)
	_result_label.no_depth_test = true
	_result_label.visible = false


func _tick(delta: float) -> void:
	_overheat_cooldown = maxf(0.0, _overheat_cooldown - delta)
	_slip_cooldown = maxf(0.0, _slip_cooldown - delta)
	var heating := (
		_holding
		and _pointer_down
		and _has_pointer
		and absf(_pointer_position.z - _seam_z) < 0.055
		and _pointer_position.x > _seam_start - 0.04
		and _pointer_position.x < _seam_end + 0.04
	)
	if heating:
		heat = minf(112.0, heat + (48.0 + difficulty * 18.0) * delta)
		_heat_sparks.emitting = true
		_heat_cone.visible = true
	else:
		heat = maxf(0.0, heat - (33.0 + tool_bonus * 5.0) * delta)
		_heat_sparks.emitting = false
		_heat_cone.visible = false
	if heat > 100.0 and _overheat_cooldown <= 0.0:
		_apply_overheat()
	_update_tool(delta)
	_update_gauges(heating, delta)
	if progress >= 1.0:
		_complete()


func _update_tool(delta: float) -> void:
	var target_x := -0.2
	if _has_pointer:
		target_x = clampf(_pointer_position.x, -0.225, 0.225)
	var target_y := 0.075 + sin(Time.get_ticks_msec() / 240.0) * 0.0016
	_tool.position.x = lerpf(_tool.position.x, target_x, minf(1.0, delta * 20.0))
	_tool.position.y = lerpf(_tool.position.y, target_y, minf(1.0, delta * 8.0))
	_tool.rotation_degrees.z = lerpf(_tool.rotation_degrees.z, (_pointer_position.x) * 18.0, 0.12)
	_heat_sparks.position = _tool.position + Vector3(0, -0.035, 0.1)


func _update_gauges(heating: bool, delta: float) -> void:
	var color := Color(0.25, 0.55, 0.72)
	if heat >= green_min and heat <= green_max:
		color = Color(0.32, 1.0, 0.42)
	elif heat > green_max:
		color = Color(1.0, 0.32, 0.08)
	var pulse := 0.75 + 0.25 * sin(Time.get_ticks_msec() / 110.0)
	var seam_energy := 0.55 + pulse * 0.55
	if heating or (heat >= green_min and heat <= green_max):
		seam_energy += 0.8
	if heat > green_max:
		seam_energy += 0.8
	_seam_material.albedo_color = color
	_seam_material.emission = color
	_seam_material.emission_energy_multiplier = seam_energy
	_tool_tip_material.albedo_color = color
	_tool_tip_material.emission = color
	_tool_tip_material.emission_energy_multiplier = 0.8 + pulse * 1.8
	_heat_cone_material.albedo_color = Color(color.r, color.g, color.b, 0.12 + pulse * 0.16)
	_heat_cone_material.emission = color
	_heat_cone_material.emission_energy_multiplier = 1.0 + pulse * 1.6
	_heat_cone.scale = Vector3(1.0, 0.8 + heat / 140.0, 1.0)

	var led_count := _led_materials.size()
	for index in led_count:
		var lower := float(index) / float(led_count) * 110.0
		var upper := float(index + 1) / float(led_count) * 110.0
		var in_zone := upper > green_min and lower < green_max
		var lit := heat > lower
		var led_color := Color(0.04, 0.055, 0.05)
		var energy := 0.22
		if lit and heat > 100.0:
			led_color = Color(1.0, 0.12, 0.04)
			energy = 3.0
		elif lit and in_zone:
			led_color = Color(0.35, 1.0, 0.42)
			energy = 2.4
		elif lit and heat > green_max:
			led_color = Color(1.0, 0.45, 0.08)
			energy = 2.2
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
			material.emission_energy_multiplier += pulse * 0.4
	for index in _progress_segments.size():
		_progress_segments[index].visible = (
			float(index) / float(_progress_segments.size()) < progress
		)
	_damage_light.light_energy = maxf(0.0, _damage_light.light_energy - delta * 9.0)


func _on_pointer_press(local: Vector3) -> void:
	if _is_on_seam(local):
		var progress_x := _seam_start + (_seam_end - _seam_start) * progress
		if local.x > progress_x + 0.09:
			_warning_label.text = "SIGUE LA JUNTA"
			return
		_holding = true
		_last_x = local.x
		_play_sound("click")
		_warning_label.text = ""
	else:
		_warning_label.text = "TOCA LA JUNTA"


func _on_pointer_move(local: Vector3, pressed: bool) -> void:
	if not _holding or not pressed:
		return
	var delta_x := local.x - _last_x
	_last_x = local.x
	if delta_x <= 0.0008:
		return
	if heat >= green_min and heat <= green_max:
		progress = clampf(progress + delta_x / (_seam_end - _seam_start), 0.0, 1.0)
	elif heat < green_min:
		_slip()
	elif heat > green_max:
		_set_detail("DEMASIADO CALOR", Color(1.0, 0.35, 0.15))


func _on_pointer_release(_local: Vector3) -> void:
	_holding = false


func _is_on_seam(local: Vector3) -> bool:
	return (
		absf(local.z - _seam_z) <= 0.06
		and local.x >= _seam_start - 0.035
		and local.x <= _seam_end + 0.035
	)


func _slip() -> void:
	if _slip_cooldown > 0.0:
		return
	_slip_cooldown = 0.75
	slips += 1
	_damage_light.light_energy = 1.2
	_play_sound("error")
	_warning_label.text = "FRIO: LA PUA RESBALA"
	_set_detail("JUNTA FRIA", Color(1.0, 0.55, 0.3))
	heat = maxf(0.0, heat - 4.0)
	if slips >= 4:
		_finish(0.0, "El adhesivo está frío y la púa resbala.")


func _apply_overheat() -> void:
	_overheat_cooldown = 1.4
	burns += 1
	heat = 62.0
	_play_sound("error")
	_damage_light.light_energy = 3.2
	_smoke.position = _tool.position + Vector3(0, -0.04, 0.1)
	_smoke.emitting = false
	_smoke.emitting = true
	_warning_label.text = "QUEMADO"
	_set_detail("EXCESO DE CALOR", Color(1.0, 0.25, 0.12))
	if burns >= 3:
		_finish(0.0, "Demasiado calor: el panel está quemado.")


func _complete() -> void:
	if completing:
		return
	completing = true
	_holding = false
	_heat_sparks.emitting = false
	_heat_cone.visible = false
	_warning_label.text = ""
	_result_label.text = "PANTALLA LIBERADA"
	_result_label.visible = true
	_result_label.scale = Vector3.ONE * 0.65
	var score := 100.0 - burns * 18.0 - slips * 6.0
	score = Repair.score_for_time(score, elapsed, time_limit, 0.8)
	_play_sound("success")
	_steam.position = Vector3(0.0, 0.06, 0.04)
	_steam.emitting = false
	_steam.emitting = true
	var lift := create_tween()
	lift.set_parallel(true)
	lift.tween_property(_screen_group, "position", Vector3(0.0, 0.105, -0.025), 0.9).set_trans(
		Tween.TRANS_CUBIC
	)
	lift.tween_property(_screen_group, "rotation_degrees", Vector3(-28, 0, 4), 0.9).set_trans(
		Tween.TRANS_CUBIC
	)
	lift.tween_property(_result_label, "scale", Vector3.ONE, 0.3)
	lift.set_parallel(false)
	lift.tween_interval(0.25)
	lift.tween_callback(
		func() -> void: _finish(score, "Junta despegada. Pantalla levantada sin daños graves.")
	)


func _position_tool_idle() -> void:
	_tool.position = Vector3(-0.205, 0.075, 0.05)


func debug_preview() -> void:
	heat = (green_min + green_max) * 0.5
	progress = 0.45
	_has_pointer = true
	_pointer_down = true
	_holding = true
	_pointer_position = Vector3(-0.205, 0.0, _seam_z)
	_tool.position = Vector3(-0.205, 0.075, 0.05)
	_warning_label.text = ""
	_result_label.visible = false
	_update_gauges(true, 0.016)
	_heat_cone.visible = true
	_heat_sparks.emitting = true
	set_process(false)
