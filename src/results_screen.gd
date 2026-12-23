extends CanvasLayer

var player_entry : PackedScene = preload("res://data/scene/ui/results_screen_player_entry.tscn")

@export var player_list : GridContainer
@export var client_label : RichTextLabel
@export var total_due_label : RichTextLabel
@export var continue_button : Button

@onready var animator : AnimationPlayer = $AnimationPlayer

var vote : Vote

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
		
		vote = Vote.new()
		add_child(vote, true)
		continue_button.pressed.connect(vote.cast_uncast.rpc_id.bind(1))
		vote.vote_cast.connect(_on_vote_cast)
		vote.vote_finished.connect(_on_vote_finished)
		_on_vote_cast()

func _on_vote_cast() -> void:
	continue_button.text = "Continue %s/%s" % [vote.votes.size(), multiplayer.get_peers().size()]

func _on_vote_finished() -> void:
	visible = false
	Context.wave_handler.reset()
	#if multiplayer.is_server():
	#	get_tree().change_scene_to_file("res://data/scene/world.tscn")
