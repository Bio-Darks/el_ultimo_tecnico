class_name PatienceTest
extends GdUnitTestSuite

var content: ContentDB


func before_test() -> void:
	content = ContentDB.new()


func test_initial_uses_client_and_case_override() -> void:
	var dramatic := content.get_client("dramatico")
	var normal := content.get_client("mara")
	var case_model := content.get_case("c_dramatico_screen")
	assert_int(Patience.initial(dramatic, null)).is_equal(80)
	assert_int(Patience.initial(normal, null)).is_equal(GameData.PATIENCE_DEFAULT)
	assert_int(Patience.initial(dramatic, case_model)).is_equal(70)


func test_drain_is_modified_by_archetype() -> void:
	assert_int(Patience.drain("visual", "normal")).is_equal(10)
	assert_int(Patience.drain("visual", "dramatic")).is_equal(14)
	assert_int(Patience.drain("visual", "rival")).is_equal(8)
	assert_int(Patience.drain("desconocido", "normal")).is_equal(0)


func test_mood_thresholds() -> void:
	assert_str(Patience.mood(100, 100)).is_equal("TRANQUILO")
	assert_str(Patience.mood(60, 100)).is_equal("ESPERANDO")
	assert_str(Patience.mood(40, 100)).is_equal("IMPACIENTE")
	assert_str(Patience.mood(20, 100)).is_equal("AL LIMITE")
	assert_str(Patience.mood(0, 100)).is_equal("SE HA CANSADO")


func test_calm_restores_but_does_not_exceed_maximum() -> void:
	var state := RunState.new()
	var ids: Array[String] = ["a"]
	state.start(1, [], ids)
	state.start_case("a", 50, "dramatic")
	state.drain_patience("visual")
	assert_int(int(state.active_case.get("patience", 0))).is_equal(36)
	state.calm_client(35)
	assert_int(int(state.active_case.get("patience", 0))).is_equal(50)
	assert_bool(bool(state.active_case.get("calm_used", false))).is_true()
	assert_bool(bool(state.active_case.get("calmed", false))).is_true()


func test_patience_lost_is_marked_at_zero() -> void:
	var state := RunState.new()
	var ids: Array[String] = ["a"]
	state.start(1, [], ids)
	state.start_case("a", 14, "dramatic")
	state.drain_patience("visual")
	assert_int(int(state.active_case.get("patience", 0))).is_equal(0)
	assert_bool(bool(state.active_case.get("patience_lost", false))).is_true()
