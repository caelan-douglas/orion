extends Camera3D
class_name Camera

var target : RigidBody3D
var offset : Vector3 = Vector3(0, 2.5, 6.5)
var follow : bool = true

var fov_min : float = 75
var fox_max : float = 135

var lock_horizon : bool = false

func _ready() -> void:
	Context.camera = self
	Data.pref_changed.connect(_on_pref_changed)
	_on_pref_changed()
	# TODO: debug npc ship cam, remove later
	if multiplayer.is_server():
		await get_tree().create_timer(1).timeout
		_debug_watch_npc_ship()

func _on_pref_changed() -> void:
	lock_horizon = Data.prefs["lock_camera_horizon"]

func _debug_watch_npc_ship() -> void:
	var npc_ships := get_tree().get_nodes_in_group(&"ally_ships")
	if npc_ships.size() > 0:
		target = npc_ships[randi_range(0, npc_ships.size() - 1)]
	await get_tree().create_timer(15).timeout
	_debug_watch_npc_ship()

func set_target(new_target : RigidBody3D) -> void:
	target = new_target

# Camera is interpolated in _physics_process
func _physics_process(delta: float) -> void:
	if target == null:
		return
	
	fov = lerpf(fov, clampf(target.linear_velocity.length() * 2, fov_min, fox_max), 0.1)
	
	global_position = global_position.lerp(target.global_position + target.basis * offset, 0.16)
	var cam_transform : Quaternion = Quaternion(transform.basis)
	var tar_transform : Quaternion = Quaternion(target.transform.basis)
	if lock_horizon:
		tar_transform = Basis.from_euler(Vector3(tar_transform.get_euler().x, tar_transform.get_euler().y, 0.0))
	var slerped : Quaternion = cam_transform.slerp(tar_transform, 0.16)
	transform.basis = Basis(slerped)
