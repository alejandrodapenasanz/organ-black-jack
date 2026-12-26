class_name RunBlackjackRules
extends Resource

@export var rules_id: StringName = &"standard_s17"
@export var stand_total: int = 17
@export var stands_soft_17: bool = true
@export var natural_numerator: int = 3
@export var natural_denominator: int = 2

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if rules_id != &"standard_s17" or stand_total != 17 or not stands_soft_17 \
			or natural_numerator != 3 or natural_denominator != 2:
		errors.append("Solo están aprobadas las reglas actuales S17 y natural 3:2.")
	return errors
