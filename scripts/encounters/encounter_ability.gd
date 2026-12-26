class_name EncounterAbility
extends RefCounted

signal activated
signal deactivated(reason: StringName)
var definition: EncounterAbilityDefinition
var remaining: int = 0
var cooldown: int = 0
var last_hand: int = 0
var activations: int = 0
var last_activation: int = -1

func _init(settings: EncounterAbilityDefinition = null) -> void:
	definition = settings.duplicate(true) as EncounterAbilityDefinition if settings!=null else null

func can_activate(phase: StringName, pressure: PressureSystem) -> bool:
	return definition!=null and definition.available_in(phase) and remaining==0 and cooldown==0 \
		and (definition.repeatable or activations==0) \
		and pressure.value-pressure.profile.minimum>=definition.pressure_cost

func activate(phase: StringName, pressure: PressureSystem, resolution: int = -1) -> bool:
	var token:=last_hand if resolution<0 else resolution
	if not can_activate(phase,pressure) or token<=last_activation: return false
	# Set the latch before resource notifications; callbacks cannot spend twice.
	remaining=definition.duration_hands
	if definition.pressure_cost>0 and not pressure.consume(definition.pressure_cost,pressure.last_command+1):
		remaining=0
		return false
	activations+=1
	last_activation=token
	activated.emit()
	return true

func deactivate(reason: StringName) -> bool:
	if remaining==0: return false
	remaining=0
	cooldown=definition.cooldown_hands
	deactivated.emit(reason)
	return true

func receive(event: EncounterEvent) -> void:
	if definition==null or event.kind!=EncounterEvent.Kind.HAND_RESOLVED or event.hand_id<=last_hand: return
	last_hand=event.hand_id
	if remaining>0 and not definition.permanent:
		remaining-=1
		if remaining==0:
			cooldown=definition.cooldown_hands
			deactivated.emit(&"duration")
	elif cooldown>0: cooldown-=1

func snapshot() -> Dictionary:
	return {"remaining":remaining,"cooldown":cooldown,"last_hand":last_hand,"activations":activations,"last_activation":last_activation}

func restore(data: Variant, round_id: int, phase: StringName) -> bool:
	if not data is Dictionary or not SaveCodec._integer(data.get("remaining"),0,definition.duration_hands if definition!=null else 0) \
			or not SaveCodec._integer(data.get("cooldown"),0,definition.cooldown_hands if definition!=null else 0) \
			or not SaveCodec._integer(data.get("last_hand"),0,round_id) or not SaveCodec._integer(data.get("activations"),0,1000000000): return false
	if not SaveCodec._integer(data.get("last_activation",-1),-1,round_id): return false
	if (int(data.remaining)>0 and (int(data.cooldown)>0 or (not definition.permanent and not definition.available_in(phase)) or int(data.activations)==0)) \
			or (definition==null and (int(data.activations)!=0 or int(data.last_hand)!=0)): return false
	if definition!=null and not definition.repeatable and int(data.activations)>1: return false
	remaining=int(data.remaining)
	cooldown=int(data.cooldown)
	last_hand=int(data.last_hand)
	activations=int(data.activations)
	last_activation=int(data.get("last_activation",last_hand if activations>0 else -1))
	return true
