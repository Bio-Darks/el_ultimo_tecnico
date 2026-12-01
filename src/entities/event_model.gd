class_name EventModel
extends RefCounted

var id: String
var title: String
var text: String
var min_week: int
var requires_flag: String
var options: Array[Dictionary] = []


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	title = str(data.get("title", ""))
	text = str(data.get("text", ""))
	min_week = maxi(1, int(data.get("min_week", 1)))
	requires_flag = str(data.get("requires_flag", ""))
	for option in data.get("options", []):
		options.append((option as Dictionary).duplicate(true))
