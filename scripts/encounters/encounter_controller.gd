class_name EncounterController
extends RefCounted

signal event_confirmed(event: EncounterEvent)

enum State { PREPARING, INTRODUCTION, PLAYING, HAND_RESOLVING, PHASE_TRANSITION,
	SPECIAL_OFFER, DECISIVE_HAND, VICTORY, DEFEAT, FINISHED }
var encounter_id: StringName
var dealer_id: StringName
var definition: EncounterDefinition
var objective: EncounterObjective
var engine: BlackjackEngine
var organs: OrganWagerSystem
var state: State = State.PREPARING
var result: EncounterEvent.Result = EncounterEvent.Result.NONE
var hand: HandTransaction = HandTransaction.new()
var event_sequence: int = 0
var journal: Array[Dictionary] = []
var observed_organ_hand: int = 0
var observed_ability_hand: int = 0
var observed_risk_hand: int = 0
var observed_risk_status: int = 0
var risk_offer: RunRiskOffer
var start_after_hand: int = 0
var pressure: PressureSystem
var phases: PhaseController
var encounter_ability: EncounterAbility
var abilities: EncounterAbilitySet
var effects: EncounterEffectState = EncounterEffectState.new()
var profile: PlayerProfile
var offers: EncounterOfferSet
var offer: EncounterOffer:
	get: return offers.focus()
var queue: EncounterRuleQueue
var resolution_open: bool = false
var point_facts: Array[String] = []
var _advancing: bool = false
var hand_modifier: int = 1
var notice_cursor: int = 0
var notice_thresholds: Dictionary = {}
var _dispatching: bool = false
var _events: Array[EncounterEvent] = []

func prepare(id: StringName, dealer: StringName, config: EncounterDefinition,
		table: BlackjackEngine, wager: OrganWagerSystem) -> bool:
	if state != State.PREPARING or engine != null or id == &"" or dealer == &"" \
			or config == null or not config.validation_errors().is_empty() or table.economy == null: return false
	encounter_id = id
	dealer_id = dealer
	definition = config.copy_definition()
	objective = definition.objective
	pressure = PressureSystem.new(definition.pressure)
	queue = EncounterRuleQueue.new(definition.pressure.rule_definitions())
	pressure.changed.connect(_pressure_changed)
	phases=PhaseController.new(definition.phases,definition.transitions)
	phases.changed.connect(_phase_changed)
	abilities=EncounterAbilitySet.new(definition.ability_definitions())
	abilities.changed.connect(_ability_changed)
	# Compatibility accessor; there is only one runtime per configured ID.
	encounter_ability=abilities.entries[0] if not abilities.entries.is_empty() else EncounterAbility.new()
	offers=EncounterOfferSet.new(definition.offer_definitions())
	for item:EncounterOffer in offers.entries:
		item.confirmed.connect(_publish)
		item.family_gate=_family_offer_allowed
	engine = table
	organs = wager
	objective.initialize(engine.economy.reserve)
	hand.hand_id = engine.round_number
	start_after_hand = engine.round_number
	pressure.last_hand = engine.round_number
	organs.settlement_confirmed.connect(observe)
	organs.commitment_confirmed.connect(observe)
	state = State.INTRODUCTION
	return true

func enter() -> bool:
	if state != State.INTRODUCTION: return false
	if not _apply_effects(phases.active().enter_effects): return false
	state = State.PLAYING
	_drain_rules()
	evaluate_objective()
	if result!=EncounterEvent.Result.NONE: finish()
	elif offers.choose(condition_view(),[],effects.requested_offers): state=State.SPECIAL_OFFER
	return true

func can_play() -> bool:
	return result == EncounterEvent.Result.NONE and state in [State.PLAYING, State.DECISIVE_HAND] and not presentation_pending()

func _family_offer_allowed(id:StringName) -> bool:
	if not objective.offer_allowed(id): return false
	var proposal:=offers.find(id)
	if proposal==null or proposal.definition.wager_units==0: return true
	return objective.allows_wager(proposal.definition.wager_units,public_state(),false)

func presentation_pending() -> bool:
	return notice_cursor<effects.notices.size()

func acknowledge_notice(index:int) -> bool:
	if not presentation_pending() or index!=notice_cursor: return false
	if notice_thresholds.has(str(index)): queue.presented(int(notice_thresholds[str(index)]))
	notice_cursor+=1
	return true

func can_begin_hand() -> bool:
	return can_play() and engine.state == BlackjackEngine.State.BETTING \
		and hand.stage not in [HandTransaction.Stage.ACTIVE, HandTransaction.Stage.LOGICAL_CONFIRMED]

func hand_started() -> bool:
	if not can_play() or engine.state != BlackjackEngine.State.DEALING or not organs.hand_open \
			or not hand.begin(engine.round_number): return false
	resolution_open=true
	point_facts.clear()
	queue.begin(engine.round_number)
	offers.begin(engine.round_number)
	if offer.status==EncounterOffer.Status.ACCEPTED:
		var bound:=offer.bind_hand(engine.round_number)
		assert(bound)
		state=State.DECISIVE_HAND
	_publish(EncounterEvent.Kind.HAND_STARTED, {"wager": engine.committed_bet,"offer":String(offer.definition.offer_id) if offer.status==EncounterOffer.Status.IN_HAND else ""})
	observe()
	return true

func public_state() -> Dictionary:
	var eligible:Array[String]=[]
	var owned:Array[String]=[]
	var organ_names:Dictionary={}
	for unit:OrganInstance in organs.inventory.units():
		owned.append(String(unit.instance_id))
		organ_names[String(unit.instance_id)]=unit.definition.display_name
		if organs._available_for_wager(unit): eligible.append(String(unit.instance_id))
	return {"reserve": engine.economy.reserve, "player_available": engine.balance + engine.committed_bet,
		"eligible_organs":eligible,"selected_organ":String(organs.selected_id),
		"owned_organs":owned,"organ_names":organ_names,"offer_id":String(offer.definition.offer_id) if offer.definition!=null else "",
		"table_state":int(engine.state),"player_cards":engine.player_hand.count(),
		"offer_status":int(offer.status),"offer_wager":offer.definition.wager_units if offer.definition!=null else 0,
		"maximum":engine.economy.maximum(engine.balance+engine.committed_bet),"increment":engine.bet_increment(),"residual":engine.economy.residual(),
		"credits":profile.credits if profile!=null else 0,
		"minimum": engine.minimum_bet(), "round": engine.round_number,"flags":effects.flags.duplicate(),
		"funded":engine.economy.normalize_bet(engine.selected_bet,engine.balance+engine.committed_bet)>0}

func observe(ability: OrganAbilitySystem = null, risk: RunRiskOffer = null) -> void:
	if state == State.FINISHED: return
	if risk == null: risk = risk_offer
	if engine.round_number <= start_after_hand: return
	if hand.stage == HandTransaction.Stage.ACTIVE and organs.committed != null and observed_organ_hand != engine.round_number:
		observed_organ_hand = engine.round_number
		_publish(EncounterEvent.Kind.ORGAN_WAGERED, {"id": String(organs.committed.instance_id)})
	if ability != null and ability.used_hand_id == engine.round_number and observed_ability_hand != engine.round_number:
		observed_ability_hand = engine.round_number
		_publish(EncounterEvent.Kind.ABILITY_ACTIVATED, {"source": "organ", "ability": "peek_next_card"})
	if risk != null and (observed_risk_hand != risk.hand_id or observed_risk_status != int(risk.status)):
		observed_risk_hand = risk.hand_id
		observed_risk_status = int(risk.status)
		match risk.status:
			RunRiskOffer.Status.PENDING: _publish(EncounterEvent.Kind.OFFER_CREATED, {"offer": "risk_x2"})
			RunRiskOffer.Status.ACCEPTED: _publish(EncounterEvent.Kind.OFFER_ACCEPTED, {"offer": "risk_x2"})
			RunRiskOffer.Status.REJECTED: _publish(EncounterEvent.Kind.OFFER_REJECTED, {"offer": "risk_x2"})
	if engine.state != BlackjackEngine.State.RESOLUTION or organs.hand_open \
			or organs.hand_id != engine.round_number or hand.stage != HandTransaction.Stage.ACTIVE: return
	var receipt := engine.economy.receipt
	if receipt.get("hand_id") != hand.hand_id or receipt.get("outcome") != int(engine.outcome): return
	# Engine confirmation and transfer already happened synchronously; recording
	# those facts here cannot cause a second payout or let animation decide them.
	if not hand.confirm(engine.round_number, int(engine.outcome)) or not hand.applied(receipt): return
	state = State.HAND_RESOLVING
	_publish(EncounterEvent.Kind.CHIPS_TRANSFERRED, receipt)
	if organs.last_organ != null:
		var lost := organs.last_result in [OrganWagerSystem.Result.LOST, OrganWagerSystem.Result.PUSH_LOST]
		_publish(EncounterEvent.Kind.ORGAN_LOST if lost else EncounterEvent.Kind.ORGAN_RETAINED,
			{"id": String(organs.last_organ.instance_id), "result": int(organs.last_result)})
	_publish(EncounterEvent.Kind.HAND_RESOLVED, {"outcome": int(engine.outcome), "net": engine.last_return-engine.last_bet})
	offer.resolve(engine.round_number,int(engine.outcome))
	var family_settled:=objective.settle_confirmed(profile,_apply_effects)
	assert(family_settled,"Validated family consequences must settle exactly once.")
	match engine.outcome:
		BlackjackEngine.Outcome.PLAYER_WIN, BlackjackEngine.Outcome.BLACKJACK: _publish(EncounterEvent.Kind.HAND_WON)
		BlackjackEngine.Outcome.DEALER_WIN: _publish(EncounterEvent.Kind.HAND_LOST)
		BlackjackEngine.Outcome.PUSH: _publish(EncounterEvent.Kind.HAND_PUSHED)
	if engine.player_hand.is_blackjack() or engine.dealer_hand.is_blackjack():
		_publish(EncounterEvent.Kind.BLACKJACK_NATURAL, {"player": engine.player_hand.is_blackjack(), "dealer": engine.dealer_hand.is_blackjack()})
	if risk != null and risk.status == RunRiskOffer.Status.ACCEPTED:
		_publish(EncounterEvent.Kind.OFFER_RESOLVED, {"offer": "risk_x2", "outcome": int(engine.outcome)})
	evaluate_objective()

func evaluate_objective() -> void:
	if result != EncounterEvent.Result.NONE: return
	sync_organ_contract()
	objective.refresh(condition_view(),point_facts)
	result = effects.terminal if effects.terminal!=EncounterEvent.Result.NONE else objective.evaluate(public_state())
	if result==EncounterEvent.Result.NONE:
		result=objective.insolvency(public_state(),objective.has_continuation(public_state()) or offers.has_alternative(condition_view(),point_facts,effects.requested_offers))
	if result == EncounterEvent.Result.NONE:
		var terms:=objective.wager_constraint(public_state())
		if engine.state==BlackjackEngine.State.BETTING and not terms.is_empty() and not objective.allows_wager(engine.selected_bet,public_state(),false):
			engine.selected_bet=int(terms.amount)
		return
	queue.finish()
	# Terminal priority discards pressure presentation together with its queue.
	# RESOLUTION can be saved before collection; no dangling notice tokens.
	effects.notices.clear()
	notice_cursor=0
	notice_thresholds.clear()
	effects.clear_requests()
	objective.finish()
	state = State.VICTORY if result == EncounterEvent.Result.VICTORY else State.DEFEAT
	_publish(EncounterEvent.Kind.ENCOUNTER_WON if result == EncounterEvent.Result.VICTORY else EncounterEvent.Kind.ENCOUNTER_LOST)

func sync_organ_contract() -> void:
	organs.decisive_id=objective.decisive_organ(offer.definition.offer_id) if offer.status==EncounterOffer.Status.ACCEPTED else &""

func after_collection() -> bool:
	observe()
	if state not in [State.HAND_RESOLVING, State.VICTORY, State.DEFEAT] \
			or hand.stage != HandTransaction.Stage.ECONOMIC_APPLIED: return false
	if result == EncounterEvent.Result.NONE: state = State.HAND_RESOLVING
	else: finish()
	return true

func cancel_unresolved() -> bool:
	if result!=EncounterEvent.Result.NONE or engine.state!=BlackjackEngine.State.CANCELLED or not hand.cancel(engine.round_number): return false
	offer.cancel_unresolved(engine.round_number)
	objective.hand_cancelled(engine.round_number)
	_publish(EncounterEvent.Kind.HAND_CANCELLED,{"refunded":engine.last_return})
	resolution_open=false;point_facts.clear();queue.cancel_resolution();effects.clear_requests()
	state=State.PLAYING
	sync_organ_contract()
	return true

func finish() -> bool:
	if result == EncounterEvent.Result.NONE or state == State.FINISHED: return false
	state = State.FINISHED
	abilities.finish()
	effects.finish()
	notice_cursor=0
	notice_thresholds.clear()
	queue.finish()
	offers.finish()
	resolution_open=false
	point_facts.clear()
	_publish(EncounterEvent.Kind.ENCOUNTER_FINISHED, {"result": int(result)})
	return true

func _publish(kind: EncounterEvent.Kind, facts: Dictionary = {}) -> void:
	event_sequence += 1
	var event := EncounterEvent.new(encounter_id,event_sequence,engine.round_number,kind,facts)
	if resolution_open:
		var name:String=EncounterEvent.Kind.keys()[kind]
		if name not in point_facts: point_facts.append(name)
	objective.receive(event)
	journal.append(event.record())
	if journal.size() > 64: journal.pop_front()
	# Payload and journal are detached from economic models; emitting is not a
	# command. The ordinary Godot signal contract (one-shot/deferred) is retained.
	_events.append(event)
	if _dispatching: return
	_dispatching=true
	while not _events.is_empty():
		var confirmed: EncounterEvent = _events.pop_front()
		event_confirmed.emit(confirmed)
		pressure.receive(confirmed)
	_dispatching=false

func change_phase(target: StringName) -> bool:
	if not can_play() or state==State.DECISIVE_HAND or engine.state!=BlackjackEngine.State.BETTING or organs.selected_id!=&"": return false
	state=State.PHASE_TRANSITION
	var requested:Array[StringName]=[]
	for rule:EncounterTransition in phases.transitions:
		if rule.from_phase==phases.active().phase_id and rule.to_phase==target: requested.append(rule.transition_id)
	var changed := not requested.is_empty() and phases.resolve(engine.round_number,condition_view(),[],requested,_validate_effects,_apply_phase_effects)
	state=State.PLAYING
	return changed

func _phase_changed(before: StringName, after: StringName) -> void:
	abilities.cleanup(condition_view(),[],pressure,_apply_effects)
	effects.notices.append("FASE · "+phases.active().display_name)
	_publish(EncounterEvent.Kind.PHASE_CHANGED,{"before":String(before),"after":String(after)})

func activate_encounter_ability(id: StringName = &"") -> bool:
	if not can_play() or engine.state not in [BlackjackEngine.State.BETTING,BlackjackEngine.State.PLAYER_TURN]: return false
	if id==&"" and encounter_ability.definition!=null: id=encounter_ability.definition.ability_id
	var entry:=abilities.find(id)
	if entry==null: return false
	return abilities.activate(abilities.entries.find(entry),condition_view(),[],pressure,engine.round_number,_apply_effects)

func condition_view() -> Dictionary:
	return {"phase":String(phases.active().phase_id),"pressure":pressure.value,"streak":pressure.streak,
		"hands":objective.resolved_hands,"credits":profile.credits if profile!=null else 0,
		"organs":organs.inventory.units().size(),"equipped":profile.equipment._equipped.size() if profile!=null else 0,
		"player_chips":engine.balance+engine.committed_bet,"reserve":engine.economy.reserve,
		"outcome":int(engine.outcome) if resolution_open else 0,"round":engine.round_number,"flags":effects.flags.duplicate()}

func _validate_effects(batch:Array[EncounterEffect]) -> bool:
	return effects.valid_batch(batch,definition)

func _apply_effects(batch:Array[EncounterEffect]) -> bool:
	return effects.apply(batch,definition,pressure)

func _apply_phase_effects(batch:Array[EncounterEffect],destination:StringName) -> bool:
	var commands:Array[EncounterEffect]=[]
	var leaving:Array[EncounterAbility]=[]
	for entry:EncounterAbility in abilities.entries:
		if entry.remaining>0 and not entry.definition.permanent and not entry.definition.available_in(destination):
			leaving.append(entry)
			commands.append_array(entry.definition.exit_effects)
	commands.append_array(batch)
	if not _apply_effects(commands): return false
	for entry:EncounterAbility in leaving: entry.deactivate(&"phase_changed")
	for entry:EncounterAbility in leaving: _ability_changed(entry.definition.ability_id,false,&"phase_changed")
	return true

func _ability_changed(id: StringName, active: bool, reason: StringName) -> void:
	if active:
		var entry:=abilities.find(id)
		if entry!=null: effects.notices.append(entry.definition.display_name+" · "+entry.definition.description)
	_publish(EncounterEvent.Kind.ABILITY_ACTIVATED if active else EncounterEvent.Kind.ABILITY_DEACTIVATED,
		{"source":"encounter","ability":String(id),"reason":String(reason)})

func _encounter_ability_activated() -> void:
	_publish(EncounterEvent.Kind.ABILITY_ACTIVATED,{"source":"encounter","ability":String(definition.ability.ability_id)})

func _encounter_ability_deactivated(reason: StringName) -> void:
	_publish(EncounterEvent.Kind.ABILITY_DEACTIVATED,{"source":"encounter","reason":String(reason)})

func present_offer(id:StringName=&"") -> bool:
	if state!=State.PLAYING or not can_begin_hand() or organs.selected_id!=&"": return false
	if id==&"" and offer.definition!=null: id=offer.definition.offer_id
	state=State.SPECIAL_OFFER
	if offers.choose(condition_view(),point_facts,[id]): return true
	state=State.PLAYING
	return false

func decide_offer(accepted: bool) -> bool:
	if state!=State.SPECIAL_OFFER or engine.state not in [BlackjackEngine.State.BETTING,BlackjackEngine.State.GAME_OVER]: return false
	if not offer.decide(accepted,phases.active().phase_id,pressure.value,condition_view(),point_facts,_apply_effects): return false
	state=State.DECISIVE_HAND if offer.status==EncounterOffer.Status.ACCEPTED else State.PLAYING
	evaluate_objective()
	if result!=EncounterEvent.Result.NONE:
		finish()
		return true
	if resolution_open: advance_resolution()
	return true

func cancel_offer() -> bool:
	if state not in [State.SPECIAL_OFFER,State.DECISIVE_HAND] or engine.state!=BlackjackEngine.State.BETTING: return false
	if offer.definition!=null and not offer.definition.optional: return false
	if not offer.cancel(): return false
	sync_organ_contract()
	if organs.selected_id!=&"" and not organs._available_for_wager(organs.inventory.find(organs.selected_id)): organs.select([])
	state=State.PLAYING
	if resolution_open: advance_resolution()
	return true

func _pressure_changed(before: int, after: int, reason: StringName) -> void:
	queue.changed(before,after)
	_publish(EncounterEvent.Kind.PRESSURE_CHANGED,{"before":before,"after":after,"reason":String(reason)})

func advance_resolution() -> void:
	if _advancing or not resolution_open or engine.state not in [BlackjackEngine.State.BETTING,BlackjackEngine.State.GAME_OVER]: return
	_advancing=true
	evaluate_objective()
	if result!=EncounterEvent.Result.NONE:
		finish()
		_advancing=false
		return
	state=State.HAND_RESOLVING
	abilities.tick(engine.round_number,pressure,_apply_effects)
	# Every rule direction and ability is bounded by its resolution token.
	# Commands append work; no event callback recursively runs this pipeline.
	_drain_rules()
	for item:EncounterOffer in offers.entries:
		if not item.pending_effects: continue
		if _apply_effects(item.consequences()): item.pending_effects=false
	_drain_rules()
	evaluate_objective()
	if result!=EncounterEvent.Result.NONE:
		finish()
		_advancing=false
		return
	if offer.status==EncounterOffer.Status.PRESENTED and not offer.eligible(phases.active().phase_id,pressure.value,condition_view(),point_facts): offer.cancel()
	if offer.status==EncounterOffer.Status.PRESENTED or offers.choose(condition_view(),point_facts,effects.requested_offers):
		state=State.SPECIAL_OFFER
		_advancing=false
		return
	# An accepted hand locks its declared terms; phase changes wait until its
	# result. Unchosen point-event transitions expire with this resolution.
	state=State.PHASE_TRANSITION
	phases.resolve(engine.round_number,condition_view(),point_facts,effects.requested_phases,_validate_effects,_apply_phase_effects)
	_drain_rules()
	if offer.status==EncounterOffer.Status.ACCEPTED and not offer.eligible(phases.active().phase_id,pressure.value,condition_view(),point_facts): offer.cancel()
	evaluate_objective()
	if result!=EncounterEvent.Result.NONE:
		finish()
		_advancing=false
		return
	resolution_open=false
	point_facts.clear()
	effects.clear_requests()
	state=State.DECISIVE_HAND if offer.status==EncounterOffer.Status.ACCEPTED else State.PLAYING
	_advancing=false

func _drain_rules() -> void:
	var attempted:Dictionary={}
	while result==EncounterEvent.Result.NONE:
		queue.revalidate_reversible(condition_view(),point_facts)
		var row:=queue.next(condition_view(),point_facts)
		if not row.is_empty():
			var first_notice:=effects.notices.size()
			if _apply_effects(queue.effects(row)) and queue.commit(row): notice_thresholds[str(first_notice)]=int(row.token)
			evaluate_objective()
			continue
		abilities.cleanup(condition_view(),point_facts,pressure,_apply_effects)
		for id:StringName in effects.disabled_abilities: abilities.deactivate(id,&"effect",pressure,_apply_effects)
		effects.disabled_abilities.clear()
		var progressed:=false
		for index:int in abilities.candidates(condition_view(),point_facts,effects.requested_abilities,engine.round_number):
			if attempted.has(index): continue
			attempted[index]=true
			if abilities.activate(index,condition_view(),point_facts,pressure,engine.round_number,_apply_effects): progressed=true
		if not progressed and queue.pending.is_empty(): break

func _pressure_threshold(threshold: int) -> void:
	_publish(EncounterEvent.Kind.PRESSURE_THRESHOLD,{"threshold":threshold})

func disconnect_observers() -> void:
	if organs != null:
		if organs.settlement_confirmed.is_connected(observe): organs.settlement_confirmed.disconnect(observe)
		if organs.commitment_confirmed.is_connected(observe): organs.commitment_confirmed.disconnect(observe)
	if risk_offer != null and risk_offer.decision_confirmed.is_connected(observe):
		risk_offer.decision_confirmed.disconnect(observe)
