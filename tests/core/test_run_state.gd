class_name RunStateTest
extends GdUnitTestSuite


func _new_state(seed: int = 1234) -> RunState:
	var ids: Array[String] = ["a", "b", "c", "d", "e", "f", "g", "h"]
	var state := RunState.new()
	state.start(seed, [], ids)
	return state


func test_start_values() -> void:
	var state := _new_state()
	assert_int(state.day).is_equal(1)
	assert_int(state.time_minutes).is_equal(GameData.DAY_START_MINUTES)
	assert_int(state.cash).is_equal(GameData.START_CASH)
	assert_int(state.reputation).is_equal(GameData.START_REPUTATION)
	assert_int(state.queue.size()).is_equal(3)
	assert_int(state.case_deck.size()).is_equal(5)
	assert_str(state.formatted_time()).is_equal("09:00")


func test_formatted_time_and_close() -> void:
	var state := _new_state()
	state.advance_time(90)
	assert_str(state.formatted_time()).is_equal("10:30")
	assert_bool(state.is_open()).is_true()
	state.advance_time(9 * 60)
	assert_str(state.formatted_time()).is_equal("19:30")
	assert_bool(state.is_open()).is_false()
	assert_int(state.overtime_minutes()).is_equal(30)


func test_reputation_is_clamped() -> void:
	var state := _new_state()
	state.add_reputation(1000)
	assert_int(state.reputation).is_equal(100)
	state.add_reputation(-1000)
	assert_int(state.reputation).is_equal(0)


func test_active_case_flow() -> void:
	var state := _new_state()
	state.start_case("a")
	assert_bool(state.has_active_case()).is_true()
	assert_str(state.active_case_id()).is_equal("a")
	state.add_test("visual", "pista")
	assert_bool(state.has_test("visual")).is_true()
	assert_array(state.clues()).contains("pista")
	state.set_diagnosis("screen", true)
	assert_bool(bool(state.active_case.get("diagnosis_correct", false))).is_true()
	state.complete_active_case()
	assert_bool(state.has_active_case()).is_false()
	assert_array(state.completed_cases).contains("a")


func test_serialization_round_trip() -> void:
	var state := _new_state()
	state.start_case("a")
	state.add_test("visual", "pista")
	state.set_diagnosis("screen", true)
	state.set_part("original", 55, "Pantalla original", 0.98)
	state.add_cash(10)
	state.add_reputation(-5)
	var loaded := RunState.from_dict(state.to_dict())
	assert_object(loaded).is_not_null()
	assert_int(loaded.day).is_equal(1)
	assert_int(loaded.cash).is_equal(state.cash)
	assert_str(loaded.active_case_id()).is_equal("a")
	assert_array(loaded.tested_tests()).contains("visual")
	assert_array(loaded.clues()).contains("pista")
	assert_bool(bool(loaded.active_case.get("diagnosis_correct", false))).is_true()
	assert_str(str(loaded.active_case.get("part_quality", ""))).is_equal("original")


func test_advance_day_draws_new_unique_queue() -> void:
	var state := _new_state()
	var first_queue := state.queue.duplicate()
	state.advance_day()
	assert_int(state.day).is_equal(2)
	assert_int(state.queue.size()).is_equal(3)
	for case_id in state.queue:
		assert_bool(first_queue.has(case_id)).is_false()
