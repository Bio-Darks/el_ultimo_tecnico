class_name EventModel
extends RefCounted

var id: String
var title: String
var text: String
var options: Array[Dictionary] = []


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	title = str(data.get("title", ""))
	text = str(data.get("text", ""))
	for option in data.get("options", []):
		options.append((option as Dictionary).duplicate(true))
