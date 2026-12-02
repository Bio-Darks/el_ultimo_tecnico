extends SceneTree


func _initialize() -> void:
	print("html #: ", Color.html_is_valid("#32433c"))
	print("html no #: ", Color.html_is_valid("32433c"))
	print("color: ", Color("32433c"))
	var look := ClientLooks.for_client("teo")
	print("look coat: ", look.get("coat"), " shirt: ", look.get("shirt"))
	quit()
