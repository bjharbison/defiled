extends SceneTree

const Registry = preload("res://tools/fixture_registry.gd")
const Common = preload("res://tools/probe_common.gd")

func _initialize() -> void:
	call_deferred("_run")

func _fail(message: String) -> void:
	printerr("Capture: ", message)
	quit(1)

func _run() -> void:
	var opts := Common.parse(OS.get_cmdline_user_args(), "screenshot")
	if opts.has("error"):
		_fail(opts.error)
		return
	var packed := Registry.get_fixture(opts.fixture)
	if packed == null:
		_fail("Unknown fixture: " + str(opts.fixture))
		return
	if DisplayServer.get_name() == "headless":
		_fail("Headless display cannot capture a rendered image")
		return
	root.size = Vector2i(1280, 800)
	var instance := packed.instantiate()
	root.add_child(instance)
	if String(opts.fixture).begins_with("idol_cover_"):
		var deadline := Time.get_ticks_msec() + 5000
		while not bool(instance.get("ready_for_capture")) and Time.get_ticks_msec() < deadline:
			await process_frame
		if not bool(instance.get("ready_for_capture")):
			_fail("Cover fixture timed out")
			return
	for index in range(12):
		await process_frame
	if root.get_camera_3d() == null:
		_fail("Fixture has no active camera")
		return
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if frame == null or frame.is_empty() or frame.get_size() != Vector2i(1280, 800):
		_fail("No rendered 1280x800 image")
		return
	if opts.fixture == "idol_cover_black":
		for pixel in [Vector2i(0, 0), Vector2i(1279, 0), Vector2i(0, 799), Vector2i(1279, 799), Vector2i(640, 400)]:
			var c := frame.get_pixelv(pixel)
			if maxf(c.r, maxf(c.g, c.b)) > 0.005:
				_fail("Cover pixel not opaque black")
				return
	var error := frame.save_png(opts.screenshot)
	if error != OK:
		_fail("PNG save failed: " + error_string(error))
		return
	print("Captured ", opts.fixture, " at 1280x800 using ", RenderingServer.get_current_rendering_method(), ": ", opts.screenshot)
	# Opt-in synthetic fixture evidence only (no manuscript). Full-resolution
	# settings capture is chunked to avoid log line limits.
	if OS.get_environment("DEFILED_CAPTURE_PREVIEW") == "1" and opts.fixture == "empty_corridor":
		var preview := frame.duplicate() as Image
		preview.resize(256, 160, Image.INTERPOLATE_BILINEAR)
		print("DEFILED_FIXTURE_PNG_BASE64=", Marshalls.raw_to_base64(preview.save_png_to_buffer()))
	if OS.get_environment("DEFILED_CAPTURE_PREVIEW") == "1" and opts.fixture == "settings_menu":
		var encoded := Marshalls.raw_to_base64(frame.save_png_to_buffer())
		print("DEFILED_SETTINGS_PNG_LENGTH=", encoded.length())
		for start in range(0, encoded.length(), 4096):
			print("DEFILED_SETTINGS_PNG_CHUNK=", encoded.substr(start, 4096))
	if OS.get_environment("DEFILED_CAPTURE_PREVIEW") == "1" and opts.fixture == "controller_test":
		var controller_encoded := Marshalls.raw_to_base64(frame.save_png_to_buffer())
		print("DEFILED_CONTROLLER_PNG_LENGTH=", controller_encoded.length())
		for start in range(0, controller_encoded.length(), 4096):
			print("DEFILED_CONTROLLER_PNG_CHUNK=", controller_encoded.substr(start, 4096))
	if OS.get_environment("DEFILED_CAPTURE_PREVIEW") == "1" and (String(opts.fixture).begins_with("corridor_") or String(opts.fixture).begins_with("idol_cover_") or String(opts.fixture).begins_with("hud_test")):
		var corridor_encoded := Marshalls.raw_to_base64(frame.save_png_to_buffer())
		print("DEFILED_CORRIDOR_PNG_BEGIN=", opts.fixture, ":", corridor_encoded.length())
		for start in range(0, corridor_encoded.length(), 4096):
			print("DEFILED_CORRIDOR_PNG_CHUNK=", corridor_encoded.substr(start, 4096))
		print("DEFILED_CORRIDOR_PNG_END=", opts.fixture)
	quit(0)
