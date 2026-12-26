class_name RunCasinoConfig
extends Resource

# Physical chips, converted to exact internal half-chips only by RunEconomy.
# PROVISIONAL balance is deliberately data, not scattered engine constants.
const MAX_AMOUNT: int = 1000000000
@export var casino_id: StringName = &"casino_01"
@export var display_name: String = "THE OPERATING ROOM"
@export var provisional_balance: bool = true
@export var starting_chips: int = 100
@export var minimum_bet: int = 10
@export var maximum_bet: int = 40
@export var bet_step: int = 2
@export var credit_numerator: int = 1
@export var chip_denominator: int = 2
@export_range(0.0, 1.0) var risk_probability: float = 0.25
@export var dealers: Array[RunDealerDefinition] = []
@export var content_id: StringName = &""
@export var first_clear_credits: int = 0
@export var completion_flag: StringName = &""
@export var environment_id: StringName = &"operating_room"
@export_file("*.json") var dialogue_path: String = ""
@export_file("*.json") var audio_path: String = ""

func copy_configuration() -> RunCasinoConfig:
	# External Resources are shared by duplicate(true). Freeze the rules as well
	# so a running encounter never observes edits to the catalog configuration.
	var copy := duplicate(true) as RunCasinoConfig
	for index: int in range(dealers.size()):
		if dealers[index] != null and dealers[index].rules != null:
			copy.dealers[index].rules = dealers[index].rules.duplicate() as RunBlackjackRules
		if dealers[index] != null and dealers[index].encounter_definition != null:
			copy.dealers[index].encounter_definition = dealers[index].encounter_definition.copy_definition()
	return copy

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if (content_id!=&"" and not WorldLocation.valid_id(String(content_id))) or first_clear_credits < 0 or first_clear_credits > MAX_AMOUNT:
		errors.append("Contenido o recompensa de casino inválidos.")
	if content_id == &"" and first_clear_credits != 0:
		errors.append("El casino heredado no concede bonus de contenido.")
	if not WorldLocation.valid_id(String(casino_id)) or display_name.strip_edges().is_empty() or (content_id==&"" and casino_id!=&"casino_01"):
		errors.append("Casino no disponible o sin nombre.")
	if completion_flag!=&"" and not WorldLocation.valid_id(String(completion_flag)):errors.append("Hito narrativo inválido.")
	if environment_id not in [&"operating_room",&"debt_factory",&"red_market",&"black_chapel"]:errors.append("Entorno desconocido.")
	if casino_id!=&"casino_01":
		if completion_flag==&"":errors.append("Falta el hito de finalización.")
		for path:String in [dialogue_path,audio_path]:
			if not path.begins_with("res://") or not path.ends_with(".json") or not FileAccess.file_exists(path):errors.append("Catálogo de presentación ausente.")
	if minimum_bet < 1 or maximum_bet < minimum_bet or maximum_bet > MAX_AMOUNT \
			or starting_chips < minimum_bet or starting_chips > MAX_AMOUNT \
			or bet_step < 1 or bet_step > maximum_bet:
		errors.append("Capital o límites de apuesta inválidos.")
	if bet_step > 0 and (minimum_bet % bet_step != 0 or maximum_bet % bet_step != 0):
		errors.append("Los límites normales deben pertenecer al paso configurado.")
	if credit_numerator < 1 or credit_numerator > 1000 or chip_denominator < 1 or chip_denominator > MAX_AMOUNT:
		errors.append("Tasa de conversión inválida.")
	if not is_finite(risk_probability) or risk_probability < 0 or risk_probability > 1:
		errors.append("Probabilidad de oferta inválida.")
	if dealers.size() != 4:
		errors.append("La run requiere exactamente cuatro crupieres.")
	var ids: Dictionary = {}
	var previous: int = 0
	for i: int in range(dealers.size()):
		var dealer := dealers[i]
		if dealer == null:
			errors.append("Definición de crupier ausente.")
			continue
		errors.append_array(dealer.validation_errors())
		if casino_id!=&"casino_01" and (dealer.appearance_id==&"" or dealer.personality.is_empty()):errors.append("Falta identidad de presentación del rival.")
		if ids.has(dealer.dealer_id) or dealer.position != i + 1 or dealer.starting_chips <= previous:
			errors.append("IDs, orden o reservas progresivas incoherentes.")
		ids[dealer.dealer_id] = true
		previous = dealer.starting_chips
	return errors
