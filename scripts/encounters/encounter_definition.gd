class_name EncounterDefinition
extends Resource

@export var definition_id: StringName = &"bankruptcy"
@export var objective: EncounterObjective = BankruptcyObjective.new()
@export var development_only: bool = false
@export var pressure: PressureProfile = PressureProfile.new()
@export var phases: Array[EncounterPhase] = [EncounterPhase.new()]
@export var transitions:Array[EncounterTransition]=[]
@export var ability: EncounterAbilityDefinition
@export var abilities: Array[EncounterAbilityDefinition] = []
@export var offer: EncounterOfferDefinition
@export var offers: Array[EncounterOfferDefinition] = []

func offer_definitions() -> Array[EncounterOfferDefinition]:
	var result: Array[EncounterOfferDefinition] = []
	if offer!=null: result.append(offer)
	result.append_array(offers)
	return result

func ability_definitions() -> Array[EncounterAbilityDefinition]:
	var result: Array[EncounterAbilityDefinition] = []
	if ability!=null: result.append(ability)
	result.append_array(abilities)
	return result

func effect_definitions() -> Array[EncounterEffect]:
	var result:Array[EncounterEffect]=[]
	for phase:EncounterPhase in phases: result.append_array(phase.enter_effects+phase.exit_effects)
	for skill:EncounterAbilityDefinition in ability_definitions(): result.append_array(skill.effects+skill.exit_effects)
	for rule:PressureThreshold in pressure.rule_definitions(): result.append_array(rule.effects+rule.exit_effects)
	for proposal:EncounterOfferDefinition in offer_definitions():
		for key:String in ["accept_effects","reject_effects","win_effects","loss_effects","push_effects"]: result.append_array(proposal.get(key))
	return result

func copy_definition() -> EncounterDefinition:
	var copy := duplicate(true) as EncounterDefinition
	copy.objective = objective.duplicate(true) as EncounterObjective
	copy.pressure = pressure.duplicate(true) as PressureProfile
	copy.phases.clear()
	for phase: EncounterPhase in phases: copy.phases.append(phase.duplicate(true) as EncounterPhase)
	copy.transitions.clear()
	for rule:EncounterTransition in transitions:copy.transitions.append(rule.duplicate(true) as EncounterTransition)
	copy.ability = ability.duplicate(true) as EncounterAbilityDefinition if ability!=null else null
	copy.abilities.clear()
	for item: EncounterAbilityDefinition in abilities: copy.abilities.append(item.duplicate(true) as EncounterAbilityDefinition)
	copy.offer=offer.duplicate(true) as EncounterOfferDefinition if offer!=null else null
	copy.offers.clear()
	for item: EncounterOfferDefinition in offers: copy.offers.append(item.duplicate(true) as EncounterOfferDefinition)
	return copy

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if not WorldLocation.valid_id(String(definition_id)): errors.append("Identidad de encuentro inválida.")
	if development_only != (definition_id == &"development"): errors.append("Perfil DEV incoherente.")
	if objective == null or objective.objective_id == &"": errors.append("Falta objetivo explícito.")
	else: errors.append_array(objective.configuration_errors())
	if pressure == null: errors.append("Falta perfil de presión.")
	else:
		errors.append_array(pressure.validation_errors())
	if phases.is_empty(): errors.append("Fase inicial requerida.")
	var ids: Array[StringName] = []
	for phase: EncounterPhase in phases:
		if phase==null or phase.phase_id==&"" or phase.phase_id in ids:
			errors.append("Fase nula o repetida.")
			continue
		ids.append(phase.phase_id)
	for i: int in range(phases.size()):
		var phase := phases[i]
		if phase==null: continue
		if phase.next_id!=&"" and phase.next_id not in ids: errors.append("Destino de transición inexistente.")
		if phase.required_pressure<0 or pressure==null or phase.required_pressure>pressure.maximum: errors.append("Requisito de fase inválido.")
		for effect:EncounterEffect in phase.enter_effects+phase.exit_effects:
			if effect==null or not effect.valid():errors.append("Efecto de fase inválido.")
	var transition_ids:Array[StringName]=[]
	for rule:EncounterTransition in transitions:
		if rule==null or not rule.valid(ids) or rule.transition_id in transition_ids:errors.append("Transición inválida o ID duplicado.")
		else:transition_ids.append(rule.transition_id)
	var ability_ids: Array[StringName] = []
	for item: EncounterAbilityDefinition in ability_definitions():
		if item==null or not item.valid() or item.ability_id in ability_ids:
			errors.append("Habilidad inválida o ID duplicado.")
			continue
		ability_ids.append(item.ability_id)
		var allowed: Array[StringName] = []
		allowed.assign(item.phases)
		if allowed.is_empty(): allowed.append(item.phase_id)
		for phase: StringName in allowed:
			if phase not in ids: errors.append("Fase de habilidad inexistente.")
	var offer_ids:Array[StringName]=[]
	for item:EncounterOfferDefinition in offer_definitions():
		if item==null or not item.valid() or item.phase_id not in ids or item.offer_id in offer_ids:
			errors.append("Oferta inválida, fase inexistente o ID duplicado.")
			continue
		offer_ids.append(item.offer_id)
		if item.currency==EncounterOfferDefinition.Currency.DEVELOPMENT_TOKENS and not development_only:
			errors.append("Los marcadores de ensayo requieren perfil DEV.")
	if errors.is_empty():
		errors.append_array(objective.definition_errors(self))
		var checker:=EncounterEffectState.new()
		var batches:Array[Array]=[]
		for phase:EncounterPhase in phases: batches.append(phase.enter_effects+phase.exit_effects)
		for skill:EncounterAbilityDefinition in ability_definitions(): batches.append(skill.effects+skill.exit_effects)
		for rule:PressureThreshold in pressure.rule_definitions(): batches.append(rule.effects+rule.exit_effects)
		for proposal:EncounterOfferDefinition in offer_definitions():
			for key:String in ["accept_effects","reject_effects","win_effects","loss_effects","push_effects"]: batches.append(proposal.get(key))
		for raw:Array in batches:
			var batch:Array[EncounterEffect]=[]
			batch.assign(raw)
			if not checker.valid_batch(batch,self): errors.append("Efecto con referencia inexistente.")
	return errors

func snapshot() -> Dictionary:
	var rows: Array[Dictionary] = []
	for phase: EncounterPhase in phases: rows.append(phase.snapshot())
	var edges:Array[Dictionary]=[]
	for rule:EncounterTransition in transitions:edges.append(rule.snapshot())
	var skills: Array[Dictionary] = []
	for item: EncounterAbilityDefinition in abilities: skills.append(item.snapshot())
	var proposals:Array[Dictionary]=[]
	for item:EncounterOfferDefinition in offers: proposals.append(item.snapshot())
	return {"id":String(definition_id),"objective":String(objective.objective_id),"family":objective.configuration(),
		"development":development_only,"pressure":pressure.snapshot(),"phases":rows,
		"ability":ability.snapshot() if ability!=null else null,"abilities":skills,"offer":offer.snapshot() if offer!=null else null,"offers":proposals,"transitions":edges}

static func restore(value: Variant) -> EncounterDefinition:
	if not value is Dictionary or not value.get("id") is String or not WorldLocation.valid_id(value.id) \
			or not value.get("objective") is String or not value.get("development") is bool: return null
	var config := EncounterDefinition.new()
	if value.has("family"):
		config.objective=EncounterObjectiveFactory.restore_configuration(value.family)
		if config.objective==null or String(config.objective.objective_id)!=value.objective: return null
	elif value.objective!="bankruptcy": return null
	config.definition_id = StringName(value.id)
	config.development_only = value.development
	config.pressure = PressureProfile.restore(value.get("pressure"))
	if value.has("phases"):
		if not value.phases is Array: return null
		config.phases.clear()
		for row: Variant in value.phases:
			var phase := EncounterPhase.restore(row)
			if phase==null: return null
			config.phases.append(phase)
	if not value.get("transitions",[]) is Array:return null
	for row:Variant in value.get("transitions",[]):
		var rule:=EncounterTransition.restore(row)
		if rule==null:return null
		config.transitions.append(rule)
	if value.get("ability")!=null:
		config.ability=EncounterAbilityDefinition.restore(value.ability)
		if config.ability==null: return null
	if not value.get("abilities",[]) is Array: return null
	for row: Variant in value.get("abilities",[]):
		var item:=EncounterAbilityDefinition.restore(row)
		if item==null: return null
		config.abilities.append(item)
	if value.get("offer")!=null:
		config.offer=EncounterOfferDefinition.restore(value.offer)
		if config.offer==null: return null
	if not value.get("offers",[]) is Array: return null
	for row:Variant in value.get("offers",[]):
		var item:=EncounterOfferDefinition.restore(row)
		if item==null: return null
		config.offers.append(item)
	return config if config.validation_errors().is_empty() else null
