extends Node

func _ready() -> void:
	var settings = get_node("/root/Settings")
	settings.settings_changed.connect(_settings_changed)
	_settings_changed(PackedStringArray())

func _settings_changed(_keys: PackedStringArray) -> void:
	var settings = get_node("/root/Settings")
	for pair in [["Master", "master"], ["Ambience", "music"], ["SFX", "sfx"], ["Idol", "sfx"], ["UI", "sfx"]]:
		var bus := AudioServer.get_bus_index(pair[0])
		if bus < 0:
			# M1-4 will author the actual bus routing and dynamic ducking.
			continue
		var level := float(settings.get_value(pair[1]))
		AudioServer.set_bus_mute(bus, level <= 0.0)
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(level, 0.0001)))
