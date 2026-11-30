class_name Economy
extends RefCounted


static func part_cost(part: PartModel, state: RunState) -> int:
	if part == null:
		return 0
	var discount := 0.0
	if int(state.flags.get("part_discount_day", -1)) == state.day:
		discount = float(state.flags.get("part_discount", 0.0))
	return maxi(1, int(round(part.cost * (1.0 - discount))))


static func case_profit(case_model: CaseModel, part: PartModel, state: RunState) -> int:
	if case_model == null:
		return 0
	return case_model.budget - part_cost(part, state)


static func daily_expenses() -> int:
	return GameData.DAILY_EXPENSES


static func rent() -> int:
	return GameData.RENT


static func can_afford(state: RunState, amount: int) -> bool:
	return state.cash >= amount


static func can_pay_rent(state: RunState) -> bool:
	return state.cash >= GameData.RENT


static func is_bankrupt(state: RunState) -> bool:
	return state.cash < 0
