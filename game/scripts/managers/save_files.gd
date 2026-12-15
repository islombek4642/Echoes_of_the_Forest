class_name SaveFiles
extends RefCounted

const DEFAULT_PATH := "user://save.json"


static func write_save(data: Dictionary, path: String = DEFAULT_PATH) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Cannot open save file for write: " + path)
		return
	file.store_string(JSON.stringify(data, "  "))
	file.close()


static func read_save(path: String = DEFAULT_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "data": {}, "error": "Saqlash fayli topilmadi"}
	var raw := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	if json.parse(raw) != OK:
		_backup_corrupt(path, raw)
		return {"ok": false, "data": {}, "error": "Saqlash fayli buzuq"}
	var parsed: Variant = json.data
	var check: Dictionary = SaveRules.validate(parsed)
	if not check.get("ok", false):
		_backup_corrupt(path, raw)
		return {"ok": false, "data": {}, "error": str(check.get("error", "Noto‘g‘ri saqlash fayli"))}
	return {"ok": true, "data": parsed, "error": ""}


static func _backup_corrupt(path: String, raw: String) -> void:
	var bak := FileAccess.open(path + ".bak", FileAccess.WRITE)
	if bak != null:
		bak.store_string(raw)
		bak.close()
