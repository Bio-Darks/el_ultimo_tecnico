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


func test_test_data_returns_raw_readings() -> void:
	var fault := content.get_fault("battery")
	var data := Diagnosis.test_data(fault, "multimeter")
	assert_bool(data.is_empty()).is_false()
	assert_str(str(data.get("summary", ""))).is_not_empty()
	var readings := Diagnosis.readings_for(fault, "multimeter")
	assert_array(readings).has_size(5)
	assert_str(str(readings[0]["value"])).contains("V")


func test_clue_for_is_a_neutral_summary() -> void:
	var fault := content.get_fault("battery")
	var clue := Diagnosis.clue_for(fault, "multimeter")
	assert_str(clue).contains("tensión")
	assert_str(clue.to_lower()).not_contains("es la batería")


func test_multimeter_tool_reduces_time() -> void:
	var state := _new_state()
	assert_int(Diagnosis.test_cost("multimeter", state)).is_equal(25)
	state.owned_tools.append("multimeter_pro")
	assert_int(Diagnosis.test_cost("multimeter", state)).is_equal(10)


func test_confidence_needs_swap_for_full_evidence() -> void:
	var empty: Array[String] = []
	var visual: Array[String] = ["visual"]
	var both: Array[String] = ["visual", "multimeter"]
	var all: Array[String] = ["visual", "multimeter", "swap"]
	assert_int(Diagnosis.confidence(empty)).is_equal(0)
	assert_int(Diagnosis.confidence(visual)).is_equal(20)
	assert_int(Diagnosis.confidence(both)).is_equal(60)
	assert_int(Diagnosis.confidence(all)).is_equal(100)


func test_evidence_complete_requires_swap_or_two_tests() -> void:
	var visual: Array[String] = ["visual"]
	var both: Array[String] = ["visual", "multimeter"]
	var swap: Array[String] = ["swap"]
	assert_bool(Diagnosis.evidence_complete(visual)).is_false()
	assert_bool(Diagnosis.evidence_complete(both)).is_true()
	assert_bool(Diagnosis.evidence_complete(swap)).is_true()


func test_available_tests() -> void:
	var state := _new_state()
	assert_array(Diagnosis.available_tests(state)).has_size(3)


func test_is_correct() -> void:
	var case_model := content.get_case("c_teo_battery")
	assert_bool(Diagnosis.is_correct(case_model, "battery")).is_true()
	assert_bool(Diagnosis.is_correct(case_model, "screen")).is_false()


func test_symptoms_are_shared_between_faults() -> void:
	var faults := content.all_faults()
	for i in faults.size():
		for j in range(i + 1, faults.size()):
			var shared := false
			for tag in faults[i].symptom_tags:
				if faults[j].symptom_tags.has(tag):
					shared = true
					break
			assert_bool(shared).is_true()


func test_non_swap_tests_do_not_name_the_fault() -> void:
	for fault in content.all_faults():
		for test_id in ["visual", "multimeter"]:
			var data := Diagnosis.test_data(fault, test_id)
			var text := str(data.get("summary", "")).to_lower()
			for reading in Diagnosis.readings_for(fault, test_id):
				text += " " + str(reading.get("label", "")).to_lower()
				text += " " + str(reading.get("value", "")).to_lower()
			assert_str(text).not_contains(fault.name.to_lower())
			assert_str(text).not_contains(fault.short.to_lower())
			assert_str(text).not_contains("concluyente")
