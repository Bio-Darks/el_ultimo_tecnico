extends GdUnitTestSuite

## Pruebas de la tensión y las etapas de los clientes.


func test_tension_maps_patience_from_calm_to_full() -> void:
	assert_float(ClientPresence.tension(100, 100)).is_equal(0.0)
	assert_float(ClientPresence.tension(50, 100)).is_equal(0.5)
	assert_float(ClientPresence.tension(0, 100)).is_equal(1.0)


func test_tension_clamps_and_accepts_building_pressure() -> void:
	assert_float(ClientPresence.tension(120, 100)).is_equal(0.0)
	assert_float(ClientPresence.tension(80, 100, 0.6)).is_equal(0.6)
	assert_float(ClientPresence.tension(0, 0)).is_equal(0.0)


func test_tension_zero_max_does_not_divide_by_zero() -> void:
	assert_float(ClientPresence.tension(40, 0, 0.2)).is_equal(0.2)


func test_stage_advances_with_tension() -> void:
	assert_str(ClientPresence.stage(0.1, "normal")).is_equal("calm")
	assert_str(ClientPresence.stage(0.4, "normal")).is_equal("tense")
	assert_str(ClientPresence.stage(0.9, "normal")).is_equal("uncanny")
	assert_str(ClientPresence.stage(0.97, "normal")).is_equal("horror")


func test_rival_reaches_horror_before_a_normal_client() -> void:
	assert_float(ClientPresence.threshold_for("rival")).is_less(
		ClientPresence.threshold_for("normal")
	)
	assert_str(ClientPresence.stage(0.62, "rival")).is_equal("uncanny")
	assert_str(ClientPresence.stage(0.62, "normal")).is_equal("tense")


func test_horror_intensity_only_grows_past_threshold() -> void:
	var threshold := ClientPresence.threshold_for("dramatic")
	assert_float(ClientPresence.horror_intensity(threshold - 0.01, "dramatic")).is_equal(0.0)
	assert_float(ClientPresence.horror_intensity(1.0, "dramatic")).is_equal(1.0)


func test_building_and_ghost_flags_add_pressure() -> void:
	assert_float(ClientPresence.building_pressure({"building_arc": true})).is_equal(
		ClientPresence.BUILDING_PRESSURE
	)
	assert_float(ClientPresence.building_pressure({"ghost_arc": true})).is_equal(
		ClientPresence.GHOST_PRESSURE
	)
	assert_float(ClientPresence.building_pressure({})).is_equal(0.0)


func test_stage_index_follows_progression() -> void:
	var previous := -1
	for stage_name in ClientPresence.STAGES:
		var index := ClientPresence.stage_index(stage_name)
		assert_int(index).is_greater(previous)
		previous = index
