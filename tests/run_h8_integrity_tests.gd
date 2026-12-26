extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func data(run:RunSession) -> Dictionary:
	return SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
func legacy(snapshot:Dictionary,version:int) -> Dictionary:
	var old:=snapshot.duplicate(true)
	old.version=version
	for key:String in ["abilities","offers","effects","queue","resolution_open","point_facts","hand_modifier","notice_cursor","notice_thresholds"]: old.run.encounter.erase(key)
	old.run.erase("retired_reserves")
	for key:String in ["streak","last_hand","last_delta","last_requested","hand_before"]: old.run.encounter.pressure.erase(key)
	for key:String in ["last_resolution","last_transition"]: old.run.encounter.phases.erase(key)
	return old
func _run() -> void:
	var run:=RunFixtures.start()
	var original:=data(run)
	expect(original.version==8 and not original.run.config.has("content_id"),"Legacy encounters retain complete v8 schema without H10 content")
	for key:String in ["queue","effects","abilities","offers","resolution_open","point_facts","hand_modifier","notice_cursor","notice_thresholds"]:
		var bad:=original.duplicate(true);bad.run.encounter.erase(key)
		expect(SaveCodec.decode(bad).has("error"),"Required v7 field: "+key)
	var bad:=original.duplicate(true);bad.run.encounter.pressure.last_requested=10;bad.run.encounter.pressure.last_delta=0
	expect(SaveCodec.decode(bad).has("error"),"Forged pressure delta rejected")
	RunFixtures.prime(run,[10,10,8,8]);run.begin_hand()
	for i:int in range(4): run.engine.deal_next_card()
	original=data(run)
	bad=original.duplicate(true);bad.run.encounter.resolution_open=false
	expect(SaveCodec.decode(bad).has("error"),"Active hand must preserve resolution")
	for version:int in [5,6]:
		var old:=legacy(original,version)
		var loaded:=SaveCodec.decode(JSON.parse_string(JSON.stringify(old)))
		expect(not loaded.has("error"),"Legacy active migration v%d: %s" % [version,str(loaded.get("error","OK"))])
		if loaded.has("error"): continue
		var migrated:RunSession=loaded.run
		var balance:=migrated.engine.balance
		var cards:=migrated.engine.deck._cursor
		expect(balance==run.engine.balance and cards==run.engine.deck._cursor,"Migration never pays or draws")
		RunFixtures.settle(migrated)
		expect(migrated.encounter.pressure.last_hand==migrated.engine.round_number,"Current legacy hand still receives approved pressure exactly once")
		migrated.after_collection()
		expect(migrated.can_play() and migrated.engine.balance==run.engine.balance+run.engine.committed_bet,"Migrated PUSH can continue without duplicate payment")
		expect(not SaveCodec.decode(data(migrated)).has("error"),"Migrated state emits complete v7")
	# Reversible effects use live state; discovery is independent of execution.
	var settings:RunCasinoConfig=load("res://resources/runs/casino_01.tres").copy_configuration()
	settings.risk_probability=0
	var rule:=PressureThreshold.new();rule.effect_id=&"reversible";rule.value=10;rule.repeatable=true;rule.reversible=true
	var on:=EncounterEffect.new();on.kind=EncounterEffect.Kind.SET_FLAG;on.target=&"tense";on.amount=1
	var off:=on.duplicate(true) as EncounterEffect;off.amount=0
	rule.effects=[on];rule.exit_effects=[off]
	settings.dealers[0].encounter_definition.pressure.rules=[rule]
	run=RunFixtures.start(settings)
	RunFixtures.prime(run,[10,10,10,7]);run.begin_hand()
	for i:int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run);run.after_collection()
	expect(run.encounter.effects.flags.get("tense",false) and run.encounter.queue.discovered.is_empty(),"Effect applied but undiscovered until shown")
	original=data(run)
	var loaded:=SaveCodec.decode(JSON.parse_string(JSON.stringify(original)))
	expect(not loaded.has("error"),"Unshown notice survives save")
	if not loaded.has("error"): run=loaded.run
	RunFixtures.acknowledge_encounter(run)
	expect(run.encounter.queue.discovered==[10] and run.can_play(),"Acknowledge resumes play and discovers once")
	original=data(run)
	bad=original.duplicate(true);bad.run.encounter.notice_cursor=0
	expect(SaveCodec.decode(bad).has("error"),"Forged discovery before presentation rejected")
	RunFixtures.prime(run,[12,1,7,13]);run.begin_hand()
	for i:int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run);run.after_collection()
	expect(not run.encounter.effects.flags.get("tense",true) and run.encounter.pressure.value==0,"Pressure drop reverses declared continuous effect")
	RunFixtures.acknowledge_encounter(run)
	expect(run.encounter.queue.discovered==[10],"Known mark remains after reversal")
	# Invalid offered conditions cancel without spending or consuming acceptance.
	var definition:=EncounterOfferDefinition.new();definition.currency=EncounterOfferDefinition.Currency.CREDITS
	definition.validity=EncounterCondition.compare(&"credits","ge",5);definition.stake=5
	var offer:=EncounterOffer.new(definition);offer.profile=PlayerProfile.create_initial();offer.profile.credits=10
	expect(offer.present(&"stress",50,{"credits":10,"round":0}),"Offer eligible when shown")
	offer.profile.credits=2
	expect(offer.decide(true,&"stress",50,{"credits":2}) and offer.status==EncounterOffer.Status.CANCELLED and offer.acceptances==0 and offer.profile.credits==2,"Invalid decision cancels without cost or consumption")
	offer.profile.credits=10
	expect(offer.present(&"stress",50,{"credits":10,"round":1}),"Cancelled invalid offer can be evaluated later")
	definition.expiry_hands=1
	offer=EncounterOffer.new(definition);offer.profile=PlayerProfile.create_initial();offer.profile.credits=10
	offer.present(&"stress",50,{"credits":10,"round":3})
	expect(offer.decide(true,&"stress",50,{"credits":10,"round":4}) and offer.status==EncounterOffer.Status.CANCELLED,"Expiry revalidated at decision")
	settings=(load("res://resources/runs/casino_01.tres") as RunCasinoConfig).copy_configuration()
	var fixed:=EncounterOfferDefinition.new();fixed.offer_id=&"fixed";fixed.phase_id=&"standard";fixed.required_pressure=0
	fixed.currency=EncounterOfferDefinition.Currency.NONE;fixed.stake=0;fixed.win_bonus=0;fixed.wager_units=20
	settings.dealers[0].encounter_definition.offers=[fixed]
	run=RunFixtures.start(settings)
	expect(run.encounter.present_offer(&"fixed") and run.encounter.decide_offer(true),"Declared fixed wager accepted explicitly")
	run.engine.selected_bet=40
	expect(not run.begin_hand() and run.engine.round_number==0,"Fixed wager cannot be changed before commitment")
	run.engine.selected_bet=20
	expect(run.begin_hand() and run.engine.committed_bet==20 and not run.begin_hand(),"Single funded fixed wager uses ordinary engine")
	expect(not SaveCodec.decode(data(run)).has("error"),"Fixed wager hand persists")
	var temporary:=EncounterAbilityDefinition.new();temporary.ability_id=&"temporary";temporary.phase_id=&"standard"
	temporary.pressure_cost=0;temporary.duration_hands=1;temporary.cooldown_hands=0
	temporary.effects=[on];temporary.exit_effects=[off]
	settings=(load("res://resources/runs/casino_01.tres") as RunCasinoConfig).copy_configuration()
	settings.dealers[0].encounter_definition.abilities=[temporary]
	run=RunFixtures.start(settings)
	expect(run.encounter.activate_encounter_ability(&"temporary") and run.encounter.effects.flags.get("tense",false),"Temporary rule installed through common effect adapter")
	RunFixtures.acknowledge_encounter(run)
	RunFixtures.prime(run,[10,10,8,8]);run.begin_hand()
	for i:int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run);run.after_collection()
	expect(not run.encounter.effects.flags.get("tense",true) and run.encounter.abilities.find(&"temporary").remaining==0,"Expiry removes temporary rule exactly once")
	var invalid:=settings.copy_configuration()
	invalid.dealers[0].encounter_definition.abilities[0].exit_effects=[]
	expect(not invalid.validation_errors().is_empty(),"Temporary lasting effect requires explicit cleanup")
	var old_offer:=EncounterOffer.new(EncounterOfferDefinition.new())
	expect(old_offer.restore({"status":6,"available":3,"reserved":0,"hand":0,"outcome":0},0) and not old_offer.present(&"stress",100),"Legacy closed offer cannot reopen during migration")
	print("H8 INTEGRITY RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
