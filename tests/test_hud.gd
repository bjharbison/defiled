extends RefCounted

const HUD = preload("res://ui/corridor_hud.tscn")
const Adapter = preload("res://player/input_adapter.gd")
const Corridor = preload("res://levels/test_corridor/test_corridor.tscn")

func run(check: Callable, root: Window) -> void:
	print("M1-6 HUD suite started")
	var hud = HUD.instantiate()
	root.add_child(hud)
	var subtitles = hud.get_node("Safe/Stack/Subtitles")
	var prompts = hud.get_node("Safe/Stack/Prompts")
	var adapter = Adapter.new()
	root.add_child(adapter)
	prompts.bind_input(adapter)
	adapter._select_device(&"gamepad")
	prompts.show_action(&"hold_act", "Seal panel", true)
	check.call(prompts.get_node("Rows/Action").text == "Hold A — Seal panel", "Gamepad hold label")
	prompts.set_hold_progress(2.0)
	check.call(prompts.get_node("Rows/Progress").value == 100.0, "Hold progress clamp")
	prompts.show_action(&"hold_act", "Seal panel", true)
	check.call(prompts.get_node("Rows/Progress").value == 100.0, "Repeated same hint preserves progress")
	prompts.apply_settings({"hold_toggle": true})
	check.call(prompts.get_node("Rows/Action").text == "Press A to start — Seal panel", "Toggle starts")
	prompts.set_hold_progress(0.4)
	check.call(prompts.get_node("Rows/Action").text == "Press A to cancel — Seal panel", "Toggle cancellation label")
	adapter._select_device(&"keyboard_mouse")
	check.call(prompts.get_node("Rows/Action").text == "Press F to cancel — Seal panel", "Live keyboard device switch")
	prompts.show_action(&"interact", "Open door")
	check.call(prompts.get_node("Rows/Action").text == "F — Open door" and not prompts.get_node("Rows/Progress").visible, "Tap clears hold")
	prompts.clear()
	check.call(not prompts.visible and prompts.get_node("Rows/Progress").value == 0.0, "Clear resets prompt")
	var ended: Array[StringName] = []
	subtitles.line_finished.connect(func(id): ended.append(id))
	subtitles.show_line("", "[Distant metal clang]", 0.01, &"clang")
	subtitles.advance(0.5)
	check.call(subtitles.visible and ended.is_empty(), "Reading minimum")
	subtitles.show_line("Operator", "Stand clear of the service hatch.", 0.0, &"replacement")
	subtitles.advance(20.0)
	check.call(not subtitles.visible and ended == [&"replacement"], "Replacement and expiry emit once")
	subtitles.show_line("", "Cancelled", 3.0, &"cancelled")
	subtitles.clear()
	subtitles.advance(20.0)
	check.call(ended.size() == 1 and not subtitles.visible, "Cancelled line does not finish")
	subtitles.apply_settings({"subtitle_size": 99})
	check.call(subtitles.get_node("Line").get_theme_font_size("font_size") == 36, "Max font clamp")
	subtitles.apply_settings({"subtitle_size": 1})
	check.call(subtitles.get_node("Line").get_theme_font_size("font_size") == 22, "Min font clamp")
	subtitles.apply_settings({"subtitle_size": 36})
	subtitles.show_line("Station", "Maintain clearance from the service corridor. Use the access panel when the passage is clear.", 60.0)
	prompts.show_action(&"hold_act", "Seal panel", true)
	prompts.set_hold_progress(0.4)
	for i in range(4):
		await root.get_tree().process_frame
	var a: Rect2 = subtitles.get_global_rect()
	var b: Rect2 = prompts.get_global_rect()
	var viewport_rect: Rect2 = root.get_visible_rect()
	print("HUD layout metrics: window=", root.size, " logical=", viewport_rect, " safe=", hud.get_node("Safe").get_global_rect(), " stack=", hud.get_node("Safe/Stack").get_global_rect(), " subtitle=", a, " prompt=", b)
	check.call(viewport_rect.size.x >= 1280 and viewport_rect.size.y >= 800, "Deck logical viewport minimum")
	check.call(a.size.x > 0 and a.size.y > 0 and b.size.x > 0 and b.size.y > 0 and a.end.y <= b.position.y and b.end.y <= viewport_rect.end.y - 31 and a.position.x >= viewport_rect.position.x + 47 and a.end.x <= viewport_rect.end.x - 47 and a.position.y >= viewport_rect.position.y, "Max-size HUD fits safe area without overlap")
	check.call(b.position.x >= viewport_rect.position.x + 47 and b.end.x <= viewport_rect.end.x - 47 and absf(b.end.y - (viewport_rect.end.y - 32)) <= 1.0, "Prompt anchored at safe bottom")
	prompts.clear()
	for i in range(4):
		await root.get_tree().process_frame
	check.call(absf(subtitles.get_global_rect().end.y - (viewport_rect.end.y - 32)) <= 1.0, "Subtitle reflows when prompt hidden")
	prompts.show_action(&"hold_act", "Seal panel", true)
	for i in range(4):
		await root.get_tree().process_frame
	check.call(subtitles.get_global_rect().end.y <= prompts.get_global_rect().position.y and absf(prompts.get_global_rect().end.y - (viewport_rect.end.y - 32)) <= 1.0, "Prompt reappearance preserves stack")
	check.call(prompts.get_node("Rows/Action").get_theme_font_size("font_size") >= 22 and prompts.get_node("Rows/Progress").get_theme_font_size("font_size") >= 22, "Prompt text minimum")
	adapter.queue_free()
	hud.queue_free()
	await root.get_tree().process_frame
	var world = Corridor.instantiate()
	root.add_child(world)
	var player = world.get_node("Player")
	var panel_prompt = world.get_node("CorridorHUD/Safe/Stack/Prompts")
	player.reset_to(world.get_route_markers()[&"hab_panel_approach"])
	player.get_node("Yaw/Pitch").rotation.x = -0.4
	for i in range(5):
		await root.get_tree().physics_frame
	check.call(panel_prompt.visible and "Open hab door" in panel_prompt.get_node("Rows/Action").text, "Real ray target shows panel prompt")
	player.set_control_lock(true, true)
	check.call(not panel_prompt.visible, "Movement lock clears prompt")
	player.set_control_lock(false, false)
	world.reset_fixture()
	for i in range(3):
		await root.get_tree().physics_frame
	check.call(not panel_prompt.visible, "Reset clears out-of-range prompt")
	world.queue_free()
	await root.get_tree().process_frame
	print("M1-6 HUD suite completed")
