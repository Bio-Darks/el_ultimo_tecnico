class_name Diagnosis
extends RefCounted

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


static func clue_for(fault: FaultModel, test_id: String) -> String:
	if fault == null:
		return "La prueba no aporta nada."
	return str(fault.test_clues.get(test_id, "La prueba no aporta nada nuevo."))


static func confidence(tested: Array[String]) -> int:
	var value := 0
	for test_id in tested:
		match test_id:
			"visual":
				value += 25
			"multimeter":
				value += 35
			"swap":
				value += 55
	return clampi(value, 0, 95)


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
