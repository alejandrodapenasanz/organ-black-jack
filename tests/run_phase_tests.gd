extends SceneTree

var checks: int=0
var failures: int=0
var received: Array[int]=[]
func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func save(run: RunSession) -> Dictionary:
	return SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
func roundtrip(run: RunSession) -> void:
	var data := save(run)
	var restored := SaveCodec.decode(JSON.parse_string(JSON.stringify(data)))
	expect(not restored.has("error"),"Phase restore valid: " + str(restored.get("error","OK")))
	if not restored.has("error"): expect(save(restored.run)==data,"Phase/ability resume silent")
func push_hand(run: RunSession) -> void:
	RunFixtures.acknowledge_encounter(run)
	RunFixtures.prime(run,[10,10,8,8])
	expect(run.begin_hand(),"Shared blackjack hand begins")
	for i: int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run)
	run.after_collection()
func _run() -> void:
	var config: RunCasinoConfig=load("res://tests/encounter_review.gd").development_config()
	var run:=RunFixtures.lobby()
	expect(run.start(config) and run.enter_table(),"Two-phase DEV starts")
	var e:=run.encounter
	e.event_confirmed.connect(func(event: EncounterEvent) -> void: received.append(event.sequence))
	expect(e.phases.active().phase_id==&"observation","Initial phase")
	expect(not e.change_phase(&"unknown") and not e.change_phase(&"stress"),"Unknown/insufficient-pressure transition rejected")
	expect(not e.activate_encounter_ability(),"Ability forbidden in wrong phase")
	e.pressure.adjust(40,1)
	expect(e.change_phase(&"stress") and e.phases.visited.size()==2,"Valid transition")
	RunFixtures.acknowledge_encounter(run)
	expect(not e.change_phase(&"observation") and not e.change_phase(&"stress"),"No cycle or reentry")
	var funds:=run.engine.balance
	var cards:=run.engine.deck.remaining()
	expect(e.activate_encounter_ability() and e.pressure.value==30,"Activation consumes declared pressure")
	expect(not e.activate_encounter_ability() and e.encounter_ability.activations==1,"No duplicate activation/cost")
	expect(run.engine.balance==funds and run.engine.deck.remaining()==cards,"DEV effect does not touch economy/cards")
	roundtrip(run)
	push_hand(run)
	expect(e.encounter_ability.remaining==1,"One completed hand decrements duration")
	e.observe()
	expect(e.encounter_ability.remaining==1,"Repeated observe cannot tick duration")
	push_hand(run)
	expect(e.encounter_ability.remaining==0 and e.encounter_ability.cooldown==1,"Expires and cooldown begins")
	expect(not e.activate_encounter_ability(),"Cooldown blocks activation")
	roundtrip(run)
	push_hand(run)
	expect(e.encounter_ability.cooldown==0 and e.activate_encounter_ability(),"One full hand clears cooldown")
	RunFixtures.acknowledge_encounter(run)
	expect(e.encounter_ability.deactivate(&"manual") and not e.encounter_ability.deactivate(&"manual"),"Deactivation once")
	for i: int in range(received.size()): expect(received[i]==i+1,"Nested facts emit in sequence order")
	var corrupted:=save(run)
	corrupted.run.encounter.phases.visited=["observation","stress","stress"]
	expect(SaveCodec.decode(corrupted).has("error"),"Cycle in saved phase rejected")
	var bad:=config.copy_configuration()
	bad.dealers[0].encounter_definition.phases[1].next_id=&"observation"
	expect(bad.validation_errors().is_empty(),"D-067 allows explicitly configured return edges")
	expect(config.validation_errors().is_empty(),"Definition copy does not mutate source")
	e.encounter_ability.cooldown=0
	e.activate_encounter_ability()
	e.result=EncounterEvent.Result.VICTORY
	expect(e.finish() and e.encounter_ability.remaining==0,"Terminal clears visual ability")
	expect(not e.activate_encounter_ability() and not e.change_phase(&"stress"),"Terminal blocks phase/ability")
	print("PHASE RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
