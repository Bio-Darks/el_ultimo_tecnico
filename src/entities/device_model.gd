class_name DeviceModel
extends RefCounted

var id: String
var brand: String
var model: String
var name: String
var components: Array[Dictionary] = []
var screws: Array[Vector2] = []
var connectors: Array[Dictionary] = []


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	brand = str(data.get("brand", ""))
	model = str(data.get("model", ""))
	name = str(data.get("name", ""))
	for component in data.get("components", []):
		components.append(component.duplicate(true))
	for screw in data.get("screws", []):
		screws.append(Vector2(float(screw[0]), float(screw[1])))
	for connector in data.get("connectors", []):
		connectors.append(connector.duplicate(true))


func get_component(component_id: String) -> Dictionary:
	for component in components:
		if str(component.get("id", "")) == component_id:
			return component
	return {}
