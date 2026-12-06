extends RefCounted
## All future model, texture and audio resources must be registered here.
const RESOURCES: Dictionary = {&"lower_ring_greybox": preload("res://assets/generated/lower_ring_greybox.tscn")}

const Soundscape = preload("res://audio/station_soundscape.gd")

static func make_audio(id: StringName) -> AudioStreamWAV:
	return Soundscape.make(id)

# Original synthetic geometry for the isolated M1-5 proxy and corridor strips.
static func make_cover_proxy(height: float, diameter: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = diameter / 2.0
	mesh.bottom_radius = diameter / 2.0
	mesh.height = height
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.025, 0.025, 0.025)
	material.roughness = 0.65
	mesh.material = material
	return mesh

static func make_lighting_strip(tint: Color) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.25, 0.045, 0.18)
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.emission_enabled = true
	material.emission = tint
	material.emission_energy_multiplier = 0.65
	mesh.material = material
	return mesh
