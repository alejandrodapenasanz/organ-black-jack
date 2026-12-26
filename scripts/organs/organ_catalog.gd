class_name OrganCatalog
extends RefCounted

var definitions: Dictionary[StringName, OrganDefinition] = {}


func _init(custom: Dictionary = {}) -> void:
	if not custom.is_empty():
		definitions.assign(custom)
		return
	var names: Array[String] = ["cybernetic_eye"]
	for part: StringName in OrganEquipment.BODY_PARTS:
		names.append("organic_%s" % part)
	for resource_name: String in names:
		var definition: OrganDefinition = load("res://resources/organs/%s.tres" % resource_name)
		definitions[definition.type_id] = definition


func find(type_id: StringName) -> OrganDefinition:
	return definitions.get(type_id)


func types() -> Array[OrganDefinition]:
	var result: Array[OrganDefinition] = []
	result.assign(definitions.values())
	return result


func is_commercial(type_id: StringName) -> bool:
	var definition := find(type_id)
	return definition != null and definition.type_id == type_id and not definition.is_basic \
		and not definition.boss_exclusive and definition.commercial_available \
		and definition.rarity in [OrganDefinition.Rarity.COMMON, OrganDefinition.Rarity.RARE] \
		and definition.base_price > 0

