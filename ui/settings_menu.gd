extends Control

signal back_requested
const Adapter = preload("res://player/input_adapter.gd")
const Deck = preload("res://core/presets/deck.tres")
const PC = preload("res://core/presets/pc.tres")
const ROWS = [
	["quality", "Quality preset", ["deck", "pc"]],
	["sensitivity", "Look sensitivity", []],
	["invert_y", "Invert Y", [false, true]],
	["subtitle_size", "Subtitle size", []],
	["master", "Master volume", []],
	["music", "Music / ambience", []],
	["sfx", "Effects volume", []],
	["reduce_motion", "Reduce motion", [false, true]],
	["flash_mode", "Lighting transitions", ["none", "normal"]],
	["hold_toggle", "Hold interactions (toggle)", [false, true]],
	["vibration", "Controller vibration", [false, true]]
]
var store: Node
var settings_path := "user://settings.cfg"
var environment: Environment
var controls: Array[Button] = []
var _status: Label
var _prompt: Label
var _adapter: Node

func _ready() -> void:
	if store == null:
		store = get_node("/root/Settings")
	_adapter = Adapter.new()
	add_child(_adapter)
	_adapter.device_changed.connect(_update_prompt)
	# Reserve the header and footer independently of the minimum-size row stack.
	# At the 1280x800 logical baseline, 13 x 39px rows + 12 x 3px gaps
	# occupy 543px. Status has two lines of space even on write failure.
	_make_label("STATION / SETTINGS", 24, 44, 32)
	_make_label("Non-flashing is default. Normal never requires rapid flashes.", 72, 32, 22)
	var column := VBoxContainer.new()
	column.position = Vector2(80, 112)
	column.size = Vector2(1120, 0)
	column.add_theme_constant_override("separation", 3)
	add_child(column)
	for index in range(ROWS.size()):
		var button := _make_button(column)
		button.pressed.connect(_adjust.bind(index, 1))
		button.gui_input.connect(_row_input.bind(index))
	var reset := _make_button(column)
	reset.text = "Reset defaults"
	reset.pressed.connect(_reset)
	var back := _make_button(column)
	back.text = "Back"
	back.pressed.connect(_back)
	_status = _make_label("", 668, 58, 22)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prompt = _make_label("", 744, 36, 22)
	for index in range(controls.size()):
		var button := controls[index]
		button.focus_neighbor_top = button.get_path_to(controls[posmod(index - 1, controls.size())])
		button.focus_neighbor_bottom = button.get_path_to(controls[(index + 1) % controls.size()])
		button.focus_previous = button.focus_neighbor_top
		button.focus_next = button.focus_neighbor_bottom
	store.settings_changed.connect(_refresh)
	_refresh(PackedStringArray())
	_update_prompt(_adapter.last_device())
	controls[0].grab_focus()

func _make_label(value: String, y: float, height: float, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.position = Vector2(80, y)
	label.size = Vector2(1120, height)
	add_child(label)
	return label

func _make_button(parent: VBoxContainer) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 39)
	button.add_theme_font_size_override("font_size", 22)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color(0, 0, 0, 0)
	focus.border_color = Color(1, 0.9, 0.7)
	focus.set_border_width_all(3)
	button.add_theme_stylebox_override("focus", focus)
	parent.add_child(button)
	controls.append(button)
	return button

func _refresh(_keys: PackedStringArray) -> void:
	for index in range(ROWS.size()):
		var row: Array = ROWS[index]
		var value: Variant = store.get_value(row[0])
		var shown := str(value)
		if typeof(value) == TYPE_BOOL:
			shown = "On" if value else "Off"
		elif row[0] in ["master", "music", "sfx"]:
			shown = "%d%%" % roundi(float(value) * 100)
		elif row[0] == "sensitivity":
			shown = "%.1f" % float(value)
		elif row[0] == "flash_mode":
			shown = "Non-flashing" if value == "none" else "Normal (bounded)"
		controls[index].text = "  %s:  %s" % [row[1], shown]

func _update_prompt(device: StringName) -> void:
	_prompt.text = "D-pad / stick: navigate or adjust   A: change   B: back" if device == &"gamepad" else "Arrows: navigate or adjust   Enter: change   Esc: back"

func _row_input(event: InputEvent, index: int) -> void:
	if event.is_action_pressed("ui_left"):
		_adjust(index, -1)
		accept_event()
	elif event.is_action_pressed("ui_right"):
		_adjust(index, 1)
		accept_event()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()

func _adjust(index: int, direction: int) -> void:
	var row: Array = ROWS[index]
	var key: String = row[0]
	var value: Variant = store.get_value(key)
	var choices: Array = row[2]
	if not choices.is_empty():
		value = choices[posmod(choices.find(value) + direction, choices.size())]
	elif key == "subtitle_size":
		value = clampi(int(value) + direction * 2, 22, 36)
	else:
		value = snappedf(float(value) + direction * 0.1, 0.1)
	store.set_value(key, value)
	_persist()

func _persist() -> void:
	var err: Error = store.save_to(settings_path)
	_status.text = "Saved." if err == OK else "Settings not saved: " + error_string(err)
	# Rendering policy only applies to explicitly supplied gameplay environment.
	if environment != null:
		var preset = Deck if store.get_value("quality") == "deck" else PC
		var notes: PackedStringArray = preset.apply(get_viewport(), environment)
		if not notes.is_empty():
			_status.text += " (Some quality features unavailable.)"

func _reset() -> void:
	store.reset_defaults()
	_persist()

func _back() -> void:
	back_requested.emit()
