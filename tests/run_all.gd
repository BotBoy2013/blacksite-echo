## Headless test runner. No addons needed.
## Run: godot --headless -s res://tests/run_all.gd [-- --filter=name]
## Exit code: 0 if all tests pass, 1 otherwise.
extends SceneTree

const TEST_DIR := "res://tests/unit"

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var filter := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--filter="):
			filter = a.trim_prefix("--filter=")
	var passed := 0
	var failed := 0
	var files := DirAccess.get_files_at(TEST_DIR)
	files.sort()
	for f in files:
		if not (f.begins_with("test_") and f.ends_with(".gd")):
			continue
		var script: GDScript = load(TEST_DIR + "/" + f)
		if script == null:
			printerr("FAIL  could not load ", f)
			failed += 1
			continue
		for m in script.get_script_method_list():
			var name: String = m.name
			if not name.begins_with("test_") or (filter != "" and not (f + "::" + name).contains(filter)):
				continue
			var t: TestCase = script.new()
			t.tree = self
			await t.before_each()
			await t.call(name)
			await t.after_each()
			if t.failures.is_empty():
				passed += 1
				print("ok    ", f, "::", name)
			else:
				failed += 1
				printerr("FAIL  ", f, "::", name)
				for msg in t.failures:
					printerr("        ", msg)
	print("\n%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 or passed == 0 else 0)
