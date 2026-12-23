extends Node
class_name Vote
signal vote_finished
signal vote_cast

var votes : Array[int] = []

func _ready() -> void:
	set_multiplayer_authority(1)

@rpc("any_peer", "call_local", "reliable")
func cast_uncast() -> void:
	if !multiplayer.is_server(): return
	
	if !votes.has(multiplayer.get_remote_sender_id()):
		votes.append(multiplayer.get_remote_sender_id())
	else:
		votes.erase(multiplayer.get_remote_sender_id())
	vote_cast_rpc.rpc(votes)
	emit_signal("vote_cast")
	
	# TODO: multiple options
	if votes.size() >= multiplayer.get_peers().size():
		vote_finished_rpc.rpc()
		emit_signal("vote_finished")
		queue_free.call_deferred()

@rpc("authority", "call_remote", "reliable")
func vote_cast_rpc(server_votes : Array[int]) -> void:
	votes = server_votes
	emit_signal("vote_cast")
	pass

@rpc("authority", "call_remote", "reliable")
func vote_finished_rpc() -> void:
	emit_signal("vote_finished")
