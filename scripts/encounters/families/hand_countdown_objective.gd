class_name HandCountdownObjective
extends EncounterObjective

# Internal half-chips, just like the authoritative run ledger.
@export var target_units:int=0
@export var initial_hands:int=0
var remaining:int=0
var adjustment:int=0
var modifier_token:int=0

func _init() -> void:
	objective_id=&"hand_countdown"
	display_name="ALCANZA LA META ANTES DE AGOTAR LAS MANOS"

func configuration() -> Dictionary:
	var data:=super.configuration()
	data.target_units=target_units
	data.initial_hands=initial_hands
	return data

func configuration_errors() -> PackedStringArray:
	var errors:=super.configuration_errors()
	if target_units<=0 or target_units>RunSaveCodec.LIMIT: errors.append("Cuenta atrás requiere meta económica positiva explícita.")
	if initial_hands<=0 or initial_hands>1000000000: errors.append("Cuenta atrás requiere número positivo de manos.")
	return errors

func initialize(reserve:int) -> void:
	super.initialize(reserve)
	remaining=initial_hands
	adjustment=0
	modifier_token=0

func receive(event:EncounterEvent) -> void:
	if _finished or event.kind!=EncounterEvent.Kind.HAND_RESOLVED or event.hand_id<=_last_hand: return
	super.receive(event)
	remaining=maxi(0,initial_hands+adjustment-resolved_hands)

func evaluate(view:Dictionary) -> EncounterEvent.Result:
	# A completed last hand wins before exhaustion; funds alone at entry don't.
	if resolved_hands>0 and int(view.player_available)>=target_units: return EncounterEvent.Result.VICTORY
	if remaining==0: return EncounterEvent.Result.DEFEAT
	return EncounterEvent.Result.NONE

func accepts_modifier(target:StringName) -> bool:
	return target==&"hands"

func apply_modifier(target:StringName,amount:int,token:int) -> bool:
	if _finished or not accepts_modifier(target) or token<=modifier_token: return false
	remaining=clampi(remaining+amount,0,1000000000)
	adjustment=remaining+resolved_hands-initial_hands
	modifier_token=token
	return true

func progress(view:Dictionary) -> Dictionary:
	return {"id":String(objective_id),"title":"ÚLTIMA MANO" if remaining==1 else "MANOS RESTANTES · %d" % remaining,
		"remaining":remaining,"target":target_units,"value":int(view.player_available),
		"text":"META %s · SALDO %s" % [RunEconomy.format_chips(target_units),RunEconomy.format_chips(int(view.player_available))]}

func snapshot() -> Dictionary:
	var data:=super.snapshot()
	data.remaining=remaining;data.adjustment=adjustment;data.modifier_token=modifier_token
	return data

func restore_progress(data:Dictionary,round_id:int) -> bool:
	if not super.restore_progress(data,round_id) \
		or not SaveCodec._integer(data.get("remaining"),0,1000000000) \
		or not SaveCodec._integer(data.get("adjustment"),-1000000000,RunSaveCodec.LIMIT) \
		or not SaveCodec._integer(data.get("modifier_token"),0,RunSaveCodec.LIMIT): return false
	if int(data.remaining)!=maxi(0,initial_hands+int(data.adjustment)-resolved_hands): return false
	remaining=int(data.remaining);adjustment=int(data.adjustment);modifier_token=int(data.modifier_token)
	return true
