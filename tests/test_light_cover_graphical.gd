extends SceneTree
const Fixture = preload("res://fixtures/idol_cover_test.tscn")
const Cover = preload("res://horror/opaque_cover.gd")

func _initialize() -> void:
	call_deferred("_run")

func _black_frame() -> bool:
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		return false
	var width := image.get_width()
	var height := image.get_height()
	for x in [0, width / 4, width / 2, width * 3 / 4, width - 1]:
		for y in [0, height / 4, height / 2, height * 3 / 4, height - 1]:
			var c := image.get_pixel(int(x), int(y))
			if maxf(c.r, maxf(c.g, c.b)) > 0.005:
				return false
	return true

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	root.size = Vector2i(1280, 800)
	for mode in [&"normal", &"none"]:
		var fixture = Fixture.instantiate()
		root.add_child(fixture)
		await RenderingServer.frame_post_draw
		var dormant_transform: Transform3D = fixture.dormant.global_transform
		var manifested_transform: Transform3D = fixture.manifested.global_transform
		var cover = fixture.cover
		var token: int = cover.request_cover(mode)
		var swapped := false
		var post_frame := false
		var revealed := false
		var frames := 0
		var deadline := Time.get_ticks_msec() + 7000
		while Time.get_ticks_msec() < deadline:
			await RenderingServer.frame_post_draw
			frames += 1
			if fixture.dormant.global_transform != dormant_transform or fixture.manifested.global_transform != manifested_transform:
				printerr("M1-5 graphical: proxy transform interpolated")
				quit(1)
				return
			if swapped != fixture.manifested.visible or swapped == fixture.dormant.visible:
				printerr("M1-5 graphical: unexpected proxy visibility")
				quit(1)
				return
			if not swapped and cover.is_fully_covered():
				if not _black_frame() or not cover.try_swap(token, fixture.swap_forms):
					printerr("M1-5 graphical: swap without presented black frame")
					quit(1)
					return
				swapped = true
				continue
			if swapped and not revealed:
				if not _black_frame():
					printerr("M1-5 graphical: post-swap frame exposed world")
					quit(1)
					return
				post_frame = true
				revealed = cover.reveal(mode)
			elif revealed and cover.state == Cover.State.CLEAR:
				break
		if not swapped or not post_frame or not revealed or cover.state != Cover.State.CLEAR:
			printerr("M1-5 graphical: transition did not finish")
			quit(1)
			return
		print("M1-5 graphical opaque transition passed: ", mode, " rendered frames=", frames)
		fixture.queue_free()
		await process_frame
	print("M1-5 graphical cover checks completed")
	quit(0)
