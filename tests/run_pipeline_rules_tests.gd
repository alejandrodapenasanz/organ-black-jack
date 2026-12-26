extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func command(kind:EncounterEffect.Kind,target:StringName=&"",amount:int=0) -> EncounterEffect:
	var effect:=EncounterEffect.new()
	effect.kind=kind;effect.target=target;effect.amount=amount
	effect.message="Efecto explícito de prueba: %s" % target
	return effect
func config() -> RunCasinoConfig:
	var settings:RunCasinoConfig=load("res://resources/runs/casino_01.tres").copy_configuration()
	settings.risk_probability=0
	return settings
func proposal(id:StringName,priority:int=0) -> EncounterOfferDefinition:
	var offer:=EncounterOfferDefinition.new()
	offer.offer_id=id;offer.phase_id=&"standard";offer.required_pressure=0
	offer.currency=EncounterOfferDefinition.Currency.CREDITS
	offer.stake=5;offer.win_bonus=2;offer.automatic=true;offer.priority=priority
	offer.condition=EncounterCondition.compare(&"hands","ge",1)
	return offer
func play(run:RunSession,ranks:Array[int]=[10,10,10,7]) -> void:
	RunFixtures.acknowledge_encounter(run)
	RunFixtures.prime(run,ranks)
	expect(run.begin_hand(),"Funded hand starts")
	for i:int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run)
func resume(run:RunSession) -> RunSession:
	var snapshot:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var result:=SaveCodec.decode(JSON.parse_string(JSON.stringify(snapshot)))
	expect(not result.has("error"),"Pipeline resumes: "+str(result.get("error","OK")))
	if result.has("error"): return run
	expect(SaveCodec.encode(result.profile,result.engine,result.organs,result.ability,result.run)==snapshot,"Resume is silent and exact")
	return result.run
func _run() -> void:
	var settings:=config()
	var definition:=settings.dealers[0].encounter_definition
	var threshold:=PressureThreshold.new()
	threshold.effect_id=&"threshold";threshold.value=10
	threshold.effects=[command(EncounterEffect.Kind.SET_FLAG,&"pressure_seen",1)]
	definition.pressure.rules=[threshold]
	var phase:=EncounterPhase.new();phase.phase_id=&"stress";phase.display_name="Tensión"
	definition.phases.append(phase)
	var edge:=EncounterTransition.new()
	edge.transition_id=&"won_to_stress";edge.from_phase=&"standard";edge.to_phase=&"stress"
	edge.condition=EncounterCondition.event("HAND_WON")
	definition.transitions=[edge]
	definition.offers=[proposal(&"choice")]
	var run:=RunFixtures.start(settings)
	run.profile.credits=20
	play(run)
	expect(run.encounter.pressure.value==10 and run.encounter.queue.pending.size()==1,"Pressure queues after single settlement")
	expect(not run.encounter.effects.flags.has("pressure_seen"),"Effect waits for collection")
	run.after_collection()
	expect(run.encounter.effects.flags.get("pressure_seen",false),"Pressure effect before decision")
	expect(run.encounter.state==EncounterController.State.SPECIAL_OFFER and run.encounter.phases.active().phase_id==&"standard","Offer before transition")
	expect(not run.begin_hand() and run.encounter.queue.discovered.is_empty(),"Decision blocks deal; unpresented threshold hidden")
	run=resume(run)
	RunFixtures.acknowledge_encounter(run)
	expect(run.encounter.queue.discovered==[10],"Threshold discovery only after presentation acknowledgement")
	expect(run.encounter.decide_offer(false) and run.profile.credits==20,"Reject free")
	expect(run.encounter.phases.active().phase_id==&"stress" and not run.encounter.resolution_open and run.encounter.point_facts.is_empty(),"Point event retained through decision then discarded")
	var state:=run.encounter.phases.snapshot()
	run.encounter.advance_resolution()
	expect(run.encounter.phases.snapshot()==state,"No second transition or pipeline replay")
	run=resume(run)
	settings=config()
	definition=settings.dealers[0].encounter_definition
	definition.offers=[proposal(&"low",0),proposal(&"high",10)]
	run=RunFixtures.start(settings);run.profile.credits=20
	play(run);run.after_collection()
	expect(run.encounter.offer.definition.offer_id==&"high","Offer priority chooses high first")
	expect(run.encounter.decide_offer(false) and run.encounter.offer.definition.offer_id==&"low","Second valid offer after rejection")
	expect(run.encounter.decide_offer(true) and run.profile.credits==15 and run.encounter.offer.reserved==5,"Credits use actual profile with one escrow")
	expect(not run.encounter.decide_offer(true) and run.profile.credits==15,"Double click cannot spend twice")
	run=resume(run)
	play(run,[12,12,8,8])
	expect(run.encounter.offer.status==EncounterOffer.Status.RESOLVED and run.profile.credits==20 and not run.encounter.offer.objective_resolved,"PUSH refunds and leaves decisive objective unresolved")
	var wallet:=run.profile.credits
	run.encounter.observe();run.after_collection()
	RunFixtures.acknowledge_encounter(run)
	expect(run.profile.credits==wallet and run.can_play(),"PUSH cannot double pay or trap player")
	run=resume(run)
	# Explicit repeat policy can produce a later opportunity, never duplicate an active one.
	settings=config();definition=settings.dealers[0].encounter_definition
	var repeat:=proposal(&"repeat");repeat.repeatable=true
	definition.offers=[repeat]
	run=RunFixtures.start(settings);run.profile.credits=20
	play(run);run.after_collection();run.encounter.decide_offer(true)
	play(run,[12,12,12,7])
	expect(run.profile.credits==22,"WIN returns escrow plus announced credits once")
	run.after_collection()
	expect(run.encounter.state==EncounterController.State.SPECIAL_OFFER and run.encounter.offer.acceptances==1,"Repeat reopens only after resolved hand")
	run=resume(run)
	# Final result cancels queued transformations and threshold discovery.
	settings=RunFixtures.fast_config();definition=settings.dealers[0].encounter_definition
	definition.pressure.rules=[threshold];definition.transitions=[]
	run=RunFixtures.start(settings)
	run.engine.selected_bet=run.engine.economy.reserve
	play(run)
	expect(run.encounter.result==EncounterEvent.Result.VICTORY and run.encounter.queue.pending.is_empty(),"Definitive victory cancels pending pressure effects")
	run.after_collection()
	expect(run.encounter.queue.discovered.is_empty() and run.encounter.effects.flags.is_empty(),"Cancelled threshold neither executes nor discovers")
	# Feedback is finite even if pressure recrosses thresholds in one resolution.
	settings=config();definition=settings.dealers[0].encounter_definition
	var up:=PressureThreshold.new();up.effect_id=&"up";up.value=10;up.repeatable=true
	up.effects=[command(EncounterEffect.Kind.PRESSURE,&"",25)]
	var down:=PressureThreshold.new();down.effect_id=&"down";down.value=20;down.repeatable=true
	down.effects=[command(EncounterEffect.Kind.PRESSURE,&"",-25)]
	definition.pressure.rules=[up,down]
	run=RunFixtures.start(settings)
	play(run);run.after_collection()
	expect(run.encounter.pressure.value==10 and run.encounter.queue.completed.size()==2,"Pressure feedback queued without recursion")
	expect(run.encounter.queue.state.up.count==1 and run.encounter.queue.state.down.count==1,"One execution per direction/resolution")
	var batch:Array[EncounterEffect]=[command(EncounterEffect.Kind.SET_FLAG,&"partial",1),command(EncounterEffect.Kind.ACTIVATE_ABILITY,&"missing")]
	var before:=run.encounter.effects.snapshot()
	expect(not run.encounter._apply_effects(batch) and before==run.encounter.effects.snapshot(),"Invalid command cancels whole effect batch")
	# A configured, announced immediate offer can resolve without a funded hand.
	settings=config();definition=settings.dealers[0].encounter_definition
	var alternative:=proposal(&"alternative")
	alternative.decisive=false;alternative.stake=0;alternative.win_bonus=0
	alternative.currency=EncounterOfferDefinition.Currency.NONE
	alternative.condition=EncounterCondition.new()
	alternative.accept_effects=[command(EncounterEffect.Kind.FINISH_ENCOUNTER,&"",2)]
	definition.offers=[alternative]
	run=RunFixtures.start(settings)
	# Test the extension contract, not an H9 objective implementation.
	run.encounter.objective=EncounterObjective.new()
	run.engine.economy.reserve+=run.engine.balance
	run.engine.balance=0
	run.engine.state=BlackjackEngine.State.GAME_OVER
	run.encounter.resolution_open=true
	run.encounter.advance_resolution()
	expect(run.encounter.result==EncounterEvent.Result.NONE and run.encounter.state==EncounterController.State.SPECIAL_OFFER,"Legitimate non-hand action prevents generic insolvency")
	expect(not run.begin_hand(),"No unfunded blackjack bet")
	expect(run.encounter.decide_offer(true) and run.encounter.result==EncounterEvent.Result.DEFEAT,"Announced consequence finishes and rechecks terminal")
	expect(not run.encounter.decide_offer(true),"No repeated consequence after terminal")
	settings=config();run=RunFixtures.start(settings)
	run.encounter.objective=EncounterObjective.new()
	run.engine.economy.reserve+=run.engine.balance;run.engine.balance=0
	run.encounter.evaluate_objective()
	expect(run.encounter.result==EncounterEvent.Result.DEFEAT,"No legitimate action invokes insolvency policy")
	settings=config();definition=settings.dealers[0].encounter_definition
	var boost_phase:=EncounterPhase.new();boost_phase.phase_id=&"boost"
	boost_phase.enter_effects=[command(EncounterEffect.Kind.ECONOMIC_MODIFIER,&"ordinary_win",2)]
	definition.phases.append(boost_phase)
	edge=edge.duplicate(true) as EncounterTransition
	edge.to_phase=&"boost"
	definition.transitions=[edge]
	run=RunFixtures.start(settings)
	play(run);run.after_collection()
	var balance:=run.engine.balance
	var stake:=run.engine.selected_bet
	play(run,[12,12,12,7])
	expect(run.engine.balance-balance==stake*2 and run.engine.economy.receipt.multiplier==2,"Announced modifier uses existing settlement on future hand")
	run=resume(run);run.after_collection();run=resume(run)
	settings=config();definition=settings.dealers[0].encounter_definition
	var escape:=proposal(&"configured_finish");escape.decisive=false;escape.stake=0;escape.win_bonus=0
	escape.currency=EncounterOfferDefinition.Currency.NONE
	escape.accept_effects=[command(EncounterEffect.Kind.FINISH_ENCOUNTER,&"",1)]
	definition.offers=[escape]
	run=RunFixtures.start(settings)
	play(run);run.after_collection();run.encounter.decide_offer(true);run.consume_encounter_result()
	expect(run.phase==RunSession.Phase.DECISION and run.engine.economy.reserve>0,"Explicit outcome does not require bankruptcy")
	run=resume(run)
	var unclaimed:=run.engine.economy.reserve
	balance=run.engine.balance
	expect(run.continue_run() and run.engine.balance==balance and run.retired_reserves==[unclaimed],"Continuing does not award unclaimed rival reserve")
	run=resume(run)
	print("PIPELINE RULES RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
