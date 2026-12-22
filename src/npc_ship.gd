extends Ship
class_name NPCShip

enum NPCType {
	ENEMY,
	ALLY
}

enum FlyingStyle {
	DIRECT,
	INDIRECT,
}

var type : NPCType = NPCType.ENEMY
var target : Node3D
var target_pos : Vector3
var reaction_time : float = randf_range(0.1, 0.7)
var near_reaction_time : float = reaction_time + 0.2
var null_target_retarget_time : float = 0.5
var retarget_time : float = 20
var flying_style : FlyingStyle = FlyingStyle.DIRECT

var _idle_time : float = 0

@onready var fire_area : Area3D = $FireArea
@onready var collision_area : Area3D = $CollisionArea
@onready var debug_label : Label3D = $DebugLabel

func _init() -> void:
	if type == NPCType.ENEMY:
		shield = 30
		shield_max = 30
		reaction_time = maxf(0.5, reaction_time)
	else:
		if randf() > 0.33:
			flying_style = FlyingStyle.INDIRECT

func _ready() -> void:
	super()
	
	server_synchronizer.replication_config.add_property(^"material_index".get_as_property_path())
	server_synchronizer.replication_config.property_set_replication_mode(^"material_index".get_as_property_path(), SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
	material_index = 0 if type == NPCType.ENEMY else 1
	
	add_to_group(&"npc_ships")
	add_to_group(&"enemy_ships" if type == NPCType.ENEMY else &"ally_ships")
	go_to_spawn()
	_find_target()
	if type == NPCType.ENEMY:
		for weapon in weapons:
			weapon.base_cooldown = 16
	
	# reduced shield sync rate for npc ships
	server_synchronizer.delta_interval = 0.33

func update_shield() -> void:
	# dont regen on npc ships
	return

func go_to_spawn() -> void:
	var spawnpoint : Node3D = get_tree().get_nodes_in_group(&"spawnpoint_npc" if type == NPCType.ENEMY else &"spawnpoint_player").pick_random()
	global_position = spawnpoint.global_position + Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))
	global_rotation = spawnpoint.global_rotation

func _find_target() -> void:
	if !multiplayer.is_server(): return
	
	await get_tree().create_timer(retarget_time if target != null && target.shield > 0 else null_target_retarget_time).timeout
	
	var targets : Array
	if type == NPCType.ENEMY:
		targets = get_tree().get_nodes_in_group(&"players") + get_tree().get_nodes_in_group(&"ally_ships")
	else:
		targets = get_tree().get_nodes_in_group(&"enemy_ships")
	
	if targets.size() < 1:
		_find_target()
		return
	
	var nearest_target : Node3D = targets[0]
	var nearest_dist : float = INF
	for p : Node3D in targets:
		var this_dist : float = p.global_position.distance_squared_to(self.global_position)
		# more influence towards chasing a player
		if p is PlayerShip: this_dist *= 0.5
		
		if this_dist < nearest_dist:
			nearest_dist = this_dist
			nearest_target = p
	
	target = nearest_target
	_find_target()

func _physics_process(delta: float) -> void:
	if !multiplayer.is_server(): return
	var indirect_flying_strength : float = 1
	if target != null:
		if flying_style == FlyingStyle.INDIRECT:
			indirect_flying_strength = clampf(1/(global_position.distance_squared_to(target_pos) * 0.0005), 0.1, 4)
			# TODO: calculating dist every frame, do this elsewhere
			target_pos = target_pos.lerp(target.global_position, delta * indirect_flying_strength)
		else:
			target_pos = target.global_position
	if debug_label.visible:
		debug_label.text = str("FS %s\nRT %.2f\nSTR %.2f" % [FlyingStyle.keys()[flying_style], reaction_time, indirect_flying_strength])
	# handle NPC input before base process
	_control()
	# base ship process
	super(delta)
	
	# die if stuck TODO: this can be better
	if linear_velocity.length() < 0.2:
		_idle_time += delta
	else:
		_idle_time = 0
	if (_idle_time > 4 && target != null) || global_position.y < -256:
		shield = 0
		queue_free()

func _control() -> void:
	if target == null || !target.is_inside_tree(): 
		roll = 0
		thrust = 0
		pitch = 0
		return
	
	if shield < 1:
		return
	
	var live_reaction_time := reaction_time
	
	# determine if should fire weapon
	# relative to forward target
	if fire_area.get_overlapping_bodies().has(target):
		live_reaction_time = near_reaction_time
		for weapon : Weapon in weapons:
			weapon.fire(-transform.basis.z)
	
	match flying_style:
		_:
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
	var rel_pos : Vector3 = target_pos - global_position
	var dot : float = self_basis.dot(rel_pos)
	# determines if self is on left or right side of target
	return clampf(dot, -1, 1)
	
	return dot
