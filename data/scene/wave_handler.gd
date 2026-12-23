extends Node
class_name WaveHandler

const SHIP := preload("res://data/ship/npc_ship.tscn")

@onready var spawnpoints : Array = get_tree().get_nodes_in_group(&"spawnpoint_npc")
@onready var results_screen : CanvasLayer = $ResultsScreen

var wave : int = 0
var team_lives : int = 3:
	set(val):
		team_lives = val
		if team_lives < 0:
			_end()

var ships_left : int = 0
var base_ships : int = 12
var additional_ships_per_wave : int = 4

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var ms : MultiplayerSynchronizer = MultiplayerSynchronizer.new()
	ms.set_multiplayer_authority(1)
	ms.replication_config = SceneReplicationConfig.new()
	ms.replication_config.add_property(^"ships_left".get_as_property_path())
	ms.replication_config.property_set_replication_mode(^"ships_left".get_as_property_path(), SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
	ms.replication_config.add_property(^"team_lives".get_as_property_path())
	ms.replication_config.property_set_replication_mode(^"team_lives".get_as_property_path(), SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
	add_child(ms, true)
	
	Context.wave_handler = self
	_next_wave()

func _wave() -> void:
	if !multiplayer.is_server(): return
	if team_lives < 0: return
	
	await get_tree().create_timer(1).timeout
	
	ships_left = 0
	for ship : NPCShip in get_tree().get_nodes_in_group(&"enemy_ships"):
		if ship.shield > 0:
			ships_left += 1
	
	if ships_left > 0:
		_wave()
		return
	
	_next_wave()

func _next_wave() -> void:
	if !multiplayer.is_server(): return
	
	wave += 1
	
	for i in base_ships + (additional_ships_per_wave * wave):
		var ship_i := SHIP.instantiate() as Ship
		get_tree().current_scene.add_child.call_deferred(ship_i, true)
	
	_wave()

func _end() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	results_screen.visible = true
