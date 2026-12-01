class_name CampaignTest
extends GdUnitTestSuite

var content: ContentDB


func before_test() -> void:
	content = ContentDB.new()


func _state(week: int = 1) -> RunState:
	var ids: Array[String] = ["a", "b", "c", "d", "e", "f", "g", "h"]
	var state := RunState.new()
	state.start(1234, [], ids, week)
	return state


func _meta() -> Dictionary:
	return {
		"unlocked_tools": [],
		"unlocked_upgrades": [],
		"runs_completed": 0,
		"runs_attempted": 0,
		"best_cash": 0,
		"last_result": "",
		"new_unlock": "",
		"fame": 0,
		"campaign_week": 1,
		"campaign_complete": false,
		"contracts_done": [],
		"best_grade": "C",
		"last_grade": "C",
		"last_fame": 0,
		"client_flags": {},
		"building_flags": {},
	}


func test_contract_for_week_and_progress() -> void:
	var contract := Campaign.contract_for_week(1)
	assert_str(contract.get("id", "")).is_equal("w1_delivery")
	var state := _state()
	state.completed_cases = ["a", "b"]
	state.claims = 0
	assert_bool(bool(Campaign.contract_progress(state).get("complete", true))).is_false()
	state.completed_cases = ["a", "b", "c"]
	assert_bool(bool(Campaign.contract_progress(state).get("complete", false))).is_true()
	state.claims = 1
	assert_bool(bool(Campaign.contract_progress(state).get("complete", true))).is_false()


func test_grade_and_fame_are_positive() -> void:
	var state := _state()
	state.victory = true
	state.cash = 250
	state.reputation = 70
	state.completed_cases = ["a", "b", "c", "d", "e", "f"]
	state.perfect_repairs = 3
	assert_str(Campaign.grade_for(state)).is_equal("S")
	assert_int(Campaign.fame_for(state)).is_greater(0)


func test_next_unlock_starts_with_ultrasonic() -> void:
	var meta := _meta()
	var next := Campaign.next_unlock(meta)
	assert_str(next.get("id", "")).is_equal("ultrasonic")
	assert_bool(bool(next.get("requires_victory", false))).is_true()


func test_first_victory_unlocks_ultrasonic() -> void:
	var meta := _meta()
	var state := _state()
	state.victory = true
	state.cash = 200
	state.reputation = 60
	state.completed_cases = ["a", "b", "c"]
	state.perfect_repairs = 1
	var result := Campaign.apply_run(meta, state)
	assert_int(meta["runs_completed"]).is_equal(1)
	assert_array(meta["unlocked_tools"]).contains("ultrasonic")
	assert_int(meta["campaign_week"]).is_equal(2)
	assert_str(str(result.get("grade", ""))).is_not_empty()
	assert_int(int(result.get("fame_gained", 0))).is_greater(0)


func test_campaign_completes_after_week_four() -> void:
	var meta := _meta()
	meta["campaign_week"] = 4
	meta["runs_completed"] = 3
	var state := _state(4)
	state.victory = true
	state.cash = 250
	state.completed_cases = ["a", "b", "c", "d", "e"]
	Campaign.apply_run(meta, state)
	assert_bool(bool(meta["campaign_complete"])).is_true()
	assert_int(meta["campaign_week"]).is_equal(4)


func test_unlock_progress_reports_next_threshold() -> void:
	var meta := _meta()
	meta["runs_completed"] = 1
	meta["unlocked_tools"] = ["ultrasonic"]
	meta["fame"] = 15
	var progress := Campaign.unlock_progress(meta)
	var next: Dictionary = progress.get("next", {})
	assert_str(next.get("id", "")).is_equal("microscope")
	assert_int(progress.get("required", 0)).is_equal(30)
	assert_float(progress.get("percent", 0.0)).is_equal_approx(50.0, 0.1)
