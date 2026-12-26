class_name OrganReplacementSystem
extends RefCounted

var inventory: OrganInventory
var equipment: OrganEquipment
var _definitions: Dictionary[StringName, OrganDefinition] = {}


func _init(owned: OrganInventory, equipped: OrganEquipment, definitions: Dictionary) -> void:
	inventory = owned
	equipment = equipped
	for definition: OrganDefinition in definitions.values():
		if definition.is_basic and definition.ability_id == &"":
			_definitions[definition.body_part] = definition


func request(slot: StringName) -> OrganInstance:
	var part := equipment.body_part(slot)
	if part == &"" or equipment.unit_at(slot) != null or not _definitions.has(part):
		return null
	# An owned basic is reused, including when it was stored after equipping a special.
	for unit: OrganInstance in inventory.units():
		if unit.definition.is_basic and unit.definition.body_part == part:
			return unit if equipment.equip(unit.instance_id, slot) else null
	var replacement := inventory.add(_definitions[part])
	if replacement != null:
		equipment.equip(replacement.instance_id, slot)
	return replacement
