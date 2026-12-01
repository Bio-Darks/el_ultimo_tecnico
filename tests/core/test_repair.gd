class_name RepairTest
extends GdUnitTestSuite

var content: ContentDB


func before_test() -> void:
	content = ContentDB.new()


func _rng(seed: int = 1) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return rng


func test_outcome_clean() -> void:
	var part := content.get_part("screen", "original")
	var result := Repair.outcome(80.0, part, _rng())
	assert_bool(bool(result["success"])).is_true()
	assert_str(str(result["quality"])).is_equal("clean")
	assert_bool(bool(result["perfect"])).is_false()
	assert_int(int(result["reputation"])).is_equal(2)


func test_outcome_perfect_at_threshold() -> void:
	var part := content.get_part("screen", "original")
	var result := Repair.outcome(85.0, part, _rng())
	assert_bool(bool(result["success"])).is_true()
	assert_bool(bool(result["perfect"])).is_true()
	assert_str(str(result["message"])).contains("perfecta")


func test_outcome_perfect_below_old_threshold() -> void:
	var part := content.get_part("screen", "original")
	var result := Repair.outcome(84.9, part, _rng())
	assert_bool(bool(result["success"])).is_true()
	assert_bool(bool(result["perfect"])).is_false()


func test_outcome_acceptable() -> void:
	var part := content.get_part("screen", "original")
	var result := Repair.outcome(60.0, part, _rng())
	assert_bool(bool(result["success"])).is_true()
	assert_str(str(result["quality"])).is_equal("acceptable")
	assert_bool(bool(result["perfect"])).is_false()
	assert_int(int(result["time"])).is_equal(15)


func test_outcome_failure() -> void:
	var part := content.get_part("screen", "original")
	var result := Repair.outcome(20.0, part, _rng())
	assert_bool(bool(result["success"])).is_false()
	assert_str(str(result["quality"])).is_equal("failed")
	assert_bool(bool(result["perfect"])).is_false()


func test_defective_part_is_detected() -> void:
	var part := (
		PartModel
		. new(
			{
				"id": "test_part",
				"part_id": "screen",
				"quality": "test",
				"name": "Pieza de prueba",
				"cost": 1,
				"reliability": -1.0,
			}
		)
	)
	var result := Repair.outcome(90.0, part, _rng())
	assert_bool(bool(result["success"])).is_false()
	assert_str(str(result["quality"])).is_equal("defective")
	assert_bool(bool(result["perfect"])).is_false()


func test_route_adds_time_and_identifies_itself() -> void:
	var part := content.get_part("screen", "original")
	var route := (
		RepairRouteModel
		. new(
			{
				"id": "test_route",
				"name": "Ruta de prueba",
				"time": 30,
				"risk": 0.0,
			}
		)
	)
	var result := Repair.outcome(90.0, part, _rng(), route)
	assert_int(int(result["time"])).is_equal(30)
	assert_str(str(result["route_id"])).is_equal("test_route")
	assert_int(int(result["route_time"])).is_equal(30)


func test_complication_adds_time_and_risk() -> void:
	var part := (
		PartModel
		. new(
			{
				"id": "reliable",
				"part_id": "screen",
				"quality": "test",
				"name": "Fiable",
				"cost": 1,
				"reliability": 2.0,
			}
		)
	)
	var route := content.get_route("screen", "heat")
	var complication := content.get_complication("screen", "screen_flex")
	var result := Repair.outcome(90.0, part, _rng(999), route, complication)
	assert_int(int(result["time"])).is_equal(route.time + complication.extra_time)
	assert_str(str(result["complication_id"])).is_equal("screen_flex")
	assert_float(float(result["route_risk"])).is_equal_approx(route.risk + complication.risk, 0.001)


func test_delivery_reputation() -> void:
	var state := RunState.new()
	state.time_minutes = 18 * 60
	assert_int(Repair.delivery_reputation(state)).is_equal(2)
	state.time_minutes = 19 * 60 + 1
	assert_int(Repair.delivery_reputation(state)).is_equal(-2)


func test_score_for_time() -> void:
	assert_float(Repair.score_for_time(100.0, 10.0, 40.0, 1.0)).is_equal_approx(100.0, 0.01)
	assert_float(Repair.score_for_time(100.0, 40.0, 40.0, 1.0)).is_equal_approx(80.0, 0.01)
