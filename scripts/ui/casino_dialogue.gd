class_name CasinoDialogue
extends RefCounted

const PATH: String = "res://resources/casino_01/dialogues.json"
static var _catalog: Dictionary = {}
static var _expansion: Dictionary = {}

static func catalog() -> Dictionary:
	if _catalog.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary: _catalog = parsed
	return _catalog

static func line(dealer: StringName, category: StringName, index: int = 0, language: String = "es") -> String:
	var data: Dictionary = catalog().get(String(dealer), {})
	if data.is_empty():
		if _expansion.is_empty():
			var parsed:Variant=JSON.parse_string(FileAccess.get_file_as_string("res://resources/world_expansion/dialogues.json"))
			if parsed is Dictionary:_expansion=parsed
		data=_expansion.get(String(dealer),{})
	var localized: Dictionary = data.get(language, data.get("es", {}))
	var lines: Array = localized.get(String(category), [])
	if lines.is_empty():lines=data.get("es",{}).get(String(category),[])
	return str(lines[posmod(index, lines.size())]) if not lines.is_empty() else ""
