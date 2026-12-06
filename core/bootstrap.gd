extends Node
const Corridor = preload("res://levels/test_corridor/test_corridor.tscn")

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("--bot"):
		call_deferred("_run_bot", args)
	else:
		call_deferred("_launch_corridor")

func _launch_corridor() -> void:
	var result := get_tree().change_scene_to_packed(Corridor)
	if result != OK:
		printerr("CP1 FAILED: cannot load corridor: ", error_string(result))
		get_tree().quit(1)

func _run_bot(args: PackedStringArray) -> void:
	# Only the registered CP1 scene is supported; no arbitrary resource paths.
	if args.size() != 2 or not args.has("--level=test_corridor"):
		printerr("BOT FAILED: expected --bot --level=test_corridor")
		get_tree().quit(1)
		return
	# The exported project deliberately excludes the development harness.
	if not OS.has_feature("editor") or not ResourceLoader.exists("res://tools/bot_player.gd"):
		printerr("BOT FAILED: development harness unavailable")
		get_tree().quit(1)
		return
	var bot_script = load("res://tools/bot_player.gd")
	if bot_script == null:
		printerr("BOT FAILED: cannot load development harness")
		get_tree().quit(1)
		return
	var world = Corridor.instantiate()
	add_child(world)
	var result: Dictionary = await bot_script.new().run(world)
	world.queue_free()
	await get_tree().process_frame
	if result.ok:
		print("BOT SUCCESS test_corridor")
		get_tree().quit(0)
	else:
		printerr("BOT FAILED: ", result.reason)
		get_tree().quit(1)
