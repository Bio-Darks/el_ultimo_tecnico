class_name Rewards
extends RefCounted

## Cálculo puro de propinas, rachas y reseñas. Se mantiene separado de
## GameSession para poder probarlo sin autoloads ni UI.


static func is_perfect(result: Dictionary) -> bool:
	return bool(result.get("perfect", false)) and bool(result.get("success", false))


static func claim_for(state: RunState, case_model: CaseModel) -> bool:
	if case_model == null or not case_model.demanding:
		return false
	return not Diagnosis.evidence_complete(state.tested_tests())


static func payment_for(case_model: CaseModel, claim: bool) -> int:
	if case_model == null:
		return 0
	if not claim:
		return case_model.budget
	return maxi(0, int(round(float(case_model.budget) * GameData.CLAIM_PAYMENT_RATE)))


static func tip_for(state: RunState, result: Dictionary, claim: bool) -> int:
	if claim or not bool(result.get("success", false)):
		return 0
	if bool(state.active_case.get("patience_lost", false)):
		return 0
	var tip := 0
	if is_perfect(result):
		tip += GameData.PERFECT_TIP
	tip += mini(maxi(state.streak, 0), GameData.MAX_STREAK_TIP) * GameData.STREAK_TIP
	if str(result.get("quality", "")) == "acceptable":
		tip = int(round(float(tip) * 0.6))
	if state.time_minutes > GameData.DAY_CLOSE_MINUTES:
		tip = int(round(float(tip) * 0.5))
	if bool(state.active_case.get("recording", false)) and is_perfect(result):
		tip += 2
	if bool(state.active_case.get("calmed", false)):
		tip += 2
	tip += maxi(0, int(state.active_case.get("tip_bonus", 0)))
	return maxi(0, tip)


static func stars_for(state: RunState, result: Dictionary, claim: bool) -> int:
	var stars := 3
	if is_perfect(result):
		stars += 1
	if state.time_minutes <= GameData.DAY_CLOSE_MINUTES:
		stars += 1
	else:
		stars -= 1
	if str(result.get("quality", "")) == "acceptable":
		stars -= 1
	var reliability := float(state.active_case.get("part_reliability", 0.0))
	if reliability > 0.0 and reliability < 0.75:
		stars -= 1
	if state.reputation >= 70:
		stars += 1
	elif state.reputation < 30:
		stars -= 1
	if bool(state.active_case.get("patience_lost", false)):
		stars -= 1
	if bool(state.active_case.get("calmed", false)):
		stars += 1
	if claim:
		stars = mini(stars - 2, 2)
	if str(result.get("quality", "")) == "defective":
		stars = 1
	return clampi(stars, 1, 5)


static func reputation_delta(stars: int) -> int:
	if stars >= 5:
		return 1
	if stars <= 2:
		return -2
	return 0


static func review_for(
	state: RunState,
	case_model: CaseModel,
	client: ClientModel,
	result: Dictionary,
	tip: int,
	claim: bool
) -> Dictionary:
	var stars := stars_for(state, result, claim)
	var client_name := "Cliente"
	if client != null:
		client_name = client.name
	var review := {
		"day": state.day,
		"case_id": case_model.id,
		"client_name": client_name,
		"stars": stars,
		"quote": _pick_line(stars, case_model.budget + int(result.get("time", 0))),
		"tip": tip,
		"claim": claim,
		"perfect": is_perfect(result),
		"quality": str(result.get("quality", "")),
		"reliability": float(state.active_case.get("part_reliability", 0.0)),
		"payment": payment_for(case_model, claim),
		"reputation_delta": reputation_delta(stars),
		"patience_lost": bool(state.active_case.get("patience_lost", false)),
		"recording": bool(state.active_case.get("recording", false)),
		"calmed": bool(state.active_case.get("calmed", false)),
		"rival_choice": str(state.active_case.get("rival_choice", "")),
		"route_id": str(state.active_case.get("route_id", "")),
		"complication_id": str(state.active_case.get("complication_id", "")),
	}
	if claim:
		review["reputation_delta"] = int(review["reputation_delta"]) + GameData.CLAIM_REPUTATION
	return review


static func _pick_line(stars: int, seed: int) -> String:
	var lines: Array = GameData.REVIEW_LINES.get(clampi(stars, 1, 5), [])
	if lines.is_empty():
		return "Sin comentarios."
	return str(lines[absi(seed) % lines.size()])
