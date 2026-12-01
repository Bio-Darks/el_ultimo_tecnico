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


func test_rewards_serialization_round_trip() -> void:
	var state := _new_state()
	state.streak = 3
	state.perfect_repairs = 2
	state.tips_earned = 27
	state.last_review = {
		"day": 1,
		"case_id": "a",
		"client_name": "Mara",
		"stars": 5,
		"quote": "Impecable.",
		"tip": 8,
		"claim": false,
		"perfect": true,
		"quality": "clean",
		"payment": 85,
		"reputation_delta": 1,
	}
	state.record_delivery(8, true, 94.0)
	var loaded := RunState.from_dict(state.to_dict())
	assert_object(loaded).is_not_null()
	assert_int(loaded.streak).is_equal(4)
	assert_int(loaded.perfect_repairs).is_equal(3)
	assert_int(loaded.tips_earned).is_equal(35)
	assert_int(loaded.day_stats["delivered"]).is_equal(1)
	assert_float(float(loaded.day_stats["best_score"])).is_equal_approx(94.0, 0.01)
	assert_str(str(loaded.last_review.get("quote", ""))).is_equal("Impecable.")


func test_schema_one_save_migrates_with_defaults() -> void:
	var state := _new_state()
	var data := state.to_dict()
	data["schema_version"] = 1
	data.erase("streak")
	data.erase("perfect_repairs")
	data.erase("tips_earned")
	data.erase("last_review")
	data.erase("day_stats")
	var loaded := RunState.from_dict(data)
	assert_object(loaded).is_not_null()
	assert_int(loaded.streak).is_equal(0)
	assert_int(loaded.perfect_repairs).is_equal(0)
	assert_int(loaded.tips_earned).is_equal(0)
	assert_bool(loaded.last_review.is_empty()).is_true()
	assert_int(int(loaded.day_stats.get("delivered", -1))).is_equal(0)


func test_new_campaign_and_patience_fields_round_trip() -> void:
	var state := _new_state()
	state.week = 3
	state.upgrades = ["microscope", "agenda"]
	state.contract_id = "w3_cash"
	state.fame_earned = 7
	state.claims = 1
	state.rejections_left = 1
	state.rent_modifier = 15
	state.start_case("a", 60, "dramatic")
	state.set_route("heat", "Calor y púa", 0, 30, 0.1, 0.0)
	state.set_complication("screen_flex", "Flex tocado", "texto", "pista", 10, 0.12, 0.08, true)
	state.drain_patience("visual")
	var loaded := RunState.from_dict(state.to_dict())
	assert_int(loaded.week).is_equal(3)
	assert_array(loaded.upgrades).contains("microscope")
	assert_str(loaded.contract_id).is_equal("w3_cash")
	assert_int(loaded.fame_earned).is_equal(7)
	assert_int(loaded.claims).is_equal(1)
	assert_int(loaded.rent_modifier).is_equal(15)
	assert_str(str(loaded.active_case.get("route_id", ""))).is_equal("heat")
	assert_str(str(loaded.active_case.get("complication_name", ""))).is_equal("Flex tocado")
	assert_bool(bool(loaded.active_case.get("complication_known", false))).is_true()
	assert_int(int(loaded.active_case.get("patience", 0))).is_equal(46)


func test_agenda_rejects_one_case_per_day() -> void:
	var state := _new_state()
	state.upgrades = ["agenda"]
	state.rejections_left = 1
	var case_id := state.queue[0]
	assert_bool(state.reject_case(case_id)).is_true()
	assert_bool(state.queue.has(case_id)).is_false()
	assert_int(state.rejections_left).is_equal(0)
	assert_array(state.rejected_cases).contains(case_id)
	assert_bool(state.reject_case(state.queue[0])).is_false()


func test_schema_two_save_migrates_with_defaults() -> void:
	var state := _new_state()
	var data := state.to_dict()
	data["schema_version"] = 2
	data.erase("week")
	data.erase("upgrades")
	data.erase("contract_id")
	data.erase("fame_earned")
	data.erase("claims")
	data.erase("rejected_cases")
	data.erase("rejections_left")
	data.erase("rent_modifier")
	var loaded := RunState.from_dict(data)
	assert_object(loaded).is_not_null()
	assert_int(loaded.week).is_equal(1)
	assert_array(loaded.upgrades).is_empty()
	assert_str(loaded.contract_id).is_equal("")
	assert_int(loaded.fame_earned).is_equal(0)
	assert_int(loaded.claims).is_equal(0)
	assert_int(loaded.rent_modifier).is_equal(0)


func test_record_delivery_updates_streak_and_day_stats() -> void:
	var state := _new_state()
	state.record_delivery(10, true, 95.0)
	assert_int(state.streak).is_equal(1)
	assert_int(state.perfect_repairs).is_equal(1)
	assert_int(state.day_stats["tips"]).is_equal(10)
	state.record_delivery(0, false, 61.0, false)
	assert_int(state.streak).is_equal(0)
	assert_int(state.day_stats["delivered"]).is_equal(2)
	assert_float(float(state.day_stats["best_score"])).is_equal_approx(95.0, 0.01)
	state.advance_day()
	assert_int(int(state.day_stats["delivered"])).is_equal(0)
	assert_int(state.streak).is_equal(0)
