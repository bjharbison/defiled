extends CanvasLayer
## World mutations require a presented full black frame, then another frame
## with the changed world still covered. No interpolation of world transforms.
enum State { CLEAR, COVERING, COVERED_PRESENTED, REVEALING }
signal covered(token: int)
signal revealed(token: int)
var state := State.CLEAR
var _generation := 0
var _mode: StringName = &"none"
var _alpha := 0.0
var _hold := 0.0
var _visible_hold := 0.7
var _presented := false
var _swapped := false
var _post_swap := false
var _rect: ColorRect

func _ready() -> void:
	layer = 1000
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_apply_alpha()
	get_viewport().size_changed.connect(invalidate_presentation)
	if DisplayServer.get_name() != "headless":
		RenderingServer.frame_post_draw.connect(_on_draw)

func _apply_alpha() -> void:
	_rect.color = Color(0, 0, 0, _alpha)
	_rect.visible = _alpha > 0.0

func request_cover(mode: StringName) -> int:
	if state != State.CLEAR or _visible_hold < 0.7:
		return -1
	_generation += 1
	_mode = &"normal" if mode == &"normal" else &"none"
	state = State.COVERING
	_presented = false
	_swapped = false
	_post_swap = false
	_hold = 0.0
	return _generation

func _process(delta: float) -> void:
	advance(delta)

func advance(delta: float) -> void:
	var duration := 0.45 if _mode == &"none" else 0.0
	match state:
		State.CLEAR:
			_visible_hold += delta
		State.COVERING:
			_alpha = 1.0 if duration == 0.0 else minf(1.0, _alpha + delta / duration)
			_apply_alpha()
		State.COVERED_PRESENTED:
			if _post_swap or not _swapped:
				_hold += delta
		State.REVEALING:
			_alpha = 0.0 if duration == 0.0 else maxf(0.0, _alpha - delta / duration)
			_apply_alpha()
			if _alpha == 0.0:
				state = State.CLEAR
				_visible_hold = 0.0
				revealed.emit(_generation)

func _on_draw() -> void:
	_acknowledge(_generation)

func acknowledge_fake_frame(token: int) -> bool:
	if DisplayServer.get_name() != "headless":
		return false
	return _acknowledge(token)

func _acknowledge(token: int) -> bool:
	if token != _generation or _alpha != 1.0 or state not in [State.COVERING, State.COVERED_PRESENTED]:
		return false
	if not _presented:
		_presented = true
		state = State.COVERED_PRESENTED
		covered.emit(token)
	elif _swapped and not _post_swap:
		_post_swap = true
		_hold = 0.0
	return true

func invalidate_presentation() -> void:
	if state == State.COVERED_PRESENTED:
		_presented = false
		_post_swap = false
		_hold = 0.0
		state = State.COVERING

func is_fully_covered() -> bool:
	return state == State.COVERED_PRESENTED and _presented and _alpha == 1.0

func try_swap(token: int, mutation: Callable) -> bool:
	if token != _generation or not is_fully_covered() or _swapped or not mutation.is_valid():
		return false
	_swapped = true
	_post_swap = false
	_hold = 0.0
	mutation.call()
	return true

func reveal(mode: StringName) -> bool:
	if not is_fully_covered() or (_swapped and not _post_swap):
		return false
	if _hold < (0.25 if _mode == &"normal" else 0.2):
		return false
	# The mode is fixed at the start; callers cannot shorten the fade.
	if mode != _mode:
		return false
	state = State.REVEALING
	return true

func cancel() -> void:
	_generation += 1
	# Before mutation it is safe to fade back. Afterwards retain the cover
	# until the new world has been presented under black and held.
	if _swapped and state in [State.COVERING, State.COVERED_PRESENTED]:
		return
	if state != State.CLEAR:
		state = State.REVEALING
