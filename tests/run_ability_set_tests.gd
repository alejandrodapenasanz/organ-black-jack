extends SceneTree

var checks:int=0
var failures:int=0
var applied:Array[String]=[]
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func skill(id:StringName,rank:int,group:StringName=&"") -> EncounterAbilityDefinition:
	var item:=EncounterAbilityDefinition.new()
	item.ability_id=id
	item.phase_id=&"standard"
	item.priority=rank
	item.pressure_cost=10
	item.conflict_group=group
	item.automatic=true
	return item
func reject(_batch:Array[EncounterEffect]) -> bool: return false
func _run() -> void:
	var low:=skill(&"low",0,&"mode")
	var high:=skill(&"high",10,&"mode")
	var tie:=skill(&"tie",10,&"mode")
	var permanent:=skill(&"permanent",0)
	permanent.permanent=true
	permanent.repeatable=false
	var set:=EncounterAbilitySet.new([low,high,tie,permanent])
	var pressure:=PressureSystem.new(PressureProfile.new())
	pressure.adjust(100,1)
	var view:Dictionary={"phase":"standard","pressure":100}
	expect(set.candidates(view,[],[],0)==[1,2,0,3],"Priority and stable declaration order")
	expect(set.activate(0,view,[],pressure,0),"Lower ability initially valid")
	expect(set.activate(1,view,[],pressure,0) and set.find(&"low").remaining==0,"Higher priority replaces conflict")
	expect(not set.activate(2,view,[],pressure,0) and pressure.value==80,"Tie loser cannot spend")
	expect(not set.activate(1,view,[],pressure,0),"No duplicate activation in resolution")
	expect(set.activate(3,view,[],pressure,0),"Independent permanent ability coexists")
	var before:=set.snapshot()
	set.tick(1,pressure)
	set.tick(1,pressure)
	expect(set.find(&"high").remaining==1 and set.find(&"permanent").remaining==2,"Duration once, permanent stable")
	set.tick(2,pressure)
	expect(set.find(&"high").remaining==0 and set.find(&"high").cooldown==1,"Expiration begins cooldown")
	set.cleanup({"phase":"other"},[],pressure)
	expect(set.find(&"permanent").remaining==2,"Permanent survives phase exit")
	set.tick(3,pressure)
	expect(set.activate(1,view,[],pressure,3),"Repeat after cooldown")
	set.cleanup({"phase":"other"},[],pressure)
	expect(set.find(&"high").remaining==0,"Phase-exclusive skill deactivates")
	var restored:=EncounterAbilitySet.new([low,high,tie,permanent])
	expect(restored.restore(set.snapshot(),3,&"other") and restored.snapshot()==set.snapshot(),"Multiple runtime states restore silently")
	set.finish()
	expect(set.find(&"permanent").remaining==0 and not set.activate(3,view,[],pressure,4),"Permanent cleanup and one-shot policy")
	set=EncounterAbilitySet.new([low,high])
	before=set.snapshot()
	var funds:=pressure.value
	expect(not set.activate(0,view,[],pressure,4,reject) and set.snapshot()==before and pressure.value==funds,"Failed effect batch is atomic")
	low.condition=EncounterCondition.event("HAND_WON")
	low.validity=EncounterCondition.compare(&"credits","ge",10)
	set=EncounterAbilitySet.new([low])
	expect(set.candidates(view,["HAND_WON"],[],5).is_empty(),"Live validity condition enforced")
	view.credits=10
	expect(set.candidates(view,[],[],5).is_empty() and set.candidates(view,["HAND_WON"],[],5)==[0],"Activation event scoped to current resolution")
	var config:RunCasinoConfig=load("res://resources/runs/casino_01.tres").copy_configuration()
	for dealer:RunDealerDefinition in config.dealers:
		dealer.encounter_definition.abilities=[high,permanent]
	var run:=RunFixtures.lobby()
	expect(run.start(config) and run.enter_table(),"Production supports multiple configured abilities")
	run.encounter.pressure.adjust(50,1)
	expect(run.encounter.activate_encounter_ability(&"high"),"Controller routes first ability ID")
	RunFixtures.acknowledge_encounter(run)
	expect(run.encounter.activate_encounter_ability(&"permanent"),"Controller routes second ability ID")
	var saved:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var loaded:=SaveCodec.decode(JSON.parse_string(JSON.stringify(saved)))
	expect(not loaded.has("error"),"Multiple abilities persist: "+str(loaded.get("error","OK")))
	if not loaded.has("error"):
		expect(loaded.run.encounter.abilities.snapshot()==run.encounter.abilities.snapshot(),"No activation replay during decode")
	var duplicate:=config.copy_configuration()
	duplicate.dealers[0].encounter_definition.abilities.append(high)
	expect(not duplicate.validation_errors().is_empty(),"Duplicate IDs rejected")
	print("ABILITY SET RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
