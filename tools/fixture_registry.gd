extends RefCounted

const FIXTURES: Dictionary = {"empty_corridor": preload("res://fixtures/empty_corridor.tscn"), "settings_menu": preload("res://fixtures/settings_menu.tscn"), "controller_test": preload("res://fixtures/controller_test.tscn"), "corridor_entry": preload("res://fixtures/corridor_entry.tscn"), "corridor_stairs": preload("res://fixtures/corridor_stairs.tscn"), "corridor_crawl": preload("res://fixtures/corridor_crawl.tscn"), "corridor_hab": preload("res://fixtures/corridor_hab.tscn")}

static func get_fixture(id: String) -> PackedScene:
	return FIXTURES.get(id) as PackedScene
