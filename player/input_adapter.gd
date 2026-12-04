extends Node
## Scene-owned input boundary; gameplay consumers use actions, not hardware keys.

const Tuning = preload("res://core/tuning.gd")
signal device_changed(device: StringName)

var _device: StringName = &"gamepad" if not Input.get_connected_joypads().is_empty() else &"keyboard_mouse"
var _mouse_delta := Vector2.ZERO
var _mouse_distance := 0.0
var _mouse_frame := -1
var _modal := false
var _interaction_mode: StringName = &"tap"

func _ready() -> void:
	# Device prompts must still switch while a pause menu is open.
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta: float) -> void:
	if _gameplay_blocked():
		_mouse_delta = Vector2.ZERO

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		reset_mouse_delta()

func _select_device(device: StringName) -> void:
	if _device != device:
		_device = device
		device_changed.emit(device)

func last_device() -> StringName:
	return _device

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		_select_device(&"gamepad")
	elif event is InputEventJoypadMotion and absf(event.axis_value) > Tuning.DEVICE_STICK_THRESHOLD:
		_select_device(&"gamepad")
	elif event is InputEventKey and event.pressed and not event.echo:
		_select_device(&"keyboard_mouse")
	elif event is InputEventMouseButton and event.pressed:
		_select_device(&"keyboard_mouse")
	elif event is InputEventMouseMotion:
		var frame := Engine.get_process_frames()
		if frame != _mouse_frame:
			_mouse_frame = frame
			_mouse_distance = 0.0
		_mouse_distance += event.relative.length()
		if _mouse_distance >= Tuning.DEVICE_MOUSE_THRESHOLD:
			_select_device(&"keyboard_mouse")
		if not _gameplay_blocked():
			_mouse_delta += event.relative

func _gameplay_blocked() -> bool:
	return _modal or (is_inside_tree() and get_tree().paused)

func set_modal(active: bool) -> void:
	_modal = active
	reset_mouse_delta()

func set_interaction_mode(mode: StringName) -> void:
	# The controller sets this from the current interactable; never dispatch both
	# semantic actions from their intentionally shared physical binding.
	if mode in [&"tap", &"hold", &"none"]:
		_interaction_mode = mode
	else:
		_interaction_mode = &"none"

func move_vector() -> Vector2:
	if _gameplay_blocked():
		return Vector2.ZERO
	return Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back", Tuning.INPUT_DEADZONE)

func look_vector() -> Vector2:
	if _gameplay_blocked():
		return Vector2.ZERO
	return Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down", Tuning.INPUT_DEADZONE)

func consume_mouse_delta() -> Vector2:
	var result := Vector2.ZERO if _gameplay_blocked() else _mouse_delta
	_mouse_delta = Vector2.ZERO
	return result

func reset_mouse_delta() -> void:
	_mouse_delta = Vector2.ZERO
	_mouse_distance = 0.0
	_mouse_frame = -1

func _allowed(action: StringName) -> bool:
	if not InputMap.has_action(action):
		return false
	if _gameplay_blocked() and action != &"pause" and not String(action).begins_with("ui_"):
		return false
	if action == &"interact":
		return _interaction_mode == &"tap"
	if action == &"hold_act":
		return _interaction_mode == &"hold"
	return true

func pressed(action: StringName) -> bool:
	return _allowed(action) and Input.is_action_pressed(action)

func just_pressed(action: StringName) -> bool:
	return _allowed(action) and Input.is_action_just_pressed(action)
