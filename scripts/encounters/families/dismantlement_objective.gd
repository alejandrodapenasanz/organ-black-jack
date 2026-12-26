class_name DismantlementObjective
extends EncounterObjective

enum PartState { INTACT, AVAILABLE, EXTRACTED }
@export var components:Array[DismantlementComponent]=[]
var states:Dictionary={}
var extractions:Dictionary={}
var failed_component:StringName

func _init() -> void:
	objective_id=&"dismantlement";display_name="DESMANTELAMIENTO"

func configuration() -> Dictionary:
	var data:=super.configuration();data.components=[]
	for part:DismantlementComponent in components: data.components.append(part.snapshot())
	return data

func configuration_errors() -> PackedStringArray:
	var errors:=super.configuration_errors()
	var ids:Array[StringName]=[];var offers:Array[StringName]=[];var required:=0
	if components.is_empty() or components.size()>32: errors.append("Lista finita de componentes requerida.")
	for part:DismantlementComponent in components:
		if part==null or not part.valid() or part.component_id in ids or part.offer_id in offers:
			errors.append("Componente/oferta nulo, inválido o repetido.");continue
		ids.append(part.component_id);offers.append(part.offer_id)
		if part.mandatory: required+=1
	if required==0: errors.append("Falta un componente obligatorio.")
	if not errors.is_empty(): return errors
	var graph:Dictionary={}
	for part:DismantlementComponent in components:
		var seen:Array[StringName]=[]
		for id:StringName in part.dependencies:
			if id not in ids or id==part.component_id or id in seen: errors.append("Dependencia de componente inválida.")
			seen.append(id)
		graph[part.component_id]=seen
	var done:Array[StringName]=[]
	for attempt:int in range(components.size()):
		for id:StringName in graph:
			if id in done: continue
			var ready:=true
			for dependency:StringName in graph[id]:
				if dependency not in done: ready=false
			if ready: done.append(id)
	if done.size()!=components.size(): errors.append("Dependencias circulares de componentes.")
	return errors

func definition_errors(definition:EncounterDefinition) -> PackedStringArray:
	var errors:=PackedStringArray()
	var checker:=EncounterEffectState.new()
	for part:DismantlementComponent in components:
		var linked:EncounterOfferDefinition
		for offer:EncounterOfferDefinition in definition.offer_definitions():
			if offer.offer_id==part.offer_id: linked=offer
		if linked==null or not linked.decisive or not linked.repeatable or linked.push_resolves_objective or linked.wager_units<=0:
			errors.append("Componente exige una decisiva repetible con apuesta explícita y PUSH sin resolver.")
		if not checker.valid_batch(part.consequences,definition): errors.append("Consecuencia de extracción inválida.")
	return errors

func context_errors(profile:PlayerProfile) -> PackedStringArray:
	var errors:=PackedStringArray()
	for part:DismantlementComponent in components:
		if part.reward_type!=&"" and (not profile.definitions.has(part.reward_type) or profile.definitions[part.reward_type].is_basic):
			errors.append("Recompensa explícita fuera del catálogo de especiales.")
	return errors

func initialize(reserve:int) -> void:
	super.initialize(reserve);states.clear();extractions.clear();failed_component=&""
	for part:DismantlementComponent in components: states[String(part.component_id)]=PartState.INTACT

func refresh(view:Dictionary,facts:Array[String]) -> void:
	for part:DismantlementComponent in components:
		var id:=String(part.component_id)
		if int(states.get(id,0))!=PartState.INTACT: continue
		var ready:=true
		for dependency:StringName in part.dependencies:
			if int(states.get(String(dependency),0))!=PartState.EXTRACTED: ready=false
		if ready and part.unlock.evaluate(view,facts): states[id]=PartState.AVAILABLE

func offer_allowed(id:StringName) -> bool:
	for part:DismantlementComponent in components:
		if part.offer_id==id: return int(states.get(String(part.component_id),0))==PartState.AVAILABLE
	return true

func receive(event:EncounterEvent) -> void:
	if _finished: return
	super.receive(event)
	if event.kind!=EncounterEvent.Kind.OFFER_RESOLVED: return
	var facts:=event.facts()
	for part:DismantlementComponent in components:
		var id:=String(part.component_id)
		if facts.get("offer")!=String(part.offer_id) or int(states[id])!=PartState.AVAILABLE or extractions.has(id): continue
		if int(facts.outcome) in [BlackjackEngine.Outcome.PLAYER_WIN,BlackjackEngine.Outcome.BLACKJACK]:
			states[id]=PartState.EXTRACTED
			extractions[id]={"hand":event.hand_id,"applied":false,"reward_unit":""}
		elif int(facts.outcome)==BlackjackEngine.Outcome.DEALER_WIN and not part.retry_loss: failed_component=part.component_id

func settle_confirmed(profile:PlayerProfile,apply:Callable) -> bool:
	for part:DismantlementComponent in components:
		var id:=String(part.component_id)
		if not extractions.has(id) or bool(extractions[id].applied): continue
		if not bool(apply.call(part.consequences)): return false
		# Commit token before inventory notifications; no await or UI authority.
		extractions[id].applied=true
		if part.reward_type!=&"":
			extractions[id].reward_unit="organ_%06d" % profile.inventory.next_serial()
			profile.inventory.add(profile.definitions[part.reward_type])
	return true

func validate_runtime(offers:EncounterOfferSet,profile:PlayerProfile) -> String:
	if not context_errors(profile).is_empty(): return "Recompensa de componente inválida."
	var rewards:Array[String]=[]
	for part:DismantlementComponent in components:
		var item:=offers.find(part.offer_id)
		var row:Dictionary=extractions.get(String(part.component_id),{})
		if item==null or item.wins!=(0 if row.is_empty() else 1): return "Extracción sin victoria decisiva."
		if failed_component==part.component_id and item.losses==0: return "Fallo crítico sin decisiva perdida."
		if row.is_empty(): continue
		if item.hand_id!=int(row.hand) or item.outcome not in [1,4]: return "Token de extracción incompatible."
		var id:=String(row.reward_unit)
		if id.is_empty(): continue
		var serial:=id.trim_prefix("organ_").to_int()
		if id in rewards or serial<1 or serial>=profile.inventory.next_serial() or id!="organ_%06d" % serial: return "Recompensa duplicada o sin unidad real."
		var unit:=profile.inventory.find(StringName(id))
		if unit!=null and unit.definition.type_id!=part.reward_type: return "Tipo de recompensa incoherente."
		rewards.append(id)
	return ""

func evaluate(_view:Dictionary) -> EncounterEvent.Result:
	if failed_component!=&"": return EncounterEvent.Result.DEFEAT
	for part:DismantlementComponent in components:
		if part.mandatory and (int(states.get(String(part.component_id),0))!=PartState.EXTRACTED or not bool(extractions.get(String(part.component_id),{}).get("applied",false))):
			return EncounterEvent.Result.NONE
	return EncounterEvent.Result.VICTORY

func progress(_view:Dictionary) -> Dictionary:
	var labels:Array[String]=[]
	for part:DismantlementComponent in components:
		labels.append(part.display_name+": "+["BLOQUEADO","DISPONIBLE","EXTRAÍDO"][int(states.get(String(part.component_id),0))])
	return {"id":String(objective_id),"title":display_name,"text":" · ".join(labels)}

func snapshot() -> Dictionary:
	var data:=super.snapshot();data.states=states.duplicate();data.extractions=extractions.duplicate(true);data.failed=String(failed_component)
	return data

func restore_progress(data:Dictionary,round_id:int) -> bool:
	if not super.restore_progress(data,round_id) or not data.get("states") is Dictionary or data.states.size()!=components.size() \
		or not data.get("extractions") is Dictionary or not data.get("failed") is String: return false
	states=EncounterSaveCodec._numbers(data.states);extractions=EncounterSaveCodec._numbers(data.extractions);failed_component=StringName(data.failed)
	var tokens:Array[int]=[];var found_failure:=failed_component==&""
	for part:DismantlementComponent in components:
		var id:=String(part.component_id)
		if not SaveCodec._integer(states.get(id),0,2) or (int(states[id])==PartState.EXTRACTED)!=extractions.has(id): return false
		if failed_component==part.component_id:
			if part.retry_loss or int(states[id])!=PartState.AVAILABLE: return false
			found_failure=true
		if int(states[id])!=PartState.INTACT:
			for dependency:StringName in part.dependencies:
				if states.get(String(dependency))!=PartState.EXTRACTED: return false
		if not extractions.has(id): continue
		var row:Variant=extractions[id]
		if not row is Dictionary or not SaveCodec._integer(row.get("hand"),1,_last_hand) or int(row.hand) in tokens \
			or row.get("applied")!=true or not row.get("reward_unit") is String or (row.reward_unit=="")!=(part.reward_type==&""): return false
		tokens.append(int(row.hand))
	return found_failure and tokens.size()==extractions.size() and tokens.size()<=resolved_hands
