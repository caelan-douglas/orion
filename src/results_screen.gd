extends CanvasLayer

var player_entry : PackedScene = preload("res://data/scene/ui/results_screen_player_entry.tscn")

@export var player_list : GridContainer
@export var client_label : RichTextLabel
@export var total_due_label : RichTextLabel

@onready var animator : AnimationPlayer = $AnimationPlayer
@onready var continue_button : Button = $Continue

func _ready() -> void:
	visible = false
	visibility_changed.connect(_on_visiblity_changed)

func _on_visiblity_changed() -> void:
	if visible:
		animator.play("reveal")
		for id in multiplayer.get_peers():
			var entry : PlayerDataLabel = player_entry.instantiate() as PlayerDataLabel
			entry.id = id
			player_list.add_child(entry)

		if total_due_label != null:
			var total : float = 0
			for id in multiplayer.get_peers():
				var this_id := id
				if this_id == 1: this_id = multiplayer.get_unique_id()
				if !Context.player_data.has(str(this_id)):
					continue
				total += Context.player_data[str(this_id)]["wave_damage"] as float
				
			total_due_label.text = str("$", int(total))
