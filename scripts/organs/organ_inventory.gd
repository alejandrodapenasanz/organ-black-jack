class_name OrganInventory
extends RefCounted

signal changed
signal unit_removed(instance_id: StringName)
signal unit_lost(type_id: StringName)

var _units: Dictionary[StringName, OrganInstance] = {}
var _next_id: int = 1


func add(definition: OrganDefinition) -> OrganInstance:
	if definition == null or definition.type_id == &"":
		return null
	var id := StringName("organ_%06d" % _next_id)
	_next_id += 1
	var unit := OrganInstance.new(id, definition)
	_units[id] = unit
	changed.emit()
	return unit


func find(id: StringName) -> OrganInstance:
	return _units.get(id)


func units() -> Array[OrganInstance]:
	var result: Array[OrganInstance] = []
	result.assign(_units.values())
	return result


func lose(id: StringName) -> bool:
	var unit := find(id)
	if unit == null:
		return false
	unit.state = OrganInstance.State.LOST
	unit.cooldown_encounter_id = -1
	_units.erase(id)
	unit_lost.emit(unit.definition.type_id)
	# Equipment clears references before consumers refresh the inventory.
	unit_removed.emit(id)
	changed.emit()
	return true


func change_state(id: StringName, state: OrganInstance.State, encounter_id: int = -1) -> bool:
	var unit := find(id)
	if unit == null or state == OrganInstance.State.LOST:
		return false
	if state == OrganInstance.State.COOLDOWN and encounter_id < 1:
		return false
	if state != OrganInstance.State.COOLDOWN and encounter_id != -1:
		return false
	if unit.state == state and unit.cooldown_encounter_id == encounter_id:
		return true
	unit.state = state
	unit.cooldown_encounter_id = encounter_id
	changed.emit()
	return true


func next_serial() -> int:
	return _next_id


func restore_units(restored: Array[OrganInstance], next_id: int) -> bool:
	# Hydrate a fresh model atomically; never overwrite an active inventory.
	if not _units.is_empty() or _next_id != 1 or next_id < 1:
		return false
	var candidate: Dictionary[StringName, OrganInstance] = {}
	for unit: OrganInstance in restored:
		if unit == null or unit.definition == null or unit.definition.type_id == &"":
			return false
		var serial := String(unit.instance_id).trim_prefix("organ_").to_int()
		if serial < 1 or serial >= next_id or String(unit.instance_id) != "organ_%06d" % serial:
			return false
		if candidate.has(unit.instance_id) or unit.state not in [OrganInstance.State.AVAILABLE, OrganInstance.State.COMMITTED, OrganInstance.State.COOLDOWN]:
			return false
		if (unit.state == OrganInstance.State.COOLDOWN and unit.cooldown_encounter_id < 1) \
			or (unit.state != OrganInstance.State.COOLDOWN and unit.cooldown_encounter_id != -1):
			return false
		candidate[unit.instance_id] = unit
	_units = candidate
	_next_id = next_id
	changed.emit()
	return true
