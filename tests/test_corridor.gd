extends RefCounted

const Selector = preload("res://world/zone_selector.gd")
const Zone = preload("res://world/drift_zone.gd")
const Corridor = preload("res://levels/test_corridor/test_corridor.tscn")
const FakeInput = preload("res://tests/test_controller.gd").FakeInput

func run(check: Callable, root: Window) -> void:
	print("M1-3 corridor traversal suite started")
	var selector = Selector.new()
	var a = Zone.new()
	a.zone_id = &"a"
	a.selection_priority = 3
	a.roll_degrees = -1.0
	var b = Zone.new()
	b.zone_id = &"b"
	b.selection_priority = 3
	b.roll_degrees = -2.0
	check.call(selector.select([]).zone_id == &"neutral", "Zone default neutral")
	check.call(selector.select([b, a]).zone_id == &"a", "Zone tie stable by ID")
	b.selection_priority = 4
	a.priority = 100.0
	b.priority = 0.0
	check.call(selector.select([a, b]).zone_id == &"b", "Selection priority wins independently of native Area3D priority")
	check.call(selector.select([a]).zone_id == &"a" and selector.select([]).zone_id == &"neutral", "Zone exit and reset")
	a.free()
	b.free()
	var world = Corridor.instantiate()
	root.add_child(world)
	var tree := root.get_tree()
	var player = world.get_node("Player")
	var fake = FakeInput.new()
	world.add_child(fake)
	player.configure(fake, {"reduce_motion": true}, {})
	var route: Dictionary = world.get_route_markers()
	check.call(route.size() == 7, "Seven stable route markers")
	for id in [&"spawn", &"stair_top", &"stair_bottom", &"service_entry", &"service_exit", &"hab_panel_approach", &"hab_exit"]:
		check.call(route.has(id), "Route marker: " + String(id))
	check.call(world.get_spawn_transform().origin.is_equal_approx(Vector3.ZERO), "Floor-origin spawn")
	var done: Array[int] = []
	world.corridor_completed.connect(func(): done.append(1))
	for i in range(5):
		await tree.physics_frame
	check.call(world.current_zone().zone_id == &"entry", "Arrival zone applied")
	fake.motion = Vector2(0, -1)
	fake.down[&"sprint"] = true
	for i in range(520):
		await tree.physics_frame
		if player.position.z < -15.0:
			break
	check.call(player.position.z < -15.0 and absf(player.position.y + 1.2) < 0.15, "Real controller descends stair collision ramp")
	check.call(world.current_zone().zone_id == &"stairs", "Stair zone applied")
	for i in range(360):
		await tree.physics_frame
	check.call(player.position.z > -23.1 and player.position.z < -21.5, "Standing blocked at low connector")
	fake.down.clear()
	var capsule: CapsuleShape3D = player.get_node("CollisionShape3D").shape
	# physics_frame fires before node physics callbacks. A persistent fake edge
	# must be held for exactly one physics tick, not a variable render frame.
	await tree.physics_frame
	fake.edges[&"crouch"] = true
	await tree.physics_frame
	fake.edges.clear()
	check.call(is_equal_approx(capsule.height, 1.15), "Crouch entry uses short capsule")
	for i in range(500):
		await tree.physics_frame
		if player.position.z < -25.0:
			break
	fake.motion = Vector2.ZERO
	for i in range(12):
		await tree.physics_frame
	check.call(player.position.z < -25.0 and player.position.z > -26.5, "Real controller stops inside connector")
	check.call(not player._can_stand(), "Standing clearance blocked inside connector")
	fake.edges[&"crouch"] = true
	await tree.physics_frame
	fake.edges.clear()
	check.call(is_equal_approx(capsule.height, 1.15), "Attempted uncrouch inside connector remains crouched")
	fake.motion = Vector2(0, -1)
	for i in range(500):
		await tree.physics_frame
		if player.position.z < -27.8:
			break
	check.call(player.position.z < -27.8 and absf(player.position.y + 1.2) < 0.15, "Crouched connector traversal")
	fake.motion = Vector2.ZERO
	for i in range(12):
		await tree.physics_frame
	var clear_to_stand: bool = player._can_stand()
	print("M1-3 exit before uncrouch: position=", player.global_position, " height=", capsule.height, " on_floor=", player.is_on_floor(), " clear=", clear_to_stand)
	check.call(is_equal_approx(capsule.height, 1.15) and clear_to_stand, "Fully clear of low ceiling before uncrouch")
	fake.edges[&"crouch"] = true
	await tree.physics_frame
	fake.edges.clear()
	print("M1-3 exit after uncrouch: position=", player.global_position, " height=", capsule.height, " on_floor=", player.is_on_floor())
	check.call(is_equal_approx(capsule.height, 1.75), "Uncrouch outside connector")
	check.call(is_zero_approx(player.get_node("Yaw/Pitch/Lean").rotation.z), "Reduced motion removes drift")
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, -1.2, -31.0)))
	fake.motion = Vector2(0, -1)
	for i in range(130):
		await tree.physics_frame
	check.call(player.position.z > -33.1 and done.is_empty(), "Closed door blocks exit")
	fake.motion = Vector2.ZERO
	player.reset_to(route[&"hab_panel_approach"])
	player.get_node("Yaw/Pitch").rotation.x = -0.4
	for i in range(4):
		await tree.physics_frame
	check.call(player._target() == world.get_node("Geometry/HabPanel"), "Hab panel within real reach")
	fake.edges[&"interact"] = true
	await tree.physics_frame
	fake.edges.clear()
	for i in range(4):
		await tree.physics_frame
	check.call(world.is_door_open(), "Real interaction opens door")
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, -1.2, -31.0)))
	fake.motion = Vector2(0, -1)
	for i in range(160):
		await tree.physics_frame
	check.call(player.position.z < -33.7 and done.size() == 1, "Exit reachable once after activation")
	fake.motion = Vector2.ZERO
	world.reset_fixture()
	for i in range(5):
		await tree.physics_frame
	check.call(not world.is_door_open() and player.position.z > -0.1 and world.current_zone().zone_id == &"entry", "Reset restores door, spawn, zone")
	world.queue_free()
	await tree.process_frame
	print("M1-3 corridor traversal suite completed")
