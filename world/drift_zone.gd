extends Area3D

@export var zone_id: StringName = &"neutral"
@export var selection_priority: int = 0
@export var roll_degrees: float = 0.0
@export_range(0.0, 1.0) var pulse_strength: float = 0.0
@export var gravity_scale: float = 1.0

func snapshot() -> Dictionary:
	return {"zone_id": zone_id, "roll_degrees": roll_degrees, "pulse_strength": clampf(pulse_strength, 0.0, 1.0), "gravity_scale": gravity_scale}
