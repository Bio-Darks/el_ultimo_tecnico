class_name Diagnosis
extends RefCounted

## Reglas de diagnóstico. Las pruebas devuelven datos crudos: esta clase no
## decide la avería, solo organiza las lecturas y mide cuánta evidencia hay.

const TEST_ORDER := ["visual", "multimeter", "swap"]


static func test_cost(test_id: String, state: RunState) -> int:
	var data: Dictionary = GameData.TESTS.get(test_id, {})
	var cost := int(data.get("cost", 0))
	if test_id == "multimeter" and state.owned_tools.has("multimeter_pro"):
		cost = maxi(0, cost - 15)
	return cost


static func test_cash_cost(test_id: String) -> int:
	var data: Dictionary = GameData.TESTS.get(test_id, {})
	return int(data.get("cash_cost", 0))


static func test_data(fault: FaultModel, test_id: String) -> Dictionary:
	if fault == null:
		return {}
	var data: Dictionary = fault.test_data.get(test_id, {})
	return data.duplicate(true)


static func clue_for(fault: FaultModel, test_id: String) -> String:
	var data := test_data(fault, test_id)
	if data.is_empty():
		return "La prueba no aporta nada nuevo."
	return str(data.get("summary", "La prueba no aporta nada nuevo."))


static func readings_for(fault: FaultModel, test_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in test_data(fault, test_id).get("readings", []):
		if item is Dictionary:
			result.append((item as Dictionary).duplicate(true))
	return result


static func confidence(tested: Array[String]) -> int:
	if tested.has("swap"):
		return 100
	var value := 0
	for test_id in tested:
		match test_id:
			"visual":
				value += 20
			"multimeter":
				value += 40
	return clampi(value, 0, 80)


static func evidence_complete(tested: Array[String]) -> bool:
	return tested.has("swap") or (tested.has("visual") and tested.has("multimeter"))


static func is_correct(case_model: CaseModel, fault_id: String) -> bool:
	return case_model != null and case_model.fault_id == fault_id


static func available_tests(state: RunState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for test_id in TEST_ORDER:
		var data: Dictionary = GameData.TESTS[test_id]
		(
			result
			. append(
				{
					"id": test_id,
					"name": str(data["name"]),
					"description": str(data["description"]),
					"cost": test_cost(test_id, state),
					"cash_cost": test_cash_cost(test_id),
				}
			)
		)
	return result
