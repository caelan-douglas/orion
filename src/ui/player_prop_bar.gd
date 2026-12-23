extends ProgressBar

@export var prop : String = "shield"
@export var prop_max : String = ""
@export var over_value : int = -1
@export var under_value : int = -1
@export var over_under_colour : Color = Color.RED

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Context.player == null: return
	
	value = Context.player.get(prop) as int
	if prop_max != "":
		max_value = Context.player.get(prop_max) as int
	self_modulate = Color.WHITE
	if over_value > 0:
		if value > over_value:
			self_modulate = over_under_colour
	if under_value > 0:
		if value < under_value:
			self_modulate = over_under_colour
