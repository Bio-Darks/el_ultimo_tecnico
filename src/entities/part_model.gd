class_name PartModel
extends RefCounted

var id: String
var part_id: String
var quality: String
var name: String
var cost: int
var reliability: float


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	part_id = str(data.get("part_id", ""))
	quality = str(data.get("quality", ""))
	name = str(data.get("name", ""))
	cost = int(data.get("cost", 0))
	reliability = float(data.get("reliability", 0.0))
