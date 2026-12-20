extends Button

@export var join_address : LineEdit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	join_address.text_changed.connect(NetworkHandler.set_address)
	#host_button.pressed.connect(NetworkHandler.host_server)
	pressed.connect(NetworkHandler.join_server)
