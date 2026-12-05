extends StaticBody3D
## Override activate in authored targets; controller owns tap/hold arbitration.
signal activated(actor: Node)
@export_enum("tap", "hold") var mode: String = "tap"
@export var enabled := true
@export var duration := 1.0

func can_interact(_actor: Node) -> bool:
	return enabled

func interaction_mode() -> StringName:
	return StringName(mode)

func hold_seconds() -> float:
	return maxf(duration, 0.05)

func activate(actor: Node) -> void:
	activated.emit(actor)
