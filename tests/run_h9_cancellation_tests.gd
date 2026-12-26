extends SceneTree
var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok: failures+=1;push_error(label)
func saved(run:RunSession) -> void:
	var copy:=SaveCodec.decode(JSON.parse_string(JSON.stringify(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run))))
	expect(not copy.has("error"),"Cancelled snapshot: "+str(copy.get("error","")))
func _run() -> void:
	for cards:int in range(5):
		var config:=RunFixtures.fast_config();config.risk_probability=0
		for i:int in range(4):config.dealers[i].starting_chips=100+i*100
		var goal:=HandCountdownObjective.new();goal.initial_hands=3;goal.target_units=100
		config.dealers[0].encounter_definition.objective=goal
		var run:=RunFixtures.start(config)
		var unit:=run.profile.inventory.units()[0]
		run.organs.select([unit.instance_id]);RunFixtures.prime(run,[10,10,7,8]);run.begin_hand()
		for i:int in range(cards): run.engine.deal_next_card()
		var cursor:=run.engine.deck._cursor;var rng:=run.organs._random.state
		expect(run.cancel_unresolved(),"Cancel unresolved at deal position %d"%cards)
		expect(run.engine.balance==20 and run.engine.committed_bet==0 and run.engine.economy.reserve==200,"Exact chip refund without rival transfer")
		expect(unit.state==OrganInstance.State.AVAILABLE and run.organs.push_draws==0 and run.organs._random.state==rng,"Organ returned without lottery")
		expect(run.engine.deck._cursor==cursor,"Cancellation never rewinds consumed cards")
		expect(run.encounter.objective.remaining==3 and run.encounter.objective.resolved_hands==0,"Cancelled hand consumes no Countdown opportunity")
		expect(not run.cancel_unresolved() and run.engine.economy.cancellations.size()==1,"Cancellation token is unique")
		expect(run.engine.economy.settle(run.engine.round_number,BlackjackEngine.Outcome.PLAYER_WIN,2).is_empty(),"Late result cannot settle cancelled hand")
		saved(run)
		RunFixtures.prime(run,[12,12,6,6]);expect(run.begin_hand(),"New hand uses next identity")
		expect(not run.encounter.queue.closed and run.encounter.queue.resolution==run.engine.round_number,"Cancellation keeps H8 queue usable for next hand")
		saved(run)
		for i:int in range(4):run.engine.deal_next_card()
		RunFixtures.settle(run);expect(not run.cancel_unresolved(),"Confirmed result cannot be cancelled")
		run.after_collection();RunFixtures.acknowledge_encounter(run)
		expect(run.encounter.objective.remaining==2,"Only subsequent resolved PUSH consumes one")
		saved(run)
	print("H9 CANCELLATION RESULT: %d checks, %d failures"%[checks,failures])
	quit(0 if failures==0 else 1)
