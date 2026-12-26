extends SceneTree
var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok: failures+=1;push_error(label)

func settings(id:StringName,earlier:bool) -> RunCasinoConfig:
	var config:=RunFixtures.fast_config();config.risk_probability=0
	for i:int in range(4):config.dealers[i].starting_chips=100+i*100
	var goal:=LastOrganObjective.new();goal.critical_id=id;goal.decisive_offer=&"critical"
	config.dealers[0].encounter_definition.objective=goal
	var offer:=EncounterOfferDefinition.new();offer.offer_id=&"critical";offer.phase_id=config.dealers[0].encounter_definition.phases[0].phase_id
	offer.required_pressure=0;offer.currency=EncounterOfferDefinition.Currency.NONE;offer.initial_tokens=0;offer.stake=0;offer.win_bonus=0
	offer.automatic=true;offer.repeatable=true;offer.wager_units=2
	offer.condition=EncounterCondition.compare(&"hands","ge",1 if earlier else 0)
	config.dealers[0].encounter_definition.offer=offer
	return config

func setup(earlier:bool=false) -> RunSession:
	var run:=RunFixtures.lobby();var id:=run.profile.inventory.units()[0].instance_id
	expect(run.start(settings(id,earlier)) and run.enter_table(),"Last Organ requires real eligible unit at entry")
	return run

func saved(run:RunSession) -> Dictionary:
	var raw:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var copy:=SaveCodec.decode(JSON.parse_string(JSON.stringify(raw)))
	expect(not copy.has("error"),"Last Organ save: "+str(copy.get("error","")))
	return copy

func begin(run:RunSession,ranks:Array[int],decisive:bool=true) -> void:
	RunFixtures.acknowledge_encounter(run)
	if decisive: expect(run.encounter.decide_offer(true),"Decisive terms explicitly accepted")
	var id:StringName=run.encounter.objective.critical_id
	expect(run.organs.select([id]),"Player chooses exact critical unit")
	saved(run)
	RunFixtures.prime(run,ranks)
	expect(run.begin_hand(),"Critical hand commits once")
	saved(run)
	for i:int in range(4):run.engine.deal_next_card()

func finish(run:RunSession) -> void:
	RunFixtures.settle(run);saved(run)
	expect(run.after_collection(),"Critical result collected")
	RunFixtures.acknowledge_encounter(run);saved(run)

func _run() -> void:
	for result:int in range(3):
		var run:=setup()
		var ranks:Array[int]=[];ranks.assign([[10,10,10,7],[10,10,7,10],[12,12,8,8]][result])
		begin(run,ranks)
		var rng:=run.organs._random.state
		finish(run)
		if result==0: expect(run.phase==RunSession.Phase.DECISION and run.profile.inventory.units().size()==1,"Decisive WIN keeps organ and wins")
		if result==1: expect(run.phase==RunSession.Phase.LOST and run.profile.inventory.units().is_empty(),"Decisive LOSS removes once and loses")
		if result==2:
			expect(run.phase==RunSession.Phase.PLAYING and run.organs.push_draws==0 and run.organs._random.state==rng,"Decisive PUSH keeps organ without lottery")
			begin(run,[1,9,13,7]);finish(run)
			expect(run.phase==RunSession.Phase.DECISION,"PUSH permits decisive retry")
	var prior:=setup(true)
	begin(prior,[10,10,7,10],false);finish(prior)
	expect(prior.phase==RunSession.Phase.LOST,"Earlier loss of critical unit defeats")
	var cooldown:=setup(true)
	begin(cooldown,[10,10,10,7],false);finish(cooldown)
	var eye:=cooldown.profile.inventory.units()[0]
	expect(eye.state==OrganInstance.State.COOLDOWN,"Earlier WIN leaves existing cooldown")
	begin(cooldown,[12,12,8,8])
	var skill:=OrganAbilitySystem.new()
	expect(not skill.can_activate(cooldown.engine,cooldown.organs,false),"APP026 critical in cooldown cannot use ability")
	finish(cooldown)
	expect(eye.state==OrganInstance.State.COOLDOWN and cooldown.organs.push_draws==0,"APP026 PUSH preserves prior cooldown without draw")
	begin(cooldown,[1,9,13,7]);finish(cooldown)
	expect(eye.state==OrganInstance.State.COOLDOWN and cooldown.phase==RunSession.Phase.DECISION,"APP026 WIN preserves ownership and cooldown")
	expect(cooldown.continue_run() and cooldown.enter_table(),"Existing run can continue to ordinary family")
	saved(cooldown)
	var cancel:=setup()
	expect(cancel.encounter.decide_offer(true) and cancel.encounter.cancel_offer(),"Cancel before commitment retains critical organ")
	expect(cancel.profile.inventory.units()[0].state==OrganInstance.State.AVAILABLE,"Cancellation has no cooldown or loss")
	saved(cancel)
	var missing:=RunFixtures.lobby()
	expect(not missing.start(settings(&"nonexistent",false)),"Missing critical unit rejected before start")
	var cold:=RunFixtures.lobby();var unit:=cold.profile.inventory.units()[0]
	cold.profile.inventory.change_state(unit.instance_id,OrganInstance.State.COOLDOWN,cold.organs.encounter.current_id)
	expect(not cold.start(settings(unit.instance_id,false)),"Initial cooldown invalid; APP026 only applies to earlier hands in same encounter")
	var wrong:=setup();wrong.encounter.decide_offer(true)
	expect(not wrong.begin_hand(),"Critical unit never silently wagered")
	print("H9 LAST ORGAN RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
