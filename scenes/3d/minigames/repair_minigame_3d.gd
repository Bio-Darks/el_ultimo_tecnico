class_name RepairMinigame3D
extends Node3D

## Base de los minijuegos 3D. Resuelve la proyección de ratón sobre el plano
## de trabajo, el temporizador, la puntuación y el feedback común.

signal finished(score: float, detail: String)

var difficulty := 0.35
var tool_bonus := 0.0
var precision := 0.0
var route_name := ""
var complication_name := ""
var fault_id := ""
var target_id := ""
var elapsed := 0.0
var time_limit := 40.0
var running := false
var progress := 0.0
var damage := 0.0
var completing := false

var _finished := false
var _pointer_down := false
var _pointer_position := Vector3.ZERO
var _has_pointer := false
var _pointer_height := 0.033
var _rng := RandomNumberGenerator.new()
var _work_mat: MeshInstance3D


func _ready() -> void:
	_rng.seed = 20261130
	_build_work_mat()
	set_process(false)


func setup(p_difficulty: float, p_tool_bonus: float, modifiers: Dictionary = {}) -> void:
	difficulty = clampf(p_difficulty, 0.0, 1.0)
	tool_bonus = clampf(p_tool_bonus, 0.0, 1.0)
	precision = clampf(float(modifiers.get("precision", 0.0)), -0.2, 0.3)
	route_name = str(modifiers.get("route_name", ""))
	complication_name = str(modifiers.get("complication_name", ""))
	fault_id = str(modifiers.get("fault_id", ""))
	target_id = str(modifiers.get("target", ""))
	_on_setup()


func start() -> void:
	running = true
	_finished = false
	completing = false
	elapsed = 0.0
	set_process(true)
	Input.set_default_cursor_shape(Input.CURSOR_CROSS)
	_on_started()


func get_status() -> Dictionary:
	return {
		"timer": maxf(0.0, time_limit - elapsed),
		"progress": clampf(progress, 0.0, 1.0),
		"damage": clampf(damage, 0.0, 1.0),
	}


func _process(delta: float) -> void:
	if not running or _finished:
		return
	elapsed += delta
	if elapsed >= time_limit:
		_finish(0.0, "Se acabó el tiempo. El cliente se impacienta.")
		return
	if not completing:
		_tick(delta)


func _unhandled_input(event: InputEvent) -> void:
	if not running or _finished or completing:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var local = _pointer_on_plane(event.position)
		if local == null:
			return
		_pointer_position = local
		_has_pointer = true
		if event.pressed:
			_pointer_down = true
			_on_pointer_press(local)
		else:
			_pointer_down = false
			_on_pointer_release(local)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var local = _pointer_on_plane(event.position)
		if local == null:
			_has_pointer = false
			_on_pointer_move(_pointer_position, _pointer_down)
			return
		_pointer_position = local
		_has_pointer = true
		_on_pointer_move(local, _pointer_down)


func _pointer_on_plane(screen_position: Vector2) -> Variant:
	var active_camera := get_viewport().get_camera_3d()
	if active_camera == null:
		return null
	var origin := active_camera.project_ray_origin(screen_position)
	var direction := active_camera.project_ray_normal(screen_position)
	var plane := Plane(Vector3.UP, global_position.y + _pointer_height)
	var hit = plane.intersects_ray(origin, direction)
	if hit == null:
		return null
	return to_local(hit)


func _finish(score: float, detail: String) -> void:
	if _finished:
		return
	_finished = true
	running = false
	completing = false
	set_process(false)
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	finished.emit(clampf(score, 0.0, 100.0), detail)


func _on_setup() -> void:
	pass


func _on_started() -> void:
	pass


func _tick(_delta: float) -> void:
	pass


func _on_pointer_press(_local: Vector3) -> void:
	pass


func _on_pointer_move(_local: Vector3, _pressed: bool) -> void:
	pass


func _on_pointer_release(_local: Vector3) -> void:
	pass


func _set_title(_title: String, _hint: String) -> void:
	pass


func _set_detail(_text: String, _color: Color = Color(0.75, 0.95, 0.72)) -> void:
	pass


func _play_sound(sound_name: String) -> void:
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.play(sound_name)


func _build_work_mat() -> void:
	var mat := ProcTextures.make_material("mat", 401, Color(0.26, 0.32, 0.34), Vector2(1.5, 1.0))
	_work_mat = PropKit.box(self, Vector3(1.08, 0.006, 0.66), Vector3(0, -0.003, 0), mat)
	_work_mat.name = "WorkMat"
	PropKit.box(
		self,
		Vector3(1.09, 0.002, 0.012),
		Vector3(0, 0.0005, -0.33),
		ProcTextures.make_color_material(Color(0.55, 0.48, 0.24))
	)
	PropKit.box(
		self,
		Vector3(0.012, 0.002, 0.66),
		Vector3(-0.54, 0.0005, 0),
		ProcTextures.make_color_material(Color(0.55, 0.48, 0.24))
	)


func _make_particle_material(color: Color, additive: bool = false) -> StandardMaterial3D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 16
	texture.height = 16
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_texture = texture
	material.albedo_color = color
	material.vertex_color_use_as_albedo = true
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.disable_receive_shadows = true
	if additive:
		material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.8
	return material


func _make_particles(
	amount: int, lifetime: float, size: float, color: Color, additive: bool = false
) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.amount = amount
	particles.lifetime = lifetime
	particles.one_shot = false
	particles.emitting = false
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 0.01
	particles.direction = Vector3(0.0, 1.0, 0.0)
	particles.spread = 35.0
	particles.gravity = Vector3(0.0, 0.05, 0.0)
	particles.initial_velocity_min = 0.02
	particles.initial_velocity_max = 0.09
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.3
	particles.color = color
	var quad := QuadMesh.new()
	quad.size = Vector2(size * 2.0, size * 2.0)
	particles.mesh = quad
	particles.material_override = _make_particle_material(Color.WHITE, additive)
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(particles)
	return particles
