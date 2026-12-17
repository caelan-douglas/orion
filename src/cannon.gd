extends Weapon

@onready var fire_audio : AudioStreamPlayer3D = $FireAudio

func _ready() -> void:
	super()
	projectile = preload("res://data/weapon/projectile/projectile.tscn")

@rpc("authority", "call_local")
func fire(dir : Vector3) -> bool:
	if !super(dir): return false
	if fire_audio != null:
		play_fire_audio_rpc.rpc()
	return true

@rpc("any_peer", "call_local")
func play_fire_audio_rpc() -> void:
	# only server should call this
	if multiplayer.get_remote_sender_id() != 1: return
	
	fire_audio.play()
