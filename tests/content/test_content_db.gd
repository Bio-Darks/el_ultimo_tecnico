class_name ContentDBTest
extends GdUnitTestSuite

var content: ContentDB


func before_test() -> void:
	content = ContentDB.new()


func test_content_is_valid() -> void:
	assert_array(content.validate()).is_empty()


func test_expected_counts() -> void:
	assert_array(content.all_cases()).has_size(15)
	assert_array(content.all_events()).has_size(8)
	assert_array(content.shop_tools()).has_size(3)
	assert_object(content.get_client("dramatico")).is_not_null()
	assert_object(content.get_client("influencer")).is_not_null()
	assert_object(content.get_client("rival")).is_not_null()


func test_every_case_has_client_and_fault() -> void:
	for case_model in content.all_cases():
		assert_object(content.get_client(case_model.client_id)).is_not_null()
		assert_object(content.get_fault(case_model.fault_id)).is_not_null()


func test_every_fault_has_three_test_data_sets() -> void:
	for case_model in content.all_cases():
		var fault := content.get_fault(case_model.fault_id)
		assert_object(fault).is_not_null()
		assert_bool(fault.test_data.has("visual")).is_true()
		assert_bool(fault.test_data.has("multimeter")).is_true()
		assert_bool(fault.test_data.has("swap")).is_true()
		assert_array(fault.expected_evidence).is_not_empty()


func test_faults_share_symptoms() -> void:
	var faults := content.all_faults()
	var shared_tags := 0
	for i in faults.size():
		for j in range(i + 1, faults.size()):
			for tag in faults[i].symptom_tags:
				if faults[j].symptom_tags.has(tag):
					shared_tags += 1
					break
	assert_int(shared_tags).is_greater(0)


func test_shop_excludes_meta_tool() -> void:
	for tool in content.shop_tools():
		assert_bool(tool.meta).is_false()
	assert_object(content.get_tool("ultrasonic")).is_not_null()
	assert_bool(content.get_tool("ultrasonic").meta).is_true()


func test_cleaning_uses_standard_kit() -> void:
	assert_object(content.get_part("cleaning", "standard")).is_not_null()
	assert_array(content.get_part_options("cleaning")).has_size(1)


func test_every_fault_has_routes_and_complication() -> void:
	for fault in content.all_faults():
		var routes := content.get_routes(fault.id)
		assert_array(routes).has_size(3)
		assert_object(routes[1]).is_not_null()
		assert_array(fault.complications).has_size(1)
		assert_str(fault.complication_hint).is_not_empty()


func test_port_has_soldering_route_locked() -> void:
	var route := content.get_route("port", "resolder")
	assert_object(route).is_not_null()
	assert_str(route.requires_upgrade).is_equal("soldering_station")


func test_new_faults_have_parts_and_routes() -> void:
	for fault_id in ["speaker", "camera", "button", "solder"]:
		var fault := content.get_fault(fault_id)
		assert_object(fault).is_not_null()
		assert_array(content.get_routes(fault_id)).has_size(3)
		assert_array(content.get_part_options(fault.part_id)).is_not_empty()


func test_solder_uses_soldering_minigame() -> void:
	var fault := content.get_fault("solder")
	assert_str(fault.minigame).is_equal("solder_joint")
	assert_array(content.get_routes("solder")).has_size(3)
