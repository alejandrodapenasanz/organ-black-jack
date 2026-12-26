extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _run() -> void:
	var config:=RunFixtures.fast_config()
	config.minimum_bet=10;config.maximum_bet=40;config.bet_step=2
	for reserve:int in [1,6,20,60,200]:
		var economy:=RunEconomy.new(config,reserve)
		var wager:=economy.normalize_bet(20,200)
		expect(economy.covers_hand(wager,200,1),"Legal wager covered including natural")
		expect(economy.covers_hand(wager,200,2),"Potential x2 covered before hand")
		for outcome:int in [1,2,3,4]:
			var returned:=economy.expected_return(outcome as BlackjackEngine.Outcome,wager,reserve,2)
			expect(returned-wager<=economy.maximum_profit(wager,2),"All outcomes bounded before commitment")
		var receipt:=economy.settle(1,BlackjackEngine.Outcome.BLACKJACK,wager)
		var after:=economy.reserve
		expect(economy.settle(1,BlackjackEngine.Outcome.BLACKJACK,wager)==receipt and economy.reserve==after,"Duplicate natural cannot pay twice")
		expect(economy.reserve>=0 and economy.reserve+int(receipt.returned)==reserve+wager,"Natural conserves funds")
	var run:=RunFixtures.start()
	RunFixtures.prime(run,[1,10,13,7]);run.engine.select_bet(run.engine.maximum_bet())
	expect(run.begin_hand(),"Bankruptcy starts a covered hand")
	for i:int in range(4):run.engine.deal_next_card()
	RunFixtures.settle(run)
	expect(run.engine.economy.reserve==0 and run.encounter.result==EncounterEvent.Result.VICTORY,"Exact zero wins before generic insolvency")
	expect(run.after_collection() and run.phase==RunSession.Phase.DECISION,"Real run continues after Bankruptcy")
	var saved:=SaveCodec.decode(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run))
	expect(not saved.has("error"),"Bankruptcy remains persistable")
	var e:=RunEconomy.new(config,20)
	expect(not e.covers_hand(22,100,2) and not e.covers_hand(20,19,1),"Cannot commit unfinanced wager")
	expect(e.maximum_profit(20,2)==20,"Approved reserve cap maintained")
	print("H9 BANKRUPTCY RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
