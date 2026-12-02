class_name ClientFace
extends Node3D

## Cara procedural de un cliente: cráneo facetado, atlas de piel, ojos 3D,
## párpados, cejas y mandíbula. La expresión se anima por estados; el horror
## intercambia el atlas y retira labios y párpados.

const HEAD_TOP := 0.255
const HEAD_CHIN := 0.012
const FACE_WIDTH := 0.158
const FACE_HEIGHT := 0.218
const FACE_CENTER_Y := 0.142
const FACE_Z := 0.1055
const EYE_Y := 0.174
const EYE_X := 0.043
const MOUTH_Y := 0.098

var look: Dictionary = {}
var _skin: Color
var _skin_material: Material
var _nose_material: Material
var _lip_material: Material
var _lip_lower_material: Material
var _hair_material: Material
var _dark_material: Material
var _head: Node3D
var _face_quad: MeshInstance3D
var _face_normal_material: ShaderMaterial
var _face_horror_material: ShaderMaterial
var _jaw: Node3D
var _upper_lip: MeshInstance3D
var _lower_lip: MeshInstance3D
var _mouth_line: MeshInstance3D
var _mouth_cavity: MeshInstance3D
var _teeth_upper: Node3D
var _teeth_lower: Node3D
var _eyes: Array[Dictionary] = []
var _brows: Array[MeshInstance3D] = []
var _eye_white_material: Material
var _eye_horror_material: Material
var _iris_normal_material: Material
var _iris_horror_material: Material
var _pupil_normal_material: Material
var _pupil_horror_material: Material
var _glint_material: Material
var _lid_material: Material
var _lid_normal_tint: Color
var _lid_horror_tint: Color
var _tension := 0.0
var _horror := 0.0
var _horror_time := 0.0
var _horror_active := false
var _talk_time := 0.0
var _blink := 0.0
var _blink_timer := 2.0
var _idle_time := 0.0
var _saccade_timer := 0.0
var _saccade := Vector2.ZERO
var _rng := RandomNumberGenerator.new()
var _head_snap := 0.0
var _skin_normal_tint: Color
var _skin_horror_tint: Color


func build(profile: Dictionary) -> void:
	look = profile.duplicate(true)
	_rng.seed = int(look.get("seed", 1))
	_skin = Color(str(look.get("skin", "b98a68")))
	_skin_normal_tint = _skin_bright()
	_skin_horror_tint = _skin_bright().lerp(Color(0.60, 0.58, 0.54), 0.55).darkened(0.10)
	_skin_material = ProcTextures.make_material("skin", int(look.get("seed", 1)), _skin_normal_tint)
	_nose_material = ProcTextures.make_material(
		"skin", int(look.get("seed", 1)) + 2, _skin_bright().darkened(0.04)
	)
	_lip_material = ProcTextures.make_color_material(_lip_color())
	_lip_lower_material = ProcTextures.make_color_material(_lip_color().lightened(0.08))
	_hair_material = ProcTextures.make_material(
		"hair", int(look.get("seed", 1)) + 3, _hair_bright()
	)
	_dark_material = ProcTextures.make_color_material(Color(0.018, 0.014, 0.012))
	_eye_white_material = _eye_material(Color(0.72, 0.68, 0.60), 0.10)
	_eye_horror_material = _eye_material(Color(0.012, 0.008, 0.008), 0.55)
	var iris_color := Color(str(look.get("eye_color", "30241b")))
	_iris_normal_material = _eye_material(iris_color.lightened(0.18), 0.05)
	_iris_horror_material = _eye_material(Color(0.62, 0.06, 0.04), 0.85)
	_pupil_normal_material = _eye_material(Color(0.006, 0.005, 0.004), 0.0)
	_pupil_horror_material = _eye_material(Color(0.92, 0.90, 0.78), 1.8)
	_lid_normal_tint = _skin_normal_tint.darkened(0.10)
	_lid_horror_tint = _skin_horror_tint.darkened(0.05)
	_lid_material = ProcTextures.make_material(
		"skin", int(look.get("seed", 1)) + 5, _lid_normal_tint
	)
	_glint_material = _eye_material(Color(1.0, 1.0, 0.96), 0.5)
	_build_head()
	_build_face_plane()
	_build_ears()
	_build_nose()
	_build_jaw_and_mouth()
	_build_eyes()
	_build_brows()
	_build_hair()
	_build_accessories()
	_disable_shadows(_head)


func set_tension(value: float) -> void:
	_tension = clampf(value, 0.0, 1.0)


## La cara no proyecta sombra sobre sí misma: en PS1 se lee mejor y evita
## que el pelo deje media cara a oscuras.
func _disable_shadows(node: Node) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_disable_shadows(child)


func talk(seconds: float) -> void:
	_talk_time = maxf(_talk_time, seconds)


func play_horror(seconds: float = 0.9) -> void:
	_horror_time = maxf(_horror_time, seconds)
	_head_snap = 1.0


func reset_expression() -> void:
	_horror_time = 0.0
	_horror = 0.0
	_talk_time = 0.0
	_head_snap = 0.0
	_set_horror_visual(false)
	if _jaw != null:
		_jaw.rotation.x = 0.0


func head_top() -> float:
	return HEAD_TOP


func update(delta: float, look_target: Vector3) -> void:
	_idle_time += delta
	_update_blink(delta)
	_update_horror(delta)
	_update_talk(delta)
	_update_head(delta, look_target)
	_update_eyes(delta, look_target)
	_update_brows()


func _build_head() -> void:
	_head = Node3D.new()
	_head.name = "Head"
	add_child(_head)
	var mesh := _build_skull_mesh()
	PropKit.mesh_instance(_head, mesh, Vector3.ZERO, _skin_material)


func _build_skull_mesh() -> ArrayMesh:
	var rings := [
		{"y": 0.245, "hw": 0.052, "hd": 0.058, "fw": 0.072},
		{"y": 0.205, "hw": 0.084, "hd": 0.094, "fw": 0.146},
		{"y": 0.160, "hw": 0.096, "hd": 0.103, "fw": 0.158},
		{"y": 0.100, "hw": 0.092, "hd": 0.100, "fw": 0.150},
		{"y": 0.050, "hw": 0.072, "hd": 0.088, "fw": 0.126},
		{"y": 0.012, "hw": 0.042, "hd": 0.068, "fw": 0.080},
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for index in rings.size() - 1:
		var top: Array[Vector3] = _ring_points(rings[index])
		var bottom: Array[Vector3] = _ring_points(rings[index + 1])
		for edge in 8:
			var next := (edge + 1) % 8
			var quad := [top[edge], top[next], bottom[next], bottom[edge]]
			_add_outward_quad(st, quad, Vector3.ZERO)
	var top_ring: Array[Vector3] = _ring_points(rings[0])
	var bottom_ring: Array[Vector3] = _ring_points(rings[rings.size() - 1])
	var top_center := Vector3(0.0, float(rings[0]["y"]), 0.0)
	var bottom_center := Vector3(0.0, float(rings[rings.size() - 1]["y"]), 0.0)
	for edge in 8:
		var next := (edge + 1) % 8
		_add_outward_triangle(st, [top_center, top_ring[edge], top_ring[next]], Vector3.UP)
		_add_outward_triangle(
			st, [bottom_center, bottom_ring[edge], bottom_ring[next]], Vector3.DOWN
		)
	return st.commit()


func _ring_points(ring: Dictionary) -> Array[Vector3]:
	var y: float = ring["y"]
	var hw: float = ring["hw"]
	var hd: float = ring["hd"]
	var fw: float = ring["fw"]
	return [
		Vector3(-fw * 0.5, y, hd),
		Vector3(fw * 0.5, y, hd),
		Vector3(hw, y, hd * 0.45),
		Vector3(hw, y, -hd * 0.45),
		Vector3(fw * 0.5, y, -hd),
		Vector3(-fw * 0.5, y, -hd),
		Vector3(-hw, y, -hd * 0.45),
		Vector3(-hw, y, hd * 0.45),
	]


func _add_outward_quad(st: SurfaceTool, points: Array, axis: Vector3) -> void:
	var center: Vector3 = (points[0] + points[1] + points[2] + points[3]) * 0.25
	var outward := Vector3(center.x, 0.0, center.z)
	if outward.length_squared() < 0.000001:
		outward = axis
	outward = outward.normalized()
	var normal: Vector3 = (points[1] - points[0]).cross(points[2] - points[0])
	if normal.dot(outward) < 0.0:
		points = [points[0], points[3], points[2], points[1]]
	_add_triangle(st, [points[0], points[1], points[2]], outward)
	_add_triangle(st, [points[0], points[2], points[3]], outward)


func _add_outward_triangle(st: SurfaceTool, points: Array, outward: Vector3) -> void:
	var normal: Vector3 = (points[1] - points[0]).cross(points[2] - points[0])
	if normal.dot(outward) < 0.0:
		points = [points[0], points[2], points[1]]
	_add_triangle(st, points, outward)


func _add_triangle(st: SurfaceTool, points: Array, normal: Vector3) -> void:
	for point in points:
		st.set_normal(normal)
		st.set_uv(Vector2((point.x + 0.12) / 0.24, point.y / 0.26))
		st.add_vertex(point)


func _build_face_plane() -> void:
	_face_normal_material = _make_face_material(false)
	_face_horror_material = _make_face_material(true)
	var outline := [
		Vector2(-0.075, 0.255),
		Vector2(0.075, 0.255),
		Vector2(0.092, 0.155),
		Vector2(0.072, 0.055),
		Vector2(0.030, 0.015),
		Vector2(-0.030, 0.015),
		Vector2(-0.072, 0.055),
		Vector2(-0.092, 0.155),
	]
	var center := Vector3(0.0, FACE_CENTER_Y, FACE_Z)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for index in outline.size():
		var a: Vector2 = outline[index]
		var b: Vector2 = outline[(index + 1) % outline.size()]
		var point_a := Vector3(a.x, a.y, FACE_Z)
		var point_b := Vector3(b.x, b.y, FACE_Z)
		var cross := (point_a - center).cross(point_b - center)
		if cross.z > 0.0:
			var swap := point_a
			point_a = point_b
			point_b = swap
		_face_vertex(st, center, Vector2(0.5, 0.48))
		_face_vertex(st, point_a, _face_uv(point_a))
		_face_vertex(st, point_b, _face_uv(point_b))
	_face_quad = PropKit.mesh_instance(_head, st.commit(), Vector3.ZERO, _face_normal_material)
	_face_quad.name = "FaceQuad"


func _face_uv(point: Vector3) -> Vector2:
	return Vector2((point.x + 0.092) / 0.184, (0.255 - point.y) / 0.240)


func _face_vertex(st: SurfaceTool, point: Vector3, uv: Vector2) -> void:
	st.set_normal(Vector3(0.0, 0.0, 1.0))
	st.set_uv(uv)
	st.add_vertex(point)


func _make_face_material(horror: bool) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = ProcTextures.MATERIAL_SHADER
	material.set_shader_parameter("albedo_texture", ProcTextures.face_texture(look, horror))
	material.set_shader_parameter("albedo_color", Color.WHITE)
	material.set_shader_parameter("uv_scale", Vector2.ONE)
	return material


func _build_ears() -> void:
	for side in [-1.0, 1.0]:
		var ear := PropKit.box(
			_head,
			Vector3(0.024, 0.052, 0.020),
			Vector3(side * 0.097, 0.158, -0.002),
			_skin_material,
			Vector3(0, 0, side * -8.0)
		)
		PropKit.box(
			ear,
			Vector3(0.010, 0.030, 0.006),
			Vector3(0, 0, 0.012),
			ProcTextures.make_color_material(_skin.darkened(0.20))
		)


func _build_nose() -> void:
	PropKit.box(_head, Vector3(0.020, 0.040, 0.016), Vector3(0.0, 0.158, 0.111), _nose_material)
	PropKit.box(_head, Vector3(0.032, 0.018, 0.024), Vector3(0.0, 0.132, 0.115), _nose_material)
	for side in [-1.0, 1.0]:
		PropKit.box(
			_head, Vector3(0.010, 0.014, 0.018), Vector3(side * 0.016, 0.130, 0.114), _nose_material
		)
		PropKit.box(
			_head,
			Vector3(0.007, 0.005, 0.005),
			Vector3(side * 0.010, 0.124, 0.127),
			ProcTextures.make_color_material(_skin.darkened(0.42))
		)


func _build_jaw_and_mouth() -> void:
	_jaw = Node3D.new()
	_jaw.name = "Jaw"
	_jaw.position = Vector3(0.0, 0.112, 0.0)
	_head.add_child(_jaw)
	PropKit.box(_jaw, Vector3(0.120, 0.070, 0.105), Vector3(0.0, -0.045, 0.018), _skin_material)
	PropKit.box(_jaw, Vector3(0.080, 0.032, 0.055), Vector3(0.0, -0.082, 0.045), _skin_material)
	_lower_lip = PropKit.box(
		_jaw, Vector3(0.056, 0.010, 0.012), Vector3(0.0, -0.0135, 0.111), _lip_lower_material
	)
	_upper_lip = PropKit.box(
		_head, Vector3(0.060, 0.007, 0.010), Vector3(0.0, 0.1055, 0.111), _lip_material
	)
	_mouth_line = PropKit.box(
		_head,
		Vector3(0.052, 0.002, 0.002),
		Vector3(0.0, 0.1035, 0.1125),
		ProcTextures.make_color_material(Color(0.060, 0.020, 0.018))
	)
	_mouth_cavity = PropKit.box(
		_head,
		Vector3(0.048, 0.010, 0.008),
		Vector3(0.0, 0.100, 0.107),
		ProcTextures.make_color_material(Color(0.025, 0.008, 0.008))
	)
	_teeth_upper = Node3D.new()
	_teeth_upper.position = Vector3(0.0, 0.103, 0.1095)
	_head.add_child(_teeth_upper)
	_teeth_lower = Node3D.new()
	_teeth_lower.position = Vector3(0.0, -0.011, 0.1095)
	_jaw.add_child(_teeth_lower)
	var tooth := ProcTextures.make_color_material(Color(0.78, 0.74, 0.58))
	for index in 5:
		var x := -0.024 + index * 0.012
		PropKit.box(_teeth_upper, Vector3(0.008, 0.006, 0.005), Vector3(x, 0, 0), tooth)
		PropKit.box(_teeth_lower, Vector3(0.008, 0.006, 0.005), Vector3(x, 0, 0), tooth)


func _build_eyes() -> void:
	for side in [-1.0, 1.0]:
		var eye := Node3D.new()
		eye.name = "Eye"
		eye.position = Vector3(side * EYE_X, EYE_Y, 0.105)
		_head.add_child(eye)
		PropKit.box(
			_head,
			Vector3(0.046, 0.0035, 0.004),
			Vector3(side * EYE_X, EYE_Y + 0.0135, 0.1155),
			ProcTextures.make_color_material(Color(0.055, 0.036, 0.028))
		)
		var sclera := PropKit.sphere(
			eye, 0.0135, Vector3(0.0, 0.0, 0.002), _eye_white_material, 10, 5
		)
		sclera.scale = Vector3(1.0, 0.62, 0.30)
		var iris := PropKit.sphere(
			eye, 0.0092, Vector3(0.0, 0.0, 0.006), _iris_normal_material, 8, 3
		)
		iris.scale = Vector3(1.0, 1.0, 0.25)
		var pupil := PropKit.sphere(
			eye, 0.0048, Vector3(0.0, 0.0, 0.008), _pupil_normal_material, 6, 3
		)
		pupil.scale = Vector3(1.0, 1.0, 0.25)
		var lid := PropKit.uv_quad(
			_head, Vector2(0.050, 0.018), Vector3(side * EYE_X, EYE_Y + 0.018, 0.115), _lid_material
		)
		lid.name = "Eyelid"
		var lower := PropKit.uv_quad(
			_head, Vector2(0.050, 0.007), Vector3(side * EYE_X, EYE_Y - 0.017, 0.115), _lid_material
		)
		lower.name = "LowerLid"
		(
			_eyes
			. append(
				{
					"root": eye,
					"sclera": sclera,
					"iris": iris,
					"pupil": pupil,
					"lid": lid,
					"open_y": EYE_Y + 0.018,
					"side": side,
				}
			)
		)


func _build_brows() -> void:
	for side in [-1.0, 1.0]:
		var brow := PropKit.box(
			_head,
			Vector3(0.052 * float(look.get("brow", 1.0)), 0.009, 0.008),
			Vector3(side * EYE_X, 0.207, 0.116),
			_hair_material
		)
		brow.rotation.z = side * -0.10
		_brows.append(brow)


func _build_hair() -> void:
	var style := str(look.get("hair_style", "short"))
	match style:
		"bald":
			_build_bald()
		"bob":
			_build_cap(0.108, 0.040, Vector3(0.0, 0.238, -0.010))
			PropKit.box(
				_head, Vector3(0.040, 0.145, 0.055), Vector3(-0.105, 0.165, -0.005), _hair_material
			)
			PropKit.box(
				_head, Vector3(0.040, 0.145, 0.055), Vector3(0.105, 0.165, -0.005), _hair_material
			)
		"bun":
			_build_cap(0.102, 0.032, Vector3(0.0, 0.242, -0.012))
			PropKit.sphere(_head, 0.048, Vector3(0.0, 0.225, -0.120), _hair_material, 8, 4)
		"ponytail":
			_build_cap(0.104, 0.034, Vector3(0.0, 0.240, -0.010))
			PropKit.box(
				_head,
				Vector3(0.052, 0.170, 0.045),
				Vector3(0.0, 0.140, -0.128),
				_hair_material,
				Vector3(12, 0, 0)
			)
		"curly":
			_build_cap(0.108, 0.036, Vector3(0.0, 0.238, -0.012))
			for offset in [
				Vector3(-0.080, 0.245, 0.020),
				Vector3(0.080, 0.245, 0.020),
				Vector3(-0.095, 0.210, -0.050),
				Vector3(0.095, 0.210, -0.050),
				Vector3(0.0, 0.255, 0.040),
			]:
				PropKit.sphere(_head, 0.040, offset, _hair_material, 6, 3)
		"long":
			_build_cap(0.108, 0.038, Vector3(0.0, 0.238, -0.012))
			for side in [-1.0, 1.0]:
				PropKit.box(
					_head,
					Vector3(0.036, 0.260, 0.060),
					Vector3(side * 0.110, 0.110, -0.030),
					_hair_material
				)
			PropKit.box(
				_head, Vector3(0.150, 0.240, 0.040), Vector3(0.0, 0.110, -0.115), _hair_material
			)
		"messy":
			_build_cap(0.106, 0.036, Vector3(0.0, 0.240, -0.010))
			for offset in [
				Vector3(-0.045, 0.252, 0.050),
				Vector3(0.030, 0.258, 0.035),
				Vector3(0.070, 0.248, 0.045),
				Vector3(-0.080, 0.238, 0.040),
			]:
				PropKit.box(
					_head,
					Vector3(0.042, 0.035, 0.045),
					offset,
					_hair_material,
					Vector3(0, 0, rng_angle(offset))
				)
		"slick":
			_build_cap(0.104, 0.032, Vector3(0.0, 0.244, -0.012))
			PropKit.box(
				_head,
				Vector3(0.140, 0.022, 0.070),
				Vector3(0.0, 0.252, 0.040),
				_hair_material,
				Vector3(-12, 0, 0)
			)
		_:
			_build_cap(0.106, 0.034, Vector3(0.0, 0.240, -0.010))
	_build_fringe(style)


func _build_bald() -> void:
	for side in [-1.0, 1.0]:
		PropKit.box(
			_head,
			Vector3(0.018, 0.045, 0.045),
			Vector3(side * 0.094, 0.180, -0.030),
			_hair_material
		)


func _build_cap(radius: float, height: float, position: Vector3) -> void:
	var center := position - Vector3(0.0, maxf(0.02, height), 0.0)
	var cap := PropKit.sphere(_head, radius, center, _hair_material, 10, 5)
	cap.scale = Vector3(1.02, 0.58, 1.06)


func _build_fringe(style: String) -> void:
	if style in ["bald", "slick"]:
		return
	var depth := 0.032
	if style in ["messy", "curly"]:
		depth = 0.024
	PropKit.box(
		_head,
		Vector3(0.140, 0.026, depth),
		Vector3(0.0, 0.252, 0.103),
		_hair_material,
		Vector3(-8, 0, 0)
	)
	for offset in [-0.045, 0.0, 0.045]:
		PropKit.box(
			_head,
			Vector3(0.036, 0.020, 0.012),
			Vector3(offset, 0.244 - absf(offset) * 0.10, 0.110),
			_hair_material,
			Vector3(0, 0, offset * 130.0)
		)


func _build_accessories() -> void:
	var accessories: Array = look.get("accessories", [])
	if bool(look.get("glasses", false)):
		_build_glasses()
		accessories = accessories.duplicate()
		accessories.erase("glasses")
	for accessory in accessories:
		match str(accessory):
			"cap":
				_build_head_cap()
			"beanie":
				_build_beanie()
			"headphones":
				_build_headphones()
			"earrings":
				_build_earrings()
			"mustache":
				_build_mustache()


func _build_glasses() -> void:
	var frame := ProcTextures.make_color_material(Color(0.030, 0.026, 0.020))
	for side in [-1.0, 1.0]:
		var x: float = float(side) * EYE_X
		PropKit.box(_head, Vector3(0.062, 0.005, 0.006), Vector3(x, 0.198, 0.121), frame)
		PropKit.box(_head, Vector3(0.062, 0.005, 0.006), Vector3(x, 0.158, 0.121), frame)
		PropKit.box(_head, Vector3(0.005, 0.045, 0.006), Vector3(x - 0.029, 0.178, 0.121), frame)
		PropKit.box(_head, Vector3(0.005, 0.045, 0.006), Vector3(x + 0.029, 0.178, 0.121), frame)
	PropKit.box(_head, Vector3(0.020, 0.004, 0.006), Vector3(0.0, 0.181, 0.121), frame)


func _build_head_cap() -> void:
	var cap_mat := ProcTextures.make_material(
		"cloth", int(look.get("seed", 1)) + 9, _accent_color()
	)
	PropKit.cylinder(_head, 0.108, 0.045, Vector3(0.0, 0.252, -0.005), cap_mat, Vector3.ZERO, 8)
	PropKit.box(
		_head, Vector3(0.150, 0.012, 0.090), Vector3(0.0, 0.238, 0.105), cap_mat, Vector3(8, 0, 0)
	)


func _build_beanie() -> void:
	var beanie_mat := ProcTextures.make_material(
		"cloth", int(look.get("seed", 1)) + 11, _accent_color().darkened(0.15)
	)
	PropKit.cylinder(_head, 0.104, 0.075, Vector3(0.0, 0.265, -0.008), beanie_mat, Vector3.ZERO, 8)
	PropKit.cylinder(_head, 0.108, 0.022, Vector3(0.0, 0.235, -0.008), beanie_mat, Vector3.ZERO, 8)


func _build_headphones() -> void:
	var metal := ProcTextures.make_color_material(Color(0.035, 0.035, 0.032))
	for side in [-1.0, 1.0]:
		PropKit.cylinder(
			_head, 0.036, 0.022, Vector3(side * 0.105, 0.170, -0.005), metal, Vector3(0, 0, 90), 8
		)
	PropKit.box(_head, Vector3(0.018, 0.018, 0.190), Vector3(0.0, 0.255, -0.020), metal)


func _build_earrings() -> void:
	var gold := ProcTextures.make_color_material(
		Color(0.52, 0.38, 0.12), Color(0.8, 0.55, 0.16), 0.4, true
	)
	for side in [-1.0, 1.0]:
		PropKit.sphere(_head, 0.008, Vector3(side * 0.101, 0.130, 0.004), gold, 5, 3)


func _build_mustache() -> void:
	for side in [-1.0, 1.0]:
		PropKit.box(
			_head,
			Vector3(0.030, 0.010, 0.010),
			Vector3(side * 0.016, 0.112, 0.116),
			_hair_material,
			Vector3(0, 0, side * -12.0)
		)


func _update_blink(delta: float) -> void:
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = _rng.randf_range(2.2, 5.5)
		_blink = 1.0
	_blink = maxf(0.0, _blink - delta * 5.5)
	for eye in _eyes:
		var lid: MeshInstance3D = eye["lid"]
		var open_y: float = eye["open_y"]
		var closed := 0.020 + _tension * 0.004
		if _horror_active:
			lid.position.y = open_y + 0.014
			lid.visible = false
		else:
			lid.visible = true
			lid.position.y = open_y - _blink * closed - _tension * 0.003


func _update_horror(delta: float) -> void:
	if _horror_time > 0.0:
		_horror_time -= delta
		_horror = minf(1.0, _horror + delta * 8.0)
	else:
		_horror = maxf(0.0, _horror - delta * 3.2)
	_head_snap = maxf(0.0, _head_snap - delta * 2.5)
	_set_horror_visual(_horror >= 0.55)
	for brow in _brows:
		brow.position.y = 0.207 + _horror * 0.018


func _set_horror_visual(active: bool) -> void:
	if active == _horror_active:
		return
	_horror_active = active
	if _face_quad == null:
		return
	var skin_tint := _skin_horror_tint if active else _skin_normal_tint
	for material in [_skin_material, _nose_material]:
		if material is ShaderMaterial:
			(material as ShaderMaterial).set_shader_parameter("albedo_color", skin_tint)
	if _lid_material is ShaderMaterial:
		var lid_tint := _lid_horror_tint if active else _lid_normal_tint
		(_lid_material as ShaderMaterial).set_shader_parameter("albedo_color", lid_tint)
	_face_quad.material_override = _face_horror_material if active else _face_normal_material
	_upper_lip.visible = not active
	_lower_lip.visible = not active
	_mouth_line.visible = not active
	_teeth_upper.visible = not active
	_teeth_lower.visible = not active
	_mouth_cavity.visible = not active
	for eye in _eyes:
		var sclera: MeshInstance3D = eye["sclera"]
		var iris: MeshInstance3D = eye["iris"]
		var pupil: MeshInstance3D = eye["pupil"]
		sclera.material_override = _eye_horror_material if active else _eye_white_material
		iris.material_override = _iris_horror_material if active else _iris_normal_material
		pupil.material_override = _pupil_horror_material if active else _pupil_normal_material
		if active:
			pupil.scale = Vector3(0.55, 0.55, 0.25)
			iris.scale = Vector3(1.25, 1.25, 0.25)
		else:
			pupil.scale = Vector3(1.0, 1.0, 0.25)
			iris.scale = Vector3(1.0, 1.0, 0.25)


func _update_talk(delta: float) -> void:
	if _talk_time > 0.0:
		_talk_time -= delta
	var mouth := 0.0
	if _talk_time > 0.0:
		mouth = maxf(0.0, sin(_idle_time * 16.0)) * 0.20
	mouth = maxf(mouth, _tension * 0.018)
	mouth = maxf(mouth, _horror * 0.58)
	_jaw.rotation.x = lerpf(_jaw.rotation.x, mouth, minf(1.0, delta * 18.0))


func _update_head(delta: float, look_target: Vector3) -> void:
	var local := _head.to_local(look_target)
	var yaw := clampf(atan2(local.x, local.z), -0.45, 0.45)
	var pitch := clampf(atan2(local.y, Vector2(local.x, local.z).length()), -0.20, 0.20)
	var sway := sin(_idle_time * 0.63) * 0.018
	var tilt := sin(_idle_time * 0.41) * 0.012 + _horror * 0.14
	tilt += _head_snap * 0.16
	_head.rotation.y = lerpf(_head.rotation.y, yaw * 0.55 + sway, minf(1.0, delta * 3.5))
	_head.rotation.x = lerpf(_head.rotation.x, -pitch * 0.35, minf(1.0, delta * 4.0))
	_head.rotation.z = lerpf(_head.rotation.z, tilt, minf(1.0, delta * 6.0))


func _update_eyes(delta: float, look_target: Vector3) -> void:
	_saccade_timer -= delta
	if _saccade_timer <= 0.0:
		_saccade_timer = _rng.randf_range(0.8, 2.8)
		_saccade = Vector2(_rng.randf_range(-0.08, 0.08), _rng.randf_range(-0.03, 0.03))
	var local := _head.to_local(look_target)
	var yaw := clampf(atan2(local.x, local.z), -0.55, 0.55) + _saccade.x
	var pitch := (
		clampf(atan2(local.y, Vector2(local.x, local.z).length()), -0.28, 0.28) + _saccade.y
	)
	if _horror_active:
		yaw += sin(_idle_time * 21.0) * 0.05
		pitch += sin(_idle_time * 17.0) * 0.03
	for eye in _eyes:
		var root: Node3D = eye["root"]
		root.rotation.y = lerpf(root.rotation.y, yaw, minf(1.0, delta * 10.0))
		root.rotation.x = lerpf(root.rotation.x, -pitch, minf(1.0, delta * 10.0))


func _update_brows() -> void:
	var inner := _tension * 0.16 + _horror * 0.22
	for index in _brows.size():
		var brow := _brows[index]
		var side := -1.0 if index == 0 else 1.0
		brow.rotation.z = side * (-0.10 - inner)
		brow.position.y = 0.207 + _horror * 0.018 - _tension * 0.004


func _eye_material(color: Color, energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if energy > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = energy
	return material


func _skin_bright() -> Color:
	return Color(
		minf(1.0, _skin.r * 0.92), minf(1.0, _skin.g * 0.92), minf(1.0, _skin.b * 0.92), 1.0
	)


func _hair_bright() -> Color:
	var hair := Color(str(look.get("hair_color", "1b1512")))
	return Color(minf(1.0, hair.r * 1.18), minf(1.0, hair.g * 1.18), minf(1.0, hair.b * 1.18), 1.0)


func _lip_color() -> Color:
	return Color(
		minf(1.0, _skin.r * 0.55 + 0.025),
		minf(1.0, _skin.g * 0.30 + 0.015),
		minf(1.0, _skin.b * 0.30 + 0.015),
		1.0
	)


func _accent_color() -> Color:
	return Color(str(look.get("coat", "3a3a36")))


func rng_angle(offset: Vector3) -> float:
	return _rng.randf_range(-18.0, 18.0) + offset.x * 30.0
