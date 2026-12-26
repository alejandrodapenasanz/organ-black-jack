class_name EncounterTransition
extends Resource

@export var transition_id:StringName=&""
@export var from_phase:StringName=&""
@export var to_phase:StringName=&""
@export var priority:int=0
@export var requires_request:bool=false
@export var condition:EncounterCondition=EncounterCondition.new()
@export var message:String="El crupier cambia de estrategia."

func valid(ids:Array[StringName]) -> bool:
	return transition_id!=&"" and from_phase in ids and to_phase in ids and from_phase!=to_phase \
		and condition!=null and condition.valid() and not message.is_empty()

func snapshot() -> Dictionary:
	return {"id":String(transition_id),"from":String(from_phase),"to":String(to_phase),"priority":priority,
		"request":requires_request,"condition":condition.snapshot(),"message":message}

static func restore(data:Variant) -> EncounterTransition:
	if not data is Dictionary or not data.get("id") is String or not data.get("from") is String or not data.get("to") is String \
		or not SaveCodec._integer(data.get("priority"),-1000000000,1000000000) or not data.get("request") is bool or not data.get("message") is String:return null
	var rule:=EncounterTransition.new()
	rule.transition_id=StringName(data.id)
	rule.from_phase=StringName(data.from)
	rule.to_phase=StringName(data.to)
	rule.priority=int(data.priority)
	rule.requires_request=data.request
	rule.condition=EncounterCondition.restore(data.get("condition"))
	rule.message=data.message
	return rule
