extends Node
## Bounded players; user preferences and transient duck gain are independent.
const Assets = preload("res://assets/asset_table.gd")
const T = preload("res://core/tuning.gd")
const ROUTES := {&"ventilation": &"Ambience", &"pulse": &"Ambience", &"conduit_tick": &"Ambience", &"distant_clang": &"Ambience", &"idol_flute": &"Idol", &"restore_sting": &"SFX"}
var _players: Dictionary = {}
var _settings: Dictionary = {"master": 0.8, "music": 0.8, "sfx": 0.8}
var _pulse := 0.0
var _target_pulse := 0.0
var _duck := 1.0
var _idol := false
var _active := false
var _next_foley := 8.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in ["Ambience", "SFX", "Idol", "UI"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus)
			AudioServer.set_bus_send(index, &"Master")
	for id in ROUTES:
		var player := AudioStreamPlayer.new()
		player.bus = ROUTES[id]
		player.stream = Assets.make_audio(id)
		player.max_polyphony = 1
		add_child(player)
		_players[id] = player
	_players[&"ventilation"].volume_db = linear_to_db(0.6)
	var settings = get_node_or_null("/root/Settings")
	if settings != null:
		settings.settings_changed.connect(_settings_changed)
		apply_settings(settings.snapshot())
	reset_scene_audio()

func _settings_changed(_keys: PackedStringArray) -> void:
	var settings = get_node_or_null("/root/Settings")
	if settings != null:
		apply_settings(settings.snapshot())

func _safe_level(value: Variant, fallback: float) -> float:
	if typeof(value) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(float(value)):
		return fallback
	return clampf(float(value), 0.0, 1.0)

func apply_settings(snapshot: Dictionary) -> void:
	for key in _settings:
		_settings[key] = _safe_level(snapshot.get(key, _settings[key]), float(_settings[key]))
	_apply_mix()

func pulse_gain(pulse: float) -> float:
	return lerpf(T.AUDIO_PULSE_MIN, T.AUDIO_PULSE_MAX, clampf(pulse, 0.0, 1.0))

func _bus_gain(bus: StringName, gain: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_mute(index, gain <= 0.0)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(gain, 0.0001)))

func _apply_mix() -> void:
	_bus_gain(&"Master", float(_settings.master))
	_bus_gain(&"Ambience", float(_settings.music) * _duck)
	_bus_gain(&"SFX", float(_settings.sfx))
	_bus_gain(&"Idol", float(_settings.sfx))
	_bus_gain(&"UI", float(_settings.sfx))
	if _players.has(&"pulse"):
		_players[&"pulse"].volume_db = linear_to_db(pulse_gain(_pulse))

func set_zone(pulse: float) -> void:
	_target_pulse = clampf(pulse, 0.0, 1.0) if is_finite(pulse) else 0.0
	if not _active and _players.has(&"ventilation"):
		_active = true
		for id in [&"ventilation", &"pulse"]:
			_players[id].play()

func begin_idol_event() -> void:
	if _idol:
		return
	_idol = true
	for id in [&"conduit_tick", &"distant_clang", &"restore_sting"]:
		if _players.has(id):
			_players[id].stop()

func end_idol_event() -> void:
	if not _idol:
		return
	_idol = false
	if _players.has(&"idol_flute"):
		_players[&"idol_flute"].stop()

func play_cue(id: StringName) -> bool:
	if not _players.has(id):
		return false
	if _idol and id in [&"conduit_tick", &"distant_clang"]:
		return false
	_players[id].play()
	return true

func advance_mix(delta: float) -> void:
	_pulse = move_toward(_pulse, _target_pulse, maxf(delta, 0.0) / T.AUDIO_ZONE_SECONDS)
	var duration := T.AUDIO_DUCK_SECONDS if _idol else T.AUDIO_RESTORE_SECONDS
	_duck = move_toward(_duck, 0.0 if _idol else 1.0, maxf(delta, 0.0) / duration)
	_apply_mix()

func _process(delta: float) -> void:
	advance_mix(delta)
	var paused := get_tree().paused and not _idol
	for id in [&"ventilation", &"pulse", &"conduit_tick", &"distant_clang"]:
		if _players.has(id):
			_players[id].stream_paused = paused
	if not _active or _idol or paused:
		return
	_next_foley -= delta
	if _next_foley <= 0.0:
		play_cue(&"conduit_tick" if _rng.randf() < 0.7 else &"distant_clang")
		_next_foley = _rng.randf_range(7.0, 15.0)

func reset_scene_audio() -> void:
	for player in _players.values():
		player.stop()
		player.stream_paused = false
	_active = false
	_idol = false
	_duck = 1.0
	_pulse = 0.0
	_target_pulse = 0.0
	_next_foley = 8.0
	_rng.seed = 42057
	_apply_mix()
