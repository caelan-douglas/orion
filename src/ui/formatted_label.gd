extends RichTextLabel
class_name FormattedLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	format_text()

func format_text() -> void:
	text = text.replace("%version%", str(ProjectSettings.get_setting("application/config/version")))
