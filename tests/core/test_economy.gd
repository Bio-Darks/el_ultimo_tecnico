class_name EconomyTest
extends GdUnitTestSuite

var content: ContentDB


func before_test() -> void:
	content = ContentDB.new()


func _new_state() -> RunState:
	var ids: Array[String] = ["a", "b", "c", "d", "e", "f", "g", "h"]
	var state := RunState.new()
	state.start(1234, [], ids)
	return state


func test_part_cost_without_discount() -> void:
	var part := content.get_part("screen", "original")
	var state := _new_state()
	assert_int(Economy.part_cost(part, state)).is_equal(55)


func test_part_discount_only_on_configured_day() -> void:
	var part := content.get_part("screen", "original")
	var state := _new_state()
	state.flags["part_discount"] = 0.15
	state.flags["part_discount_day"] = 1
	assert_int(Economy.part_cost(part, state)).is_equal(47)
	state.day = 2
	assert_int(Economy.part_cost(part, state)).is_equal(55)


func test_case_profit() -> void:
	var case_model := content.get_case("c_mara_screen")
	var part := content.get_part("screen", "compatible")
	var state := _new_state()
	assert_int(Economy.case_profit(case_model, part, state)).is_equal(case_model.budget - 32)


func test_rent_and_bankruptcy() -> void:
	var state := _new_state()
	state.cash = 120
	assert_bool(Economy.can_pay_rent(state)).is_true()
	state.cash = 119
	assert_bool(Economy.can_pay_rent(state)).is_false()
	state.cash = -1
	assert_bool(Economy.is_bankrupt(state)).is_true()
