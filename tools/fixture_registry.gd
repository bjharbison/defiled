extends RefCounted

const FIXTURES: Dictionary = {
	"empty_corridor": preload("res://fixtures/empty_corridor.tscn"),
}

static func get_fixture(id: String) -> PackedScene:
	return FIXTURES.get(id) as PackedScene
