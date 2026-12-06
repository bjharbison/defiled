extends PanelContainer
signal line_finished(cue_id: StringName)

var _remaining := 0.0
var _cue_id: StringName = &""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	clear()

func show_line(speaker: String, text: String, duration: float, cue_id: StringName = &"") -> void:
	clear()
	if text.strip_edges().is_empty():
		return
	$Line.text = text if speaker.strip_edges().is_empty() else speaker + ": " + text
	_cue_id = cue_id
	var requested := maxf(duration, 0.0) if is_finite(duration) else 0.0
	_remaining = maxf(requested, maxf(2.0, float($Line.text.length()) / 17.0))
	show()

func clear() -> void:
	_remaining = 0.0
	_cue_id = &""
	$Line.text = ""
	hide()

func apply_settings(snapshot: Dictionary) -> void:
	$Line.add_theme_font_size_override("font_size", clampi(int(snapshot.get("subtitle_size", 24)), 22, 36))

func _process(delta: float) -> void:
	advance(delta)

func advance(delta: float) -> void:
	if not visible or not is_finite(delta) or delta < 0.0:
		return
	_remaining -= delta
	if _remaining <= 0.0:
		var finished := _cue_id
		clear()
		line_finished.emit(finished)
