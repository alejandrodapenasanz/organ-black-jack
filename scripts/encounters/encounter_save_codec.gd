class_name EncounterSaveCodec
extends RefCounted

const COUNTERS: Array[String] = ["event_sequence", "start_after_hand", "observed_organ_hand",
	"observed_ability_hand", "observed_risk_hand", "observed_risk_status"]

static func check_schema(run:Dictionary,version:int=7) -> String:
	var e:Dictionary=run.encounter
	for key:String in ["pressure","phases","ability","abilities","offer","offers","queue","effects","resolution_open","point_facts","hand_modifier","notice_cursor","notice_thresholds"]:
		if not e.has(key): return "Falta campo obligatorio v7: "+key
	if not run.has("retired_reserves"): return "Falta contabilidad de reservas v7."
	if not e.pressure is Dictionary or not e.phases is Dictionary: return "Componentes v7 inválidos."
	for key:String in ["streak","last_hand","last_delta","last_requested","hand_before"]:
		if not e.pressure.has(key): return "Falta historial de presión v7."
	for key:String in ["last_resolution","last_transition"]:
		if not e.phases.has(key): return "Falta token de fase v7."
	if not run.get("config") is Dictionary or not run.config.get("dealers") is Array: return "Falta configuración v7."
	for dealer:Variant in run.config.dealers:
		if not dealer is Dictionary or not dealer.get("encounter") is Dictionary: return "Falta definición v7."
		if version>=8 and not dealer.encounter.get("family") is Dictionary: return "Falta configuración de familia v8."
		if version<8 and dealer.encounter.get("objective")!="bankruptcy": return "Familia nueva en esquema anterior a v8."
		for key:String in ["transitions","abilities","offers"]:
			if not dealer.encounter.get(key) is Array: return "Falta colección v7: "+key
	if version>=8 and (not e.effects is Dictionary or not e.effects.has("modifier_serial")): return "Falta token de efectos de familia v8."
	if version>=8 and (not run.get("economy") is Dictionary or not run.economy.get("family_payments") is Array): return "Faltan recibos de familia v8."
	if version>=8 and (not run.economy.get("cancellations") is Array or not run.get("introduced_reserves") is Array): return "Falta contabilidad familiar v8."
	return ""

static func encode(encounter: EncounterController) -> Dictionary:
	var data := {"id": String(encounter.encounter_id), "dealer": String(encounter.dealer_id),
		"definition": String(encounter.definition.definition_id), "state": int(encounter.state),
		"result": int(encounter.result), "hand": encounter.hand.snapshot(),
		"objective": encounter.objective.snapshot(), "journal": encounter.journal.duplicate(true),
		"pressure": encounter.pressure.snapshot(),"phases":encounter.phases.snapshot(),"ability":encounter.encounter_ability.snapshot(),"abilities":encounter.abilities.snapshot(),"offer":encounter.offer.snapshot()}
	for key: String in COUNTERS: data[key] = encounter.get(key)
	data.effects=encounter.effects.snapshot()
	data.offers=encounter.offers.snapshot()
	data.queue=encounter.queue.snapshot()
	data.resolution_open=encounter.resolution_open
	data.point_facts=Array(encounter.point_facts)
	data.hand_modifier=encounter.hand_modifier
	data.notice_cursor=encounter.notice_cursor
	data.notice_thresholds=encounter.notice_thresholds.duplicate()
	return data

static func migrate(run: RunSession) -> void:
	# Old files contain no event history. Restore facts silently; never replay a
	# hand, organ lottery, transfer, offer, reward or an already consumed card.
	var e := run.encounter
	var active := run.engine.state in [BlackjackEngine.State.DEALING, BlackjackEngine.State.PLAYER_TURN, BlackjackEngine.State.DEALER_TURN]
	var resolved := run.engine.state == BlackjackEngine.State.RESOLUTION
	e.resolution_open=active or resolved
	e.queue.resolution=run.engine.round_number
	e.offers.resolution=run.engine.round_number
	if active or resolved:
		e.start_after_hand = maxi(0,run.engine.round_number-1)
		e.hand.stage = HandTransaction.Stage.ACTIVE if active else HandTransaction.Stage.ECONOMIC_APPLIED
		e.hand.outcome = 0 if active else int(run.engine.outcome)
	e.state = EncounterController.State.INTRODUCTION if run.phase == RunSession.Phase.INTRO else EncounterController.State.PLAYING
	if run.organs.committed != null or run.organs.last_organ != null: e.observed_organ_hand = run.engine.round_number
	e.observed_risk_hand = run.risk.hand_id
	e.observed_risk_status = int(run.risk.status)
	if resolved or run.engine.state == BlackjackEngine.State.GAME_OVER:
		e.result = e.objective.evaluate(e.public_state())
		e.objective._finished = e.result != EncounterEvent.Result.NONE
		e.state = EncounterController.State.HAND_RESOLVING if e.result == EncounterEvent.Result.NONE else (
			EncounterController.State.VICTORY if e.result == EncounterEvent.Result.VICTORY else EncounterController.State.DEFEAT)
	if run.phase in [RunSession.Phase.DECISION, RunSession.Phase.EXTRACTED, RunSession.Phase.COMPLETED, RunSession.Phase.LOST]:
		e.state = EncounterController.State.FINISHED
		e.resolution_open=false
		e.queue.finish()

static func restore(run: RunSession, value: Variant) -> String:
	var e := run.encounter
	if not value is Dictionary or value.get("id") != String(e.encounter_id) \
			or value.get("dealer") != String(e.dealer_id) or value.get("definition") != String(e.definition.definition_id):
		return "Identidad de encuentro inválida."
	if not SaveCodec._integer(value.get("state"),0,EncounterController.State.FINISHED) \
			or not SaveCodec._integer(value.get("result"),0,EncounterEvent.Result.DEFEAT): return "Estado de encuentro inválido."
	e.state = int(value.state) as EncounterController.State
	e.result = int(value.result) as EncounterEvent.Result
	for key: String in COUNTERS:
		var limit: int = 1000000000 if key == "event_sequence" else (4 if key == "observed_risk_status" else run.engine.round_number)
		if not SaveCodec._integer(value.get(key),0,limit): return "Token de encuentro inválido."
		e.set(key,int(value[key]))
	if not value.get("hand") is Dictionary or not value.get("objective") is Dictionary or not value.get("journal") is Array:
		return "Falta transacción u objetivo."
	var hand: Dictionary = value.hand
	if not SaveCodec._integer(hand.get("hand_id"),0,run.engine.round_number) \
			or not SaveCodec._integer(hand.get("stage"),0,HandTransaction.Stage.CANCELLED) \
			or not SaveCodec._integer(hand.get("outcome"),0,4): return "Transacción de mano inválida."
	e.hand.hand_id = int(hand.hand_id)
	e.hand.stage = int(hand.stage) as HandTransaction.Stage
	e.hand.outcome = int(hand.outcome)
	var objective: Dictionary = value.objective
	if not e.objective.restore_progress(objective,run.engine.round_number) \
		or e.objective.initial_reserve!=run.introduced_reserves[run.dealer_index]: return "Progreso de objetivo inválido."
	if value.journal.size() > 64: return "Registro de eventos excedido."
	var previous: int = maxi(0,e.event_sequence-value.journal.size())
	for item: Variant in value.journal:
		if not item is Dictionary or item.get("encounter") != String(e.encounter_id) \
				or not SaveCodec._integer(item.get("sequence"),previous+1,previous+1) \
				or not SaveCodec._integer(item.get("hand"),0,run.engine.round_number) \
				or not SaveCodec._integer(item.get("kind"),0,EncounterEvent.Kind.HAND_CANCELLED) \
				or not item.get("facts") is Dictionary: return "Evento confirmado inválido."
		previous = int(item.sequence)
		e.journal.append(_numbers(item))
	if previous != e.event_sequence: return "Secuencia de eventos incompleta."
	if value.has("pressure"):
		if not e.pressure.restore(value.pressure,e.event_sequence,run.engine.round_number): return "Presión guardada inválida."
		if not value.pressure.has("streak") and run.engine.state in [BlackjackEngine.State.DEALING,BlackjackEngine.State.PLAYER_TURN,BlackjackEngine.State.DEALER_TURN]:
			e.pressure.last_hand=maxi(e.start_after_hand,run.engine.round_number-1)
	elif e.definition.development_only: return "Falta presión DEV guardada."
	if value.has("effects") and not e.effects.restore(value.effects,e.definition): return "Efectos guardados inválidos."
	if e.objective is HandCountdownObjective and e.objective.modifier_token!=e.effects.modifier_serial: return "Modificador de objetivo incoherente."
	if e.objective is ForcedWagerObjective and e.objective.modifier_token!=e.effects.modifier_serial: return "Requisito modificado sin token."
	if e.objective is PriceOfFreedomObjective:
		if e.objective.modifier_token!=e.effects.modifier_serial: return "Precio modificado sin token."
		if e.objective.paid!=run.engine.economy.payment(String(e.encounter_id)+"/pay_exit"): return "Pago de libertad sin recibo económico."
	if not SaveCodec._integer(value.get("notice_cursor",0),0,e.effects.notices.size()) or not value.get("notice_thresholds",{}) is Dictionary: return "Presentación guardada inválida."
	e.notice_cursor=int(value.get("notice_cursor",0))
	for key:Variant in value.get("notice_thresholds",{}):
		if not key is String or not key.is_valid_int() or str(key.to_int())!=key or key.to_int()<0 or key.to_int()>=e.effects.notices.size() \
			or not SaveCodec._integer(value.notice_thresholds[key],1,1000000000): return "Índice de aviso inválido."
	e.notice_thresholds=EncounterSaveCodec._numbers(value.get("notice_thresholds",{}))
	if not SaveCodec._integer(value.get("hand_modifier",1),1,2): return "Modificador confirmado inválido."
	e.hand_modifier=int(value.get("hand_modifier",1))
	if value.has("queue"):
		if not e.queue.restore(value.queue,run.engine.round_number): return "Cola de presión inválida."
	else:
		e.queue.resolution=run.engine.round_number
		# Old thresholds were already shown in the previous HUD. Migration
		# preserves consumption; it never executes their effects again.
		for i:int in range(e.queue.rules.size()):
			var rule:=e.queue.rules[i]
			if rule.value not in e.pressure.fired: continue
			e.queue.state[String(rule.effect_id)]={"consumed":true,"active":true,"armed":e.pressure.value<rule.value,"count":1}
			e.queue.serial+=1
			e.queue.completed.append({"token":e.queue.serial,"value":rule.value,"id":String(rule.effect_id),"upward":true,"presented":true})
			if rule.value not in e.queue.discovered: e.queue.discovered.append(rule.value)
	for key:String in e.notice_thresholds:
		var found:=false
		for notice:Dictionary in e.queue.completed:
			if int(notice.token)==int(e.notice_thresholds[key]):
				found=true
				if bool(notice.presented)!=(key.to_int()<e.notice_cursor): return "Descubrimiento sin presentación confirmada."
		if not found: return "Aviso sin efecto confirmado."
	if not value.get("resolution_open",false) is bool or not value.get("point_facts",[]) is Array: return "Resolución pendiente inválida."
	e.resolution_open=value.get("resolution_open",run.engine.state in [BlackjackEngine.State.DEALING,BlackjackEngine.State.PLAYER_TURN,BlackjackEngine.State.DEALER_TURN,BlackjackEngine.State.RESOLUTION])
	if e.state==EncounterController.State.FINISHED and not value.has("resolution_open"): e.resolution_open=false
	if e.state==EncounterController.State.FINISHED and not value.has("queue"): e.queue.finish()
	for fact:Variant in value.get("point_facts",[]):
		if not fact is String or fact not in EncounterEvent.Kind.keys() or fact in e.point_facts: return "Hecho puntual inválido."
		e.point_facts.append(fact)
	if not e.resolution_open and not e.point_facts.is_empty(): return "Hechos de resolución caducados."
	if value.has("phases"):
		if not e.phases.restore(value.phases,run.engine.round_number): return "Fase guardada inválida."
	elif e.definition.development_only: return "Falta fase DEV."
	if value.has("abilities"):
		if not e.abilities.restore(value.abilities,run.engine.round_number,e.phases.active().phase_id): return "Conjunto de habilidades inválido."
		if value.has("ability") and EncounterSaveCodec._numbers(value.ability)!=e.encounter_ability.snapshot(): return "Alias de habilidad incoherente."
	elif value.has("ability"):
		if not e.encounter_ability.restore(value.ability,run.engine.round_number,e.phases.active().phase_id): return "Habilidad guardada inválida."
	elif e.definition.development_only: return "Falta habilidad DEV."
	if value.has("offers"):
		if not e.offers.restore(value.offers,run.engine.round_number): return "Conjunto de ofertas inválido."
		if value.has("offer") and EncounterSaveCodec._numbers(value.offer)!=e.offer.snapshot(): return "Alias de oferta incoherente."
	elif value.has("offer"):
		if not e.offer.restore(value.offer,run.engine.round_number): return "Oferta guardada inválida."
	elif e.definition.offer!=null: return "Falta oferta DEV."
	e.sync_organ_contract()
	return validate(run)

static func validate(run: RunSession) -> String:
	var e := run.encounter
	var family_error:=e.objective.validate_runtime(e.offers,run.profile)
	if not family_error.is_empty(): return family_error
	if run.organs.selected_id!=&"" and not run.organs._available_for_wager(run.profile.inventory.find(run.organs.selected_id)): return "Selección no elegible para familia."
	var policy:=run.organs.decisive_policy
	if not policy.is_empty():
		var source:LastOrganObjective
		for i:int in range(run.dealer_index+1):
			var goal:=run.config.dealers[i].encounter_definition.objective
			if goal is LastOrganObjective and String(goal.critical_id)==policy.id: source=goal
		if source==null: return "Excepción orgánica sin familia Last Organ."
		if run.organs.hand_open and (not e.objective is LastOrganObjective or e.objective.critical_id!=StringName(policy.id)): return "Contrato orgánico activo fuera de Last Organ."
		var unit:=run.organs.committed if run.organs.hand_open else run.organs.last_organ
		if unit==null or String(unit.instance_id)!=policy.id: return "Contrato decisivo sin órgano comprometido."
		if e.objective is LastOrganObjective and run.engine.round_number>e.start_after_hand and e.objective.decisive_hand!=run.engine.round_number: return "Política de órgano fuera de decisiva."
		if run.engine.outcome==BlackjackEngine.Outcome.PUSH and run.organs.last_result!=OrganWagerSystem.Result.PUSH_AVAILABLE: return "PUSH decisivo perdió órgano."
	elif e.objective is LastOrganObjective and e.objective.decisive_hand==run.engine.round_number and run.engine.round_number>e.start_after_hand:
		return "Falta contrato de órgano decisivo."
	var table := run.engine
	var resolved := table.state == BlackjackEngine.State.RESOLUTION
	var active := table.state in [BlackjackEngine.State.DEALING,BlackjackEngine.State.PLAYER_TURN,BlackjackEngine.State.DEALER_TURN]
	if e.hand.hand_id != table.round_number or e.start_after_hand > e.hand.hand_id: return "Mano de encuentro fuera de sesión."
	if e.hand.stage==HandTransaction.Stage.LOGICAL_CONFIRMED: return "No se guarda una liquidación intermedia."
	if e.hand.stage==HandTransaction.Stage.CANCELLED and (active or resolved or table.economy.cancellation(table.round_number).is_empty()): return "Cancelación sin reembolso confirmado."
	if active:
		if e.objective is ForcedWagerObjective and (e.objective.active.is_empty() and e.objective.completed.size()<e.objective.steps.size() \
			or not e.objective.active.is_empty() and e.objective.active.wager!=table.committed_bet): return "Requisito comprometido incoherente."
		if e.hand.stage != HandTransaction.Stage.ACTIVE or e.hand.outcome != 0 or e.start_after_hand >= table.round_number:
			return "Mano activa sin transacción."
	elif resolved:
		if e.hand.stage != HandTransaction.Stage.ECONOMIC_APPLIED or e.hand.outcome != int(table.outcome):
			return "Resultado sin transferencia confirmada."
	elif e.hand.stage not in [HandTransaction.Stage.NONE,HandTransaction.Stage.ECONOMIC_APPLIED,HandTransaction.Stage.CANCELLED]:
		return "Transacción activa fuera de mano."
	if e.hand.stage == HandTransaction.Stage.ECONOMIC_APPLIED:
		if table.economy.receipt.get("hand_id") != e.hand.hand_id or table.economy.receipt.get("outcome") != e.hand.outcome:
			return "Recibo distinto de transacción."
	var expected := e.effects.terminal if e.effects.terminal!=EncounterEvent.Result.NONE else (e.objective.evaluate(e.public_state()) if run.phase!=RunSession.Phase.INTRO else EncounterEvent.Result.NONE)
	if expected==EncounterEvent.Result.NONE and run.phase!=RunSession.Phase.INTRO:
		expected=e.objective.insolvency(e.public_state(),e.objective.has_continuation(e.public_state()) or e.offers.has_alternative(e.condition_view(),e.point_facts,e.effects.requested_offers))
	if e.result != expected or e.objective._finished != (e.result != EncounterEvent.Result.NONE):
		return "Resultado del objetivo incompatible."
	var expected_state := EncounterController.State.PLAYING
	match run.phase:
		RunSession.Phase.INTRO: expected_state = EncounterController.State.INTRODUCTION
		RunSession.Phase.DECISION, RunSession.Phase.EXTRACTED, RunSession.Phase.COMPLETED, RunSession.Phase.LOST:
			expected_state = EncounterController.State.FINISHED
		RunSession.Phase.PLAYING:
			if resolved: expected_state = EncounterController.State.HAND_RESOLVING if expected == EncounterEvent.Result.NONE else (
				EncounterController.State.VICTORY if expected == EncounterEvent.Result.VICTORY else EncounterController.State.DEFEAT)
	if run.phase==RunSession.Phase.PLAYING and not resolved:
		match e.offer.status:
			EncounterOffer.Status.PRESENTED:
				if table.state!=BlackjackEngine.State.BETTING: return "Oferta presentada durante mano."
				expected_state=EncounterController.State.SPECIAL_OFFER
			EncounterOffer.Status.ACCEPTED:
				if table.state!=BlackjackEngine.State.BETTING: return "Oferta sin vincular a mano."
				expected_state=EncounterController.State.DECISIVE_HAND
			EncounterOffer.Status.IN_HAND:
				if not active or e.offer.hand_id!=table.round_number: return "Mano decisiva incompatible."
				expected_state=EncounterController.State.DECISIVE_HAND
	if e.offer.status==EncounterOffer.Status.RESOLVED and e.offer.definition.decisive and (e.offer.hand_id>table.round_number \
			or (e.offer.hand_id==table.round_number and e.offer.outcome!=e.hand.outcome)): return "Resultado de oferta incompatible."
	if e.offer.status in [EncounterOffer.Status.PRESENTED,EncounterOffer.Status.ACCEPTED,EncounterOffer.Status.IN_HAND] \
			and (run.phase!=RunSession.Phase.PLAYING or resolved): return "Oferta pendiente fuera de sesión."
	if e.offer.status in [EncounterOffer.Status.PRESENTED,EncounterOffer.Status.ACCEPTED,EncounterOffer.Status.IN_HAND] \
			and e.phases.active().phase_id!=e.offer.definition.phase_id: return "Oferta fuera de fase permitida."
	if e.state != expected_state: return "Fase del encuentro incompatible con la run."
	if active and not e.resolution_open: return "Mano activa sin resolución abierta."
	if e.state==EncounterController.State.FINISHED and (e.resolution_open or e.presentation_pending() or not e.queue.closed): return "Trabajo pendiente tras finalización."
	if table.state==BlackjackEngine.State.BETTING and e.resolution_open and e.state!=EncounterController.State.SPECIAL_OFFER: return "Resolución entre manos sin decisión pendiente."
	for entry: EncounterAbility in e.abilities.entries:
		if e.state==EncounterController.State.FINISHED and entry.remaining>0: return "Habilidad activa tras cierre."
	return ""

static func _numbers(value: Variant) -> Variant:
	if value is float and is_finite(value) and value == floor(value): return int(value)
	if value is Dictionary:
		var copy: Dictionary = {}
		for key: Variant in value: copy[key] = _numbers(value[key])
		return copy
	if value is Array:
		var copy: Array = []
		for item: Variant in value: copy.append(_numbers(item))
		return copy
	return value

static func names(values:Array[StringName]) -> Array[String]:
	var result:Array[String]=[]
	for value:StringName in values: result.append(String(value))
	return result
