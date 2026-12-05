extends TestCase

var st: SettingsManager

func before_each() -> void:
	st = SettingsManager.new()
	st.path = "user://test_settings_%d.cfg" % Time.get_ticks_usec()

func after_each() -> void:
	DirAccess.remove_absolute(st.path)
	st.reset_to_defaults()  # restores global engine state (max_fps, volume)
	st.free()

func test_defaults_when_no_file() -> void:
	check_eq(st.load_settings(), ERR_FILE_NOT_FOUND)
	check_near(st.get_value("video/fov"), 75.0)
	check_eq(st.get_value("controls/invert_y"), false)

func test_clamping_and_type_coercion() -> void:
	st.set_value("video/fov", 500)
	check_near(st.get_value("video/fov"), 110.0, 0.001, "fov clamped")
	check_eq(typeof(st.get_value("video/fov")), TYPE_FLOAT, "fov stays float")
	st.set_value("video/max_fps", 144.7)
	check_eq(st.get_value("video/max_fps"), 144, "int coerced")
	st.set_value("video/window_mode", "bogus")
	check_eq(st.get_value("video/window_mode"), "windowed", "invalid enum -> default")
	st.set_value("controls/invert_y", "yes")
	check_eq(st.get_value("controls/invert_y"), false, "string for bool -> default")
	check(not st.set_value("nope/key", 1), "unknown key rejected")

func test_persist_round_trip() -> void:
	st.set_value("controls/invert_y", true)
	st.set_value("audio/master_volume", 0.4)
	check_eq(st.save_settings(), OK)
	var st2 := SettingsManager.new()
	st2.path = st.path
	check_eq(st2.load_settings(), OK)
	check_eq(st2.get_value("controls/invert_y"), true)
	check_near(st2.get_value("audio/master_volume"), 0.4)
	st2.free()

func test_tampered_file_is_sanitized() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("video", "fov", -20.0)
	cfg.set_value("video", "shadow_quality", "ultra")
	cfg.save(st.path)
	st.load_settings()
	check_near(st.get_value("video/fov"), 60.0, 0.001, "clamped low")
	check_eq(st.get_value("video/shadow_quality"), 2, "bad type -> default")

func test_apply_changes_engine_state_and_emits() -> void:
	var got := []
	st.changed.connect(func(k, v): got.append([k, v]))
	st.set_value("video/max_fps", 90)
	check_eq(Engine.max_fps, 90, "max_fps applied")
	st.set_value("audio/master_volume", 0.5)
	check_near(AudioServer.get_bus_volume_db(0), linear_to_db(0.5), 0.01, "volume applied")
	check_eq(got.size(), 2, "changed emitted")
