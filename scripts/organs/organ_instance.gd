class_name OrganInstance
extends RefCounted

enum State { AVAILABLE, COMMITTED, COOLDOWN, LOST }

# Identity belongs to the run inventory, never to a scene node or a resource type.
var instance_id: StringName
var definition: OrganDefinition
var state: State = State.AVAILABLE
var cooldown_encounter_id: int = -1


func _init(id: StringName, data: OrganDefinition) -> void:
	instance_id = id
	definition = data
