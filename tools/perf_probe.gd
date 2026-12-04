extends SceneTree

const Registry = preload("res://tools/fixture_registry.gd")
const Common = preload("res://tools/probe_common.gd")

func _initialize() -> void:
	call_deferred("_run")

func _fail(message: String) -> void:
	printerr("Perf probe: ", message)
	quit(1)

func _run() -> void:
	var opts := Common.parse(OS.get_cmdline_user_args(), "perf")
	if opts.has("error"):
		_fail(opts.error)
		return
	var packed := Registry.get_fixture(opts.fixture)
	if packed == null:
		_fail("Unknown fixture: " + str(opts.fixture))
		return
	var headless := DisplayServer.get_name() == "headless"
	Engine.max_fps = 0
	if not headless:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		root.size = Vector2i(1280, 800)
	var fixture := packed.instantiate()
	root.add_child(fixture)
	for index in range(Common.WARMUP_FRAMES):
		await process_frame
	if root.get_camera_3d() == null:
		_fail("Fixture has no active camera")
		return
	var samples: Array[float] = []
	var previous := Time.get_ticks_usec()
	for index in range(int(opts.frames)):
		await process_frame
		var now := Time.get_ticks_usec()
		samples.append(float(now - previous) / 1000.0)
		previous = now
	var draws: Variant = null
	var objects: Variant = null
	if not headless:
		await RenderingServer.frame_post_draw
		var rendered := root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_OBJECTS_IN_FRAME)
		# A known mesh fixture yielding zero objects indicates unavailable counters.
		if rendered > 0:
			objects = rendered
			draws = root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
	var counts := Common.light_counts(fixture)
	var renderer := "headless" if headless else RenderingServer.get_current_rendering_method()
	var report := Common.make_report(opts.fixture, renderer, headless, samples, draws, objects, counts.x, counts.y)
	var output := FileAccess.open(opts.json, FileAccess.WRITE)
	if output == null:
		_fail("Cannot open JSON output: " + error_string(FileAccess.get_open_error()))
		return
	output.store_string(JSON.stringify(report, "\t") + "\n")
	output.flush()
	var status := output.get_error()
	output.close()
	if status != OK:
		_fail("Cannot write JSON: " + error_string(status))
		return
	print(JSON.stringify(report))
	quit(0)
