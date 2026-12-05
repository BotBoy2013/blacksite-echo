extends TestCase

const REQUIRED_ACTIONS := ["move_forward", "move_back", "move_left", "move_right",
	"look_up", "look_down", "look_left", "look_right",
	"jump", "sprint", "crouch", "interact", "flashlight", "pause"]

func test_renderer_is_forward_plus() -> void:
	check_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method"), "forward_plus")

func test_engine_is_4_3() -> void:
	var v := Engine.get_version_info()
	check(v.major == 4 and v.minor == 3, "engine %s" % v.string)

func test_input_actions_exist_with_keyboard_binding() -> void:
	for a in REQUIRED_ACTIONS:
		check(InputMap.has_action(a), "missing action " + a)
	for a in ["move_forward", "jump", "interact", "pause"]:
		var has_key := InputMap.action_get_events(a).any(func(e): return e is InputEventKey)
		check(has_key, a + " has no keyboard binding")

func test_deliberate_failure_is_reported() -> void:
	var probe := TestCase.new()
	probe.check_eq(1, 2)
	check_eq(probe.failures.size(), 1, "runner must record failures")
