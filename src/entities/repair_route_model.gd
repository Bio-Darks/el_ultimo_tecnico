class_name RepairRouteModel
extends RefCounted

## Una ruta concreta de reparación. La decisión ocurre antes de la destreza:
## coste, tiempo, riesgo y precisión distintos para la misma avería.

var id: String
var name: String
var description: String
var cost: int
var time: int
var difficulty: float
var risk: float
var precision: float
var requires_upgrade: String
var minigame: String


func _init(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	name = str(data.get("name", ""))
	description = str(data.get("description", ""))
	cost = maxi(0, int(data.get("cost", 0)))
	time = maxi(0, int(data.get("time", 0)))
	difficulty = float(data.get("difficulty", 0.0))
	risk = clampf(float(data.get("risk", 0.0)), 0.0, 0.9)
	precision = clampf(float(data.get("precision", 0.0)), -0.25, 0.25)
	requires_upgrade = str(data.get("requires_upgrade", ""))
	minigame = str(data.get("minigame", ""))
