extends Node3D

const Selector = preload("res://world/zone_selector.gd")
const Assets = preload("res://assets/asset_table.gd")
const Haptics = preload("res://audio/pulse_haptics.gd")
const Lighting = preload("res://world/corridor_lighting.gd")
const HUD = preload("res://ui/corridor_hud.tscn")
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
var _hud: CanvasLayer
var _panel_target := false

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
		_hud = HUD.instantiate()
		add_child(_hud)
		var prompts = _hud.get_node("Safe/Stack/Prompts")
		prompts.bind_input(player.input_adapter())
		player.input_adapter_changed.connect(prompts.bind_input)
		player.interaction_target_changed.connect(_interaction_hint)
		player.hold_progress_changed.connect(prompts.set_hold_progress)
		if settings != null:
			_apply_hud_settings(settings.snapshot())
		_audio = get_node_or_null("/root/Audio")
		_haptics = Haptics.new()
		add_child(_haptics)
		if settings != null:
			_haptics.enabled = bool(settings.get_value(&"vibration"))
		zone_changed.connect(_zone_audio)
		if get_tree().current_scene == self and DisplayServer.get_name() != "headless":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

		call_deferred("_check_playable_entry")

func _check_playable_entry() -> void:
	# Fixtures and the development bot are deliberately not production launches.
	if get_tree().current_scene != self:
		return
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_inside_tree() or get_tree().current_scene != self:
		return
	var markers := get_route_markers()
	var valid := is_instance_valid(player) and is_instance_valid(_hud)
	if valid:
		valid = player.is_physics_processing() and player.camera.is_current() and player.global_position.distance_to(get_spawn_transform().origin) <= 0.5
	for marker in [&"spawn", &"stair_top", &"stair_bottom", &"service_entry", &"service_exit", &"hab_panel_approach", &"hab_exit"]:
		valid = valid and markers.has(marker)
	if not valid:
		printerr("CP1 FAILED: invalid playable scene, player, camera, HUD or route")
		get_tree().quit(1)
		return
	print("CP1 READY test_corridor")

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
		_apply_hud_settings(settings.snapshot())
		if is_instance_valid(_haptics):
			_haptics.enabled = bool(settings.get_value(&"vibration"))
			if not _haptics.enabled:
				_haptics.cancel()

func _apply_hud_settings(snapshot: Dictionary) -> void:
	if is_instance_valid(_hud):
		_hud.get_node("Safe/Stack/Subtitles").apply_settings(snapshot)
		_hud.get_node("Safe/Stack/Prompts").apply_settings(snapshot)

func _interaction_hint(target: Node, mode: StringName) -> void:
	if not is_instance_valid(_hud):
		return
	_panel_target = is_instance_valid(target) and target == _geometry.get_node("HabPanel") and mode == &"tap"
	var prompts = _hud.get_node("Safe/Stack/Prompts")
	if _panel_target:
		prompts.show_action(&"interact", "Open hab door")
	else:
		prompts.clear()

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
	if is_instance_valid(_hud) and not _panel_target:
		var prompts = _hud.get_node("Safe/Stack/Prompts")
		if not player.movement_locked() and player.position.z < -20.0 and player.position.z > -28.5:
			prompts.show_action(&"crouch", "Toggle crouch for the low passage")
		else:
			prompts.clear()
	if _door_open and not _completed and player.position.z < -33.7:
		_completed = true
		corridor_completed.emit()
		if get_tree().current_scene == self and is_instance_valid(_hud):
			_hud.get_node("Safe/Stack/Subtitles").show_line("", "Test corridor complete. Checkpoint preview only.", 12.0)

func _open_door(_actor: Node) -> void:
	if _door_open:
		return
	_set_door(true)
	_interaction_hint(null, &"none")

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
	_interaction_hint(null, &"none")
	if is_instance_valid(_hud):
		_hud.get_node("Safe/Stack/Subtitles").clear()
	_completed = false
	player.reset_to(get_spawn_transform())
	_zone = _selector.select([])
	player.set_zone(_zone)
	zone_changed.emit(current_zone())
