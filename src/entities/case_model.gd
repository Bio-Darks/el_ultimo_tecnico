class_name CaseModel
extends RefCounted

var id: String
var client_id: String
var fault_id: String
var title: String
var notes: String
var budget: int
var difficulty: int
var demanding: bool
var patience: int


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	client_id = str(data.get("client_id", ""))
	fault_id = str(data.get("fault_id", ""))
	title = str(data.get("title", ""))
	notes = str(data.get("notes", ""))
	budget = int(data.get("budget", 0))
	difficulty = int(data.get("difficulty", 1))
	demanding = bool(data.get("demanding", false))
	patience = maxi(0, int(data.get("patience", 0)))
