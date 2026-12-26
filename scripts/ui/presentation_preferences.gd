class_name PresentationPreferences
extends RefCounted

var path: String = ""
var reduced_motion: bool = false
var sound: bool = true
var ambience_volume: float = 1.0
var effects_volume: float = 1.0
var frame_limit: int = 60
var completed_topics: PackedStringArray = []
var error: String = ""
var _config := ConfigFile.new()
var _readable: bool = true


func load_from(file_path: String) -> void:
	path = file_path
	if path.is_empty(): return
	var result := _config.load(path)
	if result == ERR_FILE_NOT_FOUND and not FileAccess.file_exists(path + ".tmp"): return
	# ConfigFile accepts some truncated documents as an empty configuration.
	# Legacy preferences always contain presentation; do not overwrite a file
	# that lost that section merely because its parser returned OK.
	if result != OK or not _config.has_section("presentation"):
		_readable = false
		error = "No se pudieron leer los ajustes. Se conserva el original; los cambios serán temporales."
		return
	reduced_motion = _config.get_value("presentation", "reduced_motion", false) == true
	sound = _config.get_value("presentation", "sound", true) == true
	ambience_volume = _volume("ambience_volume")
	effects_volume = _volume("effects_volume")
	var limit: Variant = _config.get_value("presentation", "frame_limit", 60)
	frame_limit = 30 if limit is int and limit == 30 else 60
	var topics: Variant = _config.get_value("guide", "completed", PackedStringArray())
	if topics is PackedStringArray:
		for topic: String in topics:
			if PlayerGuide.TOPICS.has(topic) and not completed_topics.has(topic): completed_topics.append(topic)


func _volume(key: String) -> float:
	var value: Variant = _config.get_value("presentation", key, 1.0)
	return clampf(float(value), 0, 1) if (value is int or value is float) and is_finite(float(value)) else 1.0


func save() -> bool:
	if path.is_empty(): return true
	if not _readable: return false
	_config.set_value("presentation", "reduced_motion", reduced_motion)
	_config.set_value("presentation", "sound", sound)
	_config.set_value("presentation", "ambience_volume", ambience_volume)
	_config.set_value("presentation", "effects_volume", effects_volume)
	_config.set_value("presentation", "frame_limit", frame_limit)
	_config.set_value("guide", "completed", completed_topics)
	var result := _config.save(path + ".tmp")
	if result == OK: result = DirAccess.rename_absolute(path + ".tmp", path)
	error = "" if result == OK else "No se pudieron guardar los ajustes. Reintenta; el progreso del juego se conserva."
	return result == OK


func complete(topic: String) -> bool:
	if not PlayerGuide.TOPICS.has(topic): return false
	if not completed_topics.has(topic): completed_topics.append(topic)
	return save()
