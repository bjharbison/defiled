extends RefCounted

const MIN_FRAMES := 180
const MAX_FRAMES := 36000
const WARMUP_FRAMES := 60

static func parse(args: PackedStringArray, mode: String) -> Dictionary:
	var output_key := "screenshot" if mode == "screenshot" else "json"
	var allowed := ["fixture", output_key]
	if mode == "perf":
		allowed.append("frames")
	var result := {}
	for arg in args:
		if not arg.begins_with("--") or not "=" in arg:
			return {"error": "Expected --key=value: " + arg}
		var pair := arg.substr(2).split("=", true, 1)
		var key := pair[0]
		if not key in allowed or result.has(key) or pair[1].strip_edges().is_empty():
			return {"error": "Unknown, duplicate or empty option: " + key}
		result[key] = pair[1]
	if not result.has("fixture") or not result.has(output_key):
		return {"error": "Required options: --fixture=NAME --" + output_key + "=PATH"}
	if mode == "perf":
		var raw: String = result.get("frames", str(MIN_FRAMES))
		if not raw.is_valid_int():
			return {"error": "Frames must be an integer"}
		var frames := raw.to_int()
		if frames < MIN_FRAMES or frames > MAX_FRAMES:
			return {"error": "Frames must be between %d and %d" % [MIN_FRAMES, MAX_FRAMES]}
		result["frames"] = frames
	return result

static func summarize(samples: Array[float]) -> Dictionary:
	if samples.is_empty():
		return {"mean_ms": null, "p95_ms": null}
	var ordered := samples.duplicate()
	ordered.sort()
	var total := 0.0
	for sample in samples:
		total += sample
	var rank := ceili(0.95 * ordered.size()) - 1
	return {"mean_ms": total / samples.size(), "p95_ms": ordered[rank]}

static func light_counts(node: Node) -> Vector2i:
	var counts := Vector2i.ZERO
	if node is Light3D:
		counts.x += 1
		if node.shadow_enabled:
			counts.y += 1
	for child in node.get_children():
		counts += light_counts(child)
	return counts

static func make_report(fixture: String, renderer: String, headless: bool, samples: Array[float], draw_calls: Variant, visible_instances: Variant, lights: int, shadow_lights: int) -> Dictionary:
	var summary := summarize(samples)
	var notes := []
	notes.append("Monotonic process-frame intervals, after 60 warmup frames; not GPU frame time.")
	notes.append("Visible instances is the renderer's visible-pass rendered-object count, not a unique mesh count.")
	notes.append("Lights and shadow_lights count authored Light3D nodes, not visible or active render lights.")
	notes.append("Deck hardware performance remains UNKNOWN.")
	if headless:
		notes.append("Headless CPU proxy only; rendering counters unavailable (null).")
	else:
		notes.append("Counters are from the last sampled visible pass; renderer/driver may be software.")
	return {"schema": 1, "fixture": fixture, "renderer": renderer, "headless": headless, "frames": samples.size(), "mean_ms": summary.mean_ms, "p95_ms": summary.p95_ms, "draw_calls": draw_calls, "visible_instances": visible_instances, "lights": lights, "shadow_lights": shadow_lights, "platform": OS.get_name(), "driver": RenderingServer.get_current_rendering_driver_name(), "notes": notes,}
