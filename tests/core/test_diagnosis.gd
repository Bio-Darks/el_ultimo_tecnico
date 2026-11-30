class_name DiagnosisTest
extends GdUnitTestSuite

var content: ContentDB


func before_test() -> void:
	content = ContentDB.new()


func _new_state() -> RunState:
	var ids: Array[String] = ["a", "b", "c", "d", "e", "f", "g", "h"]
	var state := RunState.new()
	state.start(1234, [], ids)
	return state


func test_clue_for_fault() -> void:
	var fault := content.get_fault("battery")
	assert_str(Diagnosis.clue_for(fault, "visual")).contains("hinchada")


func test_multimeter_tool_reduces_time() -> void:
	var state := _new_state()
	assert_int(Diagnosis.test_cost("multimeter", state)).is_equal(30)
	state.owned_tools.append("multimeter_pro")
	assert_int(Diagnosis.test_cost("multimeter", state)).is_equal(15)


func test_confidence() -> void:
	var empty: Array[String] = []
	var visual: Array[String] = ["visual"]
	var all: Array[String] = ["visual", "multimeter", "swap"]
	assert_int(Diagnosis.confidence(empty)).is_equal(0)
	assert_int(Diagnosis.confidence(visual)).is_equal(25)
	assert_int(Diagnosis.confidence(all)).is_equal(95)


func test_available_tests() -> void:
	var state := _new_state()
	assert_array(Diagnosis.available_tests(state)).has_size(3)


func test_is_correct() -> void:
	var case_model := content.get_case("c_teo_battery")
	assert_bool(Diagnosis.is_correct(case_model, "battery")).is_true()
	assert_bool(Diagnosis.is_correct(case_model, "screen")).is_false()
