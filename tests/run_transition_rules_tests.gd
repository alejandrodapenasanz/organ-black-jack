extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void:_run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func edge(id:StringName,source:StringName,target:StringName,priority:int,condition:EncounterCondition) -> EncounterTransition:
	var rule:=EncounterTransition.new()
	rule.transition_id=id;rule.from_phase=source;rule.to_phase=target;rule.priority=priority;rule.condition=condition
	return rule
func _run() -> void:
	var phases:Array[EncounterPhase]=[]
	for id:StringName in [&"calm",&"stress",&"alternate"]:
		var phase:=EncounterPhase.new();phase.phase_id=id;phases.append(phase)
	var rules:Array[EncounterTransition]=[
		edge(&"requires_credit",&"calm",&"alternate",20,EncounterCondition.compare(&"credits","ge",10)),
		edge(&"enter",&"calm",&"stress",10,EncounterCondition.compare(&"pressure","ge",70)),
		edge(&"tie",&"calm",&"alternate",10,EncounterCondition.compare(&"pressure","ge",70)),
		edge(&"return",&"stress",&"calm",0,EncounterCondition.compare(&"pressure","le",40))]
	var pc:=PhaseController.new(phases,rules)
	expect(pc.active().phase_id==&"calm","Initial phase")
	expect(pc.resolve(1,{"pressure":80,"credits":0},[],[]) and pc.active().phase_id==&"stress","Invalid highest candidate skipped; stable tie order")
	expect(not pc.resolve(1,{"pressure":0,"credits":0},[],[]),"No chained return in same resolution")
	expect(not pc.resolve(2,{"pressure":60,"credits":0},[],[]),"No automatic reversal from pressure drop")
	expect(pc.resolve(3,{"pressure":40,"credits":0},[],[]) and pc.active().phase_id==&"calm","Explicit return with different threshold")
	expect(pc.resolve(4,{"pressure":80,"credits":10},[],[]) and pc.active().phase_id==&"alternate","Higher priority wins when valid")
	var copy:=PhaseController.new(phases,rules)
	expect(copy.restore(pc.snapshot(),4) and copy.snapshot()==pc.snapshot(),"Return/current/token snapshot")
	var event_rule:=edge(&"won",&"calm",&"stress",0,EncounterCondition.event("HAND_WON"))
	pc=PhaseController.new(phases,[event_rule])
	expect(not pc.resolve(1,{},[],[]),"No stale event")
	expect(pc.resolve(2,{},["HAND_WON"],[]) and not pc.resolve(2,{},["HAND_WON"],[]),"Point event and once token")
	pc=PhaseController.new([phases[0]])
	expect(not pc.resolve(1,{"pressure":100},["HAND_WON"],[]),"Single-phase encounter valid")
	var config:=EncounterDefinition.new()
	config.phases.clear()
	for i:int in range(20):
		var phase:=EncounterPhase.new();phase.phase_id=StringName("phase_%d" % i);config.phases.append(phase)
	expect(config.validation_errors().is_empty(),"No engine maximum of8 phases")
	print("TRANSITION RULES RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
