extends RefCounted

const Store = preload("res://core/settings.gd")
const Menu = preload("res://ui/settings_menu.tscn")
const Deck = preload("res://core/presets/deck.tres")
const PC = preload("res://core/presets/pc.tres")

func _pad(root: Window, button: JoyButton) -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		root.push_input(event, true)
		await root.get_tree().process_frame

func _check_layout(check: Callable, menu: Control, state: String) -> void:
	var deck := Rect2(0, 0, 1280, 800)
	var clip: Rect2 = menu._scroll.get_global_rect()
	check.call(deck.encloses(clip) and menu._scroll.clip_contents, "%s: clipped scrolling region inside Deck viewport" % state)
	var previous := Rect2()
	for index in range(menu.controls.size()):
		var button: Button = menu.controls[index]
		var rect := button.get_global_rect()
		check.call(rect.position.x >= clip.position.x and rect.end.x <= clip.end.x and rect.size.y >= 39.0, "%s: row %d fits horizontal region and minimum target: %s" % [state, index, rect])
		if index > 0:
			check.call(previous.end.y <= rect.position.y, "%s: row %d does not overlap preceding row" % [state, index])
		previous = rect
	var status: Rect2 = menu._status.get_global_rect()
	var prompt: Rect2 = menu._prompt.get_global_rect()
	var title: Rect2 = menu._heading.get_global_rect()
	var notice: Rect2 = menu._notice.get_global_rect()
	check.call(deck.encloses(title) and deck.encloses(notice) and title.end.y <= notice.position.y and notice.end.y <= clip.position.y, "%s: readable header outside scrolling region" % state)
	check.call(deck.encloses(status) and deck.encloses(prompt), "%s: footer inside Deck viewport: status %s prompt %s" % [state, status, prompt])
	check.call(clip.end.y <= status.position.y and status.end.y <= prompt.position.y, "%s: footer does not overlap scrolling region or prompt" % state)
	for label in [menu._heading, menu._notice, menu._status, menu._prompt]:
		check.call(label.get_theme_font_size("font_size") >= 22, "%s: readable labels" % state)
	_check_focus_visible(check, menu, state)

func _check_focus_visible(check: Callable, menu: Control, state: String) -> void:
	var focus := menu.get_viewport().gui_get_focus_owner()
	check.call(focus in menu.controls, "%s: focus remains on a settings control" % state)
	if focus in menu.controls:
		var clip: Rect2 = menu._scroll.get_global_rect()
		check.call(clip.encloses(focus.get_global_rect()), "%s: focused row fully visible in scroll region: %s" % [state, focus.get_global_rect()])

# Store-only regressions: malformed and boundary input must preserve safe user preferences.
func _check_store_regressions(check: Callable) -> void:
	var store = Store.new()
	var path := "user://m0_5_regression.cfg"
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".tmp")
	var changes: Array[PackedStringArray] = []
	store.settings_changed.connect(func(keys: PackedStringArray) -> void: changes.append(keys))
	var defaults: Dictionary = store.snapshot()
	for invalid in [NAN, INF, -INF, "0.5", true]:
		check.call(not store.set_value(&"master", invalid), "Reject invalid/nonfinite volume")
		check.call(not store.set_value(&"sensitivity", invalid), "Reject invalid/nonfinite sensitivity")
	check.call(not store.set_value(&"flash_mode", "rapid") and not store.set_value(&"reduce_motion", 1) and not store.set_value(&"hold_toggle", "true"), "Reject unsafe or wrongly typed accessibility values")
	check.call(store.snapshot() == defaults and changes.is_empty(), "Rejected updates leave state and signals unchanged")
	check.call(store.set_value(&"subtitle_size", 100) and store.get_value(&"subtitle_size") == 36, "Subtitle upper bound")
	check.call(store.set_value(&"sensitivity", -1.0) and store.get_value(&"sensitivity") == 0.2, "Sensitivity lower bound")
	check.call(store.set_value(&"sfx", 4.0) and store.get_value(&"sfx") == 1.0, "Volume upper bound")
	store.set_value(&"reduce_motion", true)
	store.set_value(&"hold_toggle", true)
	store.set_value(&"vibration", false)
	store.set_value(&"flash_mode", "normal")
	var customized: Dictionary = store.snapshot()
	check.call(store.save_to(path) == OK, "Save accessibility preferences")
	var restored = Store.new()
	check.call(restored.load_from(path) and restored.snapshot() == customized, "All accessibility preferences survive disk roundtrip")
	var restored_changes: Array[PackedStringArray] = []
	restored.settings_changed.connect(func(keys: PackedStringArray) -> void: restored_changes.append(keys))
	check.call(restored.load_from(path) and restored_changes.is_empty(), "Identical reload does not notify consumers")
	restored.reset_defaults()
	check.call(restored.snapshot() == defaults and restored_changes.size() == 1, "Reset restores all defaults atomically")
	if restored_changes.size() == 1:
		var expected := PackedStringArray(["subtitle_size", "sensitivity", "sfx", "reduce_motion", "hold_toggle", "vibration", "flash_mode"])
		check.call(restored_changes[0].size() == expected.size(), "Reset reports exactly the changed keys")
		for key in expected:
			check.call(restored_changes[0].has(key), "Reset signal includes " + key)
	restored.reset_defaults()
	check.call(restored_changes.size() == 1, "Repeated reset emits no extra signal")
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "schema", 1)
	cfg.set_value("settings", "flash_mode", "invalid")
	cfg.set_value("settings", "subtitle_size", 500)
	cfg.set_value("settings", "hold_toggle", true)
	cfg.set_value("settings", "unknown_future_key", true)
	check.call(cfg.save(path) == OK, "Write isolated malformed preference fixture")
	check.call(restored.load_from(path), "Load supported schema with partial invalid preferences")
	check.call(restored.get_value(&"flash_mode") == "none" and restored.get_value(&"subtitle_size") == 36 and restored.get_value(&"hold_toggle") == true, "Unsafe flash value defaults; valid accessibility preferences survive")
	check.call(restored.get_value(&"unknown_future_key") == null, "Unknown preference ignored")
	check.call(not restored.load_from(path + ".missing") and restored.snapshot() == defaults, "Missing settings restore safe defaults")
	check.call(store.save_to(path) == OK and not FileAccess.file_exists(path + ".tmp"), "Replacement leaves no temporary file")
	check.call(restored.load_from(path) and restored.snapshot() == customized, "Replacement retains customized preferences")
	restored.free()
	store.free()
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".tmp")

func run(check: Callable, root: Window) -> void:
	_check_store_regressions(check)
	var store = Store.new()
	var path := "user://m0_5_test.cfg"
	DirAccess.remove_absolute(path)
	check.call(store.get_value(&"flash_mode") == "none", "Non-flashing default")
	check.call(store.get_value(&"subtitle_size") == 24, "Readable subtitle default")
	var changed: Array[PackedStringArray] = []
	store.settings_changed.connect(func(keys: PackedStringArray) -> void: changed.append(keys))
	check.call(not store.set_value(&"unknown", 1), "Unknown key rejected")
	check.call(not store.set_value(&"invert_y", 1), "Wrong type rejected")
	check.call(store.set_value(&"sensitivity", 99.0) and store.get_value(&"sensitivity") == 3.0, "Sensitivity clamped")
	check.call(store.set_value(&"subtitle_size", 1) and store.get_value(&"subtitle_size") == 22, "Subtitle floor")
	var count := changed.size()
	store.set_value(&"subtitle_size", 22)
	check.call(changed.size() == count, "Unchanged setting emits no signal")
	var copy: Dictionary = store.snapshot()
	copy.flash_mode = "normal"
	check.call(store.get_value(&"flash_mode") == "none", "Snapshot isolated")
	check.call(store.save_to(path) == OK, "Settings saved")
	var restored = Store.new()
	check.call(restored.load_from(path) and restored.snapshot() == store.snapshot(), "Settings roundtrip")
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "schema", 1)
	cfg.set_value("settings", "master", -8.0)
	cfg.set_value("settings", "vibration", "wrong")
	cfg.save(path)
	check.call(restored.load_from(path) and restored.get_value(&"master") == 0.0 and restored.get_value(&"vibration") == true, "Partial corrupt values fallback and clamp")
	cfg.set_value("settings", "schema", 2)
	cfg.save(path)
	var before := FileAccess.get_file_as_string(path)
	check.call(not restored.load_from(path), "Future schema rejected")
	check.call(restored.save_to(path) != OK and FileAccess.get_file_as_string(path) == before, "Future file preserved")
	check.call(restored.save_to("user://missing_m0_5_dir/test.cfg") != OK, "Write error reported")
	check.call(is_equal_approx(Deck.render_scale, 0.85) and Deck.shadow_atlas_size == 1024 and Deck.fsr and not Deck.sdfgi and not Deck.volumetric_fog, "Deck preset")
	check.call(PC.render_scale == 1.0 and PC.shadow_atlas_size == 2048 and not PC.fsr, "PC preset")
	var menu = Menu.instantiate()
	menu.store = store
	menu.settings_path = path + ".menu"
	root.add_child(menu)
	check.call(menu.controls.size() == 13, "All settings plus reset/back present")
	for index in range(menu.controls.size()):
		var button: Button = menu.controls[index]
		check.call(button.get_theme_font_size("font_size") >= 22 and button.focus_mode == Control.FOCUS_ALL, "Readable focusable control")
		check.call(button.get_node(button.focus_neighbor_bottom) == menu.controls[(index + 1) % menu.controls.size()], "Explicit focus order")
	menu.controls[0].grab_focus()
	check.call(root.gui_get_focus_owner() == menu.controls[0], "First control can focus")
	check.call(menu.controls[0].find_next_valid_focus() != null, "Keyboard focus can advance")
	await root.get_tree().process_frame
	await root.get_tree().process_frame
	_check_layout(check, menu, "initial")
	var first: Button = menu.controls[0]
	print("Settings layout metrics: font size=", first.get_theme_font_size("font_size"), " font height=", first.get_theme_font("font").get_height(first.get_theme_font_size("font_size")), " minimum=", first.get_combined_minimum_size(), " row=", first.get_global_rect(), " viewport=", menu._scroll.get_global_rect())
	var backs: Array[bool] = []
	menu.back_requested.connect(func() -> void: backs.append(true))
	await _pad(root, JOY_BUTTON_DPAD_DOWN)
	check.call(root.gui_get_focus_owner() == menu.controls[1], "D-pad down navigates to sensitivity")
	check.call(menu._prompt.text.contains("A: change"), "Joypad event switches prompt")
	store.set_value(&"sensitivity", 1.0)
	await _pad(root, JOY_BUTTON_DPAD_RIGHT)
	check.call(is_equal_approx(store.get_value(&"sensitivity"), 1.1), "D-pad right adjusts focused value")
	await _pad(root, JOY_BUTTON_DPAD_LEFT)
	check.call(is_equal_approx(store.get_value(&"sensitivity"), 1.0), "D-pad left adjusts focused value")
	await _pad(root, JOY_BUTTON_DPAD_UP)
	check.call(root.gui_get_focus_owner() == menu.controls[0], "D-pad up returns focus")
	await _pad(root, JOY_BUTTON_A)
	check.call(store.get_value(&"quality") == "pc", "Joypad A activates focused setting")
	await _pad(root, JOY_BUTTON_B)
	check.call(backs.size() == 1, "Joypad B requests back exactly once")
	var keyboard := InputEventKey.new()
	keyboard.keycode = KEY_SHIFT
	keyboard.pressed = true
	root.push_input(keyboard, true)
	check.call(menu._prompt.text.contains("Enter: change"), "Keyboard event restores keyboard prompt")
	keyboard = InputEventKey.new()
	keyboard.keycode = KEY_SHIFT
	root.push_input(keyboard, true)
	await root.get_tree().process_frame
	await root.get_tree().process_frame
	check.call(menu._prompt.get_global_rect().end.y <= 800.0 and menu._status.get_global_rect().end.y <= 800.0, "Bottom text fits Deck viewport")
	check.call(menu._status.text == "Saved.", "Successful write visible")
	_check_layout(check, menu, "saved")
	menu.controls[0].grab_focus()
	for index in range(1, menu.controls.size() + 1):
		await _pad(root, JOY_BUTTON_DPAD_DOWN)
		check.call(root.gui_get_focus_owner() == menu.controls[index % menu.controls.size()], "D-pad reaches row %d and wraps" % (index % menu.controls.size()))
		await root.get_tree().process_frame
		_check_focus_visible(check, menu, "D-pad down %d" % index)
	await _pad(root, JOY_BUTTON_DPAD_UP)
	await root.get_tree().process_frame
	check.call(root.gui_get_focus_owner() == menu.controls[-1], "D-pad up wraps to Back")
	_check_focus_visible(check, menu, "reverse wrap")
	await _pad(root, JOY_BUTTON_DPAD_DOWN)
	await root.get_tree().process_frame
	check.call(root.gui_get_focus_owner() == menu.controls[0], "D-pad down wraps back to first row")
	_check_focus_visible(check, menu, "forward wrap")
	menu.settings_path = "user://missing_m0_5_dir/test.cfg"
	await _pad(root, JOY_BUTTON_A)
	await root.get_tree().process_frame
	await root.get_tree().process_frame
	check.call(menu._status.text.begins_with("Settings not saved:"), "Write failure visible to controller user")
	_check_layout(check, menu, "write error")
	menu.free()
	store.free()
	restored.free()
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".menu")
	print("Settings validation, persistence, presets and joypad menu event checks executed.")
