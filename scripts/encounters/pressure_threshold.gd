class_name PressureThreshold
extends Resource

@export var effect_id:StringName=&"reaction"
@export_range(1,100) var value:int=30
@export var priority:int=0
@export var repeatable:bool=false
@export var reversible:bool=false
@export var condition:EncounterCondition=EncounterCondition.new()
@export var effects:Array[EncounterEffect]=[EncounterEffect.new()]
@export var exit_effects:Array[EncounterEffect]=[]

func valid() -> bool:
	if effect_id==&"" or value<1 or value>100 or condition==null or not condition.valid() or effects.is_empty():return false
	if reversible!=not exit_effects.is_empty():return false
	for effect:EncounterEffect in effects+exit_effects:
		if effect==null or not effect.valid():return false
	return true

func snapshot() -> Dictionary:
	var on_enter:Array[Dictionary]=[]
	var on_exit:Array[Dictionary]=[]
	for effect:EncounterEffect in effects:on_enter.append(effect.snapshot())
	for effect:EncounterEffect in exit_effects:on_exit.append(effect.snapshot())
	return {"id":String(effect_id),"value":value,"priority":priority,"repeatable":repeatable,
		"reversible":reversible,"condition":condition.snapshot(),"effects":on_enter,"exit":on_exit}

static func restore(data: Variant) -> PressureThreshold:
	if not data is Dictionary or not data.get("id") is String or not SaveCodec._integer(data.get("value"),1,100) \
		or not SaveCodec._integer(data.get("priority"),-1000000000,1000000000) or not data.get("repeatable") is bool \
		or not data.get("reversible") is bool or not data.get("effects") is Array or not data.get("exit") is Array:return null
	var rule:=PressureThreshold.new()
	rule.effect_id=StringName(data.id)
	rule.value=int(data.value)
	rule.priority=int(data.priority)
	rule.repeatable=data.repeatable
	rule.reversible=data.reversible
	rule.condition=EncounterCondition.restore(data.get("condition"))
	rule.effects.clear()
	for row:Variant in data.effects:
		var effect:=EncounterEffect.restore(row)
		if effect==null:return null
		rule.effects.append(effect)
	for row:Variant in data.exit:
		var effect:=EncounterEffect.restore(row)
		if effect==null:return null
		rule.exit_effects.append(effect)
	return rule if rule.valid() else null
