extends RefCounted

static func write_save(path: String, snapshot: Dictionary) -> bool:
	var temp := path + ".tmp"
	var backup := path + ".bak"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(snapshot))
	file.flush()
	var err := file.get_error()
	file.close()
	if err != OK:
		return false
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(backup):
			if DirAccess.remove_absolute(ProjectSettings.globalize_path(backup)) != OK:
				return false
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(backup)) != OK:
			return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path)) != OK:
		if FileAccess.file_exists(backup):
			DirAccess.rename_absolute(ProjectSettings.globalize_path(backup),ProjectSettings.globalize_path(path))
		return false
	return true

static func candidates(path: String) -> Array:
	var results: Array = []
	for candidate in [path,path+".bak"]:
		if FileAccess.file_exists(candidate):
			var parsed = JSON.parse_string(FileAccess.get_file_as_string(candidate))
			if parsed is Dictionary:
				results.append(parsed)
	return results

static func has_save(path: String) -> bool:
	return not candidates(path).is_empty()
