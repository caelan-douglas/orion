extends Node

const MAX_CLIENTS = 8
const AUTH_TIMEOUT = 10.0

var ws_peer := WebSocketMultiplayerPeer.new()
var host : String = "server.caeland.ca"
var port : int = 30815
var is_server : bool = false

func _ready() -> void:
	await get_tree().physics_frame
	if OS.get_cmdline_args().has("--server") || OS.get_cmdline_args().has("--headless"):
		host_server()
		AudioServer.set_bus_mute(0, true)
	#host_server()

func set_address(text : String) -> void:
	host = str(text)

func host_server() -> int:
	is_server = true
	
	# Create ws server
	ws_peer.create_server(port)
	multiplayer.multiplayer_peer = ws_peer
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	_setup_server_auth_callback()
	
	# host always loads the world
	get_tree().change_scene_to_file("res://data/scene/world.tscn")
	
	print("[NetworkHandler] Hosting")
	return OK

func join_server() -> void:
	# on localhost use ws not wss
	# on wss, don't need port (assume it will be setup by server host)
	var join_address : String = "wss://%s" % [host] if host != "localhost" else "ws://%s:%s" % [host, str(port)]
	print("[NetworkHandler] Joining '%s'" % [join_address])
	
	var result := ws_peer.create_client(join_address)
	if result != OK:
		print("[NetworkHandler] Failed to create client: ", error_string(result))
		return
	
	# only send packets to server
	ws_peer.set_target_peer(1)
	multiplayer.multiplayer_peer = ws_peer
	
	_setup_client_auth_callback()

func leave_server() -> void:
	ws_peer.close()

# setup auth callback that runs when peer joins
func _setup_client_auth_callback() -> void:
	var sm := multiplayer as SceneMultiplayer
	if !sm.peer_authentication_failed.is_connected(_on_client_authentication_failed):
		sm.peer_authentication_failed.connect(_on_client_authentication_failed)
	sm.auth_timeout = AUTH_TIMEOUT
	sm.auth_callback = func(peer_id: int, payload: PackedByteArray) -> void:
		sm.send_auth(1, JSON.stringify({"display_name": Data.prefs["display_name"], "version": str(ProjectSettings.get_setting("application/config/version"))}).to_utf8_buffer())
		sm.complete_auth(peer_id)
		get_tree().change_scene_to_file("res://data/scene/world.tscn")

func _on_client_authentication_failed(id : int) -> void:
	print("[NetworkHandler] Join handshake failed")
	get_tree().change_scene_to_file("res://data/scene/main_menu.tscn")

# setup auth callback that runs before peer_connected to verify
# some peer stuff
func _setup_server_auth_callback() -> void:
	if !multiplayer.is_server: return
	
	var sm := multiplayer as SceneMultiplayer
	sm.peer_authenticating.connect(_on_peer_authenticating)
	sm.auth_timeout = AUTH_TIMEOUT
	sm.auth_callback = func(peer_id: int, payload: PackedByteArray) -> void:
		var payload_json : Variant = JSON.parse_string(payload.get_string_from_utf8())

		if payload_json is not Dictionary:
			ws_peer.disconnect_peer(peer_id)
			return
		
		print("[NetworkHandler] Joining peer payload: ", payload_json)
		print("[NetworkHandler] IP of joining peer: ", ws_peer.get_peer_address(peer_id))
		
		# name check
		var display_name := str(payload_json.get("display_name", ""))
		
		if display_name.length() > 16:
			ws_peer.disconnect_peer(peer_id)
			return
		# already in use
		for p : Variant in Context.player_data:
			if Context.player_data[p]["display_name"] == display_name:
				# TODO: send reasons for disconnect to clients
				#var message := sm.send_bytes("Display name already in use!".to_ascii_buffer())
				#print(error_string(message))
				ws_peer.disconnect_peer(peer_id)
				return
		
		# version check
		var version := str(payload_json.get("version", ""))
		if str(version) != str(ProjectSettings.get_setting("application/config/version")):
			ws_peer.disconnect_peer(peer_id)
			return
		
		Context.player_data[str(peer_id)] = {"display_name": display_name, "wave_damage": 0.0}
		sm.complete_auth(peer_id)

func _on_peer_authenticating(id : int) -> void:
	print("[NetworkHandler] Peer handshake")
	var sm := multiplayer as SceneMultiplayer
	sm.send_auth(id, "0".to_ascii_buffer())

func _on_peer_disconnected(id : int) -> void:
	Notification.show_notification.rpc("[color=aqua]%s left." % [Context.player_data[str(id)]["display_name"]], 3000)
	if Context.player_data.has(str(id)):
		print("[NetworkHandler] Peer left: ", Context.player_data[str(id)])
		Context.player_data.erase(str(id))
