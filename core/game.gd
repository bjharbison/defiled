extends Node
## Owns accepted checkpoint state and the in-memory incident ledger.
## Level adapters call checkpoint APIs only at authored safe boundaries.

signal chapter_changed(chapter_id: int)
signal checkpoint_changed(checkpoint_id: StringName)
signal event_recorded(event_id: StringName)
signal run_finished(summary: Dictionary)

const Store = preload("res://core/save.gd")
var checkpoint_path := "user://checkpoint.json"
var allowed_checkpoints := {1: ["ch1_start"], 2: ["ch2_start"], 3: ["ch3_start"]}
var checkpoint_writes_allowed := true
var last_checkpoint_error := ""
var _store = Store.new()
var _state: Dictionary = {}

func snapshot() -> Dictionary:
	return _state.duplicate(true)

func _accept(next: Dictionary) -> void:
	var old_chapter: int = _state.get("chapter_id", 0)
	_state = next.duplicate(true)
	if old_chapter != int(_state.chapter_id):
		chapter_changed.emit(int(_state.chapter_id))
	checkpoint_changed.emit(StringName(_state.checkpoint_id))

func _persist(next: Dictionary) -> Error:
	if not checkpoint_writes_allowed:
		last_checkpoint_error = "Checkpoint unavailable during an active event"
		return ERR_BUSY
	var validated: Dictionary = _store.validate(next, allowed_checkpoints)
	if not validated.ok:
		last_checkpoint_error = validated.error
		return ERR_INVALID_DATA
	var result: Error = _store.write_checkpoint(checkpoint_path, validated.data, allowed_checkpoints)
	if result != OK:
		last_checkpoint_error = error_string(result)
		return result
	last_checkpoint_error = ""
	_accept(validated.data)
	return OK

func start_new_run(seed: int) -> Error:
	return _persist({"version": 1, "chapter_id": 1, "checkpoint_id": "ch1_start", "run_seed": seed, "chrono_minutes": 0, "noticed_count": 0, "incidental_deaths": 0, "scripted_deaths": 0, "events": [], "completed": false})

func request_checkpoint(id: StringName) -> Error:
	if _state.is_empty() or _state.completed:
		return ERR_UNAVAILABLE
	var next := snapshot()
	next.checkpoint_id = String(id)
	return _persist(next)

func restart_checkpoint() -> Error:
	var result: Dictionary = _store.load_checkpoint(checkpoint_path, allowed_checkpoints)
	if not result.ok:
		last_checkpoint_error = result.error
		return ERR_INVALID_DATA
	last_checkpoint_error = ""
	_accept(result.data)
	return OK

func record_incident(event: Dictionary) -> bool:
	if _state.is_empty() or _state.completed:
		return false
	if not event.has_all(["id", "kind", "minutes", "deaths"]):
		return false
	if not _store._integer(event.minutes, Store.MAX_COUNTER) or not _store._integer(event.deaths, Store.MAX_COUNTER):
		return false
	var next := snapshot()
	next.events.append(event.duplicate(true))
	next.chrono_minutes += int(event.minutes)
	if event.kind == "notice":
		next.noticed_count += 1
		next.incidental_deaths += int(event.deaths)
	elif event.kind == "scripted":
		next.scripted_deaths += int(event.deaths)
	else:
		return false
	var valid: Dictionary = _store.validate(next, allowed_checkpoints)
	if not valid.ok:
		return false
	_state = valid.data
	event_recorded.emit(StringName(event.id))
	return true

func complete_chapter() -> Error:
	if _state.is_empty() or _state.completed:
		return ERR_UNAVAILABLE
	var next := snapshot()
	if next.chapter_id < 3:
		next.chapter_id += 1
		next.checkpoint_id = "ch%d_start" % next.chapter_id
	else:
		next.completed = true
	var result := _persist(next)
	if result == OK and _state.completed:
		run_finished.emit(snapshot())
	return result
