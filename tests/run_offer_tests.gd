extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(message)
func start() -> RunSession:
	var config:RunCasinoConfig=load("res://tests/encounter_review.gd").development_config()
	var run:=RunFixtures.start(config)
	run.encounter.pressure.adjust(40,1)
	run.encounter.change_phase(&"stress")
	RunFixtures.acknowledge_encounter(run)
	return run
func data(run: RunSession) -> Dictionary: return SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
func roundtrip(run: RunSession) -> RunSession:
	var saved:=data(run)
	var loaded:=SaveCodec.decode(JSON.parse_string(JSON.stringify(saved)))
	expect(not loaded.has("error"),"Offer snapshot valid: " + str(loaded.get("error","OK")))
	if loaded.has("error"): return run
	expect(data(loaded.run)==saved,"Resume never pays/repeats/reserves again")
	return loaded.run
func _run() -> void:
	var run:=start()
	var e:=run.encounter
	expect(e.offer.status==EncounterOffer.Status.NONE,"Threshold and phase do not force offer")
	expect(e.present_offer() and not e.present_offer(),"Offer presented once")
	expect(not run.begin_hand() and not e.change_phase(&"observation") and not e.activate_encounter_ability(),"Pending decision blocks incompatible commands")
	run=roundtrip(run)
	e=run.encounter
	expect(e.decide_offer(false) and not e.decide_offer(true),"Reject once, no later acceptance")
	expect(e.offer.available==3 and e.offer.reserved==0 and run.can_play(),"Reject free; ordinary play resumes")
	expect(not e.present_offer(),"No reappearance after rejection")
	roundtrip(run)
	run=start()
	e=run.encounter
	e.present_offer()
	expect(e.decide_offer(true) and e.offer.available==2 and e.offer.reserved==1,"Acceptance reserves exactly once")
	expect(not e.decide_offer(true) and run.engine.state==BlackjackEngine.State.BETTING,"No automatic deal or double acceptance")
	expect(e.cancel_offer() and not e.cancel_offer() and e.offer.available==3,"Cancel before deal refunds once")
	expect(not e.present_offer(),"Cancel repetition policy")
	roundtrip(run)
	var poor:=EncounterOfferDefinition.new()
	poor.initial_tokens=0
	var offer:=EncounterOffer.new(poor)
	expect(not offer.present(&"stress",100),"Insufficient resource rejects presentation")
	for index:int in range(3):
		run=start()
		e=run.encounter
		e.present_offer()
		e.decide_offer(true)
		run=roundtrip(run)
		e=run.encounter
		var ranks:Array[int]=[]
		ranks.assign([[1,10,13,7],[10,1,7,13],[10,10,8,8]][index])
		RunFixtures.prime(run,ranks)
		var balance:=run.engine.balance
		var reserved:=run.engine.economy.reserve
		expect(run.begin_hand() and e.offer.status==EncounterOffer.Status.IN_HAND,"Decisive uses same funded blackjack hand")
		expect(not e.cancel_offer() and not e.offer.cancel(),"Cannot cancel once cards committed")
		run=roundtrip(run)
		e=run.encounter
		for i:int in range(4): run.engine.deal_next_card()
		RunFixtures.settle(run)
		var expected:int=[4,2,3][index]
		expect(e.offer.status==EncounterOffer.Status.RESOLVED and e.offer.available==expected and e.offer.reserved==0,"WIN/LOSE/PUSH declared DEV consequences")
		expect(run.engine.balance+run.engine.economy.reserve==balance+reserved and run.profile.credits==0,"Trial tokens cannot create permanent money")
		expect(run.profile.inventory.units().size()==1 and run.organs.last_organ==null,"No automatic organ wager")
		var sequence:=e.event_sequence
		expect(not e.offer.resolve(e.hand.hand_id,int(run.engine.outcome)) and not e.cancel_offer(),"Resolved offer immutable")
		e.observe()
		expect(sequence==e.event_sequence,"Duplicate settlement publishes nothing")
		run=roundtrip(run)
		run.after_collection()
		roundtrip(run)
		var bad:=data(run)
		bad.run.encounter.offer.available+=1
		expect(SaveCodec.decode(bad).has("error"),"Reject forged offer resource/reward")
	print("OFFER RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
