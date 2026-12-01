class_name RepairPlan
extends RefCounted

## Reglas del plan de reparación: rutas disponibles, causa secundaria,
## dificultad y precisión resultantes. Mantiene la decisión separada del
## minijuego para poder probarla sin abrir una ventana.


static func available_routes(
	content: ContentDB, fault: FaultModel, state: RunState
) -> Array[RepairRouteModel]:
	var result: Array[RepairRouteModel] = []
	if content == null or fault == null:
		return result
	for route in content.get_routes(fault.id):
		if route_is_available(route, state):
			result.append(route)
	return result


static func route_is_available(route: RepairRouteModel, state: RunState) -> bool:
	if route == null:
		return false
	if route.requires_upgrade == "":
		return true
	return state != null and state.upgrades.has(route.requires_upgrade)


static func complication_chance(
	state: RunState, case_model: CaseModel, fault: FaultModel, client: ClientModel
) -> float:
	if state == null or case_model == null or fault == null:
		return 0.0
	if fault.complications.is_empty():
		return 0.0
	var chance := GameData.COMPLICATION_BASE_CHANCE
	if not Diagnosis.evidence_complete(state.tested_tests()):
		chance += GameData.COMPLICATION_INCOMPLETE_BONUS
	if case_model.demanding:
		chance += GameData.COMPLICATION_DEMANDING_BONUS
	if client != null and client.archetype == "rival":
		chance += GameData.COMPLICATION_RIVAL_BONUS
	return clampf(chance, 0.0, 0.72)


static func roll_complication(
	fault: FaultModel, rng: RandomNumberGenerator, chance: float
) -> ComplicationModel:
	if fault == null or fault.complications.is_empty() or rng == null:
		return null
	if rng.randf() >= chance:
		return null
	return fault.complications[rng.randi_range(0, fault.complications.size() - 1)]


static func difficulty_for(route: RepairRouteModel, complication: ComplicationModel) -> float:
	var value := 0.0
	if route != null:
		value += route.difficulty
	if complication != null:
		value += complication.difficulty
	return clampf(value, -0.25, 0.35)


static func precision_for(route: RepairRouteModel, complication: ComplicationModel) -> float:
	var value := 0.0
	if route != null:
		value += route.precision
	if complication != null:
		value += complication.difficulty * 0.5
	return clampf(value, -0.2, 0.3)


static func time_for(route: RepairRouteModel, complication: ComplicationModel) -> int:
	var value := 0
	if route != null:
		value += route.time
	if complication != null:
		value += complication.extra_time
	return maxi(0, value)


static func risk_for(route: RepairRouteModel, complication: ComplicationModel) -> float:
	var value := 0.0
	if route != null:
		value += route.risk
	if complication != null:
		value += complication.risk
	return clampf(value, 0.0, 0.85)


static func route_summary(route: RepairRouteModel) -> String:
	if route == null:
		return ""
	return (
		"%s · $%d · %d min · riesgo %d%%"
		% [
			route.name,
			route.cost,
			route.time,
			int(round(route.risk * 100.0)),
		]
	)
