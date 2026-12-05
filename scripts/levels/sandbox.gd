## Phase 1 test room: floor, walls, a low crawlspace, jump box and a light switch.
## Geometry is built in code (CSG) so it is easy to tweak and has no asset deps.
extends Node3D

@onready var player: PlayerController = $Player
@onready var hud: HUD = $HUD

func _ready() -> void:
	_box(Vector3(20, 0.2, 20), Vector3(0, -0.1, 0), Color(0.25, 0.25, 0.27))  # floor
	for w in [[Vector3(20, 4, 0.3), Vector3(0, 2, -10)], [Vector3(20, 4, 0.3), Vector3(0, 2, 10)],
			[Vector3(0.3, 4, 20), Vector3(-10, 2, 0)], [Vector3(0.3, 4, 20), Vector3(10, 2, 0)]]:
		_box(w[0], w[1], Color(0.35, 0.36, 0.38))
	_box(Vector3(3, 0.3, 4), Vector3(5, 1.35, -5), Color(0.4, 0.3, 0.25))  # crawlspace roof (1.2 m gap)
	_box(Vector3(1, 0.6, 1), Vector3(-4, 0.3, -4), Color(0.3, 0.4, 0.3))   # jump box
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 3.2, -6)
	lamp.omni_range = 12.0
	lamp.shadow_enabled = true
	add_child(lamp)
	var panel := _box(Vector3(0.3, 0.4, 0.1), Vector3(-2, 1.3, -9.8), Color(0.8, 0.7, 0.2))
	var sw := LightSwitch.new()
	sw.light = lamp
	sw.save_id = "sandbox_lamp_on"
	panel.add_child(sw)
	hud.bind_player(player)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _box(size: Vector3, pos: Vector3, color: Color) -> CSGBox3D:
	var b := CSGBox3D.new()
	b.size = size
	b.position = pos
	b.use_collision = true
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	b.material = m
	add_child(b)
	return b
