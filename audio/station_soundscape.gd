extends RefCounted
## Original deterministic PCM; no recordings or external dependencies.
const RATE := 22050
const IDS := [&"ventilation", &"pulse", &"conduit_tick", &"distant_clang", &"idol_flute", &"restore_sting"]

static func make(id: StringName) -> AudioStreamWAV:
	if not id in IDS:
		return null
	var looping := id in [&"ventilation", &"pulse"]
	var seconds := 5.0 if looping else (2.0 if id == &"idol_flute" else 1.0)
	var count := int(seconds * RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41683 + IDS.find(id)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var filtered := 0.0
	var total := 0.0
	for i in range(count):
		var t := float(i) / RATE
		var noise := rng.randf_range(-1.0, 1.0)
		filtered = lerpf(filtered, noise, 0.025)
		var v := 0.0
		match id:
			&"ventilation":
				v = 0.15 * filtered + 0.035 * sin(TAU * 60.0 * t) + 0.018 * sin(TAU * 120.0 * t) + 0.012 * sin(TAU * 180.0 * t)
				v *= 0.8 + 0.2 * sin(TAU * 0.2 * t)
			&"pulse":
				v = (0.17 * sin(TAU * 48.0 * t) + 0.095 * sin(TAU * 105.0 * t) + 0.025 * sin(TAU * 144.0 * t)) * (0.7 + 0.3 * sin(TAU * 0.8 * t))
			&"conduit_tick":
				v = exp(-14.0 * t) * (0.18 * sin(TAU * 730.0 * t) + 0.10 * sin(TAU * 1031.0 * t) + 0.05 * noise)
			&"distant_clang":
				v = exp(-4.0 * t) * (0.15 * sin(TAU * 133.0 * t) + 0.11 * sin(TAU * 297.0 * t) + 0.06 * sin(TAU * 493.0 * t))
			&"idol_flute":
				for hz in [370.0, 419.0, 487.0, 557.0]:
					v += 0.055 * sin(TAU * float(hz) * t + 0.10 * sin(TAU * 3.0 * t))
				v += 0.025 * filtered
			&"restore_sting":
				v = exp(-5.0 * t) * (0.14 * filtered + 0.12 * sin(TAU * (190.0 * t + 75.0 * t * t)) + 0.04 * sin(TAU * 421.0 * t))
		samples[i] = v
		total += v
	var mean := total / count
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	for i in range(count):
		var t := float(i) / RATE
		var edge := minf(1.0, minf(t / 0.025, (seconds - t - 1.0 / RATE) / 0.06))
		if id == &"idol_flute":
			edge = minf(edge, minf(t / 0.15, (seconds - t) / 0.25))
		var v := clampf((samples[i] - mean) * maxf(edge, 0.0), -0.8, 0.8)
		pcm.encode_s16(i * 2, int(round(v * 32767.0)))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = pcm
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = count
	return stream
