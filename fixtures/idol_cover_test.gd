extends Node3D
## Isolated test only. Separate static forms; no shared mesh scaling.
const Cover = preload("res://horror/opaque_cover.gd")
const Corridor = preload("res://levels/test_corridor/test_corridor.tscn")
const Assets = preload("res://assets/asset_table.gd")
@export var capture_stage := 0
var cover
var dormant: MeshInstance3D
var manifested: MeshInstance3D
var ready_for_capture := false

func _ready() -> void:
	var corridor = Corridor.instantiate()
	corridor.capture_view = &"entry_view"
	add_child(corridor)
	dormant = _pillar(0.2032, 0.02426, Vector3(0, 1.38, -1.3))
	manifested = _pillar(2.4384, 0.19404, Vector3(0, 0, -5.5))
	manifested.hide()
	cover = Cover.new()
	add_child(cover)
	if capture_stage == 0:
		ready_for_capture = true
	elif DisplayServer.get_name() != "headless":
		_capture_transition()

func _pillar(height: float, diameter: float, base: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = Assets.make_cover_proxy(height, diameter)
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
	while not cover.reveal(token, &"normal"):
		await get_tree().process_frame
	while cover.state != Cover.State.CLEAR:
		await get_tree().process_frame
	ready_for_capture = true
