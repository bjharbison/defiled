extends Node
const Bot = preload("res://tools/bot_player.gd")
const Corridor = preload("res://levels/test_corridor/test_corridor.tscn")

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.has("--bot"):
		return
	call_deferred("_run_bot", args)

func _run_bot(args: PackedStringArray) -> void:
	# Only the registered CP1 scene is supported; no arbitrary resource paths.
	if args.size() != 2 or not args.has("--level=test_corridor"):
		printerr("BOT FAILED: expected --bot --level=test_corridor")
		get_tree().quit(1)
		return
	var world = Corridor.instantiate()
	add_child(world)
	var result: Dictionary = await Bot.new().run(world)
	world.queue_free()
	await get_tree().process_frame
	if result.ok:
		print("BOT SUCCESS test_corridor")
		get_tree().quit(0)
	else:
		printerr("BOT FAILED: ", result.reason)
		get_tree().quit(1)
