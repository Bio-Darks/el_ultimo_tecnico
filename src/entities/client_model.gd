class_name ClientModel
extends RefCounted

var id: String
var name: String
var tag: String
var quote: String
var initials: String
var color: Color
var archetype: String
var patience: int
var calm_cost: int
var tip_bonus: int
var barks: Array[String] = []


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	name = str(data.get("name", ""))
	tag = str(data.get("tag", ""))
	quote = str(data.get("quote", ""))
	initials = str(data.get("initials", "?"))
	color = Color(str(data.get("color", "c84b31")))
	archetype = str(data.get("archetype", "normal"))
	patience = maxi(1, int(data.get("patience", GameData.PATIENCE_DEFAULT)))
	calm_cost = maxi(0, int(data.get("calm_cost", GameData.CALM_COST)))
	tip_bonus = maxi(0, int(data.get("tip_bonus", 0)))
	for bark in data.get("barks", []):
		barks.append(str(bark))
