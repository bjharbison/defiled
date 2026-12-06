extends Node3D
## Isolated test only. Separate static forms; no shared mesh scaling.
const Cover = preload("res://horror/opaque_cover.gd")
@export var capture_stage := 0
var cover: CanvasLayer
var dormant: MeshInstance3D
var manifested: MeshInstance3D
var ready_for_capture := false

func _ready() -> void:
	var camera := Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0, 1.4, 3.0)
	camera.look_at(Vector3(0, 1.0, -1.0))
	camera.current = true
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.24, 0.19, 0.15)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.8, 0.7, 0.55)
	env.environment.ambient_light_energy = 1.0
	add_child(env)
	dormant = _pillar(0.2032, 0.02426, Vector3(0, 1.2, 1.8))
	manifested = _pillar(2.4384, 0.19404, Vector3(0, 0, -2.0))
	manifested.hide()
	cover = Cover.new()
	add_child(cover)
	if capture_stage == 0:
		ready_for_capture = true
	elif DisplayServer.get_name() != "headless":
		_capture_transition()

func _pillar(height: float, diameter: float, base: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = diameter / 2.0
	mesh.bottom_radius = diameter / 2.0
	mesh.height = height
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.025, 0.025, 0.025)
	material.roughness = 0.65
	mesh.material = material
	node.mesh = mesh
	node.position = base + Vector3.UP * height / 2.0
	add_child(node)
	return node

func swap_forms() -> void:
	dormant.hide()
	manifested.show()

func _capture_transition() -> void:
	var token: int = cover.request_cover(&"normal")
	while not cover.is_fully_covered():
		await get_tree().process_frame
	if not cover.try_swap(token, swap_forms):
		push_error("M1-5 fixture swap refused")
		return
	if capture_stage == 1:
		ready_for_capture = true
		return
	while not cover.reveal(&"normal"):
		await get_tree().process_frame
	while cover.state != Cover.State.CLEAR:
		await get_tree().process_frame
	ready_for_capture = true
