class_name ComplicationModel
extends RefCounted

## Causa secundaria oculta. Se telegrafía con una pista y añade tiempo,
## dificultad y riesgo a la reparación.

var id: String
var name: String
var hint: String
var text: String
var extra_time: int
var difficulty: float
var risk: float


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	name = str(data.get("name", ""))
	hint = str(data.get("hint", ""))
	text = str(data.get("text", ""))
	extra_time = maxi(0, int(data.get("extra_time", 0)))
	difficulty = float(data.get("difficulty", 0.0))
	risk = clampf(float(data.get("risk", 0.0)), 0.0, 0.9)
