## Ray from the camera that tracks the Interactable under the crosshair.
class_name Interactor
extends RayCast3D

signal focus_changed(target: Interactable)

var actor: Node
var current: Interactable

func _ready() -> void:
	if actor == null:
		actor = owner
	enabled = true

func _physics_process(_delta: float) -> void:
	refresh()

func refresh() -> void:
	force_raycast_update()
	var found: Interactable = null
	if is_colliding():
		found = Interactable.find_on(get_collider())
		if found and not found.can_interact(actor):
			found = null
	if found != current:
		current = found
		focus_changed.emit(current)

func try_interact() -> bool:
	refresh()
	return current != null and current.interact(actor)
