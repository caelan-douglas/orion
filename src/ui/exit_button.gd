extends Button


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	NetworkManager.leave_server()
	get_tree().change_scene_to_file("res://data/scene/main_menu.tscn")
