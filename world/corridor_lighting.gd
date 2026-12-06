extends Node3D
const Assets = preload("res://assets/asset_table.gd")
## Cosmetic lighting only; no collision, NPC or gameplay state changes.
var _gutter: OmniLight3D
var _elapsed := 0.0
var _stable := true
var _reduced_motion := false
var _preview: ColorRect
var _preview_amount := 0.0

func _ready() -> void:
	for i in range(8):
		var z := -2.5 - 4.0 * i
		var y := 2.60 if z > -14.0 else (1.40 if z > -23.0 or z < -27.0 else 0.05)
		var tint := Color(1.0, 0.67, 0.32)
		if i == 5:
			tint = Color(0.72, 0.24, 0.18)
		elif i == 7:
			tint = Color(0.60, 0.78, 0.9)
		var strip := MeshInstance3D.new()
		strip.mesh = Assets.make_lighting_strip(tint)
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
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	_preview = ColorRect.new()
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_preview)
	_preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shader := Shader.new()
	shader.code = "shader_type canvas_item; uniform float strength = 0.0; void fragment() { float edge = smoothstep(0.15, 0.72, length(UV - vec2(0.5))); COLOR = vec4(0.13, 0.08, 0.035, edge * strength); }"
	var mat := ShaderMaterial.new()
	mat.shader = shader
	_preview.material = mat
	set_preview(0.0)

func apply_settings(values: Dictionary) -> void:
	_reduced_motion = bool(values.get("reduce_motion", false))
	_stable = String(values.get("flash_mode", "none")) != "normal" or _reduced_motion
	set_preview(_preview_amount)
	if is_instance_valid(_gutter) and _stable:
		_gutter.light_energy = 0.65

func _process(delta: float) -> void:
	_elapsed += delta
	if not _stable and is_instance_valid(_gutter):
		# Slow, low-amplitude localized light variation; never a full-screen flash.
		_gutter.light_energy = 0.65 + 0.035 * sin(_elapsed * 0.9)

# M2 may supply a smooth preview value. No camera distortion, no flash.
func set_preview(amount: float) -> void:
	_preview_amount = clampf(amount, 0.0, 1.0)
	if is_instance_valid(_preview):
		var effective := 0.0 if _reduced_motion else _preview_amount * 0.16
		_preview.visible = effective > 0.0
		(_preview.material as ShaderMaterial).set_shader_parameter("strength", effective)
