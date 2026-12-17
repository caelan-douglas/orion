extends Node3D
class_name Weapon

enum Rank {
	PRIMARY,
	SECONDARY
}

var ship : Ship
var weapon_rank : Rank = Rank.PRIMARY
var base_cooldown : int = 8
var cooldown : int = 0
var heat : int = 0
var last_fire_time : float = 0
var projectile : PackedScene

func _ready() -> void:
	if multiplayer.is_server():
		_update_heat()

func _update_heat() -> void:
	await get_tree().create_timer(0.5).timeout
	if Time.get_ticks_msec() - last_fire_time > 600:
		heat -= 9
		heat = clampi(heat, 0, 100)
	send_weapon_heat_rpc.rpc_id(get_multiplayer_authority(), heat)
	_update_heat()

# Only run by server
@rpc("any_peer", "call_local", "reliable")
func send_weapon_heat_rpc(val : int) -> void:
	if multiplayer.get_remote_sender_id() != 1: return
	heat = val

# Only run by server
@rpc("authority", "call_local")
func fire(dir : Vector3) -> bool:
	if !multiplayer.is_server(): return false
	
	if cooldown > 0 || projectile == null: 
		return false
	
	# TODO: different values for different weapons
	if heat > 60:
		return false
	
	var p := projectile.instantiate()
	if p is Projectile:
		get_tree().current_scene.add_child(p, true)
		p.global_position = global_position
		p.dir = dir
		if owner is Ship: p.from = owner
	
	# TODO: different values for different weapons
	heat += 4
	heat = clampi(heat, 0, 100)
	send_weapon_heat_rpc.rpc_id(get_multiplayer_authority(), heat)
	cooldown = base_cooldown
	last_fire_time = Time.get_ticks_msec()
	return true

func _physics_process(delta: float) -> void:
	if cooldown > 0: cooldown -= 1
