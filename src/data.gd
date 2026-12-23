extends Node
signal pref_changed

var prefs : Dictionary = {
	"display_name": "Pilot %s" % [randi_range(0, 1024)],
	"invert_y": false,
	"lock_camera_horizon": false,
}

func _ready() -> void:
	load_file()

func _exit_tree() -> void:
	save_file()

func set_pref(key : String, value : Variant) -> void:
	print("[Data] setting pref %s to value %s" % [key, value])
	prefs[key] = value
	emit_signal("pref_changed")

func get_pref(key : String) -> Variant:
	if !prefs.has(key): return null
	
	return prefs[key]

func save_file() -> void:
	print("[Data] Saving")
	var file := FileAccess.open("user://prefs.json", FileAccess.WRITE)
	var json_string := JSON.stringify(prefs)
	file.store_line(json_string)

func load_file() -> void:
	if !FileAccess.file_exists("user://prefs.json"):
		return
	
	var file := FileAccess.open("user://prefs.json", FileAccess.READ)
	while file.get_position() < file.get_length():
		var json_string := file.get_line()
		var json : JSON = JSON.new()
		var parse_result := json.parse(json_string)
		if parse_result != OK:
			print("[Data] Failed to load: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
			continue
		
		if json.data is not Dictionary:
			return
		prefs = json.data
	
