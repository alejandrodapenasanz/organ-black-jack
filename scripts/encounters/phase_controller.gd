class_name PhaseController
extends RefCounted

signal changed(previous:StringName,current:StringName)
var definitions:Array[EncounterPhase]=[]
var transitions:Array[EncounterTransition]=[]
var current:int=0
var visited:Array[StringName]=[]
var last_resolution:int=-1
var last_transition:StringName=&""
var _resolving:bool=false

func _init(phases:Array[EncounterPhase], rules:Array[EncounterTransition]=[]) -> void:
	for phase:EncounterPhase in phases:definitions.append(phase.duplicate(true) as EncounterPhase)
	for rule:EncounterTransition in rules:transitions.append(rule.duplicate(true) as EncounterTransition)
	if transitions.is_empty():
		for phase:EncounterPhase in definitions:
			if phase.next_id==&"":continue
			var target:=_index(phase.next_id)
			if target<0:continue
			var rule:=EncounterTransition.new()
			rule.transition_id=StringName(String(phase.phase_id)+"_to_"+String(phase.next_id))
			rule.from_phase=phase.phase_id
			rule.to_phase=phase.next_id
			rule.requires_request=true
			rule.condition=EncounterCondition.compare(&"pressure","ge",definitions[target].required_pressure)
			transitions.append(rule)
	visited.append(definitions[0].phase_id)

func active() -> EncounterPhase:return definitions[current]

func _index(id:StringName) -> int:
	for i:int in range(definitions.size()):
		if definitions[i].phase_id==id:return i
	return -1

func transition(target:StringName, pressure:int, resolution_id:int=0) -> bool:
	var requested:Array[StringName]=[]
	for rule:EncounterTransition in transitions:
		if rule.from_phase==active().phase_id and rule.to_phase==target:requested.append(rule.transition_id)
	if requested.is_empty():return false
	return resolve(resolution_id,{"pressure":pressure},[],requested)

func resolve(resolution_id:int,view:Dictionary,facts:Array[String],requested:Array[StringName],validate_effects:Callable=Callable(),apply_effects:Callable=Callable()) -> bool:
	if _resolving or resolution_id<=last_resolution:return false
	_resolving=true
	var candidates:Array[int]=[]
	for i:int in range(transitions.size()):
		var rule:=transitions[i]
		if rule.from_phase==active().phase_id and (not rule.requires_request or rule.transition_id in requested):candidates.append(i)
	candidates.sort_custom(_ordered)
	for i:int in candidates:
		var rule:=transitions[i]
		if not rule.condition.evaluate(view,facts):continue
		var destination:=_index(rule.to_phase)
		if destination<0:continue
		var effects:Array[EncounterEffect]=[]
		effects.append_array(active().exit_effects)
		effects.append_array(definitions[destination].enter_effects)
		if validate_effects.is_valid() and not bool(validate_effects.call(effects)):continue
		if apply_effects.is_valid() and not bool(apply_effects.call(effects,rule.to_phase)):continue
		var previous:=active().phase_id
		current=destination
		if rule.to_phase not in visited:visited.append(rule.to_phase)
		last_resolution=resolution_id
		last_transition=rule.transition_id
		changed.emit(previous,rule.to_phase)
		_resolving=false
		return true
	_resolving=false
	return false

func _ordered(a:int,b:int) -> bool:
	return transitions[a].priority>transitions[b].priority if transitions[a].priority!=transitions[b].priority else a<b

func snapshot() -> Dictionary:
	var ids:Array[String]=[]
	for id:StringName in visited:ids.append(String(id))
	return {"current":current,"visited":ids,"last_resolution":last_resolution,"last_transition":String(last_transition)}

func restore(data:Variant,round_id:int=1000000000) -> bool:
	if not data is Dictionary or not SaveCodec._integer(data.get("current"),0,definitions.size()-1) \
		or not data.get("visited") is Array or data.visited.is_empty() or data.visited.size()>definitions.size():return false
	var restored:Array[StringName]=[]
	for id:Variant in data.visited:
		if not id is String or _index(StringName(id))<0 or StringName(id) in restored:return false
		restored.append(StringName(id))
	if restored[0]!=definitions[0].phase_id or definitions[int(data.current)].phase_id not in restored:return false
	if not SaveCodec._integer(data.get("last_resolution",-1),-1,round_id) or not data.get("last_transition","") is String:return false
	var token:int=int(data.get("last_resolution",-1))
	var last:StringName=StringName(data.get("last_transition",""))
	if last!=&"":
		var found:=false
		for rule:EncounterTransition in transitions:
			if rule.transition_id==last and rule.to_phase==definitions[int(data.current)].phase_id:found=true
		if not found or token<0:return false
	current=int(data.current)
	visited=restored
	last_resolution=token
	last_transition=last
	return true
