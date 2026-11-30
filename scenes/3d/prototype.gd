extends Node3D

## Escena de desarrollo para revisar el taller sin la UI del juego.


func _ready() -> void:
	var bench := BenchWorld.new()
	add_child(bench)
	bench.focus_bench(false)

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
