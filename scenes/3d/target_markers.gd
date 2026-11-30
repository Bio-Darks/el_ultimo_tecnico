class_name TargetMarkers
extends RefCounted

## Marcadores rojos discretos para señalar la pieza averiada sin tapar el
## teléfono con texto. La HUD de la integración explica el objetivo.

const TARGET_SHADER := preload("res://scenes/3d/shaders/target_pulse.gdshader")


static func make_target(parent: Node3D, size: Vector2, position: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "Target"
	root.position = position
	parent.add_child(root)
	var fill_material := ShaderMaterial.new()
	fill_material.shader = TARGET_SHADER
	PropKit.box(root, Vector3(size.x, 0.0015, size.y), Vector3.ZERO, fill_material)
	_add_brackets(root, size)
	_add_arrow(root)
	root.visible = false
	return root


static func make_target_frame(size: Vector2, position: Vector3, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Target"
	root.position = position
	parent.add_child(root)
	var red := ProcTextures.make_color_material(
		Color(0.62, 0.05, 0.02), Color(0.9, 0.06, 0.01), 0.8, true
	)
	PropKit.box(root, Vector3(size.x, 0.002, 0.003), Vector3(0, 0, -size.y * 0.5), red)
	PropKit.box(root, Vector3(size.x, 0.002, 0.003), Vector3(0, 0, size.y * 0.5), red)
	PropKit.box(root, Vector3(0.003, 0.002, size.y), Vector3(-size.x * 0.5, 0, 0), red)
	PropKit.box(root, Vector3(0.003, 0.002, size.y), Vector3(size.x * 0.5, 0, 0), red)
	_add_arrow(root)
	root.visible = false
	return root


static func _add_brackets(root: Node3D, size: Vector2) -> void:
	var red := ProcTextures.make_color_material(
		Color(0.62, 0.05, 0.02), Color(0.9, 0.06, 0.01), 0.8, true
	)
	var arm := minf(size.x, size.y) * 0.18
	var half := Vector3(size.x * 0.5, 0.0, size.y * 0.5)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var corner := Vector3(sx * half.x, 0.0, sz * half.z)
			PropKit.box(root, Vector3(arm, 0.002, 0.003), corner, red)
			PropKit.box(root, Vector3(0.003, 0.002, arm), corner, red)


static func _add_arrow(root: Node3D) -> void:
	var arrow := PropKit.billboard_label(
		root, "▼", Vector3(0.0, 0.05, 0.0), 14, Color(0.9, 0.14, 0.05), 0.001, 2
	)
	arrow.name = "TargetArrow"
	arrow.no_depth_test = true
