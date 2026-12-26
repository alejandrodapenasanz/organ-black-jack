extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void:_run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func rule(id:StringName,value:int,priority:int=0,repeatable:bool=false) -> PressureThreshold:
	var r:=PressureThreshold.new()
	r.effect_id=id;r.value=value;r.priority=priority;r.repeatable=repeatable
	return r
func _run() -> void:
	var condition:=EncounterCondition.new()
	condition.children.assign([EncounterCondition.compare(&"pressure","ge",30),EncounterCondition.compare(&"credits","ge",75)])
	expect(condition.valid() and condition.evaluate({"pressure":40,"credits":75},[]),"AND persistent fields")
	expect(not condition.evaluate({"pressure":40,"credits":74},[]),"AND rejects missing funds")
	condition.mode=EncounterCondition.Mode.ANY
	expect(condition.evaluate({"pressure":10,"credits":80},[]),"OR alternative")
	var event:=EncounterCondition.event("HAND_WON")
	expect(event.evaluate({},["HAND_WON"]) and not event.evaluate({},[]),"Ephemeral events must belong to current resolution")
	expect(EncounterCondition.restore(condition.snapshot()).evaluate({"pressure":30,"credits":0},[]),"Condition roundtrip")
	var rules:Array[PressureThreshold]=[rule(&"high",70),rule(&"low",30,1),rule(&"priority",30,2,true)]
	var q:=EncounterRuleQueue.new(rules)
	q.begin(1);q.changed(0,80)
	expect(q.pending.size()==3 and q.discovered.is_empty(),"Crossings queued, no premature discovery")
	var view:Dictionary={"pressure":80}
	var row:=q.next(view,[])
	expect(row.index==2 and q.commit(row) and not q.commit(row),"Priority at same threshold, execution unique")
	expect(q.discovered.is_empty() and q.presented(row.token) and q.discovered==[30],"Discovery only after actual presentation")
	row=q.next(view,[]);q.commit(row);q.presented(row.token)
	expect(row.index==1 and q.discovered==[30],"Shared threshold marker deduplicated")
	view.pressure=60
	q.changed(80,60)
	expect(q.next(view,[]).is_empty() and not q.state.high.consumed,"Cancelled high event not consumed")
	q.begin(2);q.changed(60,80);view.pressure=80
	row=q.next(view,[])
	expect(row.index==0 and q.commit(row),"Unconsumed high event can cross again")
	q.presented(row.token)
	q.begin(3);q.changed(80,0);q.changed(0,80)
	expect(q.pending.size()==1,"Only repeatable event rearms")
	row=q.next(view,[]);q.commit(row);q.presented(row.token)
	expect(q.state.priority.count==2,"Repeat effect executes once after recross")
	q.changed(80,0);q.changed(0,80)
	expect(q.pending.is_empty(),"Feedback cannot execute same effect indefinitely within resolution")
	var snapshot:=q.snapshot()
	var copy:=EncounterRuleQueue.new(rules)
	expect(copy.restore(JSON.parse_string(JSON.stringify(snapshot)),3) and copy.snapshot()==snapshot,"Queue state resumes without replay")
	var reversible:=rule(&"reversible",50,0,true)
	reversible.reversible=true
	reversible.exit_effects.assign([EncounterEffect.new()])
	var rq:=EncounterRuleQueue.new([reversible])
	rq.begin(1);rq.changed(0,60)
	row=rq.next({"pressure":60},[]);rq.commit(row)
	rq.begin(2);rq.changed(60,40)
	row=rq.next({"pressure":40},[])
	expect(not row.is_empty() and not row.upward and rq.commit(row) and not rq.state.reversible.active,"Reversible exit explicit and once")
	rq.finish()
	expect(rq.pending.is_empty() and rq.discovered.is_empty() and rq.next(view,[]).is_empty(),"Final cancels pending and clears discovery")
	var forged:=snapshot.duplicate(true)
	forged.discovered.append(99)
	expect(not copy.restore(forged,3),"Unknown discovery rejected")
	var cq:=EncounterRuleQueue.new([rule(&"candidate",10)])
	cq.begin(1);cq.changed(0,20)
	row=cq.next({"pressure":20},[])
	var forged_row:=row.duplicate();forged_row.token+=1
	expect(not cq.commit(forged_row) and not cq.state.candidate.consumed,"Only issued candidate may commit")
	var resumed:=EncounterRuleQueue.new([rule(&"candidate",10)])
	expect(resumed.restore(cq.snapshot(),1) and resumed.commit(row),"Issued but unapplied candidate resumes atomically")
	print("ENCOUNTER QUEUE RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
