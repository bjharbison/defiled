extends RefCounted
## Versioned checkpoint storage. The caller supplies the authored checkpoint registry.

const VERSION := 1
const MAX_SAFE := 9007199254740991
const MAX_COUNTER := 1000000
const MAX_EVENTS := 10000
const MAX_BYTES := 4194304
const FIELDS := ["version", "chapter_id", "checkpoint_id", "run_seed", "chrono_minutes", "noticed_count", "incidental_deaths", "scripted_deaths", "events", "completed"]
const EVENT_FIELDS := ["id", "kind", "minutes", "deaths"]

func _failure(message: String) -> Dictionary:
	return {"ok": false, "error": message, "data": {}}

func _integer(value: Variant, maximum: int) -> bool:
	if typeof(value) == TYPE_INT:
		return value >= 0 and value <= maximum
	if typeof(value) == TYPE_FLOAT:
		return is_finite(value) and value >= 0.0 and value <= float(maximum) and floor(value) == value
	return false

func _exact_fields(data: Dictionary, fields: Array) -> bool:
	if data.size() != fields.size():
		return false
	for key in fields:
		if not data.has(key):
			return false
	return true

func _id(value: Variant) -> bool:
	if typeof(value) != TYPE_STRING or value.is_empty() or value.length() > 96:
		return false
	for i in range(value.length()):
		var code: int = value.unicode_at(i)
		if not ((code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or code == 95 or code == 45):
			return false
	return true

func validate(data: Variant, allowed: Dictionary) -> Dictionary:
	if typeof(data) != TYPE_DICTIONARY or not _exact_fields(data, FIELDS):
		return _failure("Invalid checkpoint fields")
	if not _integer(data.version, MAX_SAFE) or int(data.version) != VERSION:
		return _failure("Unsupported checkpoint version")
	if not _integer(data.chapter_id, 3) or int(data.chapter_id) < 1:
		return _failure("Invalid chapter")
	var chapter := int(data.chapter_id)
	var ids: Variant = allowed.get(chapter, [])
	if not _id(data.checkpoint_id) or not (ids is Array or ids is PackedStringArray) or not ids.has(data.checkpoint_id):
		return _failure("Checkpoint is not an authored safe ID for this chapter")
	if not _integer(data.run_seed, MAX_SAFE):
		return _failure("Invalid run seed")
	for key in ["chrono_minutes", "noticed_count", "incidental_deaths", "scripted_deaths"]:
		if not _integer(data[key], MAX_COUNTER):
			return _failure("Invalid counter: " + key)
	if typeof(data.completed) != TYPE_BOOL or typeof(data.events) != TYPE_ARRAY or data.events.size() > MAX_EVENTS:
		return _failure("Invalid completion flag or ledger")
	var seen := {}
	var ledger: Array[Dictionary] = []
	var minutes := 0
	var noticed := 0
	var incidental := 0
	var scripted := 0
	for event in data.events:
		if typeof(event) != TYPE_DICTIONARY or not _exact_fields(event, EVENT_FIELDS):
			return _failure("Invalid event fields")
		if not _id(event.id) or seen.has(event.id):
			return _failure("Invalid or duplicate event ID")
		if typeof(event.kind) != TYPE_STRING or event.kind not in ["notice", "scripted"]:
			return _failure("Invalid event kind")
		if not _integer(event.minutes, MAX_COUNTER) or not _integer(event.deaths, MAX_COUNTER):
			return _failure("Invalid event counts")
		seen[event.id] = true
		minutes += int(event.minutes)
		if event.kind == "notice":
			noticed += 1
			incidental += int(event.deaths)
		else:
			scripted += int(event.deaths)
		ledger.append({"id": event.id, "kind": event.kind, "minutes": int(event.minutes), "deaths": int(event.deaths)})
	if minutes != int(data.chrono_minutes) or noticed != int(data.noticed_count) or incidental != int(data.incidental_deaths) or scripted != int(data.scripted_deaths):
		return _failure("Counters do not match event ledger")
	return {"ok": true, "error": "", "data": {"version": VERSION, "chapter_id": chapter, "checkpoint_id": data.checkpoint_id, "run_seed": int(data.run_seed), "chrono_minutes": minutes, "noticed_count": noticed, "incidental_deaths": incidental, "scripted_deaths": scripted, "events": ledger, "completed": data.completed}}

func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "Checkpoint unavailable", "value": null}
	if file.get_length() > MAX_BYTES:
		file.close()
		return {"ok": false, "error": "Checkpoint too large", "value": null}
	var raw := file.get_as_text()
	file.close()
	var parser := JSON.new()
	if parser.parse(raw) != OK:
		return {"ok": false, "error": "Malformed checkpoint JSON", "value": null}
	return {"ok": true, "error": "", "value": parser.data}

func load_checkpoint(path: String, allowed: Dictionary) -> Dictionary:
	var parsed := _read_json(path)
	if not parsed.ok:
		return _failure(parsed.error)
	return validate(parsed.value, allowed)

func _replace_file(source: String, destination: String) -> Error:
	return DirAccess.rename_absolute(source, destination)

func write_checkpoint(path: String, data: Dictionary, allowed: Dictionary) -> Error:
	var normalized := validate(data, allowed)
	if not normalized.ok:
		return ERR_INVALID_DATA
	if FileAccess.file_exists(path):
		var existing := _read_json(path)
		# Protect unknown versions even when other fields are not recognized.
		if existing.ok and existing.value is Dictionary and existing.value.has("version"):
			if not _integer(existing.value.version, MAX_SAFE) or int(existing.value.version) != VERSION:
				return ERR_UNAVAILABLE
	var target := ProjectSettings.globalize_path(path)
	var temporary := target + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	# full_precision prevents rounding an integer seed during JSON serialization.
	file.store_string(JSON.stringify(normalized.data, "", true, true))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(temporary)
		return write_error
	var roundtrip := load_checkpoint(temporary, allowed)
	if not roundtrip.ok or roundtrip.data != normalized.data:
		DirAccess.remove_absolute(temporary)
		return ERR_FILE_CORRUPT
	var result := _replace_file(temporary, target)
	if result != OK:
		DirAccess.remove_absolute(temporary)
	return result

func clear_checkpoint(path: String) -> Error:
	if not FileAccess.file_exists(path):
		return OK
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
