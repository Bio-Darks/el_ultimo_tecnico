class_name RunState
extends RefCounted

var day: int = 1
var time_minutes: int = GameData.DAY_START_MINUTES
var cash: int = GameData.START_CASH
var reputation: int = GameData.START_REPUTATION
var case_deck: Array[String] = []
var queue: Array[String] = []
var completed_cases: Array[String] = []
var expired_cases: Array[String] = []
var active_case: Dictionary = {}
var owned_tools: Array[String] = []
var event_history: Array[String] = []
var flags: Dictionary = {}
var rng_seed: int = 0
var rng_state: int = 0
var run_over: bool = false
var victory: bool = false
var day_closed: bool = false
var pending_event_id: String = ""
var end_reason: String = ""
var streak: int = 0
var perfect_repairs: int = 0
var tips_earned: int = 0
var last_review: Dictionary = {}
var day_stats: Dictionary = {"delivered": 0, "perfect": 0, "tips": 0, "best_score": 0.0}


func start(seed: int, unlocked_tools: Array[String], case_ids: Array[String]) -> void:
	day = 1
	time_minutes = GameData.DAY_START_MINUTES
	cash = GameData.START_CASH
	reputation = GameData.START_REPUTATION
	owned_tools = unlocked_tools.duplicate()
	rng_seed = seed
	rng_state = seed
	case_deck = CaseSelector.shuffle_deck(case_ids, seed)
	queue.clear()
	completed_cases.clear()
	expired_cases.clear()
	active_case = {}
	event_history.clear()
	flags.clear()
	run_over = false
	victory = false
	day_closed = false
	pending_event_id = ""
	end_reason = ""
	streak = 0
	perfect_repairs = 0
	tips_earned = 0
	last_review = {}
	day_stats = {"delivered": 0, "perfect": 0, "tips": 0, "best_score": 0.0}
	draw_day_queue()


func draw_day_queue() -> void:
	var index := clampi(day - 1, 0, GameData.CASES_PER_DAY.size() - 1)
	var count := int(GameData.CASES_PER_DAY[index])
	queue.clear()
	for _i in count:
		if case_deck.is_empty():
			break
		queue.append(case_deck.pop_front())


func advance_day() -> void:
	day += 1
	time_minutes = GameData.DAY_START_MINUTES + int(flags.get("next_day_time_penalty", 0))
	flags.erase("next_day_time_penalty")
	day_closed = false
	pending_event_id = ""
	day_stats = {"delivered": 0, "perfect": 0, "tips": 0, "best_score": 0.0}
	draw_day_queue()


func formatted_time() -> String:
	var minutes := clampi(time_minutes, 0, 24 * 60 - 1)
	var hours := int(minutes / 60)
	var mins := minutes % 60
	return "%02d:%02d" % [hours, mins]


func is_open() -> bool:
	return time_minutes < GameData.DAY_CLOSE_MINUTES


func overtime_minutes() -> int:
	return maxi(0, time_minutes - GameData.DAY_CLOSE_MINUTES)


func advance_time(minutes: int) -> void:
	time_minutes += maxi(0, minutes)


func add_cash(amount: int) -> void:
	cash += amount


func add_reputation(amount: int) -> void:
	reputation = clampi(reputation + amount, 0, 100)


func can_afford(amount: int) -> bool:
	return cash >= amount


func has_active_case() -> bool:
	return not active_case.is_empty()


func active_case_id() -> String:
	return str(active_case.get("case_id", ""))


func start_case(case_id: String) -> void:
	var tested: Array[String] = []
	var clues: Array[String] = []
	active_case = {
		"case_id": case_id,
		"tested": tested,
		"clues": clues,
		"test_results": [],
		"diagnosis": "",
		"diagnosis_correct": false,
		"wrong_attempts": 0,
		"part_quality": "",
		"part_cost_paid": 0,
		"part_name": "",
		"part_reliability": 0.0,
		"repair_score": -1.0,
		"repair_done": false,
		"repair_failed": false,
		"repair_result": {},
	}


func has_test(test_id: String) -> bool:
	for tested in active_case.get("tested", []):
		if str(tested) == test_id:
			return true
	return false


func add_test(test_id: String, clue: String, readings: Array = []) -> void:
	var tested: Array = active_case.get("tested", [])
	tested.append(test_id)
	active_case["tested"] = tested
	var clues: Array = active_case.get("clues", [])
	clues.append(clue)
	active_case["clues"] = clues
	var results: Array = active_case.get("test_results", [])
	(
		results
		. append(
			{
				"test_id": test_id,
				"summary": clue,
				"readings": readings.duplicate(true),
			}
		)
	)
	active_case["test_results"] = results


func tested_tests() -> Array[String]:
	return _to_string_array(active_case.get("tested", []))


func clues() -> Array[String]:
	return _to_string_array(active_case.get("clues", []))


func test_results() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in active_case.get("test_results", []):
		if item is Dictionary:
			result.append((item as Dictionary).duplicate(true))
	return result


func set_diagnosis(fault_id: String, correct: bool) -> void:
	active_case["diagnosis"] = fault_id
	active_case["diagnosis_correct"] = correct
	if not correct:
		active_case["wrong_attempts"] = int(active_case.get("wrong_attempts", 0)) + 1


func set_part(quality: String, cost_paid: int, part_name: String, reliability: float) -> void:
	active_case["part_quality"] = quality
	active_case["part_cost_paid"] = cost_paid
	active_case["part_name"] = part_name
	active_case["part_reliability"] = reliability


func set_repair_result(score: float, result: Dictionary) -> void:
	active_case["repair_score"] = score
	active_case["repair_result"] = result
	active_case["repair_done"] = bool(result.get("success", false))
	active_case["repair_failed"] = not bool(result.get("success", false))
	if not bool(result.get("success", false)):
		active_case["part_quality"] = ""
		active_case["part_cost_paid"] = 0
		active_case["part_name"] = ""
		active_case["part_reliability"] = 0.0


func clear_active_case() -> void:
	active_case = {}


func record_delivery(tip: int, perfect: bool, score: float, count_streak := true) -> void:
	if count_streak:
		streak += 1
	else:
		streak = 0
	if perfect:
		perfect_repairs += 1
	tips_earned += maxi(0, tip)
	day_stats["delivered"] = int(day_stats.get("delivered", 0)) + 1
	day_stats["tips"] = int(day_stats.get("tips", 0)) + maxi(0, tip)
	if perfect:
		day_stats["perfect"] = int(day_stats.get("perfect", 0)) + 1
	if score > float(day_stats.get("best_score", 0.0)):
		day_stats["best_score"] = score


func complete_active_case() -> void:
	var case_id := active_case_id()
	if case_id != "":
		completed_cases.append(case_id)
		queue.erase(case_id)
	active_case = {}


func expire_active_case() -> void:
	var case_id := active_case_id()
	if case_id != "":
		expired_cases.append(case_id)
		queue.erase(case_id)
	active_case = {}


func to_dict() -> Dictionary:
	return {
		"schema_version": GameData.SCHEMA_VERSION,
		"day": day,
		"time_minutes": time_minutes,
		"cash": cash,
		"reputation": reputation,
		"case_deck": case_deck.duplicate(),
		"queue": queue.duplicate(),
		"completed_cases": completed_cases.duplicate(),
		"expired_cases": expired_cases.duplicate(),
		"active_case": active_case.duplicate(true),
		"owned_tools": owned_tools.duplicate(),
		"event_history": event_history.duplicate(),
		"flags": flags.duplicate(true),
		"rng_seed": rng_seed,
		"rng_state": rng_state,
		"run_over": run_over,
		"victory": victory,
		"day_closed": day_closed,
		"pending_event_id": pending_event_id,
		"end_reason": end_reason,
		"streak": streak,
		"perfect_repairs": perfect_repairs,
		"tips_earned": tips_earned,
		"last_review": last_review.duplicate(true),
		"day_stats": day_stats.duplicate(true),
	}


static func from_dict(data: Dictionary) -> RunState:
	if data.is_empty():
		return null
	var version := int(data.get("schema_version", 0))
	if version < 1 or version > GameData.SCHEMA_VERSION:
		return null
	var state := RunState.new()
	state.day = maxi(1, int(data.get("day", 1)))
	state.time_minutes = maxi(0, int(data.get("time_minutes", GameData.DAY_START_MINUTES)))
	state.cash = int(data.get("cash", GameData.START_CASH))
	state.reputation = clampi(int(data.get("reputation", GameData.START_REPUTATION)), 0, 100)
	state.case_deck = _to_string_array(data.get("case_deck", []))
	state.queue = _to_string_array(data.get("queue", []))
	state.completed_cases = _to_string_array(data.get("completed_cases", []))
	state.expired_cases = _to_string_array(data.get("expired_cases", []))
	state.owned_tools = _to_string_array(data.get("owned_tools", []))
	state.event_history = _to_string_array(data.get("event_history", []))
	state.flags = (data.get("flags", {}) as Dictionary).duplicate(true)
	state.rng_seed = int(data.get("rng_seed", 0))
	state.rng_state = int(data.get("rng_state", 0))
	state.run_over = bool(data.get("run_over", false))
	state.victory = bool(data.get("victory", false))
	state.day_closed = bool(data.get("day_closed", false))
	state.pending_event_id = str(data.get("pending_event_id", ""))
	state.end_reason = str(data.get("end_reason", ""))
	state.streak = maxi(0, int(data.get("streak", 0)))
	state.perfect_repairs = maxi(0, int(data.get("perfect_repairs", 0)))
	state.tips_earned = maxi(0, int(data.get("tips_earned", 0)))
	state.last_review = _normalize_review(data.get("last_review", {}))
	state.day_stats = _normalize_day_stats(data.get("day_stats", {}))
	state.active_case = _normalize_active_case(data.get("active_case", {}))
	return state


static func _normalize_day_stats(value: Variant) -> Dictionary:
	var stats := {"delivered": 0, "perfect": 0, "tips": 0, "best_score": 0.0}
	if value is Dictionary:
		var data: Dictionary = value
		stats["delivered"] = maxi(0, int(data.get("delivered", 0)))
		stats["perfect"] = maxi(0, int(data.get("perfect", 0)))
		stats["tips"] = maxi(0, int(data.get("tips", 0)))
		stats["best_score"] = maxf(0.0, float(data.get("best_score", 0.0)))
	return stats


static func _normalize_review(value: Variant) -> Dictionary:
	if not value is Dictionary:
		return {}
	var data: Dictionary = (value as Dictionary).duplicate(true)
	if data.is_empty():
		return {}
	return {
		"day": maxi(1, int(data.get("day", 1))),
		"case_id": str(data.get("case_id", "")),
		"client_name": str(data.get("client_name", "Cliente")),
		"stars": clampi(int(data.get("stars", 3)), 1, 5),
		"quote": str(data.get("quote", "")),
		"tip": maxi(0, int(data.get("tip", 0))),
		"claim": bool(data.get("claim", false)),
		"perfect": bool(data.get("perfect", false)),
		"quality": str(data.get("quality", "")),
		"reliability": float(data.get("reliability", 0.0)),
		"payment": maxi(0, int(data.get("payment", 0))),
		"reputation_delta": int(data.get("reputation_delta", 0)),
		"reputation_total": int(data.get("reputation_total", 0)),
		"cash_total": maxi(0, int(data.get("cash_total", 0))),
	}


static func _normalize_active_case(value: Variant) -> Dictionary:
	if not value is Dictionary:
		return {}
	var active: Dictionary = (value as Dictionary).duplicate(true)
	if active.is_empty():
		return active
	active["case_id"] = str(active.get("case_id", ""))
	active["tested"] = _to_string_array(active.get("tested", []))
	active["clues"] = _to_string_array(active.get("clues", []))
	active["test_results"] = _normalize_test_results(active.get("test_results", []))
	active["diagnosis"] = str(active.get("diagnosis", ""))
	active["diagnosis_correct"] = bool(active.get("diagnosis_correct", false))
	active["wrong_attempts"] = int(active.get("wrong_attempts", 0))
	active["part_quality"] = str(active.get("part_quality", ""))
	active["part_cost_paid"] = int(active.get("part_cost_paid", 0))
	active["part_name"] = str(active.get("part_name", ""))
	active["part_reliability"] = float(active.get("part_reliability", 0.0))
	active["repair_score"] = float(active.get("repair_score", -1.0))
	active["repair_done"] = bool(active.get("repair_done", false))
	active["repair_failed"] = bool(active.get("repair_failed", false))
	if not active.get("repair_result", {}) is Dictionary:
		active["repair_result"] = {}
	return active


static func _normalize_test_results(value: Variant) -> Array:
	var results: Array = []
	if value is Array:
		for item in value:
			if not item is Dictionary:
				continue
			var data: Dictionary = item
			var readings: Array = []
			if data.get("readings", []) is Array:
				readings = (data["readings"] as Array).duplicate(true)
			(
				results
				. append(
					{
						"test_id": str(data.get("test_id", "")),
						"summary": str(data.get("summary", "")),
						"readings": readings,
					}
				)
			)
	return results


static func _to_string_array(value: Variant) -> Array[String]:
	var result: Array[String] = []
	if value is Array:
		for item in value:
			result.append(str(item))
	return result
