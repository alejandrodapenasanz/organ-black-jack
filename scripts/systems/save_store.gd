class_name SaveStore
extends RefCounted

const DEFAULT_PATH: String = "user://organ_profile.json"
var path: String


func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path


func read() -> Dictionary:
	if not FileAccess.file_exists(path):
		# An interrupted first write must not grant another initial profile.
		if FileAccess.file_exists(path + ".tmp"):
			return {"error": "Guardado interrumpido. Se conserva el archivo temporal."}
		if DirAccess.dir_exists_absolute(path):
			return {"error": "La ruta del perfil no es un archivo."}
		return {"missing": true}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"error": "No se puede leer el perfil (%s)." % error_string(FileAccess.get_open_error())}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {"error": "Guardado ilegible. El original se conserva."}
	var envelope: Variant = parser.data
	if not envelope is Dictionary or not envelope.get("payload") is String or not envelope.get("sha256") is String:
		return {"error": "Guardado ilegible. El original se conserva."}
	if envelope.payload.sha256_text() != envelope.sha256:
		return {"error": "Guardado incompleto o alterado. El original se conserva."}
	if parser.parse(envelope.payload) != OK:
		return {"error": "Contenido del perfil inválido."}
	var data: Variant = parser.data
	if not data is Dictionary:
		return {"error": "Contenido del perfil inválido."}
	return {"data": data}


func write(data: Dictionary) -> String:
	var directory := ProjectSettings.globalize_path(path).get_base_dir()
	var error := DirAccess.make_dir_recursive_absolute(directory)
	if error != OK:
		return "No se puede crear la carpeta (%s)." % error_string(error)
	var payload := JSON.stringify(data)
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return "No se puede guardar (%s)." % error_string(FileAccess.get_open_error())
	file.store_string(JSON.stringify({"payload": payload, "sha256": payload.sha256_text()}))
	file.flush()
	error = file.get_error()
	file.close()
	if error != OK:
		return "No se pudo completar el guardado (%s)." % error_string(error)
	# Rename in the same directory is the commit point. No fallback to an older
	# profile: that could resurrect organs already lost in the current session.
	error = DirAccess.rename_absolute(path + ".tmp", path)
	return "" if error == OK else "No se pudo sustituir el guardado (%s)." % error_string(error)


func preserve_version(version: int) -> String:
	# A deterministic backup makes retrying migration idempotent. Never replace
	# a different backup or proceed if the copy cannot be verified.
	var digest := FileAccess.get_sha256(path)
	if digest.is_empty():
		return "No se pudo leer el original para conservar la versión anterior."
	var destination := "%s.v%d-%s.bak" % [path, version, digest]
	if not FileAccess.file_exists(destination):
		var error := DirAccess.copy_absolute(path, destination)
		if error != OK:
			return "No se pudo conservar el perfil anterior (%s)." % error_string(error)
	if FileAccess.get_sha256(destination) != digest:
		return "La copia del perfil anterior no pudo verificarse. El original se conserva."
	return ""


func preserve_invalid() -> String:
	# Called only after the player's explicit empty-profile confirmation.
	for source: String in [path, path + ".tmp"]:
		if not FileAccess.file_exists(source):
			continue
		var destination := source + ".recovery-" + str(Time.get_unix_time_from_system()).replace(".", "-")
		var suffix: int = 0
		while FileAccess.file_exists(destination):
			suffix += 1
			destination += "-%d" % suffix
		var error := DirAccess.copy_absolute(source, destination)
		if error != OK:
			return "No se pudo conservar el original (%s)." % error_string(error)
	return ""
