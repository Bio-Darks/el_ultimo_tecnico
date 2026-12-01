class_name Cleaning3D
extends RepairMinigame3D

## Limpiar la placa: arrastra el algodón sobre la corrosión, ilumina la
## zona limpia y evita el chip frágil marcado en rojo.

var _patches: Array[Dictionary] = []
var _initial_dirt := 0.0
var _remaining_dirt := 0.0
var _brush_radius := 0.05
var _brush: Node3D
var _brush_indicator: MeshInstance3D
var _indicator_material: StandardMaterial3D
var _scrubbing := false
var _damage_cooldown := 0.0
var _clean_sound_cooldown := 0.0
var _sparkle_cooldown := 0.0
var _chip_center := Vector2(0.07, 0.0)
var _chip_half := Vector2(0.058, 0.044)
var _chip_node: Node3D
var _chip_outline_material: StandardMaterial3D
var _chip_warning: Label3D
var _clean_sparkles: CPUParticles3D
var _dirt_puff: CPUParticles3D
var _damage_light: OmniLight3D
var _progress_leds: Array[MeshInstance3D] = []
var _progress_materials: Array[StandardMaterial3D] = []
var _clean_overlay: MeshInstance3D
var _clean_overlay_material: StandardMaterial3D
var _result_label: Label3D
var _warning_label: Label3D


func _ready() -> void:
	super._ready()
	time_limit = 42.0
	_build_board()
	_build_chip()
	_build_brush()
	_build_gauges()
	_build_effects()
	_build_dirt()
	_set_title("LIMPIAR PLACA", "ARRASTRA EL ALGODON · EVITA EL CHIP ROJO")
	_apply_difficulty()
	_update_progress_display()


func _on_setup() -> void:
	_apply_difficulty()


func get_status() -> Dictionary:
	var status := super.get_status()
	status["dirt"] = clampf(_remaining_dirt / maxf(0.001, _initial_dirt), 0.0, 1.0)
	status["chip_safe"] = damage < 1.0
	return status


func _apply_difficulty() -> void:
	_brush_radius = clampf(
		0.052 - difficulty * 0.012 + tool_bonus * 0.018 - precision * 0.02, 0.028, 0.07
	)
	time_limit = maxf(28.0, 42.0 - precision * 12.0)


func _build_board() -> void:
	var frame := ProcTextures.make_color_material(Color(0.045, 0.05, 0.045))
	var pcb := ProcTextures.make_color_material(Color(0.014, 0.038, 0.022))
	var gold := ProcTextures.make_color_material(Color(0.14, 0.10, 0.035))
	var tin := ProcTextures.make_color_material(Color(0.05, 0.055, 0.05))
	var black := ProcTextures.make_color_material(Color(0.025, 0.028, 0.025))
	PropKit.box(self, Vector3(0.56, 0.032, 0.34), Vector3(0, 0.016, 0), frame)
	PropKit.box(self, Vector3(0.5, 0.005, 0.27), Vector3(0, 0.0335, 0), pcb)
	var rim := ProcTextures.make_color_material(Color(0.05, 0.055, 0.05))
	PropKit.box(self, Vector3(0.54, 0.005, 0.012), Vector3(0, 0.034, -0.158), rim)
	PropKit.box(self, Vector3(0.54, 0.005, 0.012), Vector3(0, 0.034, 0.158), rim)
	PropKit.box(self, Vector3(0.012, 0.005, 0.326), Vector3(-0.264, 0.034, 0), rim)
	PropKit.box(self, Vector3(0.012, 0.005, 0.326), Vector3(0.264, 0.034, 0), rim)
	for index in 4:
		PropKit.cylinder(
			self,
			0.007,
			0.004,
			Vector3(-0.235 + (index % 2) * 0.47, 0.036, -0.14 + int(index / 2.0) * 0.28),
			tin,
			Vector3.ZERO,
			6
		)
	PropKit.box(
		self,
		Vector3(0.53, 0.004, 0.012),
		Vector3(0, 0.023, 0.16),
		ProcTextures.make_color_material(Color(0.08, 0.09, 0.075))
	)
	for index in 8:
		PropKit.box(
			self,
			Vector3(0.36, 0.0015, 0.0016),
			Vector3(-0.04 + (index % 3) * 0.03, 0.036, -0.1 + index * 0.026),
			gold
		)
	for index in 5:
		PropKit.box(
			self, Vector3(0.0016, 0.0015, 0.2), Vector3(-0.19 + index * 0.085, 0.036, -0.01), tin
		)
	for index in 4:
		PropKit.cylinder(
			self, 0.004, 0.003, Vector3(-0.22 + index * 0.147, 0.037, 0.115), gold, Vector3.ZERO, 6
		)
	PropKit.box(self, Vector3(0.1, 0.014, 0.08), Vector3(-0.14, 0.043, -0.07), tin)
	PropKit.box(self, Vector3(0.06, 0.008, 0.05), Vector3(-0.02, 0.040, 0.08), black)
	PropKit.box(self, Vector3(0.035, 0.006, 0.03), Vector3(0.19, 0.039, -0.09), black)
	PropKit.box(self, Vector3(0.04, 0.004, 0.025), Vector3(-0.2, 0.038, 0.065), black)
	for index in 4:
		PropKit.cylinder(
			self,
			0.008,
			0.014,
			Vector3(0.16 + index * 0.02, 0.043, 0.075),
			ProcTextures.make_material("metal", 713 + index, Color(0.55, 0.55, 0.5)),
			Vector3.ZERO,
			8
		)
	for index in 7:
		PropKit.box(
			self, Vector3(0.006, 0.003, 0.018), Vector3(-0.16 + index * 0.013, 0.038, 0.126), gold
		)
	_clean_overlay_material = StandardMaterial3D.new()
	_clean_overlay_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_clean_overlay_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_clean_overlay_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_clean_overlay_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_clean_overlay_material.albedo_color = Color(0.22, 0.55, 0.38, 0.0)
	_clean_overlay_material.emission_enabled = true
	_clean_overlay_material.emission = Color(0.16, 0.5, 0.3)
	_clean_overlay_material.emission_energy_multiplier = 0.35
	_clean_overlay = PropKit.quad(
		self, Vector2(0.48, 0.25), Vector3(0, 0.0362, 0), _clean_overlay_material, Vector3(90, 0, 0)
	)


func _build_chip() -> void:
	var chip_mat := ProcTextures.make_material("plastic", 721, Color(0.035, 0.04, 0.035))
	_chip_node = Node3D.new()
	_chip_node.name = "FragileChip"
	_chip_node.position = Vector3(_chip_center.x, 0.0, _chip_center.y)
	add_child(_chip_node)
	PropKit.box(_chip_node, Vector3(0.11, 0.012, 0.085), Vector3(0, 0.044, 0), chip_mat)
	var pin_mat := ProcTextures.make_color_material(Color(0.55, 0.50, 0.30))
	for side in [-1.0, 1.0]:
		for index in 4:
			PropKit.box(
				_chip_node,
				Vector3(0.012, 0.003, 0.006),
				Vector3(side * 0.058, 0.041, -0.03 + index * 0.02),
				pin_mat
			)

	_chip_outline_material = StandardMaterial3D.new()
	_chip_outline_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_chip_outline_material.albedo_color = Color(1.0, 0.12, 0.04)
	_chip_outline_material.emission_enabled = true
	_chip_outline_material.emission = Color(1.0, 0.08, 0.02)
	_chip_outline_material.emission_energy_multiplier = 2.0
	PropKit.box(
		_chip_node, Vector3(0.12, 0.002, 0.004), Vector3(0, 0.038, -0.047), _chip_outline_material
	)
	PropKit.box(
		_chip_node, Vector3(0.12, 0.002, 0.004), Vector3(0, 0.038, 0.047), _chip_outline_material
	)
	PropKit.box(
		_chip_node, Vector3(0.004, 0.002, 0.098), Vector3(-0.06, 0.038, 0), _chip_outline_material
	)
	PropKit.box(
		_chip_node, Vector3(0.004, 0.002, 0.098), Vector3(0.06, 0.038, 0), _chip_outline_material
	)
	_chip_warning = PropKit.billboard_label(
		_chip_node, "NO TOCAR", Vector3(0, 0.062, 0.04), 9, Color(1.0, 0.35, 0.2), 0.0009, 2
	)
	_chip_warning.no_depth_test = true


func _build_brush() -> void:
	var wood := ProcTextures.make_material("wood", 731, Color(0.55, 0.42, 0.26))
	var cotton := ProcTextures.make_color_material(
		Color(0.86, 0.86, 0.78), Color(0.22, 0.22, 0.18), 0.2
	)
	_brush = Node3D.new()
	_brush.name = "CottonBrush"
	_brush.position = Vector3(-0.08, 0.07, 0.18)
	add_child(_brush)
	PropKit.cylinder(_brush, 0.005, 0.095, Vector3(0, 0.05, -0.03), wood, Vector3(30, 0, 0), 6)
	PropKit.sphere(_brush, 0.01, Vector3(0, 0.012, 0.014), cotton, 8, 5)
	PropKit.sphere(_brush, 0.007, Vector3(0.007, 0.016, 0.02), cotton, 7, 4)
	_indicator_material = StandardMaterial3D.new()
	_indicator_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_indicator_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_indicator_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_indicator_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_indicator_material.albedo_color = Color(0.5, 1.0, 0.7, 0.10)
	_indicator_material.emission_enabled = true
	_indicator_material.emission = Color(0.4, 1.0, 0.6)
	_indicator_material.emission_energy_multiplier = 0.5
	_brush_indicator = PropKit.cylinder(
		self, 1.0, 0.0006, Vector3(-0.08, 0.037, 0.18), _indicator_material, Vector3.ZERO, 16
	)
	_brush_indicator.visible = false


func _build_gauges() -> void:
	for index in 8:
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(0.03, 0.04, 0.035)
		material.emission_enabled = true
		material.emission = Color(0.04, 0.07, 0.05)
		material.emission_energy_multiplier = 0.3
		var led := PropKit.box(
			self,
			Vector3(0.036, 0.006, 0.009),
			Vector3(-0.205 + index * 0.058, 0.009, 0.19),
			material
		)
		_progress_leds.append(led)
		_progress_materials.append(material)
	_warning_label = PropKit.billboard_label(
		self, "", Vector3(0.0, 0.07, 0.06), 11, Color(1.0, 0.45, 0.2), 0.0011, 2
	)
	_warning_label.no_depth_test = true
	_result_label = PropKit.billboard_label(
		self, "", Vector3(0.0, 0.1, -0.02), 17, Color(0.45, 1.0, 0.55), 0.0013, 2
	)
	_result_label.no_depth_test = true
	_result_label.visible = false


func _build_effects() -> void:
	_clean_sparkles = _make_particles(18, 0.5, 0.004, Color(0.55, 1.0, 0.65, 1.0), true)
	_clean_sparkles.one_shot = true
	_clean_sparkles.gravity = Vector3(0, 0.03, 0)
	_clean_sparkles.initial_velocity_min = 0.02
	_clean_sparkles.initial_velocity_max = 0.12
	_dirt_puff = _make_particles(12, 0.6, 0.007, Color(0.35, 0.30, 0.14, 0.6))
	_dirt_puff.one_shot = true
	_dirt_puff.gravity = Vector3(0, -0.12, 0)
	_dirt_puff.initial_velocity_min = 0.02
	_dirt_puff.initial_velocity_max = 0.1
	_damage_light = OmniLight3D.new()
	_damage_light.position = Vector3(0.07, 0.14, 0.0)
	_damage_light.light_color = Color(1.0, 0.1, 0.03)
	_damage_light.light_energy = 0.0
	_damage_light.omni_range = 0.8
	_damage_light.shadow_enabled = false
	add_child(_damage_light)


func _build_dirt() -> void:
	var count := 44 + int(round(difficulty * 14.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 424242
	var colors := [
		Color(0.10, 0.12, 0.035),
		Color(0.17, 0.12, 0.045),
		Color(0.08, 0.15, 0.05),
		Color(0.19, 0.16, 0.06),
		Color(0.12, 0.18, 0.04),
	]
	for index in count:
		var position := Vector2.ZERO
		var valid := false
		for _attempt in 24:
			position = Vector2(rng.randf_range(-0.235, 0.235), rng.randf_range(-0.12, 0.12))
			var dx := absf(position.x - _chip_center.x) - _chip_half.x
			var dz := absf(position.y - _chip_center.y) - _chip_half.y
			if dx > 0.018 or dz > 0.018:
				valid = not _is_blocked(position)
				if valid:
					break
		if not valid:
			continue
		var amount := rng.randf_range(0.55, 1.0)
		var radius := rng.randf_range(0.008, 0.019)
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = colors[index % colors.size()]
		material.albedo_color.a = 0.96
		material.roughness = 1.0
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		var node := Node3D.new()
		node.position = Vector3(position.x, 0.0365, position.y)
		add_child(node)
		PropKit.cylinder(
			node, radius, 0.0015, Vector3.ZERO, material, Vector3(rng.randf_range(-8, 8), 0, 0), 7
		)
		var speck_material := material.duplicate() as StandardMaterial3D
		speck_material.albedo_color = material.albedo_color.darkened(0.25)
		PropKit.cylinder(
			node,
			radius * 0.45,
			0.0012,
			Vector3(radius * 0.7, 0.001, radius * 0.2),
			speck_material,
			Vector3.ZERO,
			6
		)
		(
			_patches
			. append(
				{
					"node": node,
					"position": position,
					"amount": amount,
					"max": amount,
					"radius": radius,
					"main_material": material,
					"speck_material": speck_material,
				}
			)
		)
		_initial_dirt += amount
		_remaining_dirt += amount
	if _patches.is_empty():
		_initial_dirt = 1.0
		_remaining_dirt = 1.0


func _is_blocked(point: Vector2) -> bool:
	var blockers := [
		Rect2(-0.215, -0.135, 0.15, 0.13),
		Rect2(-0.075, 0.035, 0.11, 0.09),
		Rect2(0.155, -0.125, 0.07, 0.08),
		Rect2(-0.235, 0.035, 0.08, 0.07),
		Rect2(0.135, 0.045, 0.1, 0.07),
		Rect2(-0.25, 0.11, 0.5, 0.03),
	]
	for blocker in blockers:
		if blocker.has_point(point):
			return true
	return false


func _tick(delta: float) -> void:
	_damage_cooldown = maxf(0.0, _damage_cooldown - delta)
	_clean_sound_cooldown = maxf(0.0, _clean_sound_cooldown - delta)
	_sparkle_cooldown = maxf(0.0, _sparkle_cooldown - delta)
	_update_brush(delta)
	_update_chip_visual(delta)
	if _scrubbing:
		_scrub(_pointer_position, delta)
	else:
		_brush_indicator.visible = false
	_clean_overlay_material.albedo_color.a = lerpf(
		_clean_overlay_material.albedo_color.a, progress * 0.06, delta * 3.0
	)
	_damage_light.light_energy = maxf(0.0, _damage_light.light_energy - delta * 8.0)
	if progress >= 0.94 and not completing:
		_complete()


func _update_brush(delta: float) -> void:
	var target := Vector3(-0.06, 0.072, 0.16)
	if _has_pointer:
		target = Vector3(
			clampf(_pointer_position.x, -0.27, 0.27),
			0.072,
			clampf(_pointer_position.z, -0.16, 0.16)
		)
	_brush.position = _brush.position.lerp(target, minf(1.0, delta * 22.0))
	_brush_indicator.position = Vector3(_brush.position.x, 0.037, _brush.position.z)
	_brush_indicator.scale = Vector3(_brush_radius, 1.0, _brush_radius)
	_brush.rotation_degrees.y += delta * (420.0 if _scrubbing else 30.0)
	_brush_indicator.visible = _scrubbing


func _update_chip_visual(_delta: float) -> void:
	if _chip_outline_material == null:
		return
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 150.0)
	_chip_outline_material.emission_energy_multiplier = 0.8 + pulse * 1.2
	_chip_warning.modulate = Color(1.0, 0.3 + pulse * 0.2, 0.15)
	if _chip_node != null:
		_chip_node.position.x = _chip_center.x + sin(Time.get_ticks_msec() / 30.0) * 0.0006


func _scrub(local: Vector3, delta: float) -> void:
	if local.x < -0.25 or local.x > 0.25 or local.z < -0.135 or local.z > 0.135:
		return
	_brush_indicator.visible = true
	var in_chip := (
		absf(local.x - _chip_center.x) < _chip_half.x + 0.008
		and absf(local.z - _chip_center.y) < _chip_half.y + 0.008
	)
	if in_chip:
		_damage_chip(delta)
	var cleaned_this_tick := false
	for patch in _patches:
		var amount := float(patch["amount"])
		if amount <= 0.0:
			continue
		var position: Vector2 = patch["position"]
		var radius := float(patch["radius"])
		if (
			Vector2(local.x - position.x, local.z - position.y).length()
			> _brush_radius + radius * 0.35
		):
			continue
		var removed := minf(amount, (1.8 + tool_bonus * 0.7) * delta)
		patch["amount"] = amount - removed
		_remaining_dirt = maxf(0.0, _remaining_dirt - removed)
		var ratio := clampf(float(patch["amount"]) / float(patch["max"]), 0.0, 1.0)
		var material: StandardMaterial3D = patch["main_material"]
		material.albedo_color.a = 0.85 * ratio
		var speck: StandardMaterial3D = patch["speck_material"]
		speck.albedo_color.a = 0.8 * ratio
		var node: Node3D = patch["node"]
		node.scale = Vector3.ONE * lerpf(0.35, 1.0, ratio)
		if float(patch["amount"]) <= 0.015:
			node.visible = false
			_remaining_dirt = maxf(0.0, _remaining_dirt - float(patch["amount"]))
			patch["amount"] = 0.0
			_spawn_clean_sparkle(position)
		cleaned_this_tick = true
	if cleaned_this_tick and _clean_sound_cooldown <= 0.0:
		_clean_sound_cooldown = 0.16
		_play_sound("clean")
	progress = clampf(1.0 - _remaining_dirt / maxf(0.001, _initial_dirt), 0.0, 1.0)
	_update_progress_display()


func _damage_chip(delta: float) -> void:
	if _damage_cooldown > 0.0:
		return
	if delta <= 0.0:
		return
	damage = clampf(damage + delta * 0.95, 0.0, 1.0)
	_damage_cooldown = 0.18
	_damage_light.light_energy = 2.4
	_warning_label.text = "CHIP FRAGIL"
	_play_sound("error")
	if damage >= 1.0:
		_finish(0.0, "Has arrancado un componente de la placa.")


func _spawn_clean_sparkle(position: Vector2) -> void:
	if _sparkle_cooldown > 0.0:
		return
	_sparkle_cooldown = 0.1
	_clean_sparkles.position = Vector3(position.x, 0.045, position.y)
	_clean_sparkles.emitting = false
	_clean_sparkles.emitting = true


func _update_progress_display() -> void:
	var lit := int(round(progress * _progress_materials.size()))
	for index in _progress_materials.size():
		var material := _progress_materials[index]
		if index < lit:
			material.albedo_color = Color(0.35, 1.0, 0.5)
			material.emission = Color(0.25, 1.0, 0.45)
			material.emission_energy_multiplier = 2.0
		else:
			material.albedo_color = Color(0.03, 0.04, 0.035)
			material.emission = Color(0.04, 0.07, 0.05)
			material.emission_energy_multiplier = 0.3
	var detail_color := Color(0.6, 1.0, 0.65) if damage < 0.4 else Color(1.0, 0.4, 0.25)
	if damage >= 0.4:
		_set_detail("DAÑO %d%%" % int(round(damage * 100.0)), detail_color)


func _on_pointer_press(local: Vector3) -> void:
	if local.x < -0.27 or local.x > 0.27 or local.z < -0.16 or local.z > 0.16:
		_warning_label.text = "ARRASTRA SOBRE LA PLACA"
		return
	_scrubbing = true
	_brush_indicator.visible = true
	_play_sound("click")


func _on_pointer_move(local: Vector3, _pressed: bool) -> void:
	_brush.position.x = lerpf(_brush.position.x, local.x, 0.5)
	_brush.position.z = lerpf(_brush.position.z, local.z, 0.5)


func _on_pointer_release(_local: Vector3) -> void:
	_scrubbing = false
	_brush_indicator.visible = false


func debug_preview() -> void:
	var remaining := 0.0
	for index in _patches.size():
		var patch: Dictionary = _patches[index]
		var node: Node3D = patch["node"]
		if index % 3 == 0:
			patch["amount"] = 0.0
			node.visible = false
		else:
			remaining += float(patch["amount"])
	_remaining_dirt = remaining
	progress = clampf(1.0 - remaining / maxf(0.001, _initial_dirt), 0.0, 1.0)
	_has_pointer = true
	_pointer_down = true
	_scrubbing = true
	_pointer_position = Vector3(-0.13, 0.0, 0.06)
	_brush.position = Vector3(-0.13, 0.072, 0.06)
	_brush_indicator.position = Vector3(-0.13, 0.037, 0.06)
	_brush_indicator.scale = Vector3(_brush_radius, 1.0, _brush_radius)
	_brush_indicator.visible = true
	_warning_label.text = ""
	_update_progress_display()
	set_process(false)


func _complete() -> void:
	if completing:
		return
	completing = true
	_scrubbing = false
	_brush_indicator.visible = false
	progress = 1.0
	_remaining_dirt = 0.0
	for patch in _patches:
		var node: Node3D = patch["node"]
		node.visible = false
	_result_label.text = "PLACA LIMPIA"
	_result_label.visible = true
	_result_label.scale = Vector3.ONE * 0.6
	_clean_overlay_material.albedo_color.a = 0.22
	_play_sound("success")
	for index in 4:
		_clean_sparkles.position = Vector3(-0.18 + index * 0.12, 0.05, -0.06 + (index % 2) * 0.1)
		_clean_sparkles.emitting = false
		_clean_sparkles.emitting = true
	_update_progress_display()
	var score := 100.0 - damage * 32.0
	score = Repair.score_for_time(score, elapsed, time_limit, 0.7)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_result_label, "scale", Vector3.ONE, 0.3)
	tween.tween_property(_clean_overlay_material, "albedo_color:a", 0.0, 1.0)
	tween.set_parallel(false)
	tween.tween_interval(0.45)
	tween.tween_callback(func() -> void: _finish(score, "Placa limpia sin arrancar componentes."))
