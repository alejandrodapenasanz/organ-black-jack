extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func setup(hands:int,target:int) -> RunSession:
	var config:=RunFixtures.fast_config()
	config.risk_probability=0
	for i:int in range(4):
		config.dealers[i].starting_chips=100+i*100
		var objective:=HandCountdownObjective.new()
		objective.initial_hands=hands;objective.target_units=target
		config.dealers[i].encounter_definition.objective=objective
	return RunFixtures.start(config)
func hand(run:RunSession,ranks:Array[int]) -> void:
	RunFixtures.acknowledge_encounter(run)
	RunFixtures.prime(run,ranks)
	expect(run.begin_hand(),"Manual hand begins")
	for i:int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run)
func roundtrip(run:RunSession) -> Dictionary:
	var payload:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var decoded:=SaveCodec.decode(JSON.parse_string(JSON.stringify(payload)))
	expect(not decoded.has("error"),"Family snapshot valid: "+str(decoded.get("error","")))
	return decoded
func _run() -> void:
	for result:int in [1,2,3,4]:
		var run:=setup(2,30)
		var cards:Array[int]=[]
		cards.assign([10,10,10,7] if result==1 else ([10,10,7,10] if result==2 else ([10,10,8,8] if result==3 else [1,10,13,7])))
		hand(run,cards)
		expect(run.engine.outcome==result and run.encounter.objective.remaining==1,"Every valid result including PUSH consumes one hand")
		var saved:=roundtrip(run)
		if saved.has("run"):
			saved.run.encounter.observe()
			expect(saved.run.encounter.objective.remaining==1,"Restored resolution cannot decrement again")
		run.encounter.observe();run.organs.settle(run.engine.round_number,run.engine.outcome)
		expect(run.encounter.objective.remaining==1,"Duplicate confirmation is ignored")
		expect(run.after_collection(),"Collection advances pipeline")
		roundtrip(run)
	var last:=setup(1,22)
	hand(last,[10,10,10,7])
	expect(last.encounter.result==EncounterEvent.Result.VICTORY and last.encounter.objective.remaining==0,"Target reached on last hand wins before zero")
	last.after_collection();roundtrip(last)
	var exhausted:=setup(1,100)
	hand(exhausted,[10,10,8,8]);exhausted.after_collection()
	expect(exhausted.phase==RunSession.Phase.LOST,"Last PUSH without target loses")
	roundtrip(exhausted)
	var adjusted:=setup(2,30)
	var extra:=EncounterEffect.new();extra.kind=EncounterEffect.Kind.OBJECTIVE_MODIFIER;extra.target=&"hands";extra.amount=2;extra.message="DOS MANOS MÁS"
	expect(adjusted.encounter._apply_effects([extra]) and adjusted.encounter.objective.remaining==4,"Declared H8 effect adds opportunities")
	expect(not adjusted.encounter.objective.apply_modifier(&"hands",2,1),"Effect token rejects duplicate")
	roundtrip(adjusted)
	extra.amount=-100
	expect(adjusted.encounter._apply_effects([extra]) and adjusted.encounter.objective.remaining==0,"Negative modifier clamps to zero")
	adjusted.encounter.evaluate_objective();adjusted.consume_encounter_result()
	expect(adjusted.phase==RunSession.Phase.LOST,"Exhaustion effect produces a deterministic terminal")
	roundtrip(adjusted)
	var raw:=HandCountdownObjective.new()
	expect(not raw.configuration_errors().is_empty(),"Mandatory parameters cannot be implicit")
	raw.initial_hands=3;raw.target_units=40;raw.initialize(200)
	var evt:=EncounterEvent.new(&"test",1,1,EncounterEvent.Kind.HAND_STARTED)
	raw.receive(evt)
	expect(raw.remaining==3,"Starting or cancelling an unresolved hand cannot consume opportunity")
	var invalid:=raw.snapshot();invalid.remaining=9
	expect(not raw.restore_progress(invalid,0),"Inconsistent counter rejected")
	var payload:=SaveCodec.encode(last.profile,last.engine,last.organs,OrganAbilitySystem.new(),last)
	payload.run.config.dealers[0].encounter.erase("family")
	expect(SaveCodec.decode(payload).has("error"),"Version8 requires family configuration")
	expect(EncounterObjectiveFactory.restore_configuration({"id":"res://evil.gd","name":"unknown"})==null,"No script paths or unknown families from JSON")
	print("H9 COUNTDOWN RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
