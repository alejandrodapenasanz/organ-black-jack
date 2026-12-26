extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok: failures+=1;push_error(label)

func config(reward:bool=false,retry:bool=true) -> RunCasinoConfig:
	var config:=RunFixtures.fast_config();config.risk_probability=0
	for i:int in range(4):
		config.dealers[i].starting_chips=100+i*100
		var definition:=config.dealers[i].encounter_definition
		var goal:=DismantlementObjective.new()
		definition.objective=goal
		for index:int in range(2):
			var part:=DismantlementComponent.new();part.component_id=StringName("part_%d"%index);part.display_name="Módulo %d"%index
			part.component_type=&"implant";part.offer_id=StringName("extract_%d"%index);part.retry_loss=retry
			if index==1: part.dependencies=[&"part_0"]
			if reward and index==0: part.reward_type=&"cybernetic_eye"
			var effect:=EncounterEffect.new();effect.kind=EncounterEffect.Kind.SET_FLAG;effect.target=StringName("extracted_%d"%index);effect.amount=1;effect.message="MÓDULO %d DESCONECTADO"%index
			part.consequences=[effect];goal.components.append(part)
			var offer:=EncounterOfferDefinition.new();offer.offer_id=part.offer_id;offer.phase_id=definition.phases[0].phase_id;offer.required_pressure=0
			offer.currency=EncounterOfferDefinition.Currency.NONE;offer.stake=0;offer.win_bonus=0;offer.initial_tokens=0
			offer.repeatable=true;offer.automatic=true;offer.wager_units=2
			definition.offers.append(offer)
	return config

func setup(reward:bool=false,retry:bool=true) -> RunSession:
	var run:=RunFixtures.lobby()
	expect(run.start(config(reward,retry)) and run.enter_table(),"Configured components enter normal encounter pipeline")
	return run

func saved(run:RunSession) -> Dictionary:
	var data:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var copy:=SaveCodec.decode(JSON.parse_string(JSON.stringify(data)))
	expect(not copy.has("error"),"Dismantlement save: "+str(copy.get("error","")))
	return copy

func hand(run:RunSession,ranks:Array[int]) -> void:
	RunFixtures.acknowledge_encounter(run)
	expect(run.encounter.state==EncounterController.State.SPECIAL_OFFER,"Eligible decisive opportunity displayed")
	expect(run.encounter.decide_offer(true),"Player explicitly accepts decisive terms")
	saved(run)
	RunFixtures.prime(run,ranks)
	expect(run.begin_hand(),"Decisive hand commits once")
	saved(run)
	for i:int in range(4):run.engine.deal_next_card()
	RunFixtures.settle(run)
	saved(run)
	expect(run.after_collection(),"Collection completes")
	RunFixtures.acknowledge_encounter(run)
	saved(run)

func _run() -> void:
	var run:=setup()
	expect(run.encounter.objective.states=={"part_0":1,"part_1":0},"Dependencies lock second part")
	expect(not run.encounter.offers.find(&"extract_1").eligible(&"normal",0,run.encounter.condition_view()),"Locked component cannot be bypassed through offer")
	hand(run,[10,10,7,10])
	expect(run.encounter.objective.extractions.is_empty() and run.phase==RunSession.Phase.PLAYING,"LOSS keeps opportunity and allows retry")
	hand(run,[12,12,8,8])
	expect(run.encounter.objective.extractions.is_empty(),"PUSH extracts nothing")
	hand(run,[1,9,13,7])
	expect(run.encounter.objective.states=={"part_0":2,"part_1":1} and run.encounter.effects.flags.get("extracted_0",false),"WIN extracts and applies H8 consequence, then unlocks dependency")
	expect(run.profile.inventory.units().size()==1,"Extraction grants no undeclared inventory")
	expect(not run.encounter.offers.find(&"extract_0").can_present(run.encounter.phases.active().phase_id,0,run.encounter.condition_view()),"Extracted part cannot be offered again")
	hand(run,[10,10,10,7])
	expect(run.phase==RunSession.Phase.DECISION and run.encounter.objective.extractions.size()==2,"All mandatory parts win with rival funds remaining")
	var rewards:=setup(true)
	hand(rewards,[1,9,13,7])
	expect(rewards.profile.inventory.units().size()==2,"Declared existing catalog reward delivered once")
	rewards.encounter.observe();rewards.encounter.objective.settle_confirmed(rewards.profile,rewards.encounter._apply_effects)
	expect(rewards.profile.inventory.units().size()==2,"Repeated observers do not duplicate reward")
	var reopened:=saved(rewards)
	if reopened.has("run"):
		reopened.run.encounter.objective.settle_confirmed(reopened.profile,reopened.run.encounter._apply_effects)
		expect(reopened.profile.inventory.units().size()==2,"Reopening never reapplies reward")
	var fatal:=setup(false,false)
	hand(fatal,[10,10,7,10])
	expect(fatal.phase==RunSession.Phase.LOST,"Explicit no-retry LOSS defeats")
	var circular:=config()
	circular.dealers[0].encounter_definition.objective.components[0].dependencies.assign([&"part_1"])
	expect(not circular.validation_errors().is_empty(),"Circular component dependencies rejected")
	var missing:=config()
	missing.dealers[0].encounter_definition.offers.clear()
	expect(not missing.validation_errors().is_empty(),"Missing decisive hand rejected")
	var unknown:=config(true)
	unknown.dealers[0].encounter_definition.objective.components[0].reward_type=&"invented_organ"
	expect(not RunFixtures.lobby().start(unknown),"Unknown reward cannot start")
	var raw:=SaveCodec.encode(rewards.profile,rewards.engine,rewards.organs,OrganAbilitySystem.new(),rewards)
	raw.run.encounter.objective.extractions.part_0.hand=999
	expect(SaveCodec.decode(raw).has("error"),"Forged extraction token rejected")
	print("H9 DISMANTLEMENT RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
