class_name ScaffoldSmokeTest
extends GdUnitTestSuite

const MAIN_SCENE := "res://scenes/main.tscn"


func test_project_name_is_configured() -> void:
	assert_str(ProjectSettings.get_setting("application/config/name")).is_equal("El Último Técnico")


func test_main_scene_loads() -> void:
	var packed := load(MAIN_SCENE) as PackedScene
	assert_object(packed).is_not_null()

	var scene := packed.instantiate()
	assert_object(scene).is_not_null()
	scene.queue_free()
