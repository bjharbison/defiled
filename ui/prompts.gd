extends PanelContainer
const Glyphs = preload("res://ui/input_glyphs.gd")

var _adapter: Node
var _device: StringName = &"gamepad"
var _action: StringName = &""
var _label := ""
var _hold := false
var _toggle := false
var _progress := 0.0

func _ready() -> void:
	clear()

func bind_input(adapter: Node) -> void:
	if is_instance_valid(_adapter) and _adapter.has_signal("device_changed") and _adapter.is_connected("device_changed", _device_changed):
		_adapter.disconnect("device_changed", _device_changed)
	_adapter = adapter
	if is_instance_valid(_adapter):
		if _adapter.has_method("last_device"):
			_device = _adapter.last_device()
		if _adapter.has_signal("device_changed"):
			_adapter.connect("device_changed", _device_changed)
	_refresh()

func _device_changed(device: StringName) -> void:
	_device = device
	_refresh()

func show_action(action: StringName, label: String, hold: bool = false) -> void:
	if label.strip_edges().is_empty() or Glyphs.label_for(action, _device).is_empty():
		clear()
		return
	if _action != action or _label != label or _hold != hold:
		_progress = 0.0
	_action = action
	_label = label
	_hold = hold
	show()
	_refresh()

func set_hold_progress(value: float) -> void:
	_progress = clampf(value, 0.0, 1.0) if _hold and is_finite(value) else 0.0
	_refresh()

func apply_settings(snapshot: Dictionary) -> void:
	var toggle := bool(snapshot.get("hold_toggle", false))
	if toggle != _toggle:
		_progress = 0.0
	_toggle = toggle
	_refresh()

func clear() -> void:
	_action = &""
	_label = ""
	_hold = false
	_progress = 0.0
	hide()
	_refresh()

func _refresh() -> void:
	if not is_node_ready():
		return
	var glyph := Glyphs.label_for(&"interact" if _hold else _action, _device)
	if _hold:
		if _toggle:
			glyph = "Press " + glyph + (" to cancel" if _progress > 0.0 else " to start")
		else:
			glyph = "Hold " + glyph
	$Rows/Action.text = "" if _action == &"" else glyph + " — " + _label
	$Rows/Progress.visible = _hold and visible
	$Rows/Progress.value = _progress * 100.0
