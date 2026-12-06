extends Node
const T = preload("res://core/tuning.gd")
var start_sink: Callable = _start
var stop_sink: Callable = _stop
var pulse := 0.0
var enabled := true
var _cooldown := 0.0
var _device := -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _start(device: int, weak: float, duration: float) -> void:
	Input.start_joy_vibration(device, weak, 0.0, duration)

func _stop(device: int) -> void:
	Input.stop_joy_vibration(device)

func advance(delta: float, strength: float, allowed: bool, paused: bool, device: int) -> void:
	_cooldown = maxf(0.0, _cooldown - maxf(delta, 0.0))
	if not allowed or paused or device < 0 or strength < T.AUDIO_RUMBLE_THRESHOLD or (_device >= 0 and _device != device):
		cancel()
		return
	if _cooldown > 0.0:
		return
	_device = device
	start_sink.call(device, lerpf(0.08, 0.18, clampf(strength, 0.0, 1.0)), T.AUDIO_RUMBLE_DURATION)
	_cooldown = T.AUDIO_RUMBLE_INTERVAL

func cancel() -> void:
	if _device >= 0:
		stop_sink.call(_device)
		_device = -1

func _process(delta: float) -> void:
	var devices := Input.get_connected_joypads()
	advance(delta, pulse, enabled, get_tree().paused, -1 if devices.is_empty() else devices[0])

func _exit_tree() -> void:
	cancel()
