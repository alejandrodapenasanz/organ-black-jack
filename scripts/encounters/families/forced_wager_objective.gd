class_name ForcedWagerObjective
extends EncounterObjective

@export var steps:Array[ForcedWagerStep]=[]
@export var target_units:int=0
var completed:Array[Dictionary]=[]
var amounts:Array[int]=[]
var active:Dictionary={}
var modifier_token:int=0

func _init() -> void:
	objective_id=&"forced_wager";display_name="APUESTAS OBLIGATORIAS"

func configuration() -> Dictionary:
	var data:=super.configuration();data.target_units=target_units;data.steps=[]
	for step:ForcedWagerStep in steps: data.steps.append(step.snapshot())
	return data

func configuration_errors() -> PackedStringArray:
	var errors:=super.configuration_errors()
	if target_units<=0 or target_units>RunSaveCodec.LIMIT or steps.is_empty() or steps.size()>64: errors.append("Secuencia o meta de Forced Wager inválida.")
	var ids:Array[StringName]=[]
	for step:ForcedWagerStep in steps:
		if step==null or not step.valid() or step.step_id in ids: errors.append("Escalón nulo, repetido o inválido.")
		else: ids.append(step.step_id)
	return errors

func initialize(reserve:int) -> void:
	super.initialize(reserve)
	completed.clear();active.clear();amounts.clear();modifier_token=0
	for step:ForcedWagerStep in steps: amounts.append(step.wager_units)

func wager_constraint(view:Dictionary) -> Dictionary:
	var index:=completed.size()
	if index>=steps.size(): return {}
	var step:=steps[index]
	var organ:=String(step.organ_id)
	var amount:=amounts[index]
	if not organ.is_empty() and organ not in view.get("eligible_organs",[]) and step.fallback_units>0:
		organ="";amount=step.fallback_units
	return {"amount":amount,"allow_raise":step.allow_raise,"organ":organ}

func evaluate(view:Dictionary) -> EncounterEvent.Result:
	if completed.size()==steps.size() and int(view.player_available)>=target_units: return EncounterEvent.Result.VICTORY
	if not active.is_empty(): return EncounterEvent.Result.NONE
	var terms:=wager_constraint(view)
	if not terms.is_empty() and (not funded_amount(int(terms.amount),view) or (terms.organ!="" and terms.organ not in view.get("eligible_organs",[]))):
		return EncounterEvent.Result.DEFEAT
	return EncounterEvent.Result.NONE

func receive(event:EncounterEvent) -> void:
	if _finished: return
	if event.kind==EncounterEvent.Kind.HAND_STARTED and completed.size()<steps.size() and active.is_empty():
		active={"hand":event.hand_id,"step":completed.size(),"wager":int(event.facts().wager)}
	if event.kind!=EncounterEvent.Kind.HAND_RESOLVED or event.hand_id<=_last_hand: return
	super.receive(event)
	if not active.is_empty() and int(active.hand)==event.hand_id:
		if int(event.facts().outcome)!=BlackjackEngine.Outcome.PUSH:
			completed.append({"hand":event.hand_id,"outcome":int(event.facts().outcome)})
		active.clear()

func accepts_modifier(target:StringName) -> bool: return target==&"future_wagers"

func hand_cancelled(id:int) -> void:
	if int(active.get("hand",0))==id: active.clear()

func apply_modifier(target:StringName,amount:int,token:int) -> bool:
	if _finished or not accepts_modifier(target) or token<=modifier_token: return false
	# Freeze the active requirement, including PUSH retries of that same step.
	for i:int in range(completed.size()+(1 if not active.is_empty() else 0),amounts.size()):
		amounts[i]=clampi(amounts[i]+amount,1,RunSaveCodec.LIMIT)
	modifier_token=token
	return true

func progress(view:Dictionary) -> Dictionary:
	var terms:=wager_constraint(view)
	var text:="SECUENCIA %d/%d · META %s · SALDO %s" % [completed.size(),steps.size(),RunEconomy.format_chips(target_units),RunEconomy.format_chips(int(view.player_available))]
	if not terms.is_empty():
		text+=" · SIGUIENTE %s%s" % [RunEconomy.format_chips(int(terms.amount))," O MÁS" if terms.allow_raise else " FIJA"]
		if terms.organ!="": text+=" · EXIGE "+str(view.get("organ_names",{}).get(terms.organ,terms.organ))
		var upcoming:PackedStringArray=[]
		for i:int in range(completed.size(),steps.size()): upcoming.append(RunEconomy.format_chips(amounts[i]))
		text+=" · ESCALONES: "+" → ".join(upcoming)
	return {"id":String(objective_id),"title":display_name,"text":text}

func snapshot() -> Dictionary:
	var data:=super.snapshot()
	data.completed=completed.duplicate(true);data.amounts=Array(amounts);data.active=active.duplicate();data.modifier_token=modifier_token
	return data

func restore_progress(data:Dictionary,round_id:int) -> bool:
	if not super.restore_progress(data,round_id) or not data.get("completed") is Array or data.completed.size()>steps.size() \
		or not data.get("amounts") is Array or data.amounts.size()!=steps.size() or not data.get("active") is Dictionary \
		or not SaveCodec._integer(data.get("modifier_token"),0,RunSaveCodec.LIMIT): return false
	var previous:=0
	completed.clear();amounts.clear()
	for row:Variant in data.completed:
		if not row is Dictionary or not SaveCodec._integer(row.get("hand"),previous+1,_last_hand) \
			or not SaveCodec._integer(row.get("outcome"),1,4) or int(row.outcome)==BlackjackEngine.Outcome.PUSH: return false
		previous=int(row.hand);completed.append(EncounterSaveCodec._numbers(row))
	if completed.size()>resolved_hands: return false
	for value:Variant in data.amounts:
		if not SaveCodec._integer(value,1,RunSaveCodec.LIMIT): return false
		amounts.append(int(value))
	active=EncounterSaveCodec._numbers(data.active);modifier_token=int(data.modifier_token)
	if modifier_token==0:
		for i:int in range(steps.size()):
			if amounts[i]!=steps[i].wager_units: return false
	if not active.is_empty() and (active.get("hand")!=round_id or active.get("step")!=completed.size() or completed.size()>=steps.size() \
		or not SaveCodec._integer(active.get("wager"),1,RunSaveCodec.LIMIT) or round_id<=_last_hand): return false
	return true
