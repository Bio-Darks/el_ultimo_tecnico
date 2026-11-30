class_name ClientModel
extends RefCounted

var id: String
var name: String
var tag: String
var quote: String
var initials: String
var color: Color


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	name = str(data.get("name", ""))
	tag = str(data.get("tag", ""))
	quote = str(data.get("quote", ""))
	initials = str(data.get("initials", "?"))
	color = Color(str(data.get("color", "c84b31")))
