extends Node3D
## Cosmetic lighting only; no collision, NPC or gameplay state changes.
var _gutter: OmniLight3D
var _elapsed := 0.0
var _stable := true
var _reduced_motion := false

func _ready() -> void:
	for i in range(8):
		var z := -2.5 - 4.0 * i
		var y := 2.35 if z > -9.0 else (1.1 if z > -23.0 or z < -27.0 else 0.0)
		var tint := Color(1.0, 0.67, 0.32)
		if i == 5:
			tint = Color(0.72, 0.24, 0.18)
		elif i == 7:
			tint = Color(0.60, 0.78, 0.9)
		var strip := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.25, 0.045, 0.18)
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.emission_enabled = true
		material.emission = tint
		material.emission_energy_multiplier = 0.65
		mesh.material = material
		strip.mesh = mesh
		strip.position = Vector3(0, y, z)
		add_child(strip)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0, y - 0.22, z)
		lamp.light_color = tint
		lamp.light_energy = 0.65
		lamp.omni_range = 5.0
		lamp.shadow_enabled = false
		add_child(lamp)
		if i == 5:
			_gutter = lamp

func apply_settings(values: Dictionary) -> void:
	_reduced_motion = bool(values.get("reduce_motion", false))
	_stable = String(values.get("flash_mode", "none")) != "normal" or _reduced_motion
	if is_instance_valid(_gutter) and _stable:
		_gutter.light_energy = 0.65

func _process(delta: float) -> void:
	_elapsed += delta
	if not _stable and is_instance_valid(_gutter):
		# Slow, low-amplitude localized light variation; never a full-screen flash.
		_gutter.light_energy = 0.65 + 0.035 * sin(_elapsed * 0.9)
