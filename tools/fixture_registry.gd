extends RefCounted

const FIXTURES: Dictionary = {"empty_corridor": preload("res://fixtures/empty_corridor.tscn"), "settings_menu": preload("res://fixtures/settings_menu.tscn"), "controller_test": preload("res://fixtures/controller_test.tscn")}

static func get_fixture(id: String) -> PackedScene:
	return FIXTURES.get(id) as PackedScene
