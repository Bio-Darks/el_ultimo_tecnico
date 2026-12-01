class_name Patience
extends RefCounted

## Paciencia de cliente: se gasta por acción, no en tiempo real. Los arquetipos
## modifican el desgaste y el jugador puede calmarlos una vez por encargo.


static func initial(client: ClientModel, case_model: CaseModel) -> int:
	var value := GameData.PATIENCE_DEFAULT
	if client != null:
		value = client.patience
	if case_model != null and case_model.patience > 0:
		value = mini(value, case_model.patience)
	return maxi(1, value)


static func multiplier(archetype: String) -> float:
	return float(GameData.PATIENCE_ARCHETYPE_MULT.get(archetype, 1.0))


static func drain(action: String, archetype: String) -> int:
	var base := int(GameData.PATIENCE_DRAIN.get(action, 0))
	if base <= 0:
		return 0
	return maxi(0, int(round(float(base) * multiplier(archetype))))


static func ratio(value: int, maximum: int) -> float:
	if maximum <= 0:
		return 0.0
	return clampf(float(value) / float(maximum), 0.0, 1.0)


static func mood(value: int, maximum: int) -> String:
	var current := ratio(value, maximum)
	if current <= 0.0:
		return "SE HA CANSADO"
	if current <= 0.25:
		return "AL LIMITE"
	if current <= 0.5:
		return "IMPACIENTE"
	if current <= 0.75:
		return "ESPERANDO"
	return "TRANQUILO"


static func is_warning(value: int, maximum: int) -> bool:
	return ratio(value, maximum) <= 0.25


static func is_lost(value: int) -> bool:
	return value <= 0
