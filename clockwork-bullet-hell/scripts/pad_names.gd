class_name PadNames
extends Object
## What the buttons of the connected controller are called (Xbox, PlayStation or Nintendo).
## Godot numbers them by place, so the same button is "A" here and a cross there.
## The four PlayStation symbols are brass buttons drawn in the font (row 8 of
## clockwork_font.png): two characters each, because a button is wider than a letter.

enum Style { XBOX, PLAYSTATION, NINTENDO }

const BUTTONS: Dictionary[int, Array] = {
	JOY_BUTTON_A: ["A", "\uE000\uE001", "B"],
	JOY_BUTTON_B: ["B", "\uE002\uE003", "A"],
	JOY_BUTTON_X: ["X", "\uE004\uE005", "Y"],
	JOY_BUTTON_Y: ["Y", "\uE006\uE007", "X"],
	JOY_BUTTON_BACK: ["View", "Share", "-"],
	JOY_BUTTON_START: ["Menu", "Options", "+"],
	JOY_BUTTON_LEFT_STICK: ["LS", "L3", "LS"],
	JOY_BUTTON_RIGHT_STICK: ["RS", "R3", "RS"],
	JOY_BUTTON_LEFT_SHOULDER: ["LB", "L1", "L"],
	JOY_BUTTON_RIGHT_SHOULDER: ["RB", "R1", "R"],
	JOY_BUTTON_DPAD_UP: ["D-Pad up", "D-Pad up", "D-Pad up"],
	JOY_BUTTON_DPAD_DOWN: ["D-Pad down", "D-Pad down", "D-Pad down"],
	JOY_BUTTON_DPAD_LEFT: ["D-Pad left", "D-Pad left", "D-Pad left"],
	JOY_BUTTON_DPAD_RIGHT: ["D-Pad right", "D-Pad right", "D-Pad right"],
}
const AXES: Dictionary[int, Array] = {
	JOY_AXIS_LEFT_X: ["Left Stick", "Left Stick", "Left Stick"],
	JOY_AXIS_LEFT_Y: ["Left Stick", "Left Stick", "Left Stick"],
	JOY_AXIS_RIGHT_X: ["Right Stick", "Right Stick", "Right Stick"],
	JOY_AXIS_RIGHT_Y: ["Right Stick", "Right Stick", "Right Stick"],
	JOY_AXIS_TRIGGER_LEFT: ["LT", "L2", "ZL"],
	JOY_AXIS_TRIGGER_RIGHT: ["RT", "R2", "ZR"],
}


static func label(event: InputEvent) -> String:
	var of: Style = _connected_style()
	if event is InputEventJoypadButton:
		var button: int = (event as InputEventJoypadButton).button_index
		return BUTTONS[button][of] if BUTTONS.has(button) else "Button %d" % button
	if event is InputEventJoypadMotion:
		var axis: int = (event as InputEventJoypadMotion).axis
		return AXES[axis][of] if AXES.has(axis) else "Axis %d" % axis
	return "-"


## A name as it stands in a prompt: "[E]", but a drawn button needs no brackets.
static func framed(name: String) -> String:
	return name if name.unicode_at(0) in range(0xE000, 0xE008) else "[%s]" % name


static func style(joy_name: String) -> Style:
	var low := joy_name.to_lower()
	for word: String in ["nintendo", "switch", "joy-con", "pro controller"]:
		if low.contains(word):
			return Style.NINTENDO
	for word: String in ["playstation", "dualsense", "dualshock", "sony", "ps3", "ps4", "ps5"]:
		if low.contains(word):
			return Style.PLAYSTATION
	return Style.PLAYSTATION if low == "wireless controller" else Style.XBOX  # a PS4 pad's plain name


static func _connected_style() -> Style:
	var pads := Input.get_connected_joypads()
	return style(Input.get_joy_name(pads[0])) if not pads.is_empty() else Style.XBOX
