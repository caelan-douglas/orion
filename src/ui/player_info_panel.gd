extends PanelContainer


var player_entry_scene : PackedScene = preload("res://data/scene/ui/player_info_entry.tscn")
@onready var list : Control = $VBoxContainer

func _ready() -> void:
	visible = false
	Context.player_data_updated.connect(_refresh)

func _process(delta: float) -> void:
	visible = Input.is_action_pressed("player_info")

func _refresh() -> void:
	var data := Context.player_data
	if data.is_empty(): return
	
	for c : Node in list.get_children():
		c.queue_free()
	
	for id : String in data.keys():
		var pi := player_entry_scene.instantiate()
		list.add_child(pi)
		pi.get_node("Name").text = data[id]["display_name"]
		pi.get_node("WaveDamage").text = "DMG $%s" % [int(data[id]["wave_damage"] as float)]
