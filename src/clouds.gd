extends Sprite3D

@export var cloud_speed : float = 1
@onready var _noise_tex : NoiseTexture2D = texture
@onready var _noise : FastNoiseLite = _noise_tex.noise

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var time : float = Time.get_ticks_msec() * 0.001
	_noise.offset.x = time * cloud_speed
	_noise.offset.y = time * cloud_speed
	_noise.offset.z = time * cloud_speed
