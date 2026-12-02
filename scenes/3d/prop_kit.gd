class_name PropKit
extends RefCounted

## Constructores estáticos de primitivas 3D low-poly.
## Centralizan escala, material y jerarquía para que el taller y los
## minijuegos compartan el mismo lenguaje visual.


static func box(
	parent: Node3D,
	size: Vector3,
	position: Vector3,
	material: Material,
	rotation_degrees: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh_instance(parent, mesh, position, material, rotation_degrees)


static func cylinder(
	parent: Node3D,
	radius: float,
	height: float,
	position: Vector3,
	material: Material,
	rotation_degrees: Vector3 = Vector3.ZERO,
	sides: int = 8
) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = maxi(3, sides)
	mesh.rings = 1
	return mesh_instance(parent, mesh, position, material, rotation_degrees)


static func cone(
	parent: Node3D,
	bottom_radius: float,
	top_radius: float,
	height: float,
	position: Vector3,
	material: Material,
	rotation_degrees: Vector3 = Vector3.ZERO,
	sides: int = 10
) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = maxi(3, sides)
	mesh.rings = 1
	return mesh_instance(parent, mesh, position, material, rotation_degrees)


static func plane(
	parent: Node3D,
	size: Vector2,
	position: Vector3,
	material: Material,
	rotation_degrees: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh := PlaneMesh.new()
	mesh.size = size
	return mesh_instance(parent, mesh, position, material, rotation_degrees)


static func quad(
	parent: Node3D,
	size: Vector2,
	position: Vector3,
	material: Material,
	rotation_degrees: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = size
	return mesh_instance(parent, mesh, position, material, rotation_degrees)


## Quad con UV explícitas: v=0 arriba, v=1 abajo. Se usa para caras y
## detalles que deben alinearse píxel a píxel con una textura.
static func uv_quad(
	parent: Node3D,
	size: Vector2,
	position: Vector3,
	material: Material,
	rotation_degrees: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var half := size * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := [
		Vector3(-half.x, -half.y, 0.0),
		Vector3(half.x, -half.y, 0.0),
		Vector3(half.x, half.y, 0.0),
		Vector3(-half.x, half.y, 0.0),
	]
	var uvs := [
		Vector2(0.0, 1.0),
		Vector2(1.0, 1.0),
		Vector2(1.0, 0.0),
		Vector2(0.0, 0.0),
	]
	for index in [0, 2, 1, 0, 3, 2]:
		st.set_normal(Vector3(0.0, 0.0, 1.0))
		st.set_uv(uvs[index])
		st.add_vertex(points[index])
	var mesh := st.commit()
	return mesh_instance(parent, mesh, position, material, rotation_degrees)


static func sphere(
	parent: Node3D,
	radius: float,
	position: Vector3,
	material: Material,
	radial_segments: int = 8,
	rings: int = 5
) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = maxi(3, radial_segments)
	mesh.rings = maxi(2, rings)
	return mesh_instance(parent, mesh, position, material, Vector3.ZERO)


static func torus(
	parent: Node3D,
	inner_radius: float,
	outer_radius: float,
	position: Vector3,
	material: Material,
	rotation_degrees: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_radius
	mesh.outer_radius = outer_radius
	mesh.rings = 12
	mesh.ring_segments = 6
	return mesh_instance(parent, mesh, position, material, rotation_degrees)


static func mesh_instance(
	parent: Node3D,
	mesh: Mesh,
	position: Vector3,
	material: Material,
	rotation_degrees: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation_degrees = rotation_degrees
	parent.add_child(instance)
	return instance


static func label(
	parent: Node3D,
	text: String,
	position: Vector3,
	font_size: int,
	color: Color,
	rotation_degrees: Vector3 = Vector3.ZERO,
	pixel_size: float = 0.004,
	outline: int = 0
) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = font_size
	label.pixel_size = pixel_size
	label.modulate = color
	label.shaded = false
	label.double_sided = true
	label.outline_size = outline
	label.outline_modulate = Color(0.0, 0.0, 0.0, 0.9)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = position
	label.rotation_degrees = rotation_degrees
	parent.add_child(label)
	return label


static func billboard_label(
	parent: Node3D,
	text: String,
	position: Vector3,
	font_size: int,
	color: Color,
	pixel_size: float = 0.002,
	outline: int = 0
) -> Label3D:
	var label := label(parent, text, position, font_size, color, Vector3.ZERO, pixel_size, outline)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = false
	return label


static func cable(
	parent: Node3D, points: PackedVector3Array, radius: float, material: Material, sides: int = 6
) -> Node3D:
	var root := Node3D.new()
	root.name = "Cable"
	parent.add_child(root)
	for index in points.size() - 1:
		var from := points[index]
		var to := points[index + 1]
		var direction := to - from
		var length := direction.length()
		if length < 0.0001:
			continue
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = length
		mesh.radial_segments = maxi(3, sides)
		mesh.rings = 1
		var basis := Basis.looking_at(direction.normalized(), Vector3.UP)
		basis = basis * Basis.from_euler(Vector3(-PI / 2.0, 0.0, 0.0))
		var segment := MeshInstance3D.new()
		segment.mesh = mesh
		segment.material_override = material
		segment.transform = Transform3D(basis, (from + to) * 0.5)
		root.add_child(segment)
	return root


static func flat_box(
	parent: Node3D, size: Vector3, position: Vector3, material: Material, angle: float = 0.0
) -> MeshInstance3D:
	return box(parent, size, position, material, Vector3(0.0, angle, 0.0))


static func sheen_quad(
	parent: Node3D,
	size: Vector2,
	position: Vector3,
	rotation_degrees: Vector3 = Vector3.ZERO,
	alpha: float = 0.6
) -> MeshInstance3D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 1.0, 1.0, 0.0))
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	gradient.add_point(0.43, Color(0.55, 0.72, 0.85, 0.22 * alpha))
	gradient.add_point(0.52, Color(0.55, 0.72, 0.85, 0.06 * alpha))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_LINEAR
	texture.fill_from = Vector2(0.0, 0.0)
	texture.fill_to = Vector2(1.0, 1.0)
	texture.width = 64
	texture.height = 64
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_texture = texture
	material.albedo_color = Color(0.8, 0.9, 1.0, 1.0)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return quad(parent, size, position, material, rotation_degrees)


static func floating_text(
	parent: Node3D, text: String, color: Color, origin: Vector3, font_size: int = 20
) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = font_size
	label.pixel_size = 0.0012
	label.modulate = color
	label.outline_size = 4
	label.outline_modulate = Color(0.0, 0.0, 0.0, 0.85)
	label.shaded = false
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.position = origin
	parent.add_child(label)
	var tween := parent.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", origin.y + 0.1, 1.2).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(label, "modulate:a", 0.0, 1.2).set_delay(0.35)
	tween.tween_property(label, "scale", Vector3.ONE * 1.1, 0.25)
	tween.set_parallel(false)
	tween.tween_callback(label.queue_free)


static func particle_material(
	color: Color, energy: float = 0.0, additive: bool = false
) -> StandardMaterial3D:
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
	if energy > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = energy
	return material
