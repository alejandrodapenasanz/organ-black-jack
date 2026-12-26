extends SceneTree
var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok: failures+=1;push_error(label)
func setup(index:int) -> RunSession:
	var run:=RunFixtures.lobby()
	expect(run.start(FamilyFixtures.configuration(index)) and run.enter_table(),"Family entry valid")
	RunFixtures.acknowledge_encounter(run)
	return run
func raw(run:RunSession) -> Dictionary:
	return SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
func saved(run:RunSession) -> void:
	var copy:=SaveCodec.decode(JSON.parse_string(JSON.stringify(raw(run))))
	expect(not copy.has("error"),"Integration snapshot: "+str(copy.get("error","")))
func begin(run:RunSession,ranks:Array[int]) -> void:
	RunFixtures.acknowledge_encounter(run);RunFixtures.prime(run,ranks)
	expect(run.begin_hand(),"Hand commits")
	for i:int in range(4):run.engine.deal_next_card()
func collect(run:RunSession) -> void:
	RunFixtures.settle(run);expect(run.after_collection(),"Collection completes")
	RunFixtures.acknowledge_encounter(run)
func _run() -> void:
	# Impossible prices reject before mutating any profile/run state.
	for currency:int in [PriceOfFreedomObjective.Currency.RUN_CHIPS,PriceOfFreedomObjective.Currency.PERSISTENT_CREDITS]:
		var settings:=FamilyFixtures.configuration(FamilyFixtures.Family.PRICE_OF_FREEDOM)
		settings.dealers[0].encounter_definition.objective.price=99999
		settings.dealers[0].encounter_definition.objective.currency=currency
		var run:=RunFixtures.lobby();var credits:=run.profile.credits
		expect(not run.start(settings) and not run.last_error.is_empty(),"Unreachable price has explicit rejection")
		expect(run.phase==RunSession.Phase.LOBBY and run.profile.credits==credits,"Rejected entry changes no economy")
	# Last Organ cancellation must restore its original cooldown without a lottery.
	var last:=setup(FamilyFixtures.Family.LAST_ORGAN)
	var id:=last.profile.inventory.units()[0].instance_id
	last.organs.select([id]);begin(last,[10,10,10,7]);collect(last)
	expect(last.encounter.decide_offer(true),"Accept Last Organ after ordinary WIN")
	last.organs.select([id]);begin(last,[12,12,6,8])
	var rng:=last.organs._random.state
	expect(last.cancel_unresolved(),"Internal cancellation during critical hand")
	expect(last.profile.inventory.find(id).state==OrganInstance.State.COOLDOWN and last.organs._random.state==rng,"Cancellation restores cooldown and RNG")
	saved(last)
	var next_last:=setup(FamilyFixtures.Family.LAST_ORGAN)
	var next_id:=next_last.profile.inventory.units()[0].instance_id
	next_last.organs.select([next_id]);begin(next_last,[1,9,13,7]);collect(next_last)
	expect(next_last.encounter.decide_offer(true),"Second Last Organ decisive accepted")
	next_last.organs.select([next_id]);begin(next_last,[10,10,10,7]);collect(next_last)
	expect(next_last.profile.inventory.find(next_id).state==OrganInstance.State.COOLDOWN,"Winning critical remains in cooldown until next rival")
	expect(next_last.entry_error(next_last.config,1,next_last.engine.balance).is_empty(),"Next rival preflight anticipates approved cooldown release")
	expect(next_last.continue_run() and next_last.enter_table() and next_last.profile.inventory.find(next_id).state==OrganInstance.State.AVAILABLE,"Consecutive Last Organ encounters preserve existing cooldown lifecycle")
	saved(next_last)
	# Cancellation followed by terminal/continue must not compare an old bank to a new bank.
	var continuation:=setup(FamilyFixtures.Family.COLLAR)
	begin(continuation,[10,10,10,7]);collect(continuation)
	begin(continuation,[12,12,7,8]);continuation.advance_clock(60000)
	expect(continuation.phase==RunSession.Phase.DECISION,"Timeout after prior WIN has positive comparison")
	expect(continuation.continue_run() and continuation.enter_table(),"Continue after refunded hand")
	saved(continuation)
	# 50/50 lottery is independent and exactly once in Collar, including sudden PUSH.
	var outcomes:Dictionary={}
	for seed_value:int in range(1,9):
		var run:=setup(FamilyFixtures.Family.COLLAR)
		run.organs._random.seed=seed_value
		run.organs.select([run.profile.inventory.units()[0].instance_id])
		begin(run,[12,12,8,8]);collect(run)
		outcomes[int(run.organs.last_result)]=true
		expect(run.organs.push_draws==1 and run.organs.push_keep_probability==0.5,"One approved 50/50 lottery per PUSH")
		run.encounter.observe();run.organs.settle(run.engine.round_number,run.engine.outcome)
		expect(run.organs.push_draws==1,"Repeated observer never draws again")
		saved(run)
	expect(outcomes.has(OrganWagerSystem.Result.PUSH_AVAILABLE) and outcomes.has(OrganWagerSystem.Result.PUSH_LOST),"Seeded tests exercise both real lottery branches")
	var sudden:=setup(FamilyFixtures.Family.COLLAR)
	begin(sudden,[10,10,7,8]);sudden.advance_clock(60000)
	sudden.organs.select([sudden.profile.inventory.units()[0].instance_id])
	begin(sudden,[12,12,8,8]);collect(sudden)
	expect(sudden.organs.push_draws==1 and sudden.phase==RunSession.Phase.PLAYING,"Sudden PUSH also uses organ lottery, no encounter terminal")
	begin(sudden,[10,10,7,10]);collect(sudden)
	expect(sudden.phase==RunSession.Phase.LOST,"Sudden LOSS ends run")
	saved(sudden)
	var broke:=setup(FamilyFixtures.Family.COLLAR)
	for i:int in range(10):
		if broke.phase!=RunSession.Phase.PLAYING: break
		broke.engine.select_bet(broke.engine.maximum_bet());begin(broke,[10,1,7,13]);collect(broke)
	expect(broke.phase==RunSession.Phase.LOST and broke.engine.balance==0,"Collar insolvency ends without impossible autodeal")
	saved(broke)
	# New family payload cannot masquerade as a previous schema.
	var payload:=raw(setup(FamilyFixtures.Family.HAND_COUNTDOWN));payload.version=7
	expect(SaveCodec.decode(payload).has("error"),"v7 rejects v8 family payload")
	# A fixed offer incompatible with sudden-death stake must not softlock betting.
	var config:=FamilyFixtures.configuration(FamilyFixtures.Family.COLLAR)
	var definition:=config.dealers[0].encounter_definition
	var proposal:=FamilyFixtures.decisive(&"incompatible",definition.phases[0].phase_id)
	proposal.condition=EncounterCondition.compare(&"hands","ge",1);definition.offers=[proposal]
	var offers:=RunFixtures.lobby();expect(offers.start(config) and offers.enter_table(),"Collar plus configured H8 offer")
	begin(offers,[10,10,7,8]);offers.advance_clock(60000)
	expect(not offers.encounter.offers.find(&"incompatible").eligible(definition.phases[0].phase_id,100,offers.encounter.condition_view()),"Sudden stake excludes incompatible offer")
	saved(offers)
	# Extracting a component can disable a declared H8 ability; an optional
	# component never becomes an extra mandatory victory condition.
	var parts_config:=FamilyFixtures.configuration(FamilyFixtures.Family.DISMANTLEMENT)
	var parts_def:=parts_config.dealers[0].encounter_definition
	var skill:=EncounterAbilityDefinition.new();skill.phase_id=parts_def.phases[0].phase_id
	skill.pressure_cost=0;skill.permanent=true;skill.repeatable=false
	parts_def.abilities=[skill]
	var disable:=EncounterEffect.new();disable.kind=EncounterEffect.Kind.DEACTIVATE_ABILITY;disable.target=skill.ability_id;disable.message="IMPLANTE DESCONECTADO"
	parts_def.objective.components[0].consequences.assign([disable])
	var optional:=DismantlementComponent.new();optional.component_id=&"optional";optional.display_name="OPCIONAL";optional.component_type=&"implant";optional.offer_id=&"optional_offer";optional.mandatory=false
	optional.unlock=EncounterCondition.compare(&"hands","ge",20)
	parts_def.objective.components.append(optional)
	parts_def.offers.append(FamilyFixtures.decisive(optional.offer_id,parts_def.phases[0].phase_id))
	var parts:=RunFixtures.lobby();expect(parts.start(parts_config) and parts.enter_table(),"Optional component and declared ability configure")
	# Activation uses the real set because the offer already owns the decision UI.
	expect(parts.encounter.abilities.activate(0,parts.encounter.condition_view(),[],parts.encounter.pressure,0,parts.encounter._apply_effects),"Component ability active before extraction")
	for i:int in range(2):
		RunFixtures.acknowledge_encounter(parts);expect(parts.encounter.decide_offer(true),"Accept configured extraction")
		var ranks:Array[int]=[];ranks.assign([1,9,13,7] if i==0 else [10,10,10,7])
		begin(parts,ranks);collect(parts)
		if i==0: expect(parts.encounter.abilities.entries[0].remaining==0,"Extraction disables real H8 ability")
		saved(parts)
	expect(parts.phase==RunSession.Phase.DECISION and not parts.encounter.objective.extractions.has("optional"),"Optional component not needed for victory")
	print("H9 INTEGRITY RESULT: %d checks, %d failures"%[checks,failures]);quit(0 if failures==0 else 1)
