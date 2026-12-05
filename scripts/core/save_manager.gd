## Versioned, atomic JSON save system. Autoloaded as `Save`.
## Game data is plain Variant data keyed by stable string IDs: never node references.
class_name SaveManager
extends Node

signal saved(slot: int)
signal loaded(slot: int)

const SAVE_VERSION := 1
const MAX_SLOTS := 3

var save_dir := "user://saves"
## Live game state. Systems read/write through the helper methods below.
var data: Dictionary = {}

func _init() -> void:
	reset()

func reset() -> void:
	data = {
		"checkpoint": "",
		"chapter": 1,
		"flags": {},
		"inventory": [],
		"player": {"position": [0.0, 0.0, 0.0], "yaw": 0.0, "health": 100.0},
		"play_time": 0.0,
	}

func set_flag(id: String, value: Variant = true) -> void:
	data.flags[id] = value

func get_flag(id: String, default: Variant = false) -> Variant:
	return data.flags.get(id, default)

func slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [save_dir, slot]

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(slot_path(slot))

## Writes to a .tmp file then renames, so a crash mid-write cannot corrupt an existing save.
func save_game(slot: int) -> Error:
	if slot < 0 or slot >= MAX_SLOTS:
		return ERR_PARAMETER_RANGE_ERROR
	var err := DirAccess.make_dir_recursive_absolute(save_dir)
	if err != OK:
		return err
	var payload := {"version": SAVE_VERSION, "saved_at": Time.get_datetime_string_from_system(true), "data": data}
	var path := slot_path(slot)
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	err = DirAccess.rename_absolute(tmp, path)
	if err != OK:
		return err
	saved.emit(slot)
	return OK

func load_game(slot: int) -> Error:
	var path := slot_path(slot)
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("data") or not parsed.has("version"):
		push_warning("Save slot %d is corrupt; ignoring" % slot)
		return ERR_FILE_CORRUPT
	var version := int(parsed.version)
	if version > SAVE_VERSION:
		push_warning("Save slot %d is from a newer version (%d)" % [slot, version])
		return ERR_FILE_UNRECOGNIZED
	var loaded_data: Dictionary = _migrate(parsed.data, version)
	reset()
	data.merge(loaded_data, true)  # keeps defaults for keys that older saves lack
	loaded.emit(slot)
	return OK

func delete_save(slot: int) -> void:
	if has_save(slot):
		DirAccess.remove_absolute(slot_path(slot))

## Upgrade old save layouts here, one version step at a time.
func _migrate(d: Dictionary, from_version: int) -> Dictionary:
	var v := from_version
	# while v < SAVE_VERSION: match v: 1: ...; v += 1
	return d
