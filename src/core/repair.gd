class_name Repair
extends RefCounted


static func difficulty_for(case_model: CaseModel, fault: FaultModel) -> float:
	var case_diff := float(case_model.difficulty - 1) * 0.14
	var fault_diff := float(fault.difficulty - 1) * 0.08
	return clampf(0.30 + case_diff + fault_diff, 0.25, 0.85)


static func tool_bonus(fault: FaultModel, state: RunState) -> float:
	var bonus := 0.0
	match fault.minigame:
		"heat_pry":
			bonus = 0.30 if state.owned_tools.has("heat_gun") else 0.0
		"screws_connector":
			bonus = 0.25 if state.owned_tools.has("screwdriver") else 0.0
			if state.upgrades.has("soldering_station"):
				bonus = maxf(bonus, 0.35)
		"cleaning":
			bonus = 0.30 if state.owned_tools.has("ultrasonic") else 0.0
	return bonus


static func outcome(
	score: float,
	part: PartModel,
	rng: RandomNumberGenerator,
	route: RepairRouteModel = null,
	complication: ComplicationModel = null
) -> Dictionary:
	var route_time := 0
	var route_risk := 0.0
	if route != null:
		route_time = route.time
		route_risk += route.risk
	if complication != null:
		route_time += complication.extra_time
		route_risk += complication.risk
	var result := {
		"success": false,
		"quality": "failed",
		"perfect": false,
		"reputation": -4,
		"time": 30 + route_time,
		"message": "La reparación falla. La pieza queda inservible.",
	}
	if score >= 75.0:
		var perfect := score >= GameData.PERFECT_SCORE
		result = {
			"success": true,
			"quality": "clean",
			"perfect": perfect,
			"reputation": 2,
			"time": route_time,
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
			"time": route_time + 15,
			"message": "Queda bien, pero pierdes 15 minutos en ajustar.",
		}
	var reliability := 1.0
	if part != null:
		reliability = part.reliability
	var effective_reliability := reliability * (1.0 - clampf(route_risk, 0.0, 0.85))
	if bool(result["success"]) and rng.randf() > effective_reliability:
		result = {
			"success": false,
			"quality": "defective",
			"perfect": false,
			"reputation": -5,
			"time": route_time + 20,
			"message": "La reparación vuelve al taller: la ruta elegida no aguantó.",
		}
	result["route_id"] = "" if route == null else route.id
	result["complication_id"] = "" if complication == null else complication.id
	result["route_time"] = route_time
	result["route_risk"] = route_risk
	return result


static func delivery_reputation(state: RunState) -> int:
	return -2 if state.time_minutes > GameData.DAY_CLOSE_MINUTES else 2


static func score_for_time(
	base_score: float, elapsed: float, limit: float, penalty: float
) -> float:
	return clampf(base_score - maxf(0.0, elapsed - limit * 0.5) * penalty, 0.0, 100.0)
