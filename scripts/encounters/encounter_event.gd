class_name EncounterEvent
extends RefCounted

enum Kind { HAND_STARTED, HAND_RESOLVED, HAND_WON, HAND_LOST, HAND_PUSHED,
	BLACKJACK_NATURAL, CHIPS_TRANSFERRED, ORGAN_WAGERED, ORGAN_LOST, ORGAN_RETAINED,
	PRESSURE_CHANGED, PRESSURE_THRESHOLD, PHASE_CHANGED, ABILITY_ACTIVATED,
	ABILITY_DEACTIVATED, OFFER_CREATED, OFFER_ACCEPTED, OFFER_REJECTED,
	OFFER_RESOLVED, OFFER_CANCELLED, ENCOUNTER_WON, ENCOUNTER_LOST, ENCOUNTER_FINISHED, HAND_CANCELLED }
enum Result { NONE, VICTORY, DEFEAT }

var encounter_id: StringName
var sequence: int
var hand_id: int
var kind: Kind
var _facts: Dictionary

func _init(id: StringName, number: int, round_id: int, type: Kind, facts: Dictionary = {}) -> void:
	encounter_id = id
	sequence = number
	hand_id = round_id
	kind = type
	_facts = facts.duplicate(true)

func facts() -> Dictionary:
	# Listeners receive copies, never live wallets, cards or mutable receipts.
	return _facts.duplicate(true)

func record() -> Dictionary:
	return {"encounter": String(encounter_id), "sequence": sequence,
		"hand": hand_id, "kind": int(kind), "facts": facts()}
