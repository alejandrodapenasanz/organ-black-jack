class_name EncounterEffectState
extends RefCounted

# Public encounter rules, not a second wallet or inventory. Batches validate
# completely before notifications; commands only enqueue other modules.
var flags: Dictionary = {}
var ordinary_win: int = 1
var terminal: EncounterEvent.Result = EncounterEvent.Result.NONE
var requested_phases: Array[StringName] = []
var requested_abilities: Array[StringName] = []
var disabled_abilities: Array[StringName] = []
var requested_offers: Array[StringName] = []
var notices: Array[String] = []
var _busy: bool = false
var modifier_serial:int=0

func valid_batch(batch: Array[EncounterEffect], definition: EncounterDefinition) -> bool:
	for effect: EncounterEffect in batch:
		if effect==null or not effect.valid(): return false
		match effect.kind:
			EncounterEffect.Kind.OBJECTIVE_MODIFIER:
				if not definition.objective.accepts_modifier(effect.target) or definition.objective._finished: return false
			EncounterEffect.Kind.REQUEST_PHASE:
				var found:=false
				for rule: EncounterTransition in definition.transitions:
					if rule.transition_id==effect.target: found=true
				if not found: return false
			EncounterEffect.Kind.ACTIVATE_ABILITY,EncounterEffect.Kind.DEACTIVATE_ABILITY:
				var found:=false
				for skill: EncounterAbilityDefinition in definition.ability_definitions():
					if skill.ability_id==effect.target: found=true
				if not found: return false
			EncounterEffect.Kind.OPEN_OFFER:
				var found:=false
				for offer:EncounterOfferDefinition in definition.offer_definitions():
					if offer.offer_id==effect.target: found=true
				if not found: return false
	return true

func apply(batch: Array[EncounterEffect], definition: EncounterDefinition, pressure: PressureSystem) -> bool:
	if _busy or not valid_batch(batch,definition): return false
	_busy=true
	var movements:Array[int]=[]
	var next_pressure:=pressure.value
	for effect:EncounterEffect in batch:
		match effect.kind:
			EncounterEffect.Kind.OBJECTIVE_MODIFIER:
				modifier_serial+=1
				var applied:=definition.objective.apply_modifier(effect.target,effect.amount,modifier_serial)
				assert(applied)
			EncounterEffect.Kind.PRESSURE:
				next_pressure=clampi(next_pressure+effect.amount,0,100)
				movements.append(next_pressure)
			EncounterEffect.Kind.SET_FLAG: flags[String(effect.target)]=effect.amount==1
			EncounterEffect.Kind.ECONOMIC_MODIFIER: ordinary_win=effect.amount
			EncounterEffect.Kind.FINISH_ENCOUNTER: terminal=effect.amount as EncounterEvent.Result
			EncounterEffect.Kind.REQUEST_PHASE:
				if effect.target not in requested_phases: requested_phases.append(effect.target)
			EncounterEffect.Kind.ACTIVATE_ABILITY:
				if effect.target not in requested_abilities: requested_abilities.append(effect.target)
			EncounterEffect.Kind.DEACTIVATE_ABILITY:
				if effect.target not in disabled_abilities: disabled_abilities.append(effect.target)
			EncounterEffect.Kind.OPEN_OFFER:
				if effect.target not in requested_offers: requested_offers.append(effect.target)
		notices.append(effect.message)
	# All other state is committed before observers receive pressure changes.
	for value:int in movements:
		if pressure.profile.enabled: pressure._change(value,&"effect")
	_busy=false
	return true

func clear_requests() -> void:
	requested_phases.clear()
	requested_abilities.clear()
	disabled_abilities.clear()
	requested_offers.clear()

func finish() -> void:
	clear_requests()
	flags.clear()
	ordinary_win=1
	notices.clear()

func snapshot() -> Dictionary:
	return {"flags":flags.duplicate(),"ordinary_win":ordinary_win,"terminal":int(terminal),"modifier_serial":modifier_serial,"phases":EncounterSaveCodec.names(requested_phases),
		"abilities":EncounterSaveCodec.names(requested_abilities),"disabled":EncounterSaveCodec.names(disabled_abilities),"offers":EncounterSaveCodec.names(requested_offers),"notices":Array(notices)}

func restore(data:Variant,definition:EncounterDefinition) -> bool:
	if not data is Dictionary or not SaveCodec._integer(data.get("modifier_serial",0),0,RunSaveCodec.LIMIT): return false
	modifier_serial=int(data.get("modifier_serial",0))
	if not data is Dictionary or not data.get("flags") is Dictionary or not SaveCodec._integer(data.get("ordinary_win"),1,2) \
		or not SaveCodec._integer(data.get("terminal",0),0,2): return false
	for key:Variant in data.flags:
		if not key is String or key.is_empty() or not data.flags[key] is bool: return false
	var commands:Array[EncounterEffect]=[]
	for key:String in ["phases","abilities","disabled","offers","notices"]:
		if not data.get(key) is Array: return false
		var seen:Array[String]=[]
		for value:Variant in data[key]:
			if not value is String or value.is_empty(): return false
			if key=="notices": continue
			if value in seen: return false
			seen.append(value)
			var command:=EncounterEffect.new()
			command.target=StringName(value)
			command.kind={"phases":EncounterEffect.Kind.REQUEST_PHASE,"abilities":EncounterEffect.Kind.ACTIVATE_ABILITY,
				"disabled":EncounterEffect.Kind.DEACTIVATE_ABILITY,"offers":EncounterEffect.Kind.OPEN_OFFER}[key]
			commands.append(command)
	if not valid_batch(commands,definition): return false
	flags=data.flags.duplicate()
	ordinary_win=int(data.ordinary_win)
	terminal=int(data.get("terminal",0)) as EncounterEvent.Result
	requested_phases.assign(data.phases)
	requested_abilities.assign(data.abilities)
	disabled_abilities.assign(data.disabled)
	requested_offers.assign(data.offers)
	notices.assign(data.notices)
	return true
