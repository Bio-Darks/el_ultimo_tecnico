class_name SaveService
extends RefCounted

const RUN_PATH := "user://run.json"
const META_PATH := "user://meta.json"

const DEFAULT_META := {
	"unlocked_tools": [],
	"unlocked_upgrades": [],
	"runs_completed": 0,
	"runs_attempted": 0,
	"best_cash": 0,
	"last_result": "",
	"new_unlock": "",
	"fame": 0,
	"campaign_week": 1,
	"campaign_complete": false,
	"contracts_done": [],
	"best_grade": "C",
	"last_grade": "C",
	"last_fame": 0,
	"client_flags": {},
	"building_flags": {},
}


func has_run() -> bool:
	return FileAccess.file_exists(RUN_PATH)


func save_run(state: RunState) -> bool:
	if state == null:
		return false
	var payload := {
		"schema_version": GameData.SCHEMA_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"run": state.to_dict(),
	}
	return _write_json(RUN_PATH, payload)


func load_run() -> RunState:
	var payload := _read_json(RUN_PATH)
	if payload.is_empty():
		return null
	var version := int(payload.get("schema_version", 0))
	if version < 1 or version > GameData.SCHEMA_VERSION:
		push_warning("Guardado con una versión incompatible; no se carga.")
		return null
	return RunState.from_dict(payload.get("run", {}))


func delete_run() -> void:
	var dir := DirAccess.open("user://")
	if dir != null and dir.file_exists("run.json"):
		dir.remove("run.json")


func load_meta() -> Dictionary:
	var data := _read_json(META_PATH)
	if data.is_empty():
		return DEFAULT_META.duplicate(true)
	for key in DEFAULT_META:
		if not data.has(key):
			data[key] = DEFAULT_META[key]
	if not (data.get("unlocked_tools", []) is Array):
		data["unlocked_tools"] = []
	var tools: Array[String] = []
	for tool_id in data["unlocked_tools"]:
		tools.append(str(tool_id))
	data["unlocked_tools"] = tools
	if not (data.get("unlocked_upgrades", []) is Array):
		data["unlocked_upgrades"] = []
	var upgrades: Array[String] = []
	for upgrade_id in data["unlocked_upgrades"]:
		upgrades.append(str(upgrade_id))
	data["unlocked_upgrades"] = upgrades
	if not (data.get("contracts_done", []) is Array):
		data["contracts_done"] = []
	if not (data.get("client_flags", {}) is Dictionary):
		data["client_flags"] = {}
	if not (data.get("building_flags", {}) is Dictionary):
		data["building_flags"] = {}
	data["fame"] = maxi(0, int(data.get("fame", 0)))
	data["campaign_week"] = clampi(int(data.get("campaign_week", 1)), 1, GameData.CAMPAIGN_WEEKS)
	data["campaign_complete"] = bool(data.get("campaign_complete", false))
	data["last_fame"] = int(data.get("last_fame", 0))
	return data


func save_meta(meta: Dictionary) -> bool:
	return _write_json(META_PATH, meta)


func _write_json(path: String, data: Dictionary) -> bool:
	var tmp_path := path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudo abrir el archivo temporal de guardado: %s" % tmp_path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	var dir := DirAccess.open(path.get_base_dir())
	if dir == null:
		push_error("No se pudo abrir el directorio de guardado: %s" % path.get_base_dir())
		return false
	var file_name := path.get_file()
	var tmp_name := tmp_path.get_file()
	if dir.file_exists(file_name):
		dir.remove(file_name)
	var error := dir.rename(tmp_name, file_name)
	if error != OK:
		push_error("No se pudo renombrar el guardado temporal: %s" % error_string(error))
		return false
	return true


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("No se pudo leer el guardado: %s" % path)
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("El guardado no es un objeto JSON válido: %s" % path)
		return {}
	return parsed
