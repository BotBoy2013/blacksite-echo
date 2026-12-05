## Base class for headless tests. Methods named test_* are run by tests/run_all.gd.
## A test may be a coroutine (use `await`); `tree` gives access to the SceneTree.
class_name TestCase
extends RefCounted

var tree: SceneTree
var failures: Array[String] = []

func before_each() -> void: pass
func after_each() -> void: pass

func check(cond: bool, msg: String = "check failed") -> void:
	if not cond:
		failures.append(msg)

func check_eq(actual, expected, msg: String = "") -> void:
	if typeof(actual) != typeof(expected) or actual != expected:
		failures.append("%s expected <%s> got <%s>" % [msg, str(expected), str(actual)])

func check_near(actual: float, expected: float, tol: float = 0.001, msg: String = "") -> void:
	if absf(actual - expected) > tol:
		failures.append("%s expected ~%f got %f" % [msg, expected, actual])

func physics_frames(n: int) -> void:
	for i in n:
		await tree.physics_frame
