class_name RepairPlanTest
extends GdUnitTestSuite

var content: ContentDB


func before_test() -> void:
	content = ContentDB.new()


func _state(upgrades: Array[String] = []) -> RunState:
	var ids: Array[String] = ["a", "b", "c", "d", "e", "f", "g", "h"]
	var state := RunState.new()
	state.start(1234, [], ids, 1, upgrades)
	return state


func test_every_fault_has_three_routes() -> void:
	for fault in content.all_faults():
		assert_array(content.get_routes(fault.id)).has_size(3)


func test_soldering_route_needs_upgrade() -> void:
	var state := _state()
	var port := content.get_fault("port")
	var locked := content.get_route("port", "resolder")
	assert_bool(RepairPlan.route_is_available(locked, state)).is_false()
	var unlocked_state := _state(["soldering_station"])
	assert_bool(RepairPlan.route_is_available(locked, unlocked_state)).is_true()
	var available := RepairPlan.available_routes(content, port, state)
	assert_array(available).has_size(2)


func test_complication_chance_increases_without_evidence_and_with_rival() -> void:
	var case_model := content.get_case("c_rival_battery")
	var fault := content.get_fault("battery")
	var client := content.get_client("rival")
	var state := _state()
	var low := RepairPlan.complication_chance(state, case_model, fault, client)
	state.start_case(case_model.id)
	state.add_test("visual", "lectura")
	state.add_test("multimeter", "lectura")
	var high_evidence := RepairPlan.complication_chance(state, case_model, fault, client)
	assert_float(low).is_greater(high_evidence)


func test_roll_complication_is_deterministic() -> void:
	var fault := content.get_fault("screen")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var complication := RepairPlan.roll_complication(fault, rng, 1.0)
	assert_object(complication).is_not_null()
	assert_str(complication.id).is_equal("screen_flex")
	var rng_two := RandomNumberGenerator.new()
	rng_two.seed = 1
	assert_object(RepairPlan.roll_complication(fault, rng_two, 0.0)).is_null()


func test_modifiers_add_route_and_complication() -> void:
	var route := content.get_route("screen", "heat")
	var complication := content.get_complication("screen", "screen_flex")
	assert_float(RepairPlan.difficulty_for(route, complication)).is_equal_approx(0.12, 0.001)
	assert_float(RepairPlan.precision_for(route, complication)).is_equal_approx(0.06, 0.001)
	assert_int(RepairPlan.time_for(route, complication)).is_equal(40)
	assert_float(RepairPlan.risk_for(route, complication)).is_equal_approx(0.18, 0.001)
