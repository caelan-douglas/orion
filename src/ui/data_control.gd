extends Control
class_name DataControl

@export var pref : String = ""
@export var action_signal : String = "toggled"

func _ready() -> void:
	connect(action_signal, _on_action)
	
	var loaded_value : Variant = Data.get_pref(pref)
	if loaded_value != null:
		if action_signal == "toggled":
			set("button_pressed", loaded_value as bool)

func _on_action(value : Variant) -> void:
	Data.set_pref(pref, value)
	Data.save_file()
