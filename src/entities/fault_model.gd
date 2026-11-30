class_name FaultModel
extends RefCounted

var id: String
var name: String
var short: String
var symptoms: Array[String] = []
var test_clues: Dictionary = {}
var part_id: String
var minigame: String
var target: String
var hint: String
var difficulty: int


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	name = str(data.get("name", ""))
	short = str(data.get("short", ""))
	for symptom in data.get("symptoms", []):
		symptoms.append(str(symptom))
	test_clues = (data.get("test_clues", {}) as Dictionary).duplicate(true)
	part_id = str(data.get("part_id", ""))
	minigame = str(data.get("minigame", ""))
	target = str(data.get("target", ""))
	hint = str(data.get("hint", ""))
	difficulty = int(data.get("difficulty", 1))
