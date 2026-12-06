extends RefCounted
## CP1 route driver: only the controller's injected input boundary is driven.
## No teleport, direct activation, save mutation or collision bypass.

const T = preload("res://core/tuning.gd")
const ROUTE = [&"stair_top", &"stair_bottom", &"service_entry", &"service_exit", &"hab_panel_approach", &"hab_exit"]
const ARRIVAL := 0.10
const MAX_TICKS := 1200
const STALL_TICKS := 150
var _recording := false

class BotInput extends Node:
	var motion := Vector2.ZERO
	var mouse := Vector2.ZERO
	var edges: Dictionary = {}

	func move_vector() -> Vector2:
		return motion

	func look_vector() -> Vector2:
		return Vector2.ZERO

	func consume_mouse_delta() -> Vector2:
		var result := mouse
		mouse = Vector2.ZERO
		return result

	func reset_mouse_delta() -> void:
		mouse = Vector2.ZERO

	func pressed(_action: StringName) -> bool:
		return false

	func just_pressed(action: StringName) -> bool:
		return edges.erase(action)

	func last_device() -> StringName:
		return &"gamepad"

func _result(ok: bool, reason: String, visited: Array, completions: Array) -> Dictionary:
	return {"ok": ok, "reason": reason, "visited": visited.duplicate(), "completion_count": completions.size()}

func _walk(player, input: BotInput, target: Vector3, tree: SceneTree) -> String:
	var best := INF
	var idle := 0
	for tick in range(MAX_TICKS):
		var offset: Vector3 = target - player.global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance <= ARRIVAL:
			input.motion = Vector2.ZERO
			for settle in range(12):
				await tree.physics_frame
			var actual: Vector3 = player.global_position - target
			if Vector2(actual.x, actual.z).length() <= 0.30 and absf(actual.y) <= 0.25 and player.is_on_floor():
				return ""
			return "arrival outside floor/position tolerance"
		if distance < best - 0.025:
			best = distance
			idle = 0
		else:
			idle += 1
		if idle >= STALL_TICKS:
			input.motion = Vector2.ZERO
			return "stall (no progress)"
		var local: Vector3 = player.yaw.global_basis.inverse() * offset.normalized()
		input.motion = Vector2(local.x, local.z) * clampf(distance / 0.45, 0.12, 1.0)
		if _recording:
			input.motion *= 0.7
			var desired_yaw := atan2(-offset.x, -offset.z)
			var turn := clampf(wrapf(desired_yaw - player.yaw.rotation.y, -PI, PI), -0.025, 0.025)
			if distance > 0.45:
				input.mouse = Vector2(-rad_to_deg(turn), 0.0) / T.MOUSE_DEGREES
		await tree.physics_frame
	input.motion = Vector2.ZERO
	return "stall (waypoint tick budget)"

func _aim_at(player, input: BotInput, target: Vector3, tree: SceneTree) -> void:
	var ray: Vector3 = target - player.camera.global_position
	var desired_yaw := atan2(-ray.x, -ray.z)
	var desired_pitch := atan2(ray.y, Vector2(ray.x, ray.z).length())
	var yaw_delta := wrapf(desired_yaw - player.yaw.rotation.y, -PI, PI)
	var pitch_delta: float = desired_pitch - player.pitch.rotation.x
	input.mouse = Vector2(-rad_to_deg(yaw_delta), -rad_to_deg(pitch_delta)) / T.MOUSE_DEGREES
	await tree.physics_frame

func run(world) -> Dictionary:
	var visited: Array = []
	var completions: Array = []
	var route: Dictionary = world.get_route_markers()
	for id in ROUTE:
		if not route.has(id):
			return _result(false, "missing marker " + String(id), visited, completions)
	var tree: SceneTree = world.get_tree()
	_recording = OS.get_environment("DEFILED_RECORD_GAMEPLAY") == "1"
	var start_tick := Engine.get_physics_frames()
	var player = world.get_node("Player")
	var input := BotInput.new()
	world.add_child(input)
	player.configure(input, {"reduce_motion": true, "sensitivity": 1.0, "invert_y": false}, world.current_zone())
	world.corridor_completed.connect(func(): completions.append(1))
	var capsule: CapsuleShape3D = player.get_node("CollisionShape3D").shape
	await tree.physics_frame
	if _recording:
		for tick in range(120):
			await tree.physics_frame
	for id in ROUTE:
		var marker: Transform3D = route[id]
		var failure: String = await _walk(player, input, marker.origin, tree)
		if not failure.is_empty():
			return _result(false, String(id) + ": " + failure, visited, completions)
		visited.append(id)
		print("BOT REACHED ", id)
		if id == &"service_entry":
			input.edges[&"crouch"] = true
			await tree.physics_frame
			if not is_equal_approx(capsule.height, T.CROUCH_HEIGHT):
				return _result(false, "crouch action rejected", visited, completions)
			print("BOT CROUCH verified")
		elif id == &"service_exit":
			input.edges[&"crouch"] = true
			await tree.physics_frame
			if not is_equal_approx(capsule.height, T.STAND_HEIGHT):
				return _result(false, "stand action rejected", visited, completions)
			print("BOT STAND verified")
		elif id == &"hab_panel_approach":
			var panel: Node3D = world.get_node("Geometry/HabPanel")
			await _aim_at(player, input, panel.global_position, tree)
			if _recording:
				for tick in range(60):
					await tree.physics_frame
			if player._target() != panel:
				return _result(false, "panel not in actual interaction ray", visited, completions)
			input.edges[&"interact"] = true
			await tree.physics_frame
			for settle in range(4):
				await tree.physics_frame
			if not world.is_door_open():
				return _result(false, "panel interaction did not open door", visited, completions)
			print("BOT INTERACT hab_panel")
	if completions.size() != 1 or not world.is_door_open():
		return _result(false, "missing/duplicate real completion signal", visited, completions)
	if _recording:
		input.motion = Vector2.ZERO
		# Keep the real scene/audio running long enough for a useful review clip.
		var end_tick := maxi(start_tick + 1860, Engine.get_physics_frames() + 120)
		while Engine.get_physics_frames() < end_tick:
			await tree.physics_frame
	return _result(true, "", visited, completions)
