extends SceneTree

var checks: int = 0
var failures: int = 0
var crossed: Array[int] = []
func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _run() -> void:
	var config: RunCasinoConfig = load("res://tests/encounter_review.gd").development_config()
	expect(config.validation_errors().is_empty(),"DEV profile valid")
	var profile := config.dealers[0].encounter_definition.pressure
	var p := PressureSystem.new(profile)
	p.threshold_crossed.connect(func(n: int) -> void: crossed.append(n))
	expect(p.value==0 and not p.consume(1,1),"Starts at minimum; cannot overconsume")
	expect(p.adjust(40,1) and p.value==40 and crossed==[30],"Increase and threshold")
	expect(not p.adjust(40,1) and p.value==40,"Command token not replayed")
	expect(p.consume(10,2) and p.value==30,"Consumes exact amount")
	expect(not p.consume(31,3) and p.value==30 and p.last_command==2,"Rejected consumption atomic")
	expect(p.adjust(200,3) and p.value==100 and crossed==[30,70],"Upper clamp and second threshold")
	expect(p.adjust(-200,4) and p.value==0,"Lower clamp")
	expect(p.adjust(100,5) and crossed==[30,70],"Oscillation cannot repeat thresholds")
	var restored := PressureSystem.new(profile)
	expect(restored.restore(p.snapshot(),0) and restored.snapshot()==p.snapshot(),"Silent pressure restoration")
	var invalid := p.snapshot()
	invalid.fired.append(70)
	expect(not restored.restore(invalid,0),"Duplicate threshold snapshot rejected")
	profile.event_deltas = {str(int(EncounterEvent.Kind.HAND_WON)):12}
	expect(not profile.validation_errors().is_empty(),"D-067 rejects obsolete arbitrary result formulas")
	profile.event_deltas.clear()
	p = PressureSystem.new(profile)
	var event := EncounterEvent.new(&"test",1,1,EncounterEvent.Kind.HAND_RESOLVED,{"outcome":int(BlackjackEngine.Outcome.PLAYER_WIN)})
	p.receive(event)
	p.receive(event)
	expect(p.value==10,"Approved normal victory applied once")
	expect(PressureSystem.new(PressureProfile.new()).adjust(20,1),"Pressure enabled by default")
	var run := RunFixtures.lobby()
	expect(run.start(config) and run.enter_table(),"DEV encounter starts")
	var e := run.encounter
	var balance := run.engine.balance
	var deck := run.engine.deck.remaining()
	expect(e.pressure.adjust(80,1),"Encounter pressure command")
	expect(run.engine.balance==balance and run.engine.deck.remaining()==deck and run.profile.credits==0,"Pressure does not touch economy or deck")
	var saved := SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var loaded := SaveCodec.decode(JSON.parse_string(JSON.stringify(saved)))
	expect(not loaded.has("error"),"Pressure run restore: " + str(loaded.get("error","OK")))
	if not loaded.has("error"):
		expect(SaveCodec.encode(loaded.profile,loaded.engine,loaded.organs,loaded.ability,loaded.run)==saved,"Restoration preserves profile/events/thresholds")
	RunFixtures.prime(run,[1,10,13,7])
	run.engine.select_bet(run.engine.maximum_bet())
	run.begin_hand()
	for i: int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run)
	run.after_collection()
	expect(run.continue_run() and run.encounter.pressure.value==0 and run.encounter.pressure.fired.is_empty(),"Next rival resets pressure independently")
	profile.thresholds.assign([70,30])
	expect(not profile.validation_errors().is_empty(),"Unordered thresholds invalid")
	print("PRESSURE RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
