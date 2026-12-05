## Regenerates the [input] section of project.godot.
## Run: godot --headless -s res://tools/build/gen_input_map.gd
## Edit ACTIONS below, never hand-edit the serialized events in project.godot.
extends SceneTree

const ACTIONS := {
	"move_forward": {"keys": [KEY_W], "axes": [[JOY_AXIS_LEFT_Y, -1.0]]},
	"move_back": {"keys": [KEY_S], "axes": [[JOY_AXIS_LEFT_Y, 1.0]]},
	"move_left": {"keys": [KEY_A], "axes": [[JOY_AXIS_LEFT_X, -1.0]]},
	"move_right": {"keys": [KEY_D], "axes": [[JOY_AXIS_LEFT_X, 1.0]]},
	"look_up": {"axes": [[JOY_AXIS_RIGHT_Y, -1.0]]},
	"look_down": {"axes": [[JOY_AXIS_RIGHT_Y, 1.0]]},
	"look_left": {"axes": [[JOY_AXIS_RIGHT_X, -1.0]]},
	"look_right": {"axes": [[JOY_AXIS_RIGHT_X, 1.0]]},
	"jump": {"keys": [KEY_SPACE], "buttons": [JOY_BUTTON_A]},
	"sprint": {"keys": [KEY_SHIFT], "buttons": [JOY_BUTTON_LEFT_STICK]},
	"crouch": {"keys": [KEY_CTRL, KEY_C], "buttons": [JOY_BUTTON_B]},
	"interact": {"keys": [KEY_E], "buttons": [JOY_BUTTON_X]},
	"flashlight": {"keys": [KEY_F], "buttons": [JOY_BUTTON_Y]},
	"pause": {"keys": [KEY_ESCAPE], "buttons": [JOY_BUTTON_START]},
}

func _initialize() -> void:
	for action: String in ACTIONS:
		var spec: Dictionary = ACTIONS[action]
		var events: Array = []
		for k in spec.get("keys", []):
			var e := InputEventKey.new()
			e.physical_keycode = k
			events.append(e)
		for b in spec.get("buttons", []):
			var e := InputEventJoypadButton.new()
			e.button_index = b
			events.append(e)
		for a in spec.get("axes", []):
			var e := InputEventJoypadMotion.new()
			e.axis = a[0]
			e.axis_value = a[1]
			events.append(e)
		for e in events:
			e.device = -1  # accept every keyboard/controller
		var dz := 0.2 if spec.has("axes") else 0.5
		ProjectSettings.set_setting("input/" + action, {"deadzone": dz, "events": events})
	var err := ProjectSettings.save()
	print("gen_input_map: ", ACTIONS.size(), " actions, save err=", err)
	quit(err)
