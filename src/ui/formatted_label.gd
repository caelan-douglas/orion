extends RichTextLabel
class_name FormattedLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	format_text()

func format_text() -> void:
	text = text.replace("%version%", str(ProjectSettings.get_setting("application/config/version")))
	
	text = text.replace("%license%", str("2026 Caelan Douglas\n\
	Licensed under GNU AGPL v3\n\
	See details at github.com/caelan-douglas/orion\n\
	Thank you for playing! :)"))
