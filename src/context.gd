extends Node
signal player_data_updated

var is_using_controller : bool
var display_name : String = "Pilot %s" % [randi_range(0, 1024)]:
	set(val):
		display_name = val
		Data.save_file()
# TODO: only on server right now
var player_data : Dictionary = {}
var paused : bool:
	get:
		if pause_hud == null: return false
		
		return pause_hud.visible
	set(val):
		if pause_hud == null: return
		
		pause_hud.visible = val

var camera : Camera
var player : PlayerShip
var wave_handler : WaveHandler

var hud : HUD
var pause_hud : PauseHUD

## Call to server to get data for a given peer id
@rpc("any_peer", "call_remote", "reliable")
func update_peer_data() -> void:
	if !multiplayer.is_server():
		return
	print("[Context] Server: Peer %s asked for player data" % [multiplayer.get_remote_sender_id()])
	# called by server, broadcast to all
	if multiplayer.get_remote_sender_id() == 1:
		recieve_peer_data.rpc(JSON.stringify(player_data))
	# called by a peer
	else:
		recieve_peer_data.rpc_id(multiplayer.get_remote_sender_id(), JSON.stringify(player_data))

@rpc("authority", "call_remote", "reliable")
func recieve_peer_data(data : String) -> void:
	print("[Context] Peer recieved player data: ", JSON.parse_string(data))
	player_data = JSON.parse_string(data)
	emit_signal("player_data_updated")

func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouse:
		is_using_controller = false
	elif event is InputEventJoypadButton or InputEventJoypadMotion:
		is_using_controller = true
