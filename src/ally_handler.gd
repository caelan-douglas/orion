extends Node

const SHIP := preload("res://data/ship/npc_ship.tscn")

var max_allies : int = 4

var player_count: int:
	get:
		return multiplayer.get_peers().size()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !multiplayer.is_server(): return
	
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

func _on_peer_connected(_id : int) -> void:
	if !multiplayer.is_server(): return
	
	_update_allies()
	
func _on_peer_disconnected(_id : int) -> void:
	if !multiplayer.is_server(): return
	
	_update_allies()

func _update_allies() -> void:
	var should_have_allies : int = clampi(max_allies - player_count - get_tree().get_nodes_in_group(&"ally_ships").size(), -max_allies, max_allies)
	
	if should_have_allies < 0:
		for i in absi(should_have_allies):
			var ally : NPCShip = get_tree().get_nodes_in_group(&"ally_ships")[-1]
			if ally != null:
				ally.queue_free()
	elif should_have_allies > 0:
		for i in should_have_allies:
			var ship_i := SHIP.instantiate() as NPCShip
			ship_i.type = NPCShip.NPCType.ALLY
			get_tree().current_scene.add_child(ship_i, true)
