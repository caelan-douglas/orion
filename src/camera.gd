extends Camera3D
class_name Camera

var target : RigidBody3D
var offset : Vector3 = Vector3(0, 2.5, 6.5)
var follow : bool = true

var fov_min : float = 75
var fox_max : float = 135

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
	var slerped : Quaternion = cam_transform.slerp(tar_transform, 0.16)
	transform.basis = Basis(slerped)
