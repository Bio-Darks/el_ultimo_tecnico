class_name ClientPresence
extends RefCounted

## Lógica pura de tensión y expresión de los clientes.
## La paciencia baja y la presión del edificio empujan al cliente hacia
## estados cada vez más incómodos; solo algunos arquetipos llegan al horror.

const TENSE_AT := 0.35
const HORROR_MARGIN := 0.12
const BUILDING_PRESSURE := 0.35
const GHOST_PRESSURE := 0.18
const STAGES: Array[String] = ["calm", "tense", "uncanny", "horror"]


## Tensión de 0 (cliente tranquilo) a 1 (al borde del horror).
static func tension(patience: int, patience_max: int, building_pressure: float = 0.0) -> float:
	var missing := 0.0
	if patience_max > 0:
		missing = 1.0 - clampf(float(patience) / float(patience_max), 0.0, 1.0)
	return clampf(maxf(missing, clampf(building_pressure, 0.0, 1.0)), 0.0, 1.0)


## Umbral de tensión a partir del cual el arquetipo entra en territorio raro.
static func threshold_for(archetype: String) -> float:
	match archetype:
		"rival":
			return 0.58
		"dramatic":
			return 0.68
		"influencer":
			return 0.76
		_:
			return 0.84


static func stage(tension_value: float, archetype: String) -> String:
	var threshold := threshold_for(archetype)
	if tension_value >= minf(0.98, threshold + HORROR_MARGIN):
		return "horror"
	if tension_value >= threshold:
		return "uncanny"
	if tension_value >= TENSE_AT:
		return "tense"
	return "calm"


static func stage_index(stage_name: String) -> int:
	return STAGES.find(stage_name)


## Presión ambiental de los arcos del edificio.
static func building_pressure(flags: Dictionary) -> float:
	if flags.has("building_arc"):
		return BUILDING_PRESSURE
	if flags.has("ghost_arc"):
		return GHOST_PRESSURE
	return 0.0


## 0 en el umbral del arquetipo, 1 en horror pleno. Útil para mezclar animaciones.
static func horror_intensity(tension_value: float, archetype: String) -> float:
	var threshold := threshold_for(archetype)
	if tension_value <= threshold:
		return 0.0
	return clampf((tension_value - threshold) / maxf(0.001, 1.0 - threshold), 0.0, 1.0)
