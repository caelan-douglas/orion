extends Control

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if !Context.player: return
	
	visible = Context.player.near_terrain

func _on_visibility_changed() -> void:
	if visible:
		if $Blip:
			$Blip.play()
