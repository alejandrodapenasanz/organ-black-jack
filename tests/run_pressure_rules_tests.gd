extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(message)
func _run() -> void:
	var p:=PressureSystem.new(PressureProfile.new())
	var outcomes:Array[int]=[BlackjackEngine.Outcome.PLAYER_WIN,BlackjackEngine.Outcome.PLAYER_WIN,BlackjackEngine.Outcome.PUSH,BlackjackEngine.Outcome.PLAYER_WIN,BlackjackEngine.Outcome.BLACKJACK,BlackjackEngine.Outcome.DEALER_WIN]
	var values:Array[int]=[10,25,25,45,75,65]
	var streaks:Array[int]=[1,2,2,3,4,0]
	for i:int in range(outcomes.size()):
		expect(p.settle(i+1,outcomes[i]),"Confirmed hand accepted")
		expect(p.value==values[i] and p.streak==streaks[i],"D-067 formula and streak "+str(i))
		var saved:=p.snapshot()
		expect(not p.settle(i+1,outcomes[i]) and p.snapshot()==saved,"Duplicate hand is inert")
		var copy:=PressureSystem.new(PressureProfile.new())
		expect(copy.restore(saved,0,i+1) and copy.snapshot()==saved,"Streak and delta roundtrip")
	p=PressureSystem.new(PressureProfile.new())
	expect(p.settle(1,BlackjackEngine.Outcome.BLACKJACK) and p.value==20,"Natural winner only20")
	p.receive(EncounterEvent.new(&"test",1,1,EncounterEvent.Kind.HAND_WON))
	p.receive(EncounterEvent.new(&"test",2,1,EncounterEvent.Kind.BLACKJACK_NATURAL))
	p.receive(EncounterEvent.new(&"test",3,1,EncounterEvent.Kind.ORGAN_WAGERED))
	expect(p.value==20 and p.streak==1,"No duplicate natural, wager or organ source")
	p.settle(2,BlackjackEngine.Outcome.PUSH)
	p.settle(3,BlackjackEngine.Outcome.BLACKJACK)
	expect(p.value==45 and p.streak==2,"PUSH preserves natural streak")
	p.adjust(100,1)
	p.settle(4,BlackjackEngine.Outcome.PLAYER_WIN)
	expect(p.value==100 and p.last_delta==0 and p.last_requested==20,"Clamp without hidden accumulation")
	p.settle(5,BlackjackEngine.Outcome.DEALER_WIN)
	expect(p.value==90 and p.streak==0,"Loss after cap is90")
	for id:int in range(6,18): p.settle(id,BlackjackEngine.Outcome.DEALER_WIN)
	expect(p.value==0 and p.last_delta==0,"Losses never negative")
	var config:=RunFixtures.fast_config()
	for i:int in range(config.dealers.size()): config.dealers[i].starting_chips=100+i*20
	var run:=RunFixtures.start(config)
	expect(run.encounter!=null,"Valid funded fixture")
	if run.encounter==null:
		quit(1)
		return
	run.organs.select([run.profile.equipment.unit_at(&"eye").instance_id])
	RunFixtures.prime(run,[10,1,7,13])
	run.begin_hand()
	for i:int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run)
	expect(run.encounter.pressure.value==0 and run.encounter.pressure.last_requested==-10,"Dealer natural plus organ loss reduces once")
	var snapshot:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	expect(snapshot.version==8,"Extended legacy encounter retains v8; H10 alone requires v9")
	var loaded:=SaveCodec.decode(JSON.parse_string(JSON.stringify(snapshot)))
	expect(not loaded.has("error"),"Production pressure restore: "+str(loaded.get("error","OK")))
	if not loaded.has("error"):
		var sequence:int=loaded.run.encounter.event_sequence
		loaded.run.encounter.observe()
		expect(loaded.run.encounter.event_sequence==sequence,"Resume cannot recompute pressure")
	# Actual v5 shape: no formula, disabled normal pressure and no streak history.
	var old:=snapshot.duplicate(true)
	old.version=5
	for dealer:Dictionary in old.run.config.dealers:
		dealer.encounter.pressure.erase("formula")
		dealer.encounter.pressure.enabled=false
	for key:String in ["streak","last_hand","last_delta","last_requested","hand_before"]: old.run.encounter.pressure.erase(key)
	loaded=SaveCodec.decode(old)
	expect(not loaded.has("error"),"v5 preserved across formula migration")
	if not loaded.has("error"): expect(loaded.engine.balance==run.engine.balance and loaded.profile.inventory.units().is_empty() and loaded.run.encounter.pressure.streak==0,"Migration does not refund or restore organs")
	print("PRESSURE RULES RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
