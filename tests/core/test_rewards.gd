class_name RewardsTest
extends GdUnitTestSuite

var content: ContentDB


func before_test() -> void:
	content = ContentDB.new()


func _new_state() -> RunState:
	var ids: Array[String] = ["a", "b", "c", "d", "e", "f", "g", "h"]
	var state := RunState.new()
	state.start(1234, [], ids)
	return state


func _perfect_result() -> Dictionary:
	return {"success": true, "perfect": true, "quality": "clean", "time": 0}


func test_is_perfect_requires_success() -> void:
	assert_bool(Rewards.is_perfect(_perfect_result())).is_true()
	(
		assert_bool(Rewards.is_perfect({"success": false, "perfect": true, "quality": "clean"}))
		. is_false()
	)


func test_tip_grows_with_streak() -> void:
	var state := _new_state()
	var first := Rewards.tip_for(state, _perfect_result(), false)
	assert_int(first).is_equal(GameData.PERFECT_TIP)
	state.streak = 3
	var streaked := Rewards.tip_for(state, _perfect_result(), false)
	assert_int(streaked).is_equal(GameData.PERFECT_TIP + 3 * GameData.STREAK_TIP)
	assert_int(Rewards.tip_for(state, _perfect_result(), true)).is_equal(0)


func test_tip_is_reduced_when_late() -> void:
	var state := _new_state()
	state.streak = 2
	state.time_minutes = GameData.DAY_CLOSE_MINUTES + 1
	var tip := Rewards.tip_for(state, _perfect_result(), false)
	assert_int(tip).is_equal(int(round((GameData.PERFECT_TIP + 4) * 0.5)))


func test_claim_needs_evidence_on_demanding_case() -> void:
	var state := _new_state()
	var case_model := content.get_case("c_sol_screen")
	state.start_case(case_model.id)
	assert_bool(Rewards.claim_for(state, case_model)).is_true()
	state.add_test("visual", "lectura")
	assert_bool(Rewards.claim_for(state, case_model)).is_true()
	state.add_test("multimeter", "lectura")
	assert_bool(Rewards.claim_for(state, case_model)).is_false()


func test_claim_reduces_payment_and_review() -> void:
	var state := _new_state()
	var case_model := content.get_case("c_sol_screen")
	var client := content.get_client(case_model.client_id)
	state.start_case(case_model.id)
	var payment := Rewards.payment_for(case_model, true)
	assert_int(payment).is_equal(int(round(case_model.budget * GameData.CLAIM_PAYMENT_RATE)))
	var review := Rewards.review_for(state, case_model, client, _perfect_result(), 0, true)
	assert_bool(int(review["stars"]) <= 2).is_true()
	assert_bool(bool(review["claim"])).is_true()
	assert_bool(int(review["reputation_delta"]) < 0).is_true()


func test_perfect_on_time_review_is_five_stars() -> void:
	var state := _new_state()
	var case_model := content.get_case("c_mara_screen")
	var client := content.get_client(case_model.client_id)
	var review := Rewards.review_for(state, case_model, client, _perfect_result(), 8, false)
	assert_int(int(review["stars"])).is_equal(5)
	assert_int(int(review["reputation_delta"])).is_equal(1)
	assert_str(str(review["quote"])).is_not_empty()
	assert_int(int(review["payment"])).is_equal(case_model.budget)


func test_patience_lost_removes_tip_and_penalizes_stars() -> void:
	var state := _new_state()
	state.start_case("a", 20, "normal", 4)
	state.active_case["patience_lost"] = true
	assert_int(Rewards.tip_for(state, _perfect_result(), false)).is_equal(0)
	var stars := Rewards.stars_for(state, _perfect_result(), false)
	assert_int(stars).is_less(5)


func test_client_tip_bonus_is_added() -> void:
	var state := _new_state()
	state.start_case("a", 100, "rival", 6)
	assert_int(Rewards.tip_for(state, _perfect_result(), false)).is_equal(GameData.PERFECT_TIP + 6)


func test_review_reputation_and_quality_matter() -> void:
	var state := _new_state()
	var case_model := content.get_case("c_mara_screen")
	var acceptable := {"success": true, "perfect": false, "quality": "acceptable", "time": 15}
	var low := Rewards.stars_for(state, acceptable, false)
	state.reputation = 80
	var high := Rewards.stars_for(state, acceptable, false)
	assert_int(low).is_equal(3)
	assert_int(high).is_equal(4)
