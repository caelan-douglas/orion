extends CanvasLayer
class_name PauseHUD

@onready var _resume : Button = $VBoxContainer/Resume

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Context.pause_hud = self
	_resume.pressed.connect(_on_resume_pressed)
	visibility_changed.connect(_on_visibility_changed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Context.paused = !Context.paused

var time : float = 0
func _process(delta: float) -> void:
	if multiplayer.is_server(): return
	
	# prevent mouse motion after first loading scene
	# from immediately pausing
	if time > 0.1:
		# pause when browser takes back mouse focus
		if !Context.paused && Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Context.paused = true
	time += delta

func _on_resume_pressed() -> void:
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_visibility_changed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
