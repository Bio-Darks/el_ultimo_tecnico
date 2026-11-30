class_name Repair
extends RefCounted


static func difficulty_for(case_model: CaseModel, fault: FaultModel) -> float:
	var case_diff := float(case_model.difficulty - 1) * 0.14
	var fault_diff := float(fault.difficulty - 1) * 0.08
	return clampf(0.30 + case_diff + fault_diff, 0.25, 0.85)


static func tool_bonus(fault: FaultModel, state: RunState) -> float:
	match fault.minigame:
		"heat_pry":
			return 0.30 if state.owned_tools.has("heat_gun") else 0.0
		"screws_connector":
			return 0.25 if state.owned_tools.has("screwdriver") else 0.0
		"cleaning":
			return 0.30 if state.owned_tools.has("ultrasonic") else 0.0
	return 0.0


static func outcome(score: float, part: PartModel, rng: RandomNumberGenerator) -> Dictionary:
	var result := {
		"success": false,
		"quality": "failed",
		"perfect": false,
		"reputation": -4,
		"time": 30,
		"message": "La reparación falla. La pieza queda inservible.",
	}
	if score >= 75.0:
		var perfect := score >= GameData.PERFECT_SCORE
		result = {
			"success": true,
			"quality": "clean",
			"perfect": perfect,
			"reputation": 2,
			"time": 0,
			"message":
			(
				"Reparación perfecta. Ni una marca: el cliente lo nota."
				if perfect
				else "Reparación limpia. El cliente se va contento."
			),
		}
	elif score >= 50.0:
		result = {
			"success": true,
			"quality": "acceptable",
			"perfect": false,
			"reputation": 0,
			"time": 15,
			"message": "Queda bien, pero pierdes 15 minutos en ajustar.",
		}
	if bool(result["success"]) and part != null and rng.randf() > part.reliability:
		result = {
			"success": false,
			"quality": "defective",
			"perfect": false,
			"reputation": -5,
			"time": 20,
			"message": "La pieza sale defectuosa. El cliente la devuelve.",
		}
	return result


static func delivery_reputation(state: RunState) -> int:
	return -2 if state.time_minutes > GameData.DAY_CLOSE_MINUTES else 2


static func score_for_time(
	base_score: float, elapsed: float, limit: float, penalty: float
) -> float:
	return clampf(base_score - maxf(0.0, elapsed - limit * 0.5) * penalty, 0.0, 100.0)
