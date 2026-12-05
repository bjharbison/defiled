extends RefCounted

class FakeInput extends Node:
	var motion := Vector2.ZERO
	var aim := Vector2.ZERO
	var mouse := Vector2.ZERO
	var down: Dictionary = {}
	var edges: Dictionary = {}
	func move_vector() -> Vector2:
		return motion
	func look_vector() -> Vector2:
		return aim
	func consume_mouse_delta() -> Vector2:
		var result := mouse
		mouse = Vector2.ZERO
		return result
	func reset_mouse_delta() -> void:
		mouse = Vector2.ZERO
	func set_interaction_mode(_mode: StringName) -> void:
		pass
	func pressed(action: StringName) -> bool:
		return down.get(action, false)
	func just_pressed(action: StringName) -> bool:
		return edges.get(action, false)

func run(check: Callable, root: Window) -> void:
	var fixture := load("res://fixtures/controller_test.tscn") as PackedScene
	if fixture == null:
		check.call(false, "Controller fixture loads")
		return
	var world := fixture.instantiate()
	root.add_child(world)
	var player = world.get_node("Player")
	var fake := FakeInput.new()
	world.add_child(fake)
	player.set_physics_process(false)
	player.configure(fake, {"reduce_motion": true}, {"roll_degrees": -2.0, "gravity_scale": 1.0})
	var camera: Camera3D = player.get_node("Yaw/Pitch/Lean/Camera3D")
	var pivot: Node3D = player.get_node("Yaw/Pitch")
	var lean: Node3D = player.get_node("Yaw/Pitch/Lean")
	var noises: Array[float] = []
	player.noise_emitted.connect(func(_pos: Vector3, strength: float): noises.append(strength))
	var scene_tree := root.get_tree()
	await scene_tree.physics_frame
	for i in range(12):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
	check.call(noises.is_empty(), "Idle is silent")
	fake.motion = Vector2(1, -1)
	for i in range(24):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
	check.call(Vector2(player.velocity.x, player.velocity.z).length() <= 2.21, "Diagonal speed capped")
	check.call(player.position.x > 0.1 and player.position.z < -0.1, "Yaw-plane movement")
	check.call(is_zero_approx(lean.rotation.z) and is_zero_approx(camera.position.y), "Reduced motion removes roll and bob")
	player.reset_to(Transform3D.IDENTITY)
	fake.motion = Vector2(0, -1)
	fake.down[&"sprint"] = true
	noises.clear()
	for i in range(45):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
	check.call(noises.has(0.8), "Sprint emits distance-based loud footsteps")
	player.set_control_lock(true, true)
	fake.mouse = Vector2(0, 9000)
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	check.call(is_zero_approx(player.velocity.x) and is_zero_approx(player.velocity.z) and is_zero_approx(pivot.rotation.x), "Full lock suppresses movement and look")
	player.set_control_lock(true, false)
	fake.mouse = Vector2(0, 9000)
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	check.call(is_equal_approx(rad_to_deg(pivot.rotation.x), -80.0), "Look-only lock and pitch clamp")
	player.reset_to(Transform3D.IDENTITY)
	player.apply_settings({"invert_y": true, "reduce_motion": true})
	fake.mouse = Vector2(0, 100)
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	check.call(pivot.rotation.x > 0.0, "Invert Y applies to mouse")
	player.reset_to(Transform3D.IDENTITY)
	check.call(player.velocity == Vector3.ZERO and is_zero_approx(pivot.rotation.x), "Reset clears velocity and pitch")
	# A floor-origin reset under the low ceiling must retain the crouch capsule.
	fake.motion = Vector2.ZERO
	fake.down.clear()
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(-3, 0, -3)))
	await scene_tree.physics_frame
	fake.edges[&"crouch"] = true
	player._physics_process(1.0 / 60.0)
	var capsule: CapsuleShape3D = player.get_node("CollisionShape3D").shape
	check.call(is_equal_approx(capsule.height, 1.15), "Low ceiling blocks uncrouch")
	fake.edges.clear()
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, 0, -2.6)))
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	check.call(is_equal_approx(capsule.height, 1.75), "Clear checkpoint restores standing collider")
	var target = world.get_node("Target")
	var activated: Array[int] = []
	target.activated.connect(func(_actor: Node): activated.append(1))
	fake.edges[&"interact"] = true
	fake.edges[&"hold_act"] = true
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges.clear()
	check.call(activated.size() == 1, "Shared tap/hold binding activates tap exactly once")
	target.mode = "hold"
	target.duration = 0.2
	fake.edges[&"hold_act"] = true
	fake.down[&"hold_act"] = true
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges.clear()
	fake.down.clear()
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	check.call(activated.size() == 1, "Early release cancels hold")
	fake.edges[&"hold_act"] = true
	fake.down[&"hold_act"] = true
	for i in range(24):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
		fake.edges.clear()
	check.call(activated.size() == 2, "Hold completes once even while button remains held")
	fake.down.clear()
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	player.apply_settings({"hold_toggle": true, "reduce_motion": true})
	fake.edges[&"hold_act"] = true
	for i in range(24):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
		fake.edges.clear()
	check.call(activated.size() == 3, "Toggle hold completes without continuous press")
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(3.5, 0, -3.1)))
	fake.motion = Vector2(0, -1)
	for i in range(80):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
	check.call(player.position.z < -4.0 and player.position.y > 0.15, "Walkable ramp supports controller ascent")

	# Independent QA regression: modes, obstruction, lock, real adapter.
	fake.motion = Vector2.ZERO
	fake.down.clear()
	fake.edges.clear()
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, 0, 3)))
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.aim = Vector2(0, 1)
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	check.call(pivot.rotation.x < 0.0, "Normal stick pitch")
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, 0, 3)))
	player.apply_settings({"invert_y": true, "reduce_motion": true})
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	check.call(pivot.rotation.x > 0.0, "Inverted stick pitch")
	fake.aim = Vector2.ZERO
	# Separate unobstructed lane from the dedicated wall fixture.
	for mode in [&"walk", &"slow_walk", &"crouch"]:
		player.reset_to(Transform3D(Basis.IDENTITY, Vector3(-4.0, 0, 4)))
		fake.motion = Vector2(0, -1)
		fake.down.clear()
		fake.edges.clear()
		player.apply_settings({"reduce_motion": false})
		if mode == &"slow_walk":
			fake.down[&"slow_walk"] = true
		elif mode == &"crouch":
			fake.edges[&"crouch"] = true
			fake.down[&"sprint"] = true
		noises.clear()
		for i in range(70):
			await scene_tree.physics_frame
			player._physics_process(1.0 / 60.0)
			fake.edges.clear()
		var expected_speed: float = {&"walk": 2.2, &"slow_walk": 1.2, &"crouch": 1.1}[mode]
		var expected_noise: float = {&"walk": 0.35, &"slow_walk": 0.15, &"crouch": 0.1}[mode]
		check.call(absf(Vector2(player.velocity.x, player.velocity.z).length() - expected_speed) < 0.02, "Speed for " + String(mode))
		check.call(not noises.is_empty() and noises.all(func(n: float) -> bool: return is_equal_approx(n, expected_noise)), "Footsteps for " + String(mode))
		check.call(absf(camera.position.y) <= 0.0251 and not is_zero_approx(camera.position.y) and not is_zero_approx(lean.rotation.z), "Normal motion bounded bob and roll")
	fake.motion = Vector2.ZERO
	fake.down.clear()
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(-4, 0, 4)))
	player.apply_settings({"reduce_motion": true})
	for direction in [&"lean_left", &"lean_right"]:
		fake.down.clear()
		fake.down[direction] = true
		for i in range(25):
			await scene_tree.physics_frame
			player._physics_process(1.0 / 60.0)
		var expected := -0.22 if direction == &"lean_left" else 0.22
		check.call(absf(lean.position.x - expected) < 0.005 and is_zero_approx(lean.rotation.z), "Clear lean translation in reduced motion")
	# Dedicated wall left face x=0.32, neutral eye x=0.
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, 0, 3)))
	fake.down.clear()
	fake.down[&"lean_right"] = true
	for i in range(25):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
	check.call(lean.position.x > 0.02 and lean.position.x < 0.215, "Side wall physically limits lean")
	var probe := SphereShape3D.new()
	probe.radius = 0.10
	var clearance := PhysicsShapeQueryParameters3D.new()
	clearance.shape = probe
	clearance.exclude = [player.get_rid()]
	clearance.collision_mask = player.collision_mask
	clearance.transform = Transform3D(Basis.IDENTITY, camera.global_position)
	check.call(world.get_world_3d().direct_space_state.intersect_shape(clearance, 1).is_empty(), "Blocked lean preserves near-plane clearance")
	fake.mouse = Vector2(900, 0)
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	clearance.transform.origin = camera.global_position
	check.call(world.get_world_3d().direct_space_state.intersect_shape(clearance, 1).is_empty(), "Turning beside wall preserves clearance")
	fake.down.clear()
	for i in range(25):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
	check.call(absf(lean.position.x) < 0.001, "Release returns lean to center")
	# Normal motion near the same side wall: sweep clearance includes bob.
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, 0, 3.7)))
	player.apply_settings({"reduce_motion": false})
	fake.down[&"lean_right"] = true
	fake.motion = Vector2(0, -1)
	var all_clear := true
	for i in range(32):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
		clearance.transform = Transform3D(Basis.IDENTITY, camera.global_position)
		all_clear = all_clear and world.get_world_3d().direct_space_state.intersect_shape(clearance, 1).is_empty()
	check.call(all_clear and not is_zero_approx(camera.position.y), "Normal moving lean includes bob clearance")
	fake.motion = Vector2.ZERO
	# Force an overlapping neutral eye in the query fixture; no body step here.
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0.23, 0, 3)))
	await scene_tree.physics_frame
	fake.down[&"lean_right"] = true
	player._update_camera(1.0 / 60.0, 0.0)
	check.call(is_zero_approx(lean.position.x), "Initial eye-probe overlap fails closed")
	# Freeze a leaned, airborne player; no gravity, camera settling or input.
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(-4, 2, 4)))
	player.apply_settings({"reduce_motion": false})
	for i in range(9):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
	var frozen_body: Transform3D = player.global_transform
	var frozen_camera: Transform3D = camera.global_transform
	player.set_control_lock(true, true)
	fake.motion = Vector2(1, -1)
	fake.mouse = Vector2(100, 100)
	for i in range(10):
		await scene_tree.physics_frame
		player._physics_process(1.0 / 60.0)
	check.call(player.global_transform.is_equal_approx(frozen_body) and camera.global_transform.is_equal_approx(frozen_camera) and player.velocity == Vector3.ZERO, "Full lock freezes airborne body and leaned camera")
	player.set_control_lock(true, false)
	fake.aim = Vector2(1, 0)
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	check.call(player.global_transform.is_equal_approx(frozen_body) and not camera.global_transform.is_equal_approx(frozen_camera), "Move-only lock permits look without body movement")
	fake.aim = Vector2.ZERO
	fake.motion = Vector2.ZERO
	fake.down.clear()
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, 0, -2.6)))
	player.apply_settings({"hold_toggle": true, "reduce_motion": true})
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges[&"hold_act"] = true
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges.clear()
	fake.mouse = Vector2(1800, 0)
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	check.call(not is_instance_valid(player._held_target) and is_zero_approx(player._elapsed), "Looking away cancels hold")
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, 0, -2.6)))
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges[&"hold_act"] = true
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges.clear()
	player.set_control_lock(true, true)
	check.call(not is_instance_valid(player._held_target) and is_zero_approx(player._elapsed), "Lock cancels hold")
	player.set_control_lock(false, false)
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges[&"hold_act"] = true
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges.clear()
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges[&"hold_act"] = true
	await scene_tree.physics_frame
	player._physics_process(1.0 / 60.0)
	fake.edges.clear()
	check.call(not is_instance_valid(player._held_target) and activated.size() == 3, "Second toggle press cancels without activation")
	# Exercise the actual adapter on engine-driven physics ticks. Inject physical
	# events from the idle phase (not inside the physics_frame signal); Godot
	# tracks just-pressed edges separately for physics and process frames.
	player.configure(player._owned_adapter, {"reduce_motion": true}, {})
	player.reset_to(Transform3D(Basis.IDENTITY, Vector3(0, 0, -2.6)))
	player.set_physics_process(true)
	for i in range(3):
		await scene_tree.physics_frame
	check.call(player._target() == target, "Actual adapter fixture ray reaches target")
	for use_pad in [false, true]:
		var label := "gamepad A" if use_pad else "physical F"
		# Each activation uses its own baseline so a failed tap cannot mask
		# whether a subsequent hold succeeded.
		for target_mode in ["tap", "hold"]:
			target.mode = target_mode
			var before: int = activated.size()
			await scene_tree.physics_frame
			await scene_tree.physics_frame
			check.call(player._target() == target, "Actual adapter target ready: " + label + " " + target_mode)
			await scene_tree.process_frame
			_send_shared_event(use_pad, true)
			check.call(Input.is_action_pressed(&"interact") and Input.is_action_pressed(&"hold_act"), "Actual shared binding sets both actions: " + label)
			# Stay pressed beyond the target's 0.2 s hold duration. These
			# are actual callbacks, not calls to _physics_process by the test.
			for i in range(30):
				await scene_tree.physics_frame
			check.call(activated.size() == before + 1, "Actual adapter activates " + target_mode + " exactly once: " + label)
			await scene_tree.process_frame
			_send_shared_event(use_pad, false)
			check.call(not Input.is_action_pressed(&"interact") and not Input.is_action_pressed(&"hold_act"), "Actual shared binding releases both actions: " + label)
			for i in range(3):
				await scene_tree.physics_frame
			check.call(activated.size() == before + 1, "Actual adapter release never duplicates activation: " + label + " " + target_mode)
	player.set_physics_process(false)
	world.queue_free()
	await scene_tree.process_frame

func _send_shared_event(use_pad: bool, is_pressed: bool) -> void:
	if use_pad:
		var event := InputEventJoypadButton.new()
		event.device = 0
		event.button_index = JOY_BUTTON_A
		event.pressed = is_pressed
		Input.parse_input_event(event)
	else:
		var event := InputEventKey.new()
		event.device = 0
		event.keycode = KEY_F
		event.physical_keycode = KEY_F
		event.pressed = is_pressed
		Input.parse_input_event(event)
	Input.flush_buffered_events()
