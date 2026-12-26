class_name RunDealerDefinition
extends Resource

@export var dealer_id: StringName
@export var display_name: String
@export_range(1, 4) var position: int = 1
@export var starting_chips: int = 40
@export var presentation_scene: PackedScene
@export_range(0, 3) var visual_variant: int = 0
@export var accent: Color = Color("87b98f")
@export var rules: RunBlackjackRules
@export var special_conditions: PackedStringArray = []
@export var encounter_definition: EncounterDefinition = EncounterDefinition.new()
@export var critical_slot: StringName = &""
@export var appearance_id: StringName = &""
@export_multiline var personality: String = ""

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if critical_slot != &"" and (critical_slot != &"eye" or encounter_definition == null or not encounter_definition.objective is LastOrganObjective):
		errors.append("Selección crítica incompatible con el encuentro.")
	if dealer_id == &"" or display_name.strip_edges().is_empty():
		errors.append("El crupier necesita identidad y nombre.")
	if position < 1 or position > 4 or starting_chips <= 0 or starting_chips > RunCasinoConfig.MAX_AMOUNT:
		errors.append("Posición o reserva inicial inválida.")
	if presentation_scene == null or visual_variant < 0 or visual_variant > 3:
		errors.append("Falta una presentación válida.")
	if rules == null:
		errors.append("Falta configuración de blackjack.")
	else:
		errors.append_array(rules.validation_errors())
	if not special_conditions.is_empty():
		errors.append("No hay condiciones especiales aprobadas en H6.")
	if encounter_definition == null: errors.append("Falta objetivo de encuentro.")
	else: errors.append_array(encounter_definition.validation_errors())
	return errors
