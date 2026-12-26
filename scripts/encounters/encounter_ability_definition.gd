class_name EncounterAbilityDefinition
extends Resource

@export var ability_id: StringName = &"diagnostic"
@export var display_name: String = "Diagnóstico DEV"
@export var description: String = "Señal visual; no modifica cartas, órganos ni dinero."
@export var phase_id: StringName = &"stress"
@export var pressure_cost: int = 10
@export var duration_hands: int = 2
@export var cooldown_hands: int = 1
@export var phases: Array[StringName] = []
@export var priority: int = 0
@export var automatic: bool = false
@export var repeatable: bool = true
@export var permanent: bool = false
@export var conflict_group: StringName = &""
@export var condition: EncounterCondition = EncounterCondition.new()
@export var validity: EncounterCondition = EncounterCondition.new()
@export var effects: Array[EncounterEffect] = []
@export var exit_effects: Array[EncounterEffect] = []

func available_in(phase: StringName) -> bool:
	return phase in phases if not phases.is_empty() else phase == phase_id

func valid() -> bool:
	if condition == null or validity == null or not condition.valid() or not validity.valid(): return false
	var seen: Array[StringName] = []
	for phase: StringName in phases:
		if phase == &"" or phase in seen: return false
		seen.append(phase)
	for effect: EncounterEffect in effects + exit_effects:
		if effect == null or not effect.valid(): return false
	# Point effects are never reversed implicitly. Lasting temporary rules must
	# declare their cleanup so duration/phase exit cannot leave them installed.
	if not permanent:
		for effect:EncounterEffect in effects:
			if effect.kind not in [EncounterEffect.Kind.SET_FLAG,EncounterEffect.Kind.ECONOMIC_MODIFIER]: continue
			var cleanup:=false
			for ending:EncounterEffect in exit_effects:
				if ending.kind==effect.kind and ending.target==effect.target: cleanup=true
			if not cleanup: return false
	return ability_id!=&"" and not display_name.is_empty() and display_name.length()<=80 \
		and description.length()<=240 and phase_id!=&"" and pressure_cost>=0 and pressure_cost<=1000000 \
		and duration_hands>=1 and cooldown_hands>=0

func snapshot() -> Dictionary:
	var commands: Array[Dictionary] = []
	var cleanup: Array[Dictionary] = []
	for effect: EncounterEffect in effects: commands.append(effect.snapshot())
	for effect: EncounterEffect in exit_effects: cleanup.append(effect.snapshot())
	return {"id":String(ability_id),"name":display_name,"description":description,"phase":String(phase_id),
		"cost":pressure_cost,"duration":duration_hands,"cooldown":cooldown_hands,
		"phases":EncounterSaveCodec.names(phases),"priority":priority,"automatic":automatic,"repeatable":repeatable,
		"permanent":permanent,"conflict":String(conflict_group),"condition":condition.snapshot(),
		"validity":validity.snapshot(),"effects":commands,"exit_effects":cleanup}

static func restore(data: Variant) -> EncounterAbilityDefinition:
	if not data is Dictionary or not data.get("id") is String or not data.get("name") is String \
			or not data.get("description") is String or not data.get("phase") is String \
			or not SaveCodec._integer(data.get("cost"),0,1000000) or not SaveCodec._integer(data.get("duration"),1,1000000000) \
			or not SaveCodec._integer(data.get("cooldown"),0,1000000000): return null
	var ability := EncounterAbilityDefinition.new()
	ability.ability_id=StringName(data.id)
	ability.display_name=data.name
	ability.description=data.description
	ability.phase_id=StringName(data.phase)
	ability.pressure_cost=int(data.cost)
	ability.duration_hands=int(data.duration)
	ability.cooldown_hands=int(data.cooldown)
	if not data.get("phases",[]) is Array or not SaveCodec._integer(data.get("priority",0),-1000000000,1000000000) \
		or not data.get("conflict","") is String: return null
	for phase: Variant in data.get("phases",[]):
		if not phase is String: return null
		ability.phases.append(StringName(phase))
	ability.priority=int(data.get("priority",0))
	ability.conflict_group=StringName(data.get("conflict",""))
	for key: String in ["automatic","repeatable","permanent"]:
		if data.has(key):
			if not data[key] is bool: return null
			ability.set(key,data[key])
	for key: String in ["condition","validity"]:
		if data.has(key):
			var rule:=EncounterCondition.restore(data[key])
			if rule==null: return null
			ability.set(key,rule)
	for key: String in ["effects","exit_effects"]:
		if not data.get(key,[]) is Array: return null
		for row: Variant in data.get(key,[]):
			var effect:=EncounterEffect.restore(row)
			if effect==null: return null
			ability.get(key).append(effect)
	return ability if ability.valid() else null
