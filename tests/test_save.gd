extends RefCounted

const Store = preload("res://core/save.gd")
const GameScript = preload("res://core/game.gd")

class FailingStore extends "res://core/save.gd":
	func _replace_file(_source: String, _destination: String) -> Error:
		return ERR_CANT_CREATE

func sample() -> Dictionary:
	return {"version": 1, "chapter_id": 1, "checkpoint_id": "ch1_start", "run_seed": 123, "chrono_minutes": 5, "noticed_count": 1, "incidental_deaths": 1, "scripted_deaths": 0, "events": [{"id": "ch1_npc_01", "kind": "notice", "minutes": 5, "deaths": 1}], "completed": false}

func run(check: Callable) -> void:
	var store = Store.new()
	var allowed := {1: ["ch1_start", "ch1_safe"], 2: ["ch2_start"], 3: ["ch3_start"]}
	var path := "user://save_test_%s_%s.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	var valid := sample()
	var result: Dictionary = store.validate(valid, allowed)
	check.call(result.ok and result.data == valid, "Save valid normalization")
	if result.ok:
		result.data.events[0].minutes = 77
		check.call(valid.events[0].minutes == 5, "Save deep copy")
	for pair in [["version", 2], ["chapter_id", 4], ["chapter_id", 2], ["checkpoint_id", "res://arbitrary.tscn"], ["chrono_minutes", -1], ["chrono_minutes", 5.5], ["noticed_count", "1"], ["noticed_count", 2], ["incidental_deaths", 0], ["run_seed", 9007199254740992], ["completed", 0]]:
		var bad := sample()
		bad[pair[0]] = pair[1]
		check.call(not store.validate(bad, allowed).ok, "Save rejects " + str(pair))
	var duplicate := sample()
	duplicate.events.append(duplicate.events[0].duplicate())
	check.call(not store.validate(duplicate, allowed).ok, "Save rejects duplicate event ID")
	var bad_event := sample()
	bad_event.events[0].kind = "unknown"
	check.call(not store.validate(bad_event, allowed).ok, "Save rejects unknown event kind")
	bad_event = sample()
	bad_event.events[0].deaths = -1
	check.call(not store.validate(bad_event, allowed).ok, "Save rejects negative event deaths")
	var extra := sample()
	extra["player_transform"] = "untrusted"
	check.call(not store.validate(extra, allowed).ok, "Save rejects extra state")
	check.call(not store.load_checkpoint(path, allowed).ok, "Missing checkpoint unavailable")
	check.call(store.write_checkpoint(path, valid, allowed) == OK, "Save initial write")
	result = store.load_checkpoint(path, allowed)
	check.call(result.ok and result.data == valid, "Save roundtrip")
	var updated := sample()
	updated.checkpoint_id = "ch1_safe"
	check.call(store.write_checkpoint(path, updated, allowed) == OK, "Save replaces existing file")
	result = store.load_checkpoint(path, allowed)
	check.call(result.ok and result.data == updated, "Save replaced contents")
	check.call(FailingStore.new().write_checkpoint(path, valid, allowed) != OK, "Save simulated rename failure")
	result = store.load_checkpoint(path, allowed)
	check.call(result.ok and result.data == updated, "Save previous data retained on failure")
	check.call(not FileAccess.file_exists(path + ".tmp"), "Save cleans failed temporary file")
	check.call(store.write_checkpoint(path.path_join("missing.json"), valid, allowed) != OK, "Save reports invalid parent")
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string("{ malformed")
		file.close()
	check.call(not store.load_checkpoint(path, allowed).ok, "Malformed checkpoint unavailable")
	file = FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string('{"version":2}')
		file.close()
	check.call(store.write_checkpoint(path, valid, allowed) != OK, "Future version not overwritten")
	check.call(FileAccess.get_file_as_string(path) == '{"version":2}', "Future version retained")
	check.call(store.clear_checkpoint(path) == OK, "Clear checkpoint")
	var precise := sample()
	precise.run_seed = 9007199254740991
	check.call(store.write_checkpoint(path, precise, allowed) == OK, "Maximum safe seed persists")
	check.call(store.load_checkpoint(path, allowed).data.get("run_seed") == precise.run_seed, "Maximum safe seed roundtrip")
	check.call(store.clear_checkpoint(path) == OK, "Clear precise checkpoint")
	var game = GameScript.new()
	game.checkpoint_path = path
	game.allowed_checkpoints = allowed.duplicate(true)
	check.call(game.start_new_run(123) == OK, "Game starts at authored checkpoint")
	check.call(game.record_incident(valid.events[0]), "Game records incident")
	check.call(not game.record_incident(valid.events[0]), "Game rejects duplicate")
	check.call(game.request_checkpoint(&"ch1_safe") == OK, "Game saves safe checkpoint")
	check.call(game.record_incident({"id": "later", "kind": "notice", "minutes": 3, "deaths": 1}), "Game records later incident")
	game.checkpoint_writes_allowed = false
	check.call(game.request_checkpoint(&"ch1_start") == ERR_BUSY, "Game refuses checkpoint while event active")
	game.checkpoint_writes_allowed = true
	check.call(game.restart_checkpoint() == OK and game.snapshot() == updated, "Game restores accepted checkpoint")
	game.free()
	var restored = GameScript.new()
	restored.checkpoint_path = path
	restored.allowed_checkpoints = allowed.duplicate(true)
	check.call(restored.restart_checkpoint() == OK and restored.snapshot() == updated, "Game restores across instance")
	check.call(not restored.record_incident(valid.events[0]), "Game retains deduplication after restart")
	check.call(restored.complete_chapter() == OK and restored.snapshot().chapter_id == 2, "Game advances to chapter 2 start")
	check.call(restored.complete_chapter() == OK and restored.snapshot().chapter_id == 3, "Game advances to chapter 3 start")
	check.call(restored.complete_chapter() == OK and restored.snapshot().completed, "Game persists final completion")
	check.call(restored.complete_chapter() != OK, "Game does not complete twice")
	var before: Dictionary = restored.snapshot()
	file = FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string("{ invalid")
		file.close()
	check.call(restored.restart_checkpoint() != OK and restored.snapshot() == before, "Failed load preserves live state")
	restored.free()
	check.call(store.clear_checkpoint(path) == OK, "Save test cleanup")
