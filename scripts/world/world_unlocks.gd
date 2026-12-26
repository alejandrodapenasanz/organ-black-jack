class_name WorldUnlocks
extends RefCounted

const INITIAL: Array[StringName] = [&"workshop", &"casino_01"]

static func owned(profile: PlayerProfile, location: WorldLocation) -> bool:
	return location.initially_unlocked or location.location_id in profile.world_unlocked

static func purchase(profile: PlayerProfile, location: WorldLocation) -> String:
	# Controller persists these two fields together in the existing atomic file.
	# No inventory, run balance or reward is created by this transaction.
	if location == null or not location.validation_errors().is_empty(): return "Ubicación inválida."
	if not location.has_destination(): return "Contenido no disponible. No se cobran créditos."
	if owned(profile, location): return "Esta ubicación ya está desbloqueada."
	if location.requirement!=null and not location.requirement.matches(profile):return "No cumples los requisitos de esta ubicación."
	if location.unlock_cost < 0: return "Precio de desbloqueo no configurado."
	if profile.credits < location.unlock_cost: return "No tienes créditos suficientes."
	profile.credits -= location.unlock_cost
	profile.world_unlocked.append(location.location_id)
	return ""

static func restore(profile: PlayerProfile, value: Variant) -> bool:
	if not value is Dictionary or not value.get("unlocked") is Array or value.unlocked.size() > 256:
		return false
	var ids: Array[StringName] = []
	for id: Variant in value.unlocked:
		if not id is String or not WorldLocation.valid_id(id) or StringName(id) in ids: return false
		ids.append(StringName(id))
	for id: StringName in INITIAL:
		if not id in ids: return false
	# Unknown IDs are preserved for forward content compatibility, never loaded
	# as resource paths or interpreted as implemented destinations.
	profile.world_unlocked = ids
	profile.world_enabled = true
	if value.has("flags"):
		if not value.flags is Array or value.flags.size()>256:return false
		var flags:Array[StringName]=[]
		for flag:Variant in value.flags:
			if not flag is String or not WorldLocation.valid_id(flag) or StringName(flag) in flags:return false
			flags.append(StringName(flag))
		profile.world_flags=flags
		profile.world_progress_enabled=true
	return true

static func valid_flags(profile:PlayerProfile) -> bool:
	var expected:Array[StringName]=[]
	for location:WorldLocation in WorldCatalog.production().locations:
		var config:=location.casino_config
		if config!=null and config.completion_flag!=&"" and profile.casino_progress.has(String(config.casino_id)):
			expected.append(config.completion_flag)
	return expected.size()==profile.world_flags.size() and expected.all(func(flag:StringName)->bool:return flag in profile.world_flags)
