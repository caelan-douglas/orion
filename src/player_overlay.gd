extends Control
class_name PlayerOverlay

var friend_id : String = "1"
var friend_display_name : String = "unknown"
var distance : float = 0
var ship : Ship

@onready var label : Label = $Label
@onready var shield_bar : ProgressBar = $ProgressBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	label.text = friend_display_name
	_check_distance()

func _process(delta: float) -> void:
	if ship == null: return
	
	if Context.player != null:
		label.text = "%s %0.fm" % [friend_display_name, distance]
	
	var cam : Camera3D = get_viewport().get_camera_3d()
	var spos := ship.global_position
	if !cam.is_position_behind(spos):
		visible = true
		position = cam.unproject_position(spos) - (size * 0.5)
		position.y += 12
		position.x = clampf(position.x, 0, get_viewport_rect().size.x - size.x)
		position.y = clampf(position.y, 0, get_viewport_rect().size.y - size.y)
		
		shield_bar.value = ship.shield
	else:
		visible = false

func _check_distance() -> void:
	if Context.player != null:
		distance = ship.global_position.distance_to(Context.player.global_position)
	await get_tree().create_timer(0.15).timeout
	_check_distance()

func _on_peer_disconnected(id : int) -> void:
	if str(id) == friend_id:
		queue_free()
