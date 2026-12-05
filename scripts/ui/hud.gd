## Crosshair + interaction prompt. Prompt is shown only while a usable target is focused.
class_name HUD
extends CanvasLayer

@onready var prompt: Label = $Prompt

func bind_player(p: PlayerController) -> void:
	p.interaction_focus_changed.connect(_on_focus)
	_on_focus(null)

func _on_focus(target: Interactable) -> void:
	prompt.visible = target != null
	if target:
		var key := _first_key("interact")
		prompt.text = "[%s] %s" % [key, target.get_prompt()]

func _first_key(action: String) -> String:
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			return OS.get_keycode_string(e.physical_keycode)
	return "?"

func _process(_delta: float) -> void:
	# Prompt text can change after interacting (e.g. on/off); keep it fresh.
	var p := get_tree().get_first_node_in_group("player") as PlayerController
	if p and p.interactor.current:
		prompt.text = "[%s] %s" % [_first_key("interact"), p.interactor.current.get_prompt()]
