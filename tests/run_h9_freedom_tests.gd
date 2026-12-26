extends SceneTree

var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func setup(price:int,credits:bool=false) -> RunSession:
	var config:=RunFixtures.fast_config()
	config.risk_probability=0
	for i:int in range(4):
		config.dealers[i].starting_chips=100+i*100
		var goal:=PriceOfFreedomObjective.new()
		goal.price=price
		goal.currency=PriceOfFreedomObjective.Currency.PERSISTENT_CREDITS if credits else PriceOfFreedomObjective.Currency.RUN_CHIPS
		config.dealers[i].encounter_definition.objective=goal
	var run:=RunFixtures.lobby()
	run.profile.credits=500
	expect(run.start(config) and run.enter_table(),"Price family enters existing run")
	return run
func saved(run:RunSession) -> Dictionary:
	var payload:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var result:=SaveCodec.decode(JSON.parse_string(JSON.stringify(payload)))
	expect(not result.has("error"),"Price save valid: "+str(result.get("error","")))
	return result
func hand(run:RunSession,ranks:Array[int]) -> void:
	RunFixtures.acknowledge_encounter(run);RunFixtures.prime(run,ranks)
	expect(run.begin_hand(),"Player may keep betting voluntarily")
	for i:int in range(4):run.engine.deal_next_card()
	RunFixtures.settle(run);run.after_collection();RunFixtures.acknowledge_encounter(run)
func _run() -> void:
	for price:int in [10,20,22]:
		var run:=setup(price)
		expect(run.encounter.result==EncounterEvent.Result.NONE,"Reaching price is not automatic victory")
		if price==22: hand(run,[10,10,10,7])
		expect(run.family_action_available(&"pay_exit"),"Exact or excess funds allow voluntary exit")
		var before:=run.engine.balance
		expect(run.family_action(&"pay_exit") and run.engine.balance==before-price,"Confirmed action debits exact price once")
		expect(not run.family_action(&"pay_exit") and run.engine.economy.family_payments.size()==1,"Duplicate payment rejected")
		expect(run.phase==RunSession.Phase.DECISION,"Win recorded after debit")
		var copy:=saved(run)
		if copy.has("run"): expect(not copy.run.family_action(&"pay_exit"),"Reopen cannot debit again")
		expect(run.extract(),"Existing extraction after paid victory")
		saved(run)
	var loss:=setup(20)
	hand(loss,[10,10,7,10])
	expect(not loss.family_action_available(&"pay_exit") and loss.encounter.result==EncounterEvent.Result.NONE,"Continuing can lose ability to pay")
	var before:=loss.engine.balance
	expect(not loss.family_action(&"pay_exit") and loss.engine.balance==before,"Insufficient funds leave balances unchanged")
	hand(loss,[12,12,8,8])
	expect(loss.encounter.objective.current_price==20,"PUSH does not alter price")
	saved(loss)
	var credits:=setup(400,true)
	expect(credits.family_action(&"pay_exit") and credits.profile.credits==100 and credits.engine.balance==20,"Configured credit payment 500 minus400, no chip conversion")
	saved(credits)
	var insolvent:=setup(400,true)
	expect(insolvent.engine.select_bet(20),"Commit all chips deliberately")
	hand(insolvent,[10,1,7,13])
	expect(insolvent.engine.balance==0 and insolvent.phase==RunSession.Phase.PLAYING,"Credit exit prevents false defeat when unable to bet")
	saved(insolvent)
	expect(insolvent.family_action(&"pay_exit") and insolvent.profile.credits==100,"Insolvent player can pay configured credit exit")
	saved(insolvent)
	var continued:=setup(10)
	expect(continued.family_action(&"pay_exit") and continued.continue_run() and continued.enter_table(),"Paid encounter continues without gifting unclaimed rival funds")
	saved(continued)
	var change:=setup(30)
	var modifier:=EncounterEffect.new();modifier.kind=EncounterEffect.Kind.OBJECTIVE_MODIFIER;modifier.target=&"price";modifier.amount=-10;modifier.message="PRECIO REDUCIDO"
	expect(change.encounter._apply_effects([modifier]),"Announced H8 price modifier")
	RunFixtures.acknowledge_encounter(change)
	expect(change.family_action(&"pay_exit"),"Modified price is payable")
	saved(change)
	expect(not change.encounter._apply_effects([modifier]),"Confirmed payment cannot be modified")
	var raw:=PriceOfFreedomObjective.new()
	expect(not raw.configuration_errors().is_empty(),"Missing price and currency rejected")
	var bad:=SaveCodec.encode(credits.profile,credits.engine,credits.organs,OrganAbilitySystem.new(),credits)
	bad.run.economy.family_payments.append(bad.run.economy.family_payments[0].duplicate(true))
	expect(SaveCodec.decode(bad).has("error"),"Duplicate economic receipt rejected")
	print("H9 FREEDOM RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
