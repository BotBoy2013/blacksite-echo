extends TestCase

var sm: SaveManager

func before_each() -> void:
	sm = SaveManager.new()
	sm.save_dir = "user://test_saves_%d" % Time.get_ticks_usec()

func after_each() -> void:
	for s in SaveManager.MAX_SLOTS:
		sm.delete_save(s)
	DirAccess.remove_absolute(sm.save_dir)
	sm.free()

func test_round_trip() -> void:
	sm.set_flag("door_a_open")
	sm.data.inventory.append("keycard_blue")
	sm.data.player.position = [1.5, 0.0, -3.0]
	sm.data.checkpoint = "ch1_cp2"
	check_eq(sm.save_game(0), OK, "save")
	sm.reset()
	check_eq(sm.get_flag("door_a_open"), false, "reset clears")
	check_eq(sm.load_game(0), OK, "load")
	check_eq(sm.get_flag("door_a_open"), true, "flag")
	check_eq(sm.data.inventory, ["keycard_blue"], "inventory")
	check_eq(sm.data.checkpoint, "ch1_cp2", "checkpoint")
	check_near(sm.data.player.position[2], -3.0)

func test_no_tmp_file_left_behind() -> void:
	sm.save_game(1)
	check(sm.has_save(1), "slot exists")
	check(not FileAccess.file_exists(sm.slot_path(1) + ".tmp"), "tmp removed")

func test_overwrite_existing_save() -> void:
	sm.data.chapter = 1
	sm.save_game(0)
	sm.data.chapter = 2
	check_eq(sm.save_game(0), OK, "overwrite")
	sm.reset()
	sm.load_game(0)
	check_eq(int(sm.data.chapter), 2)

func test_missing_and_corrupt_and_future_saves() -> void:
	check_eq(sm.load_game(2), ERR_FILE_NOT_FOUND, "missing")
	DirAccess.make_dir_recursive_absolute(sm.save_dir)
	var f := FileAccess.open(sm.slot_path(2), FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	sm.set_flag("keep_me")
	check_eq(sm.load_game(2), ERR_FILE_CORRUPT, "corrupt")
	check_eq(sm.get_flag("keep_me"), true, "corrupt load must not wipe state")
	f = FileAccess.open(sm.slot_path(2), FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 999, "data": {}}))
	f.close()
	check_eq(sm.load_game(2), ERR_FILE_UNRECOGNIZED, "future version")

func test_old_save_missing_keys_gets_defaults() -> void:
	DirAccess.make_dir_recursive_absolute(sm.save_dir)
	var f := FileAccess.open(sm.slot_path(0), FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 1, "data": {"chapter": 3}}))
	f.close()
	check_eq(sm.load_game(0), OK)
	check_eq(int(sm.data.chapter), 3)
	check(sm.data.has("inventory") and sm.data.has("player"), "defaults filled in")

func test_invalid_slot_rejected() -> void:
	check_eq(sm.save_game(-1), ERR_PARAMETER_RANGE_ERROR)
	check_eq(sm.save_game(SaveManager.MAX_SLOTS), ERR_PARAMETER_RANGE_ERROR)
