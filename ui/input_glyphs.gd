extends RefCounted
## Text labels avoid external glyph assets; UI consumers choose a minimum 22px font.

const PAD := {
	&"move_forward": "LS Up", &"move_back": "LS Down",
	&"move_left": "LS Left", &"move_right": "LS Right",
	&"look_left": "RS Left", &"look_right": "RS Right",
	&"look_up": "RS Up", &"look_down": "RS Down",
	&"crouch": "B", &"lean_left": "LB", &"lean_right": "RB",
	&"slow_walk": "LT", &"sprint": "L3", &"interact": "A",
	&"hold_act": "Hold A", &"flashlight": "Y", &"notebook": "X",
	&"pause": "Menu", &"ui_accept": "A", &"ui_cancel": "B",
	&"ui_left": "D-pad Left / LS", &"ui_right": "D-pad Right / LS",
	&"ui_up": "D-pad Up / LS", &"ui_down": "D-pad Down / LS",
}
const KEYBOARD := {
	&"move_forward": "W", &"move_back": "S",
	&"move_left": "A", &"move_right": "D",
	&"look_left": "Mouse Left", &"look_right": "Mouse Right",
	&"look_up": "Mouse Up", &"look_down": "Mouse Down",
	&"crouch": "C", &"lean_left": "Q", &"lean_right": "E",
	&"slow_walk": "Alt", &"sprint": "Shift", &"interact": "F",
	&"hold_act": "Hold F", &"flashlight": "T", &"notebook": "Tab",
	&"pause": "Esc", &"ui_accept": "Enter", &"ui_cancel": "Esc",
	&"ui_left": "Left", &"ui_right": "Right",
	&"ui_up": "Up", &"ui_down": "Down",
}

static func label_for(action: StringName, device: StringName) -> String:
	var table: Dictionary = PAD if device == &"gamepad" else KEYBOARD
	return String(table.get(action, ""))
