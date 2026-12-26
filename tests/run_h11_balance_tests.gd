extends SceneTree

var checks:int=0
var failures:int=0
func _initialize()->void:_run.call_deferred()
func expect(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)

func _run()->void:
	var report:Dictionary={"policy":"64 seeded decks per casino; hit below17; minimum required; accept offers; pay freedom when affordable; only critical organ; Collar advances 5s per settled hand (simulation)","casinos":[]}
	var aggressive:bool="--aggressive" in OS.get_cmdline_user_args()
	if aggressive:report.policy=String(report.policy).replace("minimum required","maximum legal outside fixed offers/steps")
	for tier:int in range(2,5):
		var config:=WorldCatalog.production().casino(StringName("casino_%02d"%tier))
		var rows:Array[Dictionary]=[]
		for seed_id:int in range(1,65):
			var run:=RunFixtures.start(config);var shuffle_id:=0
			run.engine.deck=Deck.new();run.engine.deck.shuffle(tier*100000+seed_id*1000)
			var counts:Array[int]=[0,0,0,0];var wins:Array[bool]=[false,false,false,false]
			for attempt:int in range(1500):
				RunFixtures.acknowledge_encounter(run)
				if run.phase==RunSession.Phase.DECISION:
					wins[run.dealer_index]=true
					if not run.entry_error(run.config,run.dealer_index+1,run.engine.balance).is_empty():
						expect(run.extract(),"Explicit extraction available when next entry lacks requirements");break
					expect(run.continue_run() and run.enter_table(),"Measured legal continuation");continue
				if run.phase!=RunSession.Phase.PLAYING:break
				if run.encounter.objective is PriceOfFreedomObjective and run.family_action_available(&"pay_exit"):
					expect(run.family_action(&"pay_exit"),"Explicit measured payment");continue
				if run.encounter.offer.status==EncounterOffer.Status.PRESENTED:
					expect(run.encounter.decide_offer(true),"Accept measured offer");RunFixtures.acknowledge_encounter(run)
				if run.organs.decisive_id!=&"":expect(run.organs.select([run.organs.decisive_id]),"Only critical eye is risked")
				var terms:=run.encounter.objective.wager_constraint(run.encounter.public_state())
				var amount:=int(terms.amount) if not terms.is_empty() else run.engine.minimum_bet()
				if aggressive and terms.is_empty():amount=run.engine.maximum_bet()
				if run.encounter.offer.status==EncounterOffer.Status.ACCEPTED and run.encounter.offer.definition.wager_units>0:amount=run.encounter.offer.definition.wager_units
				expect(run.engine.select_bet(amount),"Measured wager legal")
				if run.engine.deck.remaining()<BlackjackEngine.RESHUFFLE_THRESHOLD:
					shuffle_id+=1;run.engine.deck=Deck.new();run.engine.deck.shuffle(tier*100000+seed_id*1000+shuffle_id)
				if not run.begin_hand():expect(false,"No unexplained softlock");break
				counts[run.dealer_index]+=1
				for card:int in range(4):run.engine.deal_next_card()
				if run.risk.consider(run.engine):run.risk.decide(run.engine,false)
				while run.engine.state==BlackjackEngine.State.PLAYER_TURN and run.engine.player_hand.total()<17:run.engine.hit()
				RunFixtures.settle(run);run.encounter.observe();expect(run.after_collection(),"Measured hand collected")
				if run.clock()!=null:run.advance_clock(5000)
				if run.engine.round_number%10==0:
					var restored:=SaveCodec.decode(JSON.parse_string(JSON.stringify(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run))))
					expect(not restored.has("error"),"Measured state restores: "+str(restored.get("error","")))
			expect(run.phase in [RunSession.Phase.COMPLETED,RunSession.Phase.LOST,RunSession.Phase.EXTRACTED],"Measured run terminates within cap")
			if run.phase==RunSession.Phase.COMPLETED:wins[3]=true
			rows.append({"seed":seed_id,"hands":counts,"wins":wins,"phase":int(run.phase),"credits":run.profile.credits})
		var summary:Dictionary={"id":String(config.casino_id),"runs":rows,"dealers":[]}
		for dealer:int in range(4):
			var hands:Array[int]=[];var won:=0
			for row:Dictionary in rows:
				if row.hands[dealer]>0 or row.wins[dealer]:hands.append(row.hands[dealer])
				if row.wins[dealer]:won+=1
			hands.sort()
			summary.dealers.append({"id":String(config.dealers[dealer].dealer_id),"reached":hands.size(),"won":won,"min":hands.front() if not hands.is_empty() else 0,"median":hands[hands.size()/2] if not hands.is_empty() else 0,"max":hands.back() if not hands.is_empty() else 0})
		report.casinos.append(summary)
	FileAccess.open("res://.godot/h11-balance-aggressive.json" if aggressive else "res://.godot/h11-balance.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	print("H11 BALANCE RESULT: %d checks, %d failures"%[checks,failures]);quit(1 if failures else 0)
