extends CanvasLayer

var _show_time : float = 0
var _duration : float = 5000

@onready var _label : RichTextLabel = $Notification

func _ready() -> void:
	set_multiplayer_authority(1, true)
	visible = false

@rpc("authority", "call_local", "reliable")
func show_notification(text : String, duration_ms : float = 5000) -> void:
	visible = true
	_label.text = text
	_show_time = Time.get_ticks_msec()
	_duration = duration_ms

func _process(delta: float) -> void:
	if visible:
		if Time.get_ticks_msec() - _show_time > _duration:
			visible = false
