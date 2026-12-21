extends Ship
class_name NPCShip

enum FlyingStyle {
	TARGET
}

var target : Node3D
var reaction_time : float = 0.6
var near_reaction_time : float = 0.9
var null_target_retarget_time : float = 0.5
var retarget_time : float = 20
var flying_style : FlyingStyle = FlyingStyle.TARGET

@onready var fire_area : Area3D = $FireArea
@onready var collision_area : Area3D = $CollisionArea

func _init() -> void:
	shield = 30
	shield_max = 30

func _ready() -> void:
	super()
	add_to_group(&"npc_ships")
	go_to_spawn()
	_find_target()
	for weapon in weapons:
		weapon.base_cooldown = 16
	
	# reduced shield sync rate for npc ships
	server_synchronizer.delta_interval = 0.33

func update_shield() -> void:
	# dont regen on npc ships
	return

func go_to_spawn() -> void:
	var spawnpoint : Node3D = get_tree().get_nodes_in_group(&"spawnpoint_npc").pick_random()
	global_position = spawnpoint.global_position + Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))
	global_rotation = spawnpoint.global_rotation

func _find_target() -> void:
	if !multiplayer.is_server(): return
	
	await get_tree().create_timer(retarget_time if target != null else null_target_retarget_time).timeout
	
	var players : Array = get_tree().get_nodes_in_group(&"players")
	if players.size() < 1:
		_find_target()
		return
	var nearest_player : Node3D = players[0]
	var nearest_dist : float = INF
	for p : Node3D in players:
		var this_dist : float = p.global_position.distance_squared_to(self.global_position)
		if this_dist < nearest_dist:
			nearest_dist = this_dist
			nearest_player = p
	
	target = nearest_player
	_find_target()

func _physics_process(delta: float) -> void:
	if !multiplayer.is_server(): return
	
	# handle NPC input before base process
	_control()
	# base ship process
	super(delta)

func _control() -> void:
	if target == null || !target.is_inside_tree(): 
		roll = 0
		thrust = 0
		pitch = 0
		return
	
	var live_reaction_time := reaction_time
	
	# determine if should fire weapon
	# relative to forward target
	if fire_area.get_overlapping_bodies().has(target):
		live_reaction_time = near_reaction_time
		for weapon : Weapon in weapons:
			weapon.fire(-transform.basis.z)
	
	match flying_style:
		FlyingStyle.TARGET:
			if target == null:
				return
			
			roll = lerpf(roll, get_dot_to_target_from_basis(global_transform.basis.x), live_reaction_time)
			thrust = 1
			#thrust = lerpf(thrust, -get_dot_to_target_from_basis(global_transform.basis.z), reaction_time)
			pitch = lerpf(pitch, get_dot_to_target_from_basis(global_transform.basis.y), live_reaction_time)
	
	if collision_area.has_overlapping_bodies():
		pitch = 1

func get_dot_to_target_from_basis(_dir : Vector3) -> int:
	# relative to target left/right
	var self_basis : Vector3 = _dir
	var rel_pos : Vector3 = target.global_position - global_position
	var dot : float = self_basis.dot(rel_pos)
	# determines if self is on left or right side of target
	return clampf(dot, -1, 1)
	
	return dot
