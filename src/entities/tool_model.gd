class_name ToolModel
extends RefCounted

var id: String
var name: String
var description: String
var cost: int
var effect: String
var meta: bool


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	name = str(data.get("name", ""))
	description = str(data.get("description", ""))
	cost = int(data.get("cost", 0))
	effect = str(data.get("effect", ""))
	meta = bool(data.get("meta", false))
