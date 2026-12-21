extends Node3D
class_name Projectile

var dir : Vector3
var speed : int = 200
var ray : ShapeCast3D
var age : int = 0
var from : Ship

func _ready() -> void:
	ray = $Raycast

func _physics_process(delta: float) -> void:
	age += 1
	
	var trajectory := dir * speed * delta
	ray.global_position = global_position
	ray.target_position = trajectory
	if ray.is_colliding():
		var hit := ray.get_collider(0)
		# server is authority (or should always be authority) here
		if is_multiplayer_authority():
			if hit != null:
				if hit is Ship:
					hit.on_hit.rpc(from.get_multiplayer_authority())
				queue_free()
	
	global_position += trajectory
	
	if age > 120:
		# destroy the projectile
		if is_multiplayer_authority():
			queue_free()
