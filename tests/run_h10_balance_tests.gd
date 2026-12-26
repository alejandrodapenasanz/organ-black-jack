extends SceneTree

# Measurement only: actual shuffled 52-card decks, never chosen outcomes.
# A repeatable conservative player hits below 17, stakes the minimum required,
# accepts encounter offers, declines risk x2 and only risks the decisive eye.
var checks:int=0
var failures:int=0
var measurements:Array[Dictionary]=[]
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func checkpoint(run:RunSession) -> void:
	var data:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var restored:=SaveCodec.decode(JSON.parse_string(JSON.stringify(data)))
	expect(not restored.has("error"),"Measured run resumes: "+str(restored.get("error","")))
func _run() -> void:
	for seed_id:int in range(1,65):
		var run:=RunFixtures.start(load("res://resources/casino_01/casino_01.tres"))
		var shuffle_id:=0
		run.engine.deck=Deck.new();run.engine.deck.shuffle(seed_id*1000)
		var counts:Array[int]=[0,0,0,0]
		var wins:Array[bool]=[false,false,false,false]
		for attempt:int in range(2000):
			RunFixtures.acknowledge_encounter(run)
			if run.phase==RunSession.Phase.DECISION:
				wins[run.dealer_index]=true;checkpoint(run)
				expect(run.continue_run() and run.enter_table(),"Legal measured continuation")
				continue
			if run.phase!=RunSession.Phase.PLAYING:break
			if run.encounter.offer.status==EncounterOffer.Status.PRESENTED:
				expect(run.encounter.decide_offer(true),"Voluntary measured offer")
				RunFixtures.acknowledge_encounter(run)
			if run.organs.decisive_id!=&"":expect(run.organs.select([run.organs.decisive_id]),"Measured critical wager")
			var terms:=run.encounter.objective.wager_constraint(run.encounter.public_state())
			var amount:=int(terms.amount) if not terms.is_empty() else run.engine.minimum_bet()
			if run.encounter.offer.status==EncounterOffer.Status.ACCEPTED and run.encounter.offer.definition.wager_units>0:amount=run.encounter.offer.definition.wager_units
			expect(run.engine.select_bet(amount),"Measured legal wager")
			if run.engine.deck.remaining()<BlackjackEngine.RESHUFFLE_THRESHOLD:
				shuffle_id+=1;run.engine.deck=Deck.new();run.engine.deck.shuffle(seed_id*1000+shuffle_id)
			if not run.begin_hand():expect(false,"No unannounced softlock in measured run");break
			counts[run.dealer_index]+=1
			for card:int in range(4):run.engine.deal_next_card()
			if run.risk.consider(run.engine):run.risk.decide(run.engine,false)
			while run.engine.state==BlackjackEngine.State.PLAYER_TURN and run.engine.player_hand.total()<17:run.engine.hit()
			RunFixtures.settle(run);run.encounter.observe()
			if run.encounter.result!=EncounterEvent.Result.NONE:checkpoint(run)
			expect(run.after_collection(),"Measured confirmed hand collected")
			if run.engine.round_number%10==0:checkpoint(run)
		expect(run.phase in [RunSession.Phase.COMPLETED,RunSession.Phase.LOST],"Measured run terminates within safety cap")
		if run.phase==RunSession.Phase.COMPLETED:wins[3]=true
		checkpoint(run)
		measurements.append({"seed":seed_id,"hands":counts,"wins":wins,"phase":int(run.phase),"credits":run.profile.credits})
	var report:Dictionary={"policy":"hit below 17; minimum required bet; accept encounter offers; decline risk; no ordinary organ wager","seeds":64,"runs":measurements,"dealers":[]}
	for dealer:int in range(4):
		var hands:Array[int]=[];var won:int=0
		for row:Dictionary in measurements:
			if row.hands[dealer]>0:hands.append(row.hands[dealer])
			if row.wins[dealer]:won+=1
		hands.sort()
		expect(not hands.is_empty() and won>0,"Measured actual path can defeat rival%d"%(dealer+1))
		report.dealers.append({"reached":hands.size(),"won":won,"min":hands.front(),"median":hands[hands.size()/2],"max":hands.back()})
	FileAccess.open("res://.godot/h10-balance.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	print("H10 BALANCE: %d checks, %d failures"%[checks,failures]);quit(1 if failures else 0)
