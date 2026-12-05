## First-person controller: walk / sprint / crouch / jump, mouse + gamepad look,
## flashlight and interaction. Input is gathered into plain variables so tests
## (and later cutscenes/AI) can drive it by setting them with `use_device_input = false`.
class_name PlayerController
extends CharacterBody3D

signal interaction_focus_changed(target: Interactable)

@export var walk_speed := 3.2
@export var sprint_speed := 5.6
@export var crouch_speed := 1.6
@export var acceleration := 12.0
@export var air_control := 0.25
@export var jump_velocity := 4.2
@export var stand_height := 1.75
@export var crouch_height := 1.0
@export var crouch_transition := 10.0
@export var eye_offset := 0.12  # eye distance below top of capsule
@export var head_bob_amount := 0.035
@export var head_bob_freq := 1.9  # steps per metre factor

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interactor: Interactor = $Head/Camera3D/Interactor
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var ceiling_check: ShapeCast3D = $CeilingCheck

var use_device_input := true
var move_input := Vector2.ZERO  # x = right, y = forward
var wants_jump := false
var wants_sprint := false
var wants_crouch := false

var is_crouching := false
var current_height := 1.75
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _bob_time := 0.0

func _ready() -> void:
	current_height = stand_height
	_apply_height()
	interactor.actor = self
	interactor.add_exception(self)
	interactor.focus_changed.connect(func(t): interaction_focus_changed.emit(t))
	var settings := _settings()
	if settings:
		camera.fov = settings.get_value("video/fov")
		settings.changed.connect(_on_setting_changed)

func _settings() -> SettingsManager:
	return get_node_or_null("/root/Settings") as SettingsManager

func _setting(key: String) -> Variant:
	var s := _settings()
	return s.get_value(key) if s else SettingsManager.DEFAULTS[key]

func _on_setting_changed(key: String, value: Variant) -> void:
	if key == "video/fov":
		camera.fov = value

func _unhandled_input(event: InputEvent) -> void:
	if not use_device_input:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		apply_look(event.relative * float(_setting("controls/mouse_sensitivity")))
	elif event.is_action_pressed("interact"):
		interactor.try_interact()
	elif event.is_action_pressed("flashlight"):
		toggle_flashlight()

## delta in radians: x = yaw (right positive), y = pitch (down positive).
func apply_look(delta: Vector2) -> void:
	if _setting("controls/invert_y"):
		delta.y = -delta.y
	rotate_y(-delta.x)
	head.rotation.x = clampf(head.rotation.x - delta.y, deg_to_rad(-88.0), deg_to_rad(88.0))

func toggle_flashlight() -> void:
	flashlight.visible = not flashlight.visible

func _gather_device_input(delta: float) -> void:
	move_input = Input.get_vector("move_left", "move_right", "move_back", "move_forward")
	wants_jump = Input.is_action_just_pressed("jump")
	wants_sprint = Input.is_action_pressed("sprint")
	wants_crouch = Input.is_action_pressed("crouch")
	var stick := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if stick != Vector2.ZERO:
		apply_look(stick * float(_setting("controls/gamepad_sensitivity")) * delta)

func _physics_process(delta: float) -> void:
	if use_device_input:
		_gather_device_input(delta)
	_update_crouch(delta)

	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif wants_jump and not is_crouching:
		velocity.y = jump_velocity
	wants_jump = false

	var speed := walk_speed
	if is_crouching:
		speed = crouch_speed
	elif wants_sprint and move_input.y > 0.1:
		speed = sprint_speed
	var dir := (transform.basis * Vector3(move_input.x, 0.0, -move_input.y))
	dir.y = 0.0
	dir = dir.normalized() * minf(move_input.length(), 1.0)
	var target := dir * speed
	var accel := acceleration * (1.0 if is_on_floor() else air_control)
	var horiz := Vector2(velocity.x, velocity.z).lerp(Vector2(target.x, target.z), clampf(accel * delta, 0.0, 1.0))
	velocity.x = horiz.x
	velocity.z = horiz.y
	move_and_slide()
	_update_head_bob(delta, horiz.length())

func _update_crouch(delta: float) -> void:
	if wants_crouch:
		is_crouching = true
	elif is_crouching:
		ceiling_check.force_shapecast_update()
		if not ceiling_check.is_colliding():
			is_crouching = false
	var target_h := crouch_height if is_crouching else stand_height
	if not is_equal_approx(current_height, target_h):
		current_height = move_toward(current_height, target_h, crouch_transition * delta * absf(stand_height - crouch_height) * 0.5 + 0.0001)
		_apply_height()

func _apply_height() -> void:
	var capsule := collider.shape as CapsuleShape3D
	capsule.height = current_height
	collider.position.y = current_height * 0.5
	head.position.y = current_height - eye_offset
	ceiling_check.position.y = current_height
	ceiling_check.target_position = Vector3(0, stand_height - current_height + 0.05, 0)

func _update_head_bob(delta: float, ground_speed: float) -> void:
	if is_on_floor() and ground_speed > 0.5:
		_bob_time += delta * ground_speed * head_bob_freq
		camera.position.y = sin(_bob_time * TAU * 0.5) * head_bob_amount
	else:
		camera.position.y = move_toward(camera.position.y, 0.0, delta * 0.3)
