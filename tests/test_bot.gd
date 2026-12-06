extends RefCounted

const Bot = preload("res://tools/bot_player.gd")
const Corridor = preload("res://levels/test_corridor/test_corridor.tscn")

func run(check: Callable, root: Window) -> void:
	print("M1-7 bot negative suite started")
	var world = Corridor.instantiate()
	root.add_child(world)
	var player = world.get_node("Player")
	player.set_control_lock(true, true)
	var before: Vector3 = player.global_position
	var result: Dictionary = await Bot.new().run(world)
	check.call(not result.ok and result.reason.contains("stall"), "Locked real controller stalls, not false success")
	check.call(player.global_position.is_equal_approx(before) and not world.is_door_open(), "Bot cannot bypass collision/control lock or open door directly")
	check.call(result.visited.is_empty(), "Stalled bot never claims a waypoint")
	world.queue_free()
	await root.get_tree().process_frame
	print("M1-7 bot negative suite completed")
