extends RefCounted
## All future model, texture and audio resources must be registered here.
const RESOURCES: Dictionary = {&"lower_ring_greybox": preload("res://assets/generated/lower_ring_greybox.tscn")}

const Soundscape = preload("res://audio/station_soundscape.gd")

static func make_audio(id: StringName) -> AudioStreamWAV:
	return Soundscape.make(id)
