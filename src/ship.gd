extends RigidBody3D
class_name Ship

var display_name : String = ""

var accel_force : float = 55000
var pitch_force : float = 21000
var roll_force : float = 17000

var addl_accel : float = 0
var drag : float = 1200
var roll_airspeed_div : float = 22

var thrust : float = 0
var pitch : float = 0
var roll : float = 0

var weapons : Array[Weapon]
var primary_weapon_heat : int:
	get:
		return weapons[0].heat
var secondary_weapon_heat : int:
	get:
		return weapons[1].heat

var shield : int = 60:
	set(val):
		if val < shield:
			if hit_audio:
				hit_audio.play()
		shield = val
		if damage_particles:
			damage_particles.emitting = shield < 30
		_on_shield_changed()
var shield_max : int = 60

var materials : Array[Material] = [
	preload("res://data/ship/mat-ship_enemy.tres"),
	preload("res://data/ship/mat-ship_ally.tres")
]

var material_index : int:
	set(val):
		mesh_inst.set_surface_override_material(0, materials[val])
		material_index = val

@export var worth_hit : int = 120
@export var worth_kill : int = 300

# server-auth synchronizer for shield
@onready var server_synchronizer : MultiplayerSynchronizer = MultiplayerSynchronizer.new()
@onready var hit_audio : AudioStreamPlayer3D = $HitAudio
@onready var raycast_ground : RayCast3D = $GroundCast
@onready var damage_particles : GPUParticles3D = $DamageParticles
@onready var ground_particles : GPUParticles3D = $GroundParticles
@onready var mesh_inst : MeshInstance3D = $Mesh/ship

func _ready() -> void:
	if $PrimaryWeapons:
		for n : Node in $PrimaryWeapons.get_children():
			if n is Weapon:
				weapons.append(n)
	if $SecondaryWeapons:
		for n : Node in $SecondaryWeapons.get_children():
			if n is Weapon:
				n.weapon_rank = Weapon.Rank.SECONDARY
				weapons.append(n)
	
	if multiplayer.is_server():
		update_shield()
	
	server_synchronizer.set_multiplayer_authority(1)
	server_synchronizer.replication_config = SceneReplicationConfig.new()
	server_synchronizer.replication_config.add_property(^"shield".get_as_property_path())
	server_synchronizer.replication_config.property_set_replication_mode(^"shield".get_as_property_path(), SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
	add_child(server_synchronizer, true)

# Only run by server
@rpc("any_peer", "call_local", "reliable")
func on_hit(by_whom : int = 0) -> void:
	if multiplayer.get_remote_sender_id() != 1: return
	
	if multiplayer.is_server():
		if shield < 1: return
		
		shield = shield - 10
		if self is NPCShip:
			if Context.player_data.has(str(by_whom)):
				var wave_damage : int = 0
				if Context.player_data[str(by_whom)].has("wave_damage"):
					wave_damage = Context.player_data[str(by_whom)]["wave_damage"]
				Context.player_data[str(by_whom)]["wave_damage"] = wave_damage + (worth_hit if shield > 0 else worth_kill)
				print(Context.player_data)
				Context.update_peer_data()

func _on_shield_changed() -> void:
	pass

func update_shield() -> void:
	if !multiplayer.is_server(): return
	
	# stop regenerating once dead
	if shield < 1: return
	
	# regen
	shield = shield + 2
	shield = clampi(shield, 0, shield_max)
	await get_tree().create_timer(1).timeout
	update_shield()

func _get_airspeed() -> float:
	return linear_velocity.length()

func _physics_process(delta: float) -> void:
	# set ground cast position (cast is top level)
	raycast_ground.global_position = global_position
	raycast_ground.global_rotation = Vector3.ZERO
	thrust = clampf(thrust, 0, 1)
	angular_damp = 4 + thrust
	
	_move()
	_check_raycasts()

func _move() -> void:
	if shield > 0:
		addl_accel = clampf(_get_airspeed() * 1000, 0, 40000)
		apply_force(-basis.z * thrust * (accel_force + addl_accel))
		apply_torque(basis.x * pitch * pitch_force)
		apply_torque(-basis.z * roll * (roll_force * _get_airspeed() / roll_airspeed_div))
		linear_damp = pow(_get_airspeed(), 2) / drag
	else:
		linear_damp = 0
		angular_damp = 0

func _check_raycasts() -> void:
	if raycast_ground.is_colliding() and _get_airspeed() > 10:
		ground_particles.global_position = raycast_ground.get_collision_point()
		ground_particles.emitting = true
	else:
		ground_particles.emitting = false
