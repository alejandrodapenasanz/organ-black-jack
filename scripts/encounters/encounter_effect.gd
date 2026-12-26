class_name EncounterEffect
extends Resource

# Commands are explicit adapters, never executable scripts from save data.
enum Kind { ANNOUNCE, PRESSURE, REQUEST_PHASE, ACTIVATE_ABILITY, DEACTIVATE_ABILITY, OPEN_OFFER, SET_FLAG, ECONOMIC_MODIFIER, FINISH_ENCOUNTER, OBJECTIVE_MODIFIER }
@export var kind:Kind=Kind.ANNOUNCE
@export var target:StringName=&""
@export var amount:int=0
@export var message:String="Reacción del crupier"

func valid() -> bool:
	if kind<Kind.ANNOUNCE or kind>Kind.OBJECTIVE_MODIFIER or message.is_empty():return false
	if kind==Kind.PRESSURE:return amount>=-100 and amount<=100
	if kind==Kind.ANNOUNCE:return true
	if kind==Kind.FINISH_ENCOUNTER:return amount in [1,2]
	if target==&"":return false
	if kind==Kind.SET_FLAG:return amount in [0,1]
	if kind==Kind.OBJECTIVE_MODIFIER:return amount>=-1000000000 and amount<=1000000000
	# The adapter changes only a future ordinary-win modifier; never a receipt.
	if kind==Kind.ECONOMIC_MODIFIER:return target==&"ordinary_win" and amount in [1,2]
	return true

func snapshot() -> Dictionary:
	return {"kind":int(kind),"target":String(target),"amount":amount,"message":message}

static func restore(data: Variant) -> EncounterEffect:
	if not data is Dictionary or not SaveCodec._integer(data.get("kind"),0,Kind.OBJECTIVE_MODIFIER) \
		or not data.get("target") is String or not SaveCodec._integer(data.get("amount"),-1000000000,1000000000) or not data.get("message") is String:return null
	var effect:=EncounterEffect.new()
	effect.kind=int(data.kind) as Kind
	effect.target=StringName(data.target)
	effect.amount=int(data.amount)
	effect.message=data.message
	return effect if effect.valid() else null
