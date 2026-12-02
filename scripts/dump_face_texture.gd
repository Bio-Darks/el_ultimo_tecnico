extends SceneTree


func _initialize() -> void:
	var look := ClientLooks.for_client("teo")
	var texture := ProcTextures.face_texture(look)
	var image := texture.get_image()
	image.save_png("res://screenshots/debug_face_texture.png")
	var horror := ProcTextures.face_texture(look, true).get_image()
	horror.save_png("res://screenshots/debug_face_texture_horror.png")
	print("skin: ", look.get("skin"), " center: ", image.get_pixel(64, 64))
	quit()
