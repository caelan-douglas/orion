extends Node3D

@export var for_player : bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if for_player:
		add_to_group(&"spawnpoint_player")
	else:
		add_to_group(&"spawnpoint_npc")
