extends LineEdit


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	text = Context.display_name
	text_changed.connect(_on_text_changed)

func _on_text_changed(text : String) -> void:
	Context.display_name = text
