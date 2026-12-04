extends RefCounted

const Registry = preload("res://tools/fixture_registry.gd")
const Common = preload("res://tools/probe_common.gd")

func run(check: Callable) -> void:
	check.call(Registry.get_fixture("empty_corridor") != null, "Known capture fixture")
	check.call(Registry.get_fixture("../unknown") == null, "Registry rejects arbitrary fixture paths")
	check.call(Common.parse(PackedStringArray(["--fixture=empty_corridor", "--screenshot=/tmp/frame.png"]), "screenshot").get("error", "") == "", "Capture args accepted")
	check.call(Common.parse(PackedStringArray(["--fixture=empty_corridor"]), "screenshot").has("error"), "Missing capture path rejected")
	check.call(Common.parse(PackedStringArray(["--fixture=empty_corridor", "--screenshot="]), "screenshot").has("error"), "Empty output rejected")
	check.call(Common.parse(PackedStringArray(["--fixture=empty_corridor", "--fixture=unknown", "--screenshot=/tmp/frame.png"]), "screenshot").has("error"), "Duplicate args rejected")
	check.call(Common.parse(PackedStringArray(["--fixture=empty_corridor", "--json=/tmp/perf.json", "--frames=179"]), "perf").has("error"), "Insufficient samples rejected")
	check.call(Common.parse(PackedStringArray(["--fixture=empty_corridor", "--json=/tmp/perf.json", "--frames=180junk"]), "perf").has("error"), "Noninteger sample count rejected")
	check.call(Common.parse(PackedStringArray(["--fixture=empty_corridor", "--json=/tmp/perf.json", "--frames=180"]), "perf").get("frames", 0) == 180, "Perf args accepted")
	var samples: Array[float] = [30.0, 10.0, 20.0, 40.0]
	var summary := Common.summarize(samples)
	check.call(is_equal_approx(summary.mean_ms, 25.0) and is_equal_approx(summary.p95_ms, 40.0), "Mean and nearest-rank p95")
	check.call(samples[0] == 30.0, "Summary does not mutate samples")
	var report := Common.make_report("empty_corridor", "headless", true, samples, null, null, 2, 0)
	for key in ["schema", "fixture", "renderer", "headless", "frames", "mean_ms", "p95_ms", "draw_calls", "visible_instances", "lights", "notes", "platform", "shadow_lights"]:
		check.call(report.has(key), "Perf schema missing " + key)
	check.call(report.schema == 1 and report.frames == 4 and report.headless, "Perf schema values")
	check.call(report.draw_calls == null and report.visible_instances == null and report.lights == 2, "No invented headless render counters")
	print("Capture/performance helper checks completed.")
