extends Node3D
const Adapter = preload("res://player/input_adapter.gd")

@export var large_text := false

func _ready() -> void:
	var adapter = Adapter.new()
	add_child(adapter)
	adapter._select_device(&"keyboard_mouse" if large_text else &"gamepad")
	var subtitles = $CorridorHUD/Safe/Stack/Subtitles
	var prompts = $CorridorHUD/Safe/Stack/Prompts
	subtitles.apply_settings({"subtitle_size": 36 if large_text else 24})
	prompts.bind_input(adapter)
	if large_text:
		subtitles.show_line("Station", "Maintain clearance from the service corridor. Use the access panel when the passage is clear.", 60.0)
		prompts.apply_settings({"hold_toggle": true})
		prompts.show_action(&"hold_act", "Seal service panel", true)
		prompts.set_hold_progress(0.45)
	else:
		subtitles.show_line("", "[Distant metal clang]", 60.0)
		prompts.show_action(&"interact", "Open hab door")
