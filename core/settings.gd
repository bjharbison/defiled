extends Node

signal settings_changed(keys: PackedStringArray)
const DEFAULTS = {
	"quality": "deck", "sensitivity": 1.0, "invert_y": false,
	"subtitle_size": 24, "master": 0.8, "music": 0.8, "sfx": 0.8,
	"reduce_motion": false, "flash_mode": "none", "hold_toggle": false, "vibration": true
}
const PATH = "user://settings.cfg"
var _values: Dictionary = DEFAULTS.duplicate(true)

func _ready() -> void:
	load_from(PATH)

func snapshot() -> Dictionary:
	return _values.duplicate(true)

func get_value(key: StringName) -> Variant:
	return _values.get(String(key))

func _validated(key: String, value: Variant) -> Variant:
	match key:
		"quality":
			return value if typeof(value) == TYPE_STRING and value in ["deck", "pc"] else null
		"flash_mode":
			return value if typeof(value) == TYPE_STRING and value in ["none", "normal"] else null
		"invert_y", "reduce_motion", "hold_toggle", "vibration":
			return value if typeof(value) == TYPE_BOOL else null
		"subtitle_size":
			return clampi(value, 22, 36) if typeof(value) == TYPE_INT else null
		"sensitivity", "master", "music", "sfx":
			if typeof(value) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(float(value)):
				return null
			return clampf(float(value), 0.2, 3.0) if key == "sensitivity" else clampf(float(value), 0.0, 1.0)
	return null

func _replace(next: Dictionary) -> void:
	var changed := PackedStringArray()
	for key in DEFAULTS:
		if _values[key] != next[key]:
			changed.append(key)
	_values = next
	if not changed.is_empty():
		settings_changed.emit(changed)

func set_value(key: StringName, value: Variant) -> bool:
	var name_string := String(key)
	var valid: Variant = _validated(name_string, value)
	if valid == null:
		return false
	var next := snapshot()
	next[name_string] = valid
	_replace(next)
	return true

func reset_defaults() -> void:
	_replace(DEFAULTS.duplicate(true))

func load_from(path: String) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		reset_defaults()
		return false
	if cfg.get_value("settings", "schema", 1) != 1:
		reset_defaults()
		push_warning("Unsupported settings schema; using safe defaults.")
		return false
	var next: Dictionary = DEFAULTS.duplicate(true)
	for key in DEFAULTS:
		var valid: Variant = _validated(key, cfg.get_value("settings", key, DEFAULTS[key]))
		if valid != null:
			next[key] = valid
	_replace(next)
	return true

func save_to(path: String) -> Error:
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(path):
		var old := ConfigFile.new()
		if old.load(path) == OK and old.get_value("settings", "schema", 1) != 1:
			return ERR_UNAVAILABLE
	cfg.set_value("settings", "schema", 1)
	for key in DEFAULTS:
		cfg.set_value("settings", key, _values[key])
	var temporary := path + ".tmp"
	var err := cfg.save(temporary)
	if err != OK:
		return err
	var verify := ConfigFile.new()
	err = verify.load(temporary)
	if err == OK:
		err = DirAccess.rename_absolute(temporary, path)
	if err != OK:
		DirAccess.remove_absolute(temporary)
	return err
