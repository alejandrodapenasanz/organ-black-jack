class_name OrganEquipment
extends RefCounted

signal changed

const BODY_PARTS: Array[StringName] = [&"eye", &"brain", &"heart", &"arm", &"leg"]
const SLOT_NAMES: Dictionary = {&"eye": "OJO", &"brain": "CEREBRO", &"heart": "CORAZÓN", &"arm": "BRAZO", &"leg": "PIERNA"}

var inventory: OrganInventory
var _parts: Dictionary[StringName, StringName] = {}
var _equipped: Dictionary[StringName, StringName] = {}


func _init(owned: OrganInventory, compatibility: Dictionary = {}) -> void:
	inventory = owned
	if compatibility.is_empty():
		for part: StringName in BODY_PARTS:
			_parts[part] = part
	else:
		_parts.assign(compatibility)
	inventory.unit_removed.connect(_on_removed)


func slots() -> Array[StringName]:
	return _parts.keys()


func body_part(slot: StringName) -> StringName:
	return _parts.get(slot, &"")


func unit_at(slot: StringName) -> OrganInstance:
	return inventory.find(_equipped.get(slot, &""))


func slot_of(id: StringName) -> StringName:
	for slot: StringName in _equipped:
		if _equipped[slot] == id:
			return slot
	return &""


func can_equip(id: StringName, slot: StringName) -> bool:
	var unit := inventory.find(id)
	if unit == null or not _parts.has(slot) or unit.definition.body_part != _parts[slot]:
		return false
	if unit.state not in [OrganInstance.State.AVAILABLE, OrganInstance.State.COOLDOWN]:
		return false
	var current := unit_at(slot)
	if current != null and current.state == OrganInstance.State.COMMITTED:
		return false
	return slot_of(id) in [&"", slot]


func equip(id: StringName, slot: StringName) -> bool:
	if not can_equip(id, slot):
		return false
	if _equipped.get(slot, &"") != id:
		_equipped[slot] = id
		changed.emit()
	return true


func unequip(slot: StringName) -> bool:
	var unit := unit_at(slot)
	if unit == null or unit.state == OrganInstance.State.COMMITTED:
		return false
	_equipped.erase(slot)
	changed.emit()
	return true


func is_eligible(id: StringName) -> bool:
	var unit := inventory.find(id)
	return unit != null and slot_of(id) != &"" and not unit.definition.is_basic \
		and unit.state == OrganInstance.State.AVAILABLE


func _on_removed(id: StringName) -> void:
	var slot := slot_of(id)
	if slot != &"":
		_equipped.erase(slot)
		changed.emit()
