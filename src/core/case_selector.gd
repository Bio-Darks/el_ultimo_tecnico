class_name CaseSelector
extends RefCounted


static func shuffle_deck(case_ids: Array[String], seed: int) -> Array[String]:
	var result: Array[String] = []
	result.assign(case_ids)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in range(result.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := result[i]
		result[i] = result[j]
		result[j] = tmp
	return result
