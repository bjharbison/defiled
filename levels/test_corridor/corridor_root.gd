extends Node3D

const Selector = preload("res://world/zone_selector.gd")
const Assets = preload("res://assets/asset_table.gd")
const Haptics = preload("res://audio/pulse_haptics.gd")
const Lighting = preload("res://world/corridor_lighting.gd")
signal corridor_completed()
signal zone_changed(zone: Dictionary)

@export var capture_view: StringName = &""
@onready var player = $Player
var _selector = Selector.new()
var _zone: Dictionary = {}
var _door_open := false
var _completed := false
var _geometry: Node3D
var _audio: Node
var _haptics: Node
var _lighting

func _ready() -> void:
	var geometry_scene: PackedScene = Assets.RESOURCES[&"lower_ring_greybox"]
	_geometry = geometry_scene.instantiate()
	add_child(_geometry)
	_geometry.get_node("HabPanel").activated.connect(_open_door)
	_lighting = Lighting.new()
	add_child(_lighting)
	var settings = get_node_or_null("/root/Settings")
	if settings != null:
		_lighting.apply_settings(settings.snapshot())
		player.apply_settings(settings.snapshot())
		settings.settings_changed.connect(_settings_changed)
	player.set_zone(_selector.select([]))
	if capture_view != &"":
		player.set_physics_process(false)
		set_physics_process(false)
		var marker: Marker3D = $Views.get_node(NodePath(capture_view))
		var camera := Camera3D.new()
		add_child(camera)
		camera.global_transform = marker.global_transform
		camera.current = true
	else:
		_audio = get_node_or_null("/root/Audio")
		_haptics = Haptics.new()
		add_child(_haptics)
		if settings != null:
			_haptics.enabled = bool(settings.get_value(&"vibration"))
		zone_changed.connect(_zone_audio)
		if get_tree().current_scene == self and DisplayServer.get_name() != "headless":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _exit_tree() -> void:
	if is_instance_valid(_audio):
		_audio.reset_scene_audio()
	if get_tree().current_scene == self and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().current_scene == self and event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED

func _settings_changed(_keys: PackedStringArray) -> void:
	var settings = get_node_or_null("/root/Settings")
	if settings != null:
		player.apply_settings(settings.snapshot())
		_lighting.apply_settings(settings.snapshot())
		if is_instance_valid(_haptics):
			_haptics.enabled = bool(settings.get_value(&"vibration"))
			if not _haptics.enabled:
				_haptics.cancel()

func _zone_audio(zone: Dictionary) -> void:
	var pulse := float(zone.get("pulse_strength", 0.0))
	if is_instance_valid(_audio):
		_audio.set_zone(pulse)
	if is_instance_valid(_haptics):
		_haptics.pulse = pulse

func get_route_markers() -> Dictionary:
	var result := {}
	for marker in $Route.get_children():
		result[StringName(marker.name)] = marker.global_transform
	return result

func get_spawn_transform() -> Transform3D:
	return $Route/spawn.global_transform

func current_zone() -> Dictionary:
	return _zone.duplicate(true)

func is_door_open() -> bool:
	return _door_open

func _physics_process(_delta: float) -> void:
	var overlaps := []
	for zone in $Zones.get_children():
		if zone.overlaps_body(player):
			overlaps.append(zone)
	var selected: Dictionary = _selector.select(overlaps)
	if selected != _zone:
		_zone = selected
		player.set_zone(_zone)
		zone_changed.emit(current_zone())
	if _door_open and not _completed and player.position.z < -33.7:
		_completed = true
		corridor_completed.emit()

func _open_door(_actor: Node) -> void:
	if _door_open:
		return
	_set_door(true)

func _set_door(open: bool) -> void:
	_door_open = open
	_geometry.get_node("HabDoor/CollisionShape3D").set_deferred("disabled", open)
	_geometry.get_node("HabDoor/MeshInstance3D").visible = not open
	_geometry.get_node("HabPanel").enabled = not open
	_geometry.get_node("HabPanel/ClosedIndicator").visible = not open
	_geometry.get_node("HabPanel/OpenIndicator").visible = open

func reset_fixture() -> void:
	if is_instance_valid(_audio):
		_audio.reset_scene_audio()
	if is_instance_valid(_haptics):
		_haptics.cancel()
	_set_door(false)
	_completed = false
	player.reset_to(get_spawn_transform())
	_zone = _selector.select([])
	player.set_zone(_zone)
	zone_changed.emit(current_zone())
