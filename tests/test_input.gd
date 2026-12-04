extends RefCounted

const Adapter = preload("res://player/input_adapter.gd")
const Glyphs = preload("res://ui/input_glyphs.gd")

func _key(code: Key, down: bool = true) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	return event

func _button(code: JoyButton, down: bool = true) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = code
	event.pressed = down
	return event

func _axis(code: JoyAxis, strength: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = code
	event.axis_value = strength
	return event

func _mouse(delta: Vector2) -> InputEventMouseMotion:
	var event := InputEventMouseMotion.new()
	event.relative = delta
	return event

func run(check: Callable) -> void:
	var mappings: Dictionary = {
		&"move_forward": [_key(KEY_W), _axis(JOY_AXIS_LEFT_Y, -1.0)],
		&"move_back": [_key(KEY_S), _axis(JOY_AXIS_LEFT_Y, 1.0)],
		&"move_left": [_key(KEY_A), _axis(JOY_AXIS_LEFT_X, -1.0)],
		&"move_right": [_key(KEY_D), _axis(JOY_AXIS_LEFT_X, 1.0)],
		&"look_left": [_axis(JOY_AXIS_RIGHT_X, -1.0)],
		&"look_right": [_axis(JOY_AXIS_RIGHT_X, 1.0)],
		&"look_up": [_axis(JOY_AXIS_RIGHT_Y, -1.0)],
		&"look_down": [_axis(JOY_AXIS_RIGHT_Y, 1.0)],
		&"crouch": [_key(KEY_C), _button(JOY_BUTTON_B)],
		&"lean_left": [_key(KEY_Q), _button(JOY_BUTTON_LEFT_SHOULDER)],
		&"lean_right": [_key(KEY_E), _button(JOY_BUTTON_RIGHT_SHOULDER)],
		&"slow_walk": [_key(KEY_ALT), _axis(JOY_AXIS_TRIGGER_LEFT, 1.0)],
		&"sprint": [_key(KEY_SHIFT), _button(JOY_BUTTON_LEFT_STICK)],
		&"interact": [_key(KEY_F), _button(JOY_BUTTON_A)],
		&"hold_act": [_key(KEY_F), _button(JOY_BUTTON_A)],
		&"flashlight": [_key(KEY_T), _button(JOY_BUTTON_Y)],
		&"notebook": [_key(KEY_TAB), _button(JOY_BUTTON_X)],
		&"pause": [_key(KEY_ESCAPE), _button(JOY_BUTTON_START)],
		&"ui_left": [_button(JOY_BUTTON_DPAD_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0)],
		&"ui_right": [_button(JOY_BUTTON_DPAD_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0)],
		&"ui_up": [_button(JOY_BUTTON_DPAD_UP), _axis(JOY_AXIS_LEFT_Y, -1.0)],
		&"ui_down": [_button(JOY_BUTTON_DPAD_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0)],
		&"ui_accept": [_button(JOY_BUTTON_A)],
		&"ui_cancel": [_button(JOY_BUTTON_B)],
	}
	for action in mappings:
		check.call(InputMap.has_action(action), "Missing input action: " + String(action))
		if not InputMap.has_action(action):
			continue
		for event in mappings[action]:
			check.call(InputMap.event_is_action(event, action, true), "Incorrect binding: " + String(action) + " " + event.as_text())
		if not String(action).begins_with("ui_"):
			check.call(is_equal_approx(InputMap.action_get_deadzone(action), 0.2), "Wrong deadzone: " + String(action))
			check.call(not Glyphs.label_for(action, &"gamepad").is_empty(), "Missing pad prompt: " + String(action))
			check.call(not Glyphs.label_for(action, &"keyboard_mouse").is_empty(), "Missing keyboard prompt: " + String(action))
	var adapter = Adapter.new()
	var changed: Array[StringName] = []
	adapter.device_changed.connect(func(device: StringName) -> void: changed.append(device))
	adapter._input(_key(KEY_W))
	check.call(adapter.last_device() == &"keyboard_mouse", "Keyboard selects device")
	adapter._input(_axis(JOY_AXIS_LEFT_X, 0.24))
	check.call(adapter.last_device() == &"keyboard_mouse", "Stick noise must not switch device")
	adapter._input(_axis(JOY_AXIS_LEFT_X, 0.26))
	check.call(adapter.last_device() == &"gamepad", "Intentional stick input selects pad")
	adapter._input(_key(KEY_W, false))
	adapter._input(_mouse(Vector2(2, 0)))
	check.call(adapter.last_device() == &"gamepad", "Key release and tiny mouse movement must not switch device")
	adapter._input(_mouse(Vector2(2, 0)))
	check.call(adapter.last_device() == &"keyboard_mouse", "Cumulative mouse threshold switches device")
	check.call(adapter.consume_mouse_delta() == Vector2(4, 0), "Mouse delta accumulates")
	check.call(adapter.consume_mouse_delta() == Vector2.ZERO, "Mouse delta is consumed once")
	adapter._input(_button(JOY_BUTTON_A))
	check.call(adapter.last_device() == &"gamepad" and changed.size() >= 3, "Device changes emit signal")
	adapter._input(_mouse(Vector2(5, 0)))
	adapter.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	check.call(adapter.consume_mouse_delta() == Vector2.ZERO, "Focus loss clears mouse")
	Input.action_press(&"move_right")
	Input.action_press(&"move_forward")
	var diagonal: Vector2 = adapter.move_vector()
	check.call(is_equal_approx(diagonal.length(), 1.0) and diagonal.x > 0.0 and diagonal.y < 0.0, "Move is radial-clamped, right and forward")
	Input.action_release(&"move_right")
	Input.action_release(&"move_forward")
	Input.action_press(&"look_right", 0.1)
	check.call(adapter.look_vector() == Vector2.ZERO, "Look deadzone rejects drift")
	Input.action_press(&"look_right", 0.6)
	check.call(adapter.look_vector().x > 0.0 and adapter.look_vector().x < 1.0, "Analog look direction/strength")
	Input.action_release(&"look_right")
	adapter.set_interaction_mode(&"tap")
	Input.action_press(&"interact")
	Input.action_press(&"hold_act")
	check.call(adapter.pressed(&"interact") and not adapter.pressed(&"hold_act"), "Tap context dispatches only tap")
	adapter.set_interaction_mode(&"hold")
	check.call(adapter.pressed(&"hold_act") and not adapter.pressed(&"interact"), "Hold context dispatches only hold")
	adapter.set_modal(true)
	check.call(not adapter.pressed(&"hold_act") and not adapter.pressed(&"interact"), "Modal suppresses gameplay action")
	check.call(adapter.move_vector() == Vector2.ZERO and adapter.look_vector() == Vector2.ZERO, "Modal suppresses movement and aim")
	adapter._input(_mouse(Vector2(10, 0)))
	check.call(adapter.consume_mouse_delta() == Vector2.ZERO, "Modal suppresses mouse motion")
	Input.action_release(&"interact")
	Input.action_release(&"hold_act")
	adapter.set_modal(false)
	check.call(Glyphs.label_for(&"hold_act", &"gamepad") == "Hold A", "Hold pad prompt")
	check.call(Glyphs.label_for(&"hold_act", &"keyboard_mouse") == "Hold F", "Hold keyboard prompt")
	check.call(Glyphs.label_for(&"lean_left", &"gamepad") == "LB", "Left shoulder label")
	check.call(Glyphs.label_for(&"pause", &"keyboard_mouse") == "Esc", "Escape label")
	adapter.free()
	print("Input mapping, device switching, analog vectors and interaction context checks executed.")
