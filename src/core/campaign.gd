class_name Campaign
extends RefCounted

## Progresión meta de la campaña de 4 semanas. La fama es una sola moneda de
## prestigio; las mejoras se desbloquean al alcanzar hitos, no se compran con
## una tienda repetible. Cada run sigue siendo una semana de 3 días.

const GRADE_ORDER := ["C", "B", "A", "S"]


static func contract_for_week(week: int) -> Dictionary:
	var safe_week := clampi(week, 1, GameData.CAMPAIGN_WEEKS)
	var contract: Dictionary = GameData.CONTRACTS.get(safe_week, {})
	return contract.duplicate(true)


static func contract_progress(state: RunState) -> Dictionary:
	var result := {
		"id": "",
		"title": "",
		"text": "",
		"current": 0,
		"target": 0,
		"complete": false,
		"fame": 0,
	}
	if state == null:
		return result
	var contract := contract_for_week(state.week)
	if contract.is_empty():
		return result
	result["id"] = str(contract.get("id", ""))
	result["title"] = str(contract.get("title", ""))
	result["text"] = str(contract.get("text", ""))
	result["fame"] = int(contract.get("fame", 0))
	var target := maxi(1, int(contract.get("target", 1)))
	result["target"] = target
	match str(contract.get("type", "")):
		"deliveries_no_claims":
			result["current"] = state.completed_cases.size()
			result["complete"] = state.completed_cases.size() >= target and state.claims == 0
		"perfect":
			result["current"] = state.perfect_repairs
			result["complete"] = state.perfect_repairs >= target
		"cash":
			result["current"] = maxi(0, state.cash)
			result["complete"] = state.cash >= target
		"deliveries_victory":
			result["current"] = state.completed_cases.size()
			result["complete"] = state.completed_cases.size() >= target and state.victory
	return result


static func grade_for(state: RunState) -> String:
	if state == null:
		return "C"
	var score := state.cash
	score += state.completed_cases.size() * 20
	score += state.perfect_repairs * 30
	score += int(round(float(state.reputation) * 0.5))
	score -= state.claims * 40
	score -= state.expired_cases.size() * 25
	if state.victory:
		score += 60
	if contract_progress(state).get("complete", false):
		score += 40
	if score >= 450:
		return "S"
	if score >= 320:
		return "A"
	if score >= 200:
		return "B"
	return "C"


static func fame_for(state: RunState) -> int:
	if state == null:
		return 0
	var fame := 8 + state.week * 2
	fame += state.completed_cases.size() * 2
	fame += state.perfect_repairs * 3
	fame += state.fame_earned
	fame -= state.claims * 2
	fame -= state.expired_cases.size() * 2
	if state.victory:
		fame += 10
	var contract := contract_progress(state)
	if bool(contract.get("complete", false)):
		fame += int(contract.get("fame", 0))
	return maxi(0, fame)


static func has_unlock(meta: Dictionary, unlock: Dictionary) -> bool:
	var unlock_id := str(unlock.get("id", ""))
	if unlock_id == "":
		return false
	if str(unlock.get("kind", "")) == "tool":
		var tools: Array = meta.get("unlocked_tools", [])
		return tools.has(unlock_id)
	var upgrades: Array = meta.get("unlocked_upgrades", [])
	return upgrades.has(unlock_id)


static func next_unlock(meta: Dictionary) -> Dictionary:
	for unlock in GameData.UNLOCKS:
		if not has_unlock(meta, unlock):
			return (unlock as Dictionary).duplicate(true)
	return {}


static func unlock_progress(meta: Dictionary) -> Dictionary:
	var next := next_unlock(meta)
	var fame := maxi(0, int(meta.get("fame", 0)))
	if next.is_empty():
		return {
			"next": {},
			"fame": fame,
			"required": fame,
			"percent": 100.0,
			"complete": true,
		}
	var required := maxi(0, int(next.get("fame", 0)))
	var percent := 100.0
	if required > 0:
		percent = clampf(float(fame) / float(required) * 100.0, 0.0, 100.0)
	return {
		"next": next,
		"fame": fame,
		"required": required,
		"percent": percent,
		"complete": false,
	}


static func unlocks_for_fame(meta: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var fame := maxi(0, int(meta.get("fame", 0)))
	var runs_completed := maxi(0, int(meta.get("runs_completed", 0)))
	for unlock in GameData.UNLOCKS:
		if has_unlock(meta, unlock):
			continue
		if bool(unlock.get("requires_victory", false)) and runs_completed < 1:
			continue
		if fame >= int(unlock.get("fame", 0)):
			result.append((unlock as Dictionary).duplicate(true))
	return result


static func apply_run(meta: Dictionary, state: RunState) -> Dictionary:
	var result := {
		"fame_gained": 0,
		"grade": "C",
		"contract": {},
		"unlocked": [],
		"campaign_week": 1,
		"campaign_complete": false,
		"victory": false,
	}
	if state == null:
		return result
	var grade := grade_for(state)
	var fame_gained := fame_for(state)
	var contract := contract_progress(state)
	var was_victory := state.victory
	var runs_completed := maxi(0, int(meta.get("runs_completed", 0)))
	var runs_attempted := maxi(0, int(meta.get("runs_attempted", 0)))
	if was_victory:
		runs_completed += 1
	else:
		runs_attempted += 1
	meta["runs_completed"] = runs_completed
	meta["runs_attempted"] = runs_attempted
	meta["fame"] = maxi(0, int(meta.get("fame", 0))) + fame_gained
	meta["best_cash"] = maxi(int(meta.get("best_cash", 0)), state.cash)
	meta["last_result"] = "victory" if was_victory else "defeat"
	meta["last_grade"] = grade
	meta["last_fame"] = fame_gained
	var best_grade := str(meta.get("best_grade", "C"))
	if GRADE_ORDER.find(grade) > GRADE_ORDER.find(best_grade):
		best_grade = grade
	meta["best_grade"] = best_grade
	var week := maxi(1, int(meta.get("campaign_week", 1)))
	if was_victory:
		if week >= GameData.CAMPAIGN_WEEKS:
			meta["campaign_complete"] = true
		else:
			week += 1
	meta["campaign_week"] = clampi(week, 1, GameData.CAMPAIGN_WEEKS)
	if bool(contract.get("complete", false)):
		var done: Array = meta.get("contracts_done", [])
		if not done.has(contract.get("id", "")):
			done.append(contract.get("id", ""))
		meta["contracts_done"] = done
	# Banderas narrativas de clientes y edificio.
	var client_flags: Dictionary = meta.get("client_flags", {})
	var state_flags: Dictionary = state.flags
	for key in state_flags:
		var text := str(key)
		if text.begins_with("client_"):
			client_flags[text.trim_prefix("client_")] = state_flags[key]
	meta["client_flags"] = client_flags
	if state.flags.has("building_arc") or state.flags.has("building_contract"):
		var building: Dictionary = meta.get("building_flags", {})
		for key in ["building_arc", "building_contract"]:
			if state.flags.has(key):
				building[key] = true
		meta["building_flags"] = building
	# Desbloqueos por hitos de fama.
	var unlocked_names: Array[String] = []
	for unlock in unlocks_for_fame(meta):
		var unlock_id := str(unlock.get("id", ""))
		if str(unlock.get("kind", "")) == "tool":
			var tools: Array = meta.get("unlocked_tools", [])
			if not tools.has(unlock_id):
				tools.append(unlock_id)
			meta["unlocked_tools"] = tools
		else:
			var upgrades: Array = meta.get("unlocked_upgrades", [])
			if not upgrades.has(unlock_id):
				upgrades.append(unlock_id)
			meta["unlocked_upgrades"] = upgrades
		unlocked_names.append(str(unlock.get("name", unlock_id)))
	result["fame_gained"] = fame_gained
	result["grade"] = grade
	result["contract"] = contract
	result["unlocked"] = unlocked_names
	result["campaign_week"] = int(meta.get("campaign_week", 1))
	result["campaign_complete"] = bool(meta.get("campaign_complete", false))
	result["victory"] = was_victory
	meta["new_unlock"] = ", ".join(unlocked_names)
	return result
