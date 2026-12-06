extends CharacterBody3D
## Body origin is at the walkable floor. The camera never drives collision.
const T = preload("res://core/tuning.gd")
const Adapter = preload("res://player/input_adapter.gd")
signal noise_emitted(position: Vector3, strength: float)
signal interaction_requested(target: Node)
signal hold_progress_changed(value: float)
signal interaction_target_changed(target: Node, mode: StringName)
signal input_adapter_changed(adapter: Node)
var _hint_id := 0
var _hint_mode: StringName = &"none"

@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var yaw: Node3D = $Yaw
@onready var pitch: Node3D = $Yaw/Pitch
@onready var lean: Node3D = $Yaw/Pitch/Lean
@onready var camera: Camera3D = $Yaw/Pitch/Lean/Camera3D
var _input: Node
var _settings: Dictionary = {}
var _zone: Dictionary = {}
var _capsule: CapsuleShape3D
var _standing := CapsuleShape3D.new()
var _eye_probe := SphereShape3D.new()
var _crouched := false
var _move_locked := false
var _look_locked := false
var _step_distance := 0.0
var _phase := 0.0
var _zone_roll := 0.0
var _held_target: Node
var _elapsed := 0.0
var _wait_release := false
var _owned_adapter: Node

func _ready() -> void:
	_capsule = collider.shape.duplicate() as CapsuleShape3D
	collider.shape = _capsule
	_standing.radius = T.BODY_RADIUS
	_standing.height = T.STAND_HEIGHT
	_eye_probe.radius = T.EYE_CLEARANCE
	floor_snap_length = 0.25
	_owned_adapter = Adapter.new()
	add_child(_owned_adapter)
	if not is_instance_valid(_input):
		_input = _owned_adapter
	_set_crouched(false)

func configure(input_adapter: Node, settings: Dictionary, zone: Dictionary) -> void:
	_input = input_adapter
	input_adapter_changed.emit(_input)
	apply_settings(settings)
	set_zone(zone)

func apply_settings(snapshot: Dictionary) -> void:
	_settings = snapshot.duplicate(true)
	_cancel_hold()
	if is_instance_valid(lean) and _settings.get("reduce_motion", false):
		lean.rotation.z = 0.0
		camera.position.y = 0.0
		_zone_roll = 0.0

func set_zone(zone: Dictionary) -> void:
	_zone = zone.duplicate(true)

func input_adapter() -> Node:
	return _input

func movement_locked() -> bool:
	return _move_locked

func _publish_hint(target: Node, mode: StringName) -> void:
	var id := target.get_instance_id() if is_instance_valid(target) else 0
	if id != _hint_id or mode != _hint_mode:
		_hint_id = id
		_hint_mode = mode
		interaction_target_changed.emit(target, mode)

func set_control_lock(move_locked: bool, look_locked: bool) -> void:
	_move_locked = move_locked
	_look_locked = look_locked
	if move_locked:
		velocity = Vector3.ZERO
		_cancel_hold()
		_publish_hint(null, &"none")
		_wait_release = true
	if is_instance_valid(_input) and _input.has_method("reset_mouse_delta"):
		_input.reset_mouse_delta()

func reset_to(marker: Transform3D) -> void:
	global_position = marker.origin
	rotation = Vector3.ZERO
	yaw.rotation = Vector3(0.0, marker.basis.get_euler().y, 0.0)
	pitch.rotation = Vector3.ZERO
	lean.position = Vector3.ZERO
	lean.rotation = Vector3.ZERO
	camera.position = Vector3.ZERO
	velocity = Vector3.ZERO
	_step_distance = 0.0
	_phase = 0.0
	_zone_roll = 0.0
	_cancel_hold()
	_publish_hint(null, &"none")
	_wait_release = true
	_move_locked = false
	_look_locked = false
	_set_crouched(not _can_stand())
	pitch.position.y = T.CROUCH_EYE if _crouched else T.STAND_EYE
	if is_instance_valid(_input) and _input.has_method("reset_mouse_delta"):
		_input.reset_mouse_delta()

func _set_crouched(value: bool) -> void:
	_crouched = value
	_capsule.height = T.CROUCH_HEIGHT if value else T.STAND_HEIGHT
	collider.position.y = _capsule.height * 0.5

func _can_stand() -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _standing
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * (T.STAND_HEIGHT * 0.5 + 0.015))
	query.exclude = [get_rid()]
	query.collision_mask = collision_mask
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_input):
		return
	# A stills lock is a freeze, not a zero-input movement simulation.
	# Do not advance gravity, floor snapping, crouch height, bob or sway.
	if _move_locked and _look_locked:
		velocity = Vector3.ZERO
		if _input.has_method("reset_mouse_delta"):
			_input.reset_mouse_delta()
		return
	var sensitivity := clampf(float(_settings.get("sensitivity", 1.0)), 0.2, 3.0)
	var turned := false
	if not _look_locked:
		var stick: Vector2 = _input.look_vector()
		var mouse: Vector2 = _input.consume_mouse_delta()
		var turn := (stick.limit_length() * T.STICK_DEGREES * delta + mouse * T.MOUSE_DEGREES) * sensitivity
		turned = not turn.is_zero_approx()
		yaw.rotate_y(-deg_to_rad(turn.x))
		var sign_y := -1.0 if _settings.get("invert_y", false) else 1.0
		pitch.rotation.x = clampf(pitch.rotation.x - deg_to_rad(turn.y * sign_y), -T.PITCH_LIMIT, T.PITCH_LIMIT)
	elif _input.has_method("reset_mouse_delta"):
		_input.reset_mouse_delta()

	if _move_locked:
		velocity = Vector3.ZERO
		# The look-only mode preserves the still pose; revalidate the existing
		# offset on an intentional turn so the eye cannot rotate through a wall.
		if turned:
			lean.position.x = _safe_lean(lean.position.x)
		return

	var direction := Vector2.ZERO
	var speed := T.WALK_SPEED
	var strength := T.WALK_NOISE
	if not _move_locked:
		if _input.just_pressed(&"crouch"):
			if not _crouched or _can_stand():
				_set_crouched(not _crouched)
		var raw: Vector2 = _input.move_vector()
		direction = raw.limit_length()
		if _crouched:
			speed = T.CROUCH_SPEED
			strength = T.CROUCH_NOISE
		elif _input.pressed(&"slow_walk"):
			speed = T.SLOW_SPEED
			strength = T.SLOW_NOISE
		elif _input.pressed(&"sprint"):
			speed = T.SPRINT_SPEED
			strength = T.SPRINT_NOISE
	var desired := yaw.global_basis * Vector3(direction.x, 0.0, direction.y) * speed
	var horizontal := Vector2(velocity.x, velocity.z)
	var rate := T.ACCEL if direction.length_squared() > 0.0 else T.DECEL
	horizontal = Vector2.ZERO if _move_locked else horizontal.move_toward(Vector2(desired.x, desired.z), rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	if not is_on_floor():
		velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)) * float(_zone.get("gravity_scale", 1.0)) * delta
	else:
		velocity.y = minf(velocity.y, 0.0)
	var before := global_position
	move_and_slide()
	var traveled := Vector2(global_position.x - before.x, global_position.z - before.z).length()
	if not _move_locked and is_on_floor() and traveled > 0.0001:
		_step_distance += traveled
		var interval := T.CROUCH_STEP if _crouched else T.STAND_STEP
		while _step_distance >= interval:
			_step_distance -= interval
			noise_emitted.emit(global_position, strength)
	_update_camera(delta, traveled)
	if not _move_locked:
		_update_interaction(delta)

func _update_camera(delta: float, traveled: float) -> void:
	var reduced: bool = _settings.get("reduce_motion", false)
	var eye := T.CROUCH_EYE if _crouched else T.STAND_EYE
	# Drop immediately if the previous camera height could intersect a low ceiling.
	if _crouched and not _can_stand():
		pitch.position.y = eye
	else:
		pitch.position.y = move_toward(pitch.position.y, eye, T.EYE_SPEED * delta)
	var requested := 0.0
	if not _move_locked:
		requested = (float(_input.pressed(&"lean_right")) - float(_input.pressed(&"lean_left"))) * T.LEAN_DISTANCE
	var desired := move_toward(lean.position.x, requested, T.LEAN_SPEED * delta)
	lean.position.x = _safe_lean(desired)
	if reduced:
		lean.rotation.z = 0.0
		camera.position.y = 0.0
		_zone_roll = 0.0
		return
	_phase += delta
	_zone_roll = lerpf(_zone_roll, float(_zone.get("roll_degrees", 0.0)), minf(delta, 1.0))
	lean.rotation.z = deg_to_rad(_zone_roll + sin(_phase * TAU / T.SWAY_PERIOD) * T.SWAY_AMPLITUDE - lean.position.x / T.LEAN_DISTANCE * T.LEAN_ROLL)
	camera.position.y = sin(_phase * T.BOB_RATE) * T.BOB_AMPLITUDE if traveled > 0.0001 and is_on_floor() else 0.0

# Sweep from the neutral eye on every frame (including return/turn), not
# from the previous leaned eye. cast_motion alone ignores initial overlaps.
# The probe includes the camera near-plane diagonal and maximum bob at
# 1280x800 and 16:9. A small contact margin keeps the rendered eye clear.
func _safe_lean(desired: float) -> float:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _eye_probe
	query.transform = Transform3D(Basis.IDENTITY, pitch.global_position)
	query.exclude = [get_rid()]
	query.collision_mask = collision_mask
	query.margin = T.EYE_CONTACT_MARGIN
	var space := get_world_3d().direct_space_state
	if not space.intersect_shape(query, 1).is_empty():
		# Neutral itself is obstructed: never extend into unknown clearance.
		return 0.0
	if is_zero_approx(desired):
		return 0.0
	query.motion = pitch.global_basis.x * desired
	var fractions := space.cast_motion(query)
	if fractions.size() < 2:
		return 0.0
	return desired * clampf(fractions[0], 0.0, 1.0)

func _target() -> Node:
	var start := camera.global_position
	var query := PhysicsRayQueryParameters3D.create(start, start - camera.global_basis.z * T.INTERACT_REACH, collision_mask, [get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var node: Node = hit.get("collider")
	if is_instance_valid(node) and node.has_method("can_interact") and node.has_method("interaction_mode") and node.has_method("hold_seconds") and node.has_method("activate") and node.can_interact(self):
		return node
	return null

func _cancel_hold() -> void:
	if _elapsed > 0.0 or is_instance_valid(_held_target):
		hold_progress_changed.emit(0.0)
	_held_target = null
	_elapsed = 0.0

func _activate(target: Node) -> void:
	target.activate(self)
	interaction_requested.emit(target)

func _update_interaction(delta: float) -> void:
	var target := _target()
	var mode: StringName = target.interaction_mode() if is_instance_valid(target) else &"none"
	_publish_hint(target, mode)
	if _input.has_method("set_interaction_mode"):
		_input.set_interaction_mode(mode)
	if _wait_release:
		# Both semantics intentionally share one physical binding. Temporarily
		# select hold to sample the raw held state even when no target is present.
		if _input.has_method("set_interaction_mode"):
			_input.set_interaction_mode(&"hold")
		_wait_release = _input.pressed(&"hold_act")
		if _input.has_method("set_interaction_mode"):
			_input.set_interaction_mode(mode)
		return
	if is_instance_valid(_held_target) and (_held_target != target or mode != &"hold"):
		_cancel_hold()
		_wait_release = true
		return
	if mode == &"tap":
		if _input.just_pressed(&"interact"):
			_activate(target)
		return
	if mode != &"hold":
		return
	var toggle: bool = _settings.get("hold_toggle", false)
	var edge: bool = _input.just_pressed(&"hold_act")
	if is_instance_valid(_held_target):
		if (toggle and edge) or (not toggle and not _input.pressed(&"hold_act")):
			_cancel_hold()
			return
	elif edge:
		_held_target = target
	else:
		return
	_elapsed += delta
	var duration := maxf(float(target.hold_seconds()), 0.05)
	hold_progress_changed.emit(clampf(_elapsed / duration, 0.0, 1.0))
	if _elapsed >= duration:
		_cancel_hold()
		_wait_release = true
		_activate(target)
