extends Node

class_name SaveSystem

const SAVE_PATH = "user://extraction_protocol_save.json"

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

static func save(data: Dictionary) -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var json = JSON.stringify(data, "\t")
		file.store_string(json)
		file.close()
		print("Game saved to: ", SAVE_PATH)

static func load() -> Dictionary:
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json = file.get_as_text()
		file.close()
		var result = JSON.parse_string(json)
		if result.error == OK:
			return result.value
	return {}

static func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		FileAccess.remove(SAVE_PATH)