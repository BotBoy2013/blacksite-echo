## Example Interactable: toggles a light and records its state in the save data.
class_name LightSwitch
extends Interactable

@export var light: Light3D

func _ready() -> void:
	prompt_text = "Turn off light" if light and light.visible else "Turn on light"

func _on_interact(_actor: Node) -> void:
	if light == null:
		return
	light.visible = not light.visible
	prompt_text = "Turn off light" if light.visible else "Turn on light"
	var save := get_node_or_null("/root/Save") as SaveManager
	if save and save_id != "":
		save.set_flag(save_id, light.visible)
