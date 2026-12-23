extends Node
class_name World

const SHIP := preload("res://data/ship/player_ship.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if multiplayer.is_server():
		_on_host()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_window().focus_exited.connect(_on_window_focus_exited)

func _on_window_focus_exited() -> void:
	Context.paused = true

func _on_host() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	# TODO: debug
	$HUD/ServerText.visible = true

func _on_peer_connected(id : int) -> void:
	spawn_ship(id)
	Notification.show_notification.rpc("[color=aqua]%s joined." % [Context.player_data[str(id)]["display_name"]], 3000)
	
func _on_peer_disconnected(id : int) -> void:
	delete_ship(id)
	
func spawn_ship(id : int) -> void:
	if !multiplayer.is_server():
		return
	
	var ship_i := SHIP.instantiate() as Ship
	ship_i.name = str(id)
	ship_i.display_name = Context.player_data[str(id)]["display_name"]
	add_child(ship_i)
	Context.update_peer_data()

func delete_ship(id : int) -> void:
	if !multiplayer.is_server():
		return
	
	get_node(str(id)).queue_free()
	Context.update_peer_data()
