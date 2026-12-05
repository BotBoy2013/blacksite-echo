## Component: add as a child of any CollisionObject3D (or put on the body itself)
## to make it usable with the player's Interactor. Prompt only shows when can_interact() is true.
class_name Interactable
extends Node

signal interacted(actor: Node)

@export var prompt_text := "Interact"
@export var enabled := true
@export var one_shot := false
## Stable ID for save data (e.g. "ch1_door_lab"). Leave empty if state is not saved.
@export var save_id := ""

var _used := false

func can_interact(_actor: Node) -> bool:
	return enabled and not (one_shot and _used)

func get_prompt() -> String:
	return prompt_text

func interact(actor: Node) -> bool:
	if not can_interact(actor):
		return false
	_used = true
	interacted.emit(actor)
	_on_interact(actor)
	return true

## Override in subclasses for custom behaviour.
func _on_interact(_actor: Node) -> void:
	pass

## Returns the Interactable on a collider (itself or a direct child), or null.
static func find_on(node: Object) -> Interactable:
	if node is Interactable:
		return node
	if node is Node:
		for c in (node as Node).get_children():
			if c is Interactable:
				return c
	return null
