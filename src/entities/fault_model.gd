class_name FaultModel
extends RefCounted

var id: String
var name: String
var short: String
var symptoms: Array[String] = []
var symptom_tags: Array[String] = []
var expected_evidence: Array[String] = []
var test_data: Dictionary = {}
var part_id: String
var minigame: String
var target: String
var hint: String
var complication_hint: String
var complications: Array[ComplicationModel] = []
var difficulty: int


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	name = str(data.get("name", ""))
	short = str(data.get("short", ""))
	for symptom in data.get("symptoms", []):
		symptoms.append(str(symptom))
	for tag in data.get("symptom_tags", []):
		symptom_tags.append(str(tag))
	for evidence in data.get("expected_evidence", []):
		expected_evidence.append(str(evidence))
	test_data = (data.get("test_data", {}) as Dictionary).duplicate(true)
	part_id = str(data.get("part_id", ""))
	minigame = str(data.get("minigame", ""))
	target = str(data.get("target", ""))
	hint = str(data.get("hint", ""))
	complication_hint = str(data.get("complication_hint", ""))
	for complication in data.get("complications", []):
		complications.append(ComplicationModel.new(complication))
	difficulty = int(data.get("difficulty", 1))


func get_complication(complication_id: String) -> ComplicationModel:
	for complication in complications:
		if complication.id == complication_id:
			return complication
	return null
