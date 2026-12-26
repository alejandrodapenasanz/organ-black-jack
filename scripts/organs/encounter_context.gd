class_name EncounterContext
extends RefCounted

# Only an encounter transition changes this ID; rounds and timers do not.
var current_id: int = 1


func advance() -> void:
	current_id += 1
