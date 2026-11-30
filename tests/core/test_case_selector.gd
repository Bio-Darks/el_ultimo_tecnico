class_name CaseSelectorTest
extends GdUnitTestSuite


func _ids() -> Array[String]:
	return ["a", "b", "c", "d", "e", "f", "g", "h"]


func test_same_seed_is_deterministic() -> void:
	var first := CaseSelector.shuffle_deck(_ids(), 42)
	var second := CaseSelector.shuffle_deck(_ids(), 42)
	assert_array(first).is_equal(second)
	assert_array(first).has_size(8)


func test_deck_contains_all_ids_without_duplicates() -> void:
	var deck := CaseSelector.shuffle_deck(_ids(), 7)
	assert_array(deck).has_size(8)
	for case_id in _ids():
		assert_array(deck).contains(case_id)


func test_empty_deck() -> void:
	var empty: Array[String] = []
	assert_array(CaseSelector.shuffle_deck(empty, 1)).is_empty()
