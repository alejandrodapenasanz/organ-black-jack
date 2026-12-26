class_name CompetitiveSave
extends RefCounted

const TUTORIALS: Array[String] = ["casino_01", "casino_02", "casino_03", "casino_04"]

static func validate(data: Variant, profile: PlayerProfile) -> String:
	if not data is Dictionary or not data.get("session") is Dictionary or not data.get("tutorials") is Array or not data.get("statistics") is Dictionary:
		return "Perfil competitivo incompleto."
	if not SaveCodec._integer(data.get("next_id"), 1): return "Identidad de duelo inválida."
	var seen: Dictionary = {}
	for tutorial: Variant in data.tutorials:
		if not tutorial is String or tutorial not in TUTORIALS or seen.has(tutorial): return "Progreso tutorial inválido."
		seen[tutorial] = true
	for key: String in ["completed", "wins", "losses", "draws"]:
		if not SaveCodec._integer(data.statistics.get(key), 0): return "Estadísticas inválidas."
	if int(data.statistics.completed) != int(data.statistics.wins) + int(data.statistics.losses) + int(data.statistics.draws): return "Estadísticas incoherentes."
	if data.session.is_empty(): return ""
	var session: Dictionary = data.session
	if not SaveCodec._integer(session.get("id"), 1, int(data.next_id) - 1) or not SaveCodec._integer(session.get("difficulty"), 0, 2) or not session.get("recorded") is bool:
		return "Metadatos del duelo inválidos."
	if not session.get("tutorial") is String or (not session.tutorial.is_empty() and session.tutorial not in TUTORIALS): return "Tutorial desconocido."
	var model := DuelSession.restore(session.get("snapshot"))
	if model == null or model.ids != ["human", "bot"]: return "Sesión competitiva no reproducible."
	if session.recorded != (model.phase == DuelSession.Phase.FINISHED): return "Recibo terminal inconsistente."
	if model.participants.human.organs.size() > 1 or model.participants.bot.organs.size() != model.participants.human.organs.size(): return "Preparación orgánica desigual."
	for id: String in model.participants.human.organs:
		var unit := profile.inventory.find(StringName(id))
		if model.participants.human.organs[id] == "lost":
			if unit != null: return "Pérdida competitiva sin aplicar."
		elif unit == null or unit.definition.type_id != &"cybernetic_eye" or profile.equipment.unit_at(&"eye") != unit or unit.state != OrganInstance.State.AVAILABLE:
			return "Órgano competitivo sin propiedad/equipo válido."
	return ""
