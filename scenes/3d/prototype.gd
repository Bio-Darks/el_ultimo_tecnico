extends Node3D


func _ready() -> void:
	var bench := BenchWorld.new()
	add_child(bench)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.3, 0.3)
	camera.fov = 58.0
	camera.near = 0.01
	camera.far = 30.0
	add_child(camera)
	camera.look_at(Vector3(0, 0.84, -0.32), Vector3.UP)
	camera.current = true

	var post_layer := CanvasLayer.new()
	post_layer.layer = 10
	add_child(post_layer)
	var post_rect := ColorRect.new()
	post_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	post_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://scenes/3d/shaders/ps1_post.gdshader")
	post_rect.material = material
	post_layer.add_child(post_rect)
