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
	world.queue_free()
	await scene_tree.process_frame
