class_name ForcedWagerStep
extends Resource

@export var step_id:StringName
@export var wager_units:int=0
@export var allow_raise:bool=false
@export var organ_id:StringName
# Zero means no alternative; only a declared fallback may replace a missing organ.
@export var fallback_units:int=0

func valid() -> bool:
	return step_id!=&"" and wager_units>0 and wager_units<=RunSaveCodec.LIMIT and fallback_units>=0 \
		and fallback_units<=RunSaveCodec.LIMIT and (fallback_units==0 or organ_id!=&"")

func snapshot() -> Dictionary:
	return {"id":String(step_id),"wager_units":wager_units,"allow_raise":allow_raise,"organ_id":String(organ_id),"fallback_units":fallback_units}

static func restore(data:Variant) -> ForcedWagerStep:
	if not data is Dictionary or not data.get("id") is String or not data.get("organ_id") is String \
		or not data.get("allow_raise") is bool or not SaveCodec._integer(data.get("wager_units"),1,RunSaveCodec.LIMIT) \
		or not SaveCodec._integer(data.get("fallback_units"),0,RunSaveCodec.LIMIT): return null
	var step:=ForcedWagerStep.new()
	step.step_id=StringName(data.id);step.wager_units=int(data.wager_units);step.allow_raise=data.allow_raise
	step.organ_id=StringName(data.organ_id);step.fallback_units=int(data.fallback_units)
	return step if step.valid() else null
