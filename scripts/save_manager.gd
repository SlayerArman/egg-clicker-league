extends Node

const SAVE_PATH: String = "user://save_data.cfg"
const SECTION: String = "progress"


func save_game(data: Dictionary) -> void:
	var config := ConfigFile.new()
	for key in data.keys():
		config.set_value(SECTION, key, data[key])
	
	var err: Error = config.save(SAVE_PATH)
	if err != OK:
		push_warning("Failed to save game data. Error code: %d" % err)


func load_game() -> Dictionary:
	var defaults: Dictionary = {
		"egg_index": 0,
		"clicks_left": -1,
		"coins": 0,
		"tap_power": 1,
		"tap_level": 0,
		"auto_level": 0,
		"is_muted": false,
	}
	
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return defaults
	
	var result: Dictionary = {}
	for key in defaults.keys():
		result[key] = config.get_value(SECTION, key, defaults[key])
	return result


func reset_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
