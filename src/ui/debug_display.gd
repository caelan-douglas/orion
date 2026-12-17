extends Label

@export var fps : bool = true
@export var draw_calls : bool = true
var ping_ms_sent : float = 0
var ping_ms : float = 0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	text = ""
	if fps:
		text += str("fps: ", Engine.get_frames_per_second(), "\n")
	if draw_calls:
		text += str("dc:  ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "\n")
	text += str("ping:  ", ping_ms, "\n")

func _ready() -> void:
	_ping_update()
	multiplayer.server_disconnected.connect(func() -> void: ping_ms_sent = 0)

func _ping_update() -> void:
	await get_tree().create_timer(2).timeout
	if multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		if ping_ms_sent != 0:
			ping_ms = Time.get_ticks_msec() - ping_ms_sent
			_ping_update()
			return
		if multiplayer.get_unique_id() != 1:
			ping_ms_sent = Time.get_ticks_msec()
			ping_server.rpc_id(1)
		else:
			# server shows 0 ping
			ping_ms = 0
	_ping_update()

@rpc("any_peer", "call_remote", "reliable")
func ping_server() -> void:
	receive_ping.rpc_id(multiplayer.get_remote_sender_id())

@rpc("any_peer", "call_remote", "reliable")
func receive_ping() -> void:
	ping_ms = Time.get_ticks_msec() - ping_ms_sent
	ping_ms_sent = 0
