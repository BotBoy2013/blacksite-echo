extends TestCase

const PlayerScene := preload("res://scenes/player/player.tscn")

var world: Node3D
var player: PlayerController

func _box(size: Vector3, pos: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	body.position = pos
	world.add_child(body)
	return body

func before_each() -> void:
	world = Node3D.new()
	tree.root.add_child(world)
	_box(Vector3(40, 1, 40), Vector3(0, -0.5, 0))  # floor, top at y=0
	player = PlayerScene.instantiate()
	player.use_device_input = false
	player.position = Vector3(0, 0.05, 0)
	world.add_child(player)
	await physics_frames(10)

func after_each() -> void:
	world.queue_free()
	await tree.process_frame

func test_lands_on_floor() -> void:
	check(player.is_on_floor(), "on floor")
	check_near(player.global_position.y, 0.0, 0.05, "feet at y=0")

func test_walks_forward_at_walk_speed() -> void:
	player.move_input = Vector2(0, 1)
	await physics_frames(60)
	check(player.global_position.z < -2.5, "moved forward (-Z), z=%f" % player.global_position.z)
	var hs := Vector2(player.velocity.x, player.velocity.z).length()
	check_near(hs, player.walk_speed, 0.1, "walk speed")

func test_sprint_faster_and_only_forward() -> void:
	player.move_input = Vector2(0, 1)
	player.wants_sprint = true
	await physics_frames(60)
	check_near(Vector2(player.velocity.x, player.velocity.z).length(), player.sprint_speed, 0.1, "sprint")
	player.move_input = Vector2(1, 0)
	await physics_frames(60)
	check_near(Vector2(player.velocity.x, player.velocity.z).length(), player.walk_speed, 0.1, "no strafe sprint")

func test_movement_follows_yaw() -> void:
	player.apply_look(Vector2(PI / 2.0, 0))  # turn right 90°
	player.move_input = Vector2(0, 1)
	await physics_frames(40)
	check(player.global_position.x > 1.5, "forward now +X, x=%f" % player.global_position.x)
	check(absf(player.global_position.z) < 0.2, "no drift in z")

func test_stops_when_input_released() -> void:
	player.move_input = Vector2(0, 1)
	await physics_frames(30)
	player.move_input = Vector2.ZERO
	await physics_frames(40)
	check(Vector2(player.velocity.x, player.velocity.z).length() < 0.05, "stopped")

func test_jump() -> void:
	player.wants_jump = true
	await physics_frames(10)
	check(player.global_position.y > 0.5, "airborne y=%f" % player.global_position.y)
	await physics_frames(80)
	check(player.is_on_floor(), "landed again")

func test_pitch_clamped() -> void:
	player.apply_look(Vector2(0, -10.0))
	check_near(player.head.rotation.x, deg_to_rad(88.0), 0.001, "look up clamp")
	player.apply_look(Vector2(0, 20.0))
	check_near(player.head.rotation.x, deg_to_rad(-88.0), 0.001, "look down clamp")

func test_crouch_lowers_and_slows_and_blocked_by_ceiling() -> void:
	player.wants_crouch = true
	player.move_input = Vector2(0, 1)
	await physics_frames(60)
	check(player.is_crouching, "crouching")
	check_near(player.current_height, player.crouch_height, 0.01, "crouch height")
	check_near(Vector2(player.velocity.x, player.velocity.z).length(), player.crouch_speed, 0.1, "crouch speed")
	# Stop under a 1.3 m ceiling, release crouch: must stay crouched.
	player.move_input = Vector2.ZERO
	_box(Vector3(4, 0.2, 4), player.global_position + Vector3(0, 1.4, 0))
	await physics_frames(20)
	player.wants_crouch = false
	await physics_frames(30)
	check(player.is_crouching, "ceiling keeps player crouched")
	# Move out from under it (stay crouched while moving), then stand.
	player.wants_crouch = true
	player.move_input = Vector2(0, 1)
	await physics_frames(150)
	player.wants_crouch = false
	player.move_input = Vector2.ZERO
	await physics_frames(60)
	check(not player.is_crouching, "stands when clear")
	check_near(player.current_height, player.stand_height, 0.01, "stand height")

func test_interaction_focus_and_use() -> void:
	var target := _box(Vector3(1, 2, 1), Vector3(0, 1, -1.5))
	var it := Interactable.new()
	it.prompt_text = "Open"
	it.one_shot = true
	target.add_child(it)
	var focused := []
	player.interaction_focus_changed.connect(func(t): focused.append(t))
	await physics_frames(3)
	check(player.interactor.current == it, "focused on interactable")
	check_eq(focused.back(), it, "focus signal")
	var used := []
	it.interacted.connect(func(a): used.append(a))
	check(player.interactor.try_interact(), "interact succeeds")
	check_eq(used.size(), 1)
	check(used[0] == player, "actor is player")
	await physics_frames(2)
	check(player.interactor.current == null, "one-shot no longer focusable -> prompt hidden")
	check(not player.interactor.try_interact(), "cannot reuse one-shot")

func test_no_focus_when_out_of_range_or_disabled() -> void:
	var far := _box(Vector3(1, 2, 1), Vector3(0, 1, -5))
	var it := Interactable.new()
	far.add_child(it)
	await physics_frames(3)
	check(player.interactor.current == null, "out of range")
	far.position.z = -1.5
	it.enabled = false
	await physics_frames(3)
	check(player.interactor.current == null, "disabled ignored")
	it.enabled = true
	await physics_frames(3)
	check(player.interactor.current == it, "re-enabled focusable")

func test_flashlight_toggle() -> void:
	check(not player.flashlight.visible, "off by default")
	player.toggle_flashlight()
	check(player.flashlight.visible, "on")

func test_fov_follows_settings() -> void:
	var s := tree.root.get_node_or_null("Settings") as SettingsManager
	if s == null:
		failures.append("Settings autoload missing in test tree")
		return
	var old: float = s.get_value("video/fov")
	s.set_value("video/fov", 90.0)
	check_near(player.camera.fov, 90.0, 0.01, "fov updated live")
	s.set_value("video/fov", old)

func test_sandbox_scene_loads_and_player_lands() -> void:
	var scene: Node3D = load("res://scenes/levels/sandbox.tscn").instantiate()
	world.add_child(scene)
	await physics_frames(30)
	var p: PlayerController = scene.get_node("Player")
	p.use_device_input = false
	check(p.is_on_floor(), "player lands on sandbox floor")
	check(scene.get_node("HUD/Prompt").visible == false, "prompt hidden with nothing focused")
	scene.queue_free()
