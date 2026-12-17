extends Label

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	text = "LEFT %s" % [Context.wave_handler.ships_left]
