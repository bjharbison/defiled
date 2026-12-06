extends RefCounted
## Pure deterministic choice; caller owns the live overlap set.

func select(zones: Array) -> Dictionary:
	var best = null
	for zone in zones:
		if not is_instance_valid(zone):
			continue
		if best == null or zone.selection_priority > best.selection_priority or (zone.selection_priority == best.selection_priority and String(zone.zone_id) < String(best.zone_id)):
			best = zone
	if best == null:
		return {"zone_id": &"neutral", "roll_degrees": 0.0, "pulse_strength": 0.0, "gravity_scale": 1.0}
	return best.snapshot()
