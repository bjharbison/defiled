extends RefCounted

const Assets = preload("res://assets/asset_table.gd")
const Haptics = preload("res://audio/pulse_haptics.gd")

func run(check: Callable, root: Window) -> void:
	print("M1-4 audio suite started")
	for id in [&"ventilation", &"pulse", &"conduit_tick", &"distant_clang", &"idol_flute", &"restore_sting"]:
		var stream: AudioStreamWAV = Assets.make_audio(id)
		var repeat: AudioStreamWAV = Assets.make_audio(id)
		check.call(stream != null and repeat != null, "Generated audio: " + String(id))
		if stream == null or repeat == null:
			continue
		var data := stream.data
		check.call(data == repeat.data and data.size() > 1000, "Deterministic PCM: " + String(id))
		var peak := 0
		var sum := 0.0
		for offset in range(0, data.size(), 2):
			var sample := data.decode_s16(offset)
			peak = maxi(peak, absi(sample))
			sum += sample
		check.call(peak > 100 and peak <= 26214, "Nonempty bounded PCM: " + String(id))
		check.call(absf(sum / (data.size() / 2.0)) < 100.0, "Low DC: " + String(id))
		if id in [&"ventilation", &"pulse"]:
			check.call(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and absi(data.decode_s16(0) - data.decode_s16(data.size() - 2)) < 150, "Loop seam: " + String(id))
		else:
			check.call(stream.loop_mode == AudioStreamWAV.LOOP_DISABLED, "Finite cue: " + String(id))
	var director = root.get_node("Audio")
	var settings = root.get_node("Settings")
	for bus in ["Master", "Ambience", "SFX", "Idol", "UI"]:
		check.call(AudioServer.get_bus_index(bus) >= 0, "Bus: " + bus)
	check.call(director.pulse_gain(0.0) < director.pulse_gain(0.5) and director.pulse_gain(0.5) < director.pulse_gain(1.0), "Monotone pulse gain")
	director.reset_scene_audio()
	director.set_zone(0.85)
	check.call(director._players[&"ventilation"].playing and director._players[&"pulse"].playing, "Real ambience playback requested")
	check.call(director._players[&"pulse"].bus == &"Ambience" and director._players[&"idol_flute"].bus == &"Idol", "Player routing")
	director.apply_settings({"master": 0.0, "music": 0.7, "sfx": 2.0})
	check.call(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")), "Master zero mutes")
	check.call(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")), 0.0), "Volume clamp")
	director.begin_idol_event()
	director.begin_idol_event()
	director.advance_mix(1.0)
	check.call(AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambience")), "Idol silence")
	director.apply_settings({"master": 1.0, "music": 0.4, "sfx": 0.0})
	check.call(AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambience")) and AudioServer.is_bus_mute(AudioServer.get_bus_index("Idol")), "Settings during duck")
	check.call(director.play_cue(&"idol_flute") and not director.play_cue(&"unknown"), "Known cue and unknown rejection")
	director.end_idol_event()
	director.end_idol_event()
	director.advance_mix(1.0)
	check.call(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambience")) and is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambience")), linear_to_db(0.4)), "Restore current user volume")
	director.begin_idol_event()
	director.reset_scene_audio()
	check.call(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambience")) and not director._players[&"idol_flute"].playing and not director._players[&"pulse"].playing, "Reset stops audio and clears duck")
	director.apply_settings(settings.snapshot())
	var h = Haptics.new()
	var bursts: Array = []
	var stops: Array = []
	h.start_sink = func(device: int, weak: float, duration: float): bursts.append([device, weak, duration])
	h.stop_sink = func(device: int): stops.append(device)
	h.advance(0.1, 0.85, true, false, 7)
	check.call(bursts.size() == 1 and bursts[0][1] <= 0.18 and bursts[0][2] <= 0.25, "Bounded weak rumble")
	h.advance(0.5, 0.85, true, false, 7)
	check.call(bursts.size() == 1, "Rumble cooldown")
	h.advance(0.1, 0.85, true, true, 7)
	check.call(stops.has(7), "Pause stops rumble")
	h.advance(2.1, 0.85, false, false, 7)
	check.call(bursts.size() == 1, "Vibration off")
	h.advance(2.1, 0.85, true, false, -1)
	check.call(bursts.size() == 1, "Disconnected controller")
	h.free()
	print("M1-4 audio suite completed")
