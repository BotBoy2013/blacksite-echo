## Player settings persisted to user://settings.cfg. Autoloaded as `Settings`.
## Read with get_value(); change with set_value() which validates, applies and emits `changed`.
class_name SettingsManager
extends Node

signal changed(key: String, value: Variant)

const DEFAULTS := {
	"controls/mouse_sensitivity": 0.0025,  # radians per pixel
	"controls/gamepad_sensitivity": 3.0,    # radians per second at full stick
	"controls/invert_y": false,
	"video/fov": 75.0,
	"video/window_mode": "windowed",  # windowed | fullscreen | borderless
	"video/vsync": true,
	"video/max_fps": 0,  # 0 = unlimited
	"video/shadow_quality": 2,  # 0 low .. 3 ultra
	"audio/master_volume": 1.0,  # linear 0..1
}
const RANGES := {
	"controls/mouse_sensitivity": [0.0002, 0.02],
	"controls/gamepad_sensitivity": [0.5, 10.0],
	"video/fov": [60.0, 110.0],
	"video/max_fps": [0, 500],
	"video/shadow_quality": [0, 3],
	"audio/master_volume": [0.0, 1.0],
}
const WINDOW_MODES := ["windowed", "fullscreen", "borderless"]

var path := "user://settings.cfg"
var _values: Dictionary = DEFAULTS.duplicate()

func _ready() -> void:
	load_settings()
	apply_all()

func get_value(key: String) -> Variant:
	return _values.get(key, DEFAULTS.get(key))

func set_value(key: String, value: Variant) -> bool:
	if not DEFAULTS.has(key):
		push_warning("Unknown setting " + key)
		return false
	var v: Variant = _sanitize(key, value)
	_values[key] = v
	_apply(key, v)
	changed.emit(key, v)
	return true

func reset_to_defaults() -> void:
	for k in DEFAULTS:
		set_value(k, DEFAULTS[k])

func save_settings() -> Error:
	var cfg := ConfigFile.new()
	for k: String in _values:
		var parts := k.split("/")
		cfg.set_value(parts[0], parts[1], _values[k])
	return cfg.save(path)

func load_settings() -> Error:
	_values = DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	var err := cfg.load(path)
	if err != OK:
		return err
	for k: String in DEFAULTS:
		var parts := k.split("/")
		if cfg.has_section_key(parts[0], parts[1]):
			_values[k] = _sanitize(k, cfg.get_value(parts[0], parts[1]))
	return OK

func apply_all() -> void:
	for k in _values:
		_apply(k, _values[k])

## Coerces to the default's type and clamps to range; bad values fall back to default.
func _sanitize(key: String, value: Variant) -> Variant:
	var def: Variant = DEFAULTS[key]
	match typeof(def):
		TYPE_BOOL:
			return bool(value) if typeof(value) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT] else def
		TYPE_INT, TYPE_FLOAT:
			if not typeof(value) in [TYPE_INT, TYPE_FLOAT]:
				return def
			var n: Variant = int(value) if typeof(def) == TYPE_INT else float(value)
			if RANGES.has(key):
				n = clamp(n, RANGES[key][0], RANGES[key][1])
			return n
		TYPE_STRING:
			if key == "video/window_mode":
				return value if value in WINDOW_MODES else def
			return str(value)
	return def

func _apply(key: String, v: Variant) -> void:
	var headless := DisplayServer.get_name() == "headless"
	match key:
		"audio/master_volume":
			AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.0001)))
		"video/max_fps":
			Engine.max_fps = v
		"video/vsync":
			if not headless:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if v else DisplayServer.VSYNC_DISABLED)
		"video/window_mode":
			if not headless:
				var mode := DisplayServer.WINDOW_MODE_WINDOWED
				if v == "fullscreen": mode = DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
				elif v == "borderless": mode = DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(mode)
		"video/shadow_quality":
			var sizes := [1024, 2048, 4096, 8192]
			RenderingServer.directional_shadow_atlas_set_size(sizes[v], true)
		# fov / controls are read by the player via get_value() and the `changed` signal.
