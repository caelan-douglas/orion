extends Label

enum InfoType {
	ENEMIES_LEFT,
	WAVE_DAMAGE,
	LIVES_LEFT
}

@export var show_what : InfoType

func _ready() -> void:
	Context.player_data_updated.connect(_on_player_data_updated)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if show_what == InfoType.ENEMIES_LEFT:
		text = "LEFT %s" % [Context.wave_handler.ships_left]
	if show_what == InfoType.LIVES_LEFT:
		text = "TEAM LIVES %s" % [Context.wave_handler.team_lives]

func _on_player_data_updated() -> void:
	if show_what == InfoType.WAVE_DAMAGE:
		if Context.player_data.has(str(multiplayer.get_unique_id())):
			if Context.player_data[str(multiplayer.get_unique_id())].has("wave_damage"):
				text = "DMG $%s" % [int(Context.player_data[str(multiplayer.get_unique_id())]["wave_damage"] as float)]
