extends LineEdit


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	text = Data.prefs["display_name"]
	text_changed.connect(_on_text_changed)

func _on_text_changed(text : String) -> void:
	Data.prefs["display_name"] = text
	Data.save_file()
