extends RichTextLabel
class_name PlayerDataLabel

var id : int = 1
@export var display_name : bool = true
@export var wave_damage : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Context.player_data_updated.connect(_update)
	_update()

func _update() -> void:
	# client will not find itself in peers list so
	# use 1 as placeholder (server has no player data anyway)
	if id == 1:
		id = multiplayer.get_unique_id()
	
	if !Context.player_data.has(str(id)):
		text = "---"
		return
	
	text = ""
	
	var data : Dictionary = Context.player_data[str(id)]
	if display_name:
		text += str(data["display_name"])
	if wave_damage:
		if text != "": text += "\n"
		text += str("Paycheque $", int(data["wave_damage"] as float))
