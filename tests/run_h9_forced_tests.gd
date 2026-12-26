extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok: failures+=1;push_error(label)

func step(id:StringName,amount:int,organ:StringName=&"",fallback:int=0,raise_allowed:bool=false) -> ForcedWagerStep:
	var row:=ForcedWagerStep.new();row.step_id=id;row.wager_units=amount;row.organ_id=organ;row.fallback_units=fallback;row.allow_raise=raise_allowed
	return row

func setup(rows:Array[ForcedWagerStep],target:int=20) -> RunSession:
	var config:=RunFixtures.fast_config();config.risk_probability=0
	for i:int in range(4):
		config.dealers[i].starting_chips=100+i*100
		var goal:=ForcedWagerObjective.new();goal.steps=rows;goal.target_units=target
		config.dealers[i].encounter_definition.objective=goal
	var run:=RunFixtures.lobby()
	expect(run.start(config) and run.enter_table(),"Forced family prepared and entered")
	return run

func saved(run:RunSession) -> Dictionary:
	var raw:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var copy:=SaveCodec.decode(JSON.parse_string(JSON.stringify(raw)))
	expect(not copy.has("error"),"Forced snapshot: "+str(copy.get("error","")))
	return copy

func hand(run:RunSession,ranks:Array[int]) -> void:
	RunFixtures.acknowledge_encounter(run);RunFixtures.prime(run,ranks)
	expect(run.begin_hand(),"Required wager begins")
	saved(run)
	for i:int in range(4):run.engine.deal_next_card()
	RunFixtures.settle(run)
	var count:int=run.encounter.objective.completed.size()
	run.encounter.observe();run.organs.settle(run.engine.round_number,run.engine.outcome)
	expect(run.encounter.objective.completed.size()==count,"Duplicate result does not consume another step")
	saved(run)
	expect(run.after_collection(),"Collection advances once")
	RunFixtures.acknowledge_encounter(run)
	saved(run)

func _run() -> void:
	var run:=setup([step(&"first",2),step(&"second",4)])
	expect(run.engine.selected_bet==2,"First explicit amount selected")
	hand(run,[10,10,7,10])
	expect(run.encounter.objective.completed.size()==1 and run.engine.selected_bet==4,"LOSS consumes step and announces next amount")
	hand(run,[12,12,8,8])
	expect(run.encounter.objective.completed.size()==1 and run.engine.selected_bet==4,"PUSH repeats requirement")
	hand(run,[13,13,7,8])
	expect(run.encounter.objective.completed.size()==2 and run.phase==RunSession.Phase.PLAYING,"All steps without economic goal do not win")
	hand(run,[1,9,10,7])
	expect(run.phase==RunSession.Phase.DECISION,"Goal AND consumed sequence produce victory")
	var high:=setup([step(&"first",2),step(&"second",2)],10)
	hand(high,[10,10,10,7])
	expect(high.phase==RunSession.Phase.PLAYING,"Money goal alone cannot skip sequence")
	var strict:=setup([step(&"fixed",4)])
	expect(strict.engine.selected_bet==4,"Fixed amount synchronized before deal")
	strict.engine.select_bet(2)
	var balance:=strict.engine.balance
	expect(not strict.begin_hand() and strict.engine.balance==balance and strict.engine.round_number==0,"Bypassing UI cannot commit wrong stake")
	var flexible:=setup([step(&"minimum",4,&"",0,true)])
	flexible.engine.select_bet(6)
	expect(flexible.begin_hand() and flexible.engine.committed_bet==6,"Explicit increase permitted")
	saved(flexible)
	var missing:=setup([step(&"organ",2,&"absent")])
	expect(missing.phase==RunSession.Phase.LOST and missing.engine.round_number==0,"Missing organ without declared alternative loses before deal")
	saved(missing)
	var alternative:=setup([step(&"organ",2,&"absent",4)])
	expect(alternative.phase==RunSession.Phase.PLAYING and alternative.engine.selected_bet==4,"Only configured fallback replaces missing organ")
	hand(alternative,[1,9,10,7])
	var organ_run:=setup([step(&"eye",2)])
	var eye:=organ_run.profile.inventory.units()[0]
	# Build an explicit configuration referring to this deterministic profile ID.
	organ_run=setup([step(&"eye",2,eye.instance_id)])
	expect(not organ_run.begin_hand(),"Required organ never silently selected")
	expect(organ_run.organs.select([eye.instance_id]),"Player explicitly selects required unit")
	organ_run.organs.push_keep_probability=1
	hand(organ_run,[10,10,10,10])
	expect(organ_run.encounter.objective.completed.is_empty(),"Organ PUSH repeats same step")
	expect(organ_run.organs.select([eye.instance_id]),"Retained unit may be selected for retry")
	hand(organ_run,[1,9,13,7])
	expect(organ_run.phase==RunSession.Phase.DECISION,"Organ step reaches ordinary WIN terminal")
	var changed:=setup([step(&"a",2),step(&"b",4)],100)
	RunFixtures.prime(changed,[10,10,10,7]);changed.begin_hand()
	var effect:=EncounterEffect.new();effect.kind=EncounterEffect.Kind.OBJECTIVE_MODIFIER;effect.target=&"future_wagers";effect.amount=2;effect.message="FUTURAS APUESTAS +1"
	expect(changed.encounter._apply_effects([effect]),"Explicit H8 modification accepted")
	expect(changed.engine.committed_bet==2 and changed.encounter.objective.amounts==[2,6],"Committed requirement remains frozen; future amount changes")
	saved(changed)
	for i:int in range(4):changed.engine.deal_next_card()
	RunFixtures.settle(changed);changed.after_collection();RunFixtures.acknowledge_encounter(changed)
	expect(changed.engine.selected_bet==6,"New requirement appears before next commitment")
	saved(changed)
	var unfunded:=setup([step(&"impossible",100)])
	expect(unfunded.phase==RunSession.Phase.LOST,"Explicit impossibility loses without arbitrary scaling")
	var bad:=ForcedWagerObjective.new();bad.target_units=20;bad.steps=[step(&"duplicate",2),step(&"duplicate",4)]
	expect(not bad.configuration_errors().is_empty(),"Duplicate step IDs rejected")
	var raw:=SaveCodec.encode(changed.profile,changed.engine,changed.organs,OrganAbilitySystem.new(),changed)
	raw.run.encounter.objective.completed.append(raw.run.encounter.objective.completed[0].duplicate())
	expect(SaveCodec.decode(raw).has("error"),"Duplicate completed hand rejected on restore")
	print("H9 FORCED RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
