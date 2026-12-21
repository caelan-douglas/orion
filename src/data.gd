extends Node

func _ready() -> void:
	load_file()

func _exit_tree() -> void:
	save_file()

func save_file() -> void:
	print("[Data] Saving")
	var file := FileAccess.open("user://prefs.json", FileAccess.WRITE)
	var json_string := JSON.stringify({"display_name": str(Context.display_name)})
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
		var data : Dictionary = json.data
		
		# TODO: function for loading a given pref in this class
		if data["display_name"]:
			Context.display_name = data["display_name"]
	
