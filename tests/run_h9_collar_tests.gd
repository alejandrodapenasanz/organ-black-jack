extends SceneTree
var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok: failures+=1;push_error(label)

func config() -> RunCasinoConfig:
	var settings:=RunFixtures.fast_config();settings.risk_probability=0
	for dealer:RunDealerDefinition in settings.dealers:
		var goal:=CollarObjective.new();goal.duration_ms=60000;goal.decision_limit_ms=5000;goal.between_hands_ms=2000
		goal.sudden_wager_units=4;goal.automatic_bet_policy=&"previous_or_minimum";goal.initial_balance_policy=&"match_player_run_balance"
		dealer.encounter_definition.objective=goal
	return settings

func setup() -> RunSession:
	var run:=RunFixtures.lobby();run.profile.credits=111
	expect(run.start(config()) and run.enter_table(),"Collar valid config enters")
	expect(run.engine.balance==20 and run.engine.economy.reserve==20 and run.profile.credits==111,"Equal encounter balances without changing permanent credits")
	return run

func saved(run:RunSession) -> Dictionary:
	var raw:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var copy:=SaveCodec.decode(JSON.parse_string(JSON.stringify(raw)))
	expect(not copy.has("error"),"Collar snapshot: "+str(copy.get("error","")))
	return copy

func deal(run:RunSession,ranks:Array[int],organ:bool=false) -> void:
	RunFixtures.acknowledge_encounter(run);RunFixtures.prime(run,ranks)
	if organ:run.organs.select([run.profile.inventory.units()[0].instance_id])
	expect(run.begin_hand(),"Timed hand begins once")
	for i:int in range(4):run.engine.deal_next_card()
	run.clock().sync(run.encounter.public_state())

func collect(run:RunSession) -> void:
	RunFixtures.settle(run);expect(run.after_collection(),"Timed hand collects once");RunFixtures.acknowledge_encounter(run)

func _run() -> void:
	var run:=setup()
	expect(run.advance_clock(90000).is_empty() and run.clock().remaining_ms==60000,"Clock waits for first commitment")
	saved(run)
	deal(run,[10,10,6,8,2])
	expect(run.advance_clock(4999).is_empty() and run.clock().decision_ms==1,"Five-second legal decision budget")
	expect(run.advance_clock(1).has("stand") and run.engine.state==BlackjackEngine.State.DEALER_TURN,"Deadline stands immediately once")
	expect(not run.engine.hit() and not run.engine.stand() and not run.advance_clock(0).has("stand"),"Late HIT/STAND cannot duplicate timeout action")
	collect(run);saved(run)
	expect(run.advance_clock(1999).is_empty(),"Next hand waits two seconds")
	expect(run.advance_clock(1).has("deal"),"Autodeal request after approved wait")
	var pause:=setup();deal(pause,[10,10,6,8])
	pause.advance_clock(1000);pause.clock().paused=true
	expect(pause.advance_clock(90000).is_empty() and pause.clock().remaining_ms==59000 and pause.clock().decision_ms==4000,"Real pause freezes both clocks")
	saved(pause);pause.clock().paused=false
	expect(pause.advance_clock(4000).has("stand"),"Resume keeps exact remaining decision budget")
	var reset:=setup();deal(reset,[10,10,3,8,2])
	reset.advance_clock(4000);reset.engine.hit();reset.clock().sync(reset.encounter.public_state())
	expect(reset.clock().decision_ms==5000 and reset.clock().remaining_ms==56000,"New HIT decision resets only local timer")
	saved(reset)
	var tie:=setup();deal(tie,[10,10,6,8],true)
	var rng:=tie.organs._random.state;var cursor:=tie.engine.deck._cursor
	expect(tie.advance_clock(60000).has("timeout"),"Real deadline cancels unresolved hand")
	expect(tie.engine.balance==20 and tie.engine.economy.reserve==20 and tie.clock().mode==CollarObjective.ClockMode.SUDDEN_DEATH,"Equal refunded balances enter sudden death")
	expect(tie.organs.push_draws==0 and tie.organs._random.state==rng and tie.profile.inventory.units()[0].state==OrganInstance.State.AVAILABLE,"Timeout returns organ without lottery")
	expect(tie.engine.deck._cursor==cursor and tie.engine.selected_bet==4,"Sudden fixed funded wager and no deck rewind")
	saved(tie)
	deal(tie,[12,12,8,8]);collect(tie)
	expect(tie.clock().mode==CollarObjective.ClockMode.SUDDEN_DEATH and tie.phase==RunSession.Phase.PLAYING,"Sudden PUSH repeats without main clock")
	expect(tie.advance_clock(90000).has("deal") and tie.clock().remaining_ms==0,"Sudden death has no main deadline")
	deal(tie,[1,9,13,7]);collect(tie)
	expect(tie.phase==RunSession.Phase.DECISION,"Sudden decisive WIN finishes")
	saved(tie)
	expect(tie.continue_run() and tie.enter_table() and tie.engine.economy.reserve==tie.engine.balance,"Later Collar matches carried run funds")
	saved(tie)
	for win:bool in [true,false]:
		var finish_time:=setup()
		var ranks:Array[int]=[];ranks.assign([10,10,10,7] if win else [10,10,7,10])
		deal(finish_time,ranks);collect(finish_time)
		finish_time.advance_clock(60000)
		expect(finish_time.phase==(RunSession.Phase.DECISION if win else RunSession.Phase.LOST),"Deadline compares confirmed funds")
		saved(finish_time)
	var natural:=setup();deal(natural,[1,9,13,7],true)
	natural.advance_clock(60000)
	expect(natural.phase==RunSession.Phase.DECISION and natural.engine.balance==23 and natural.organs.last_result==OrganWagerSystem.Result.WIN_COOLDOWN,"Already determined natural counts on timeout, no cancellation")
	saved(natural)
	var abandon:=setup();deal(abandon,[10,10,7,8],true)
	abandon.clock().paused=true
	var copy:=saved(abandon)
	if copy.has("run"):
		var reopened:RunSession=copy.run
		expect(reopened.abandon_reopened_collar() and reopened.phase==RunSession.Phase.LOST,"Reopen during paused active duel is defeat")
		expect(reopened.engine.balance==20 and reopened.profile.credits==111 and reopened.profile.inventory.units().size()==1,"Abandonment refunds unresolved commitments without extraction")
		expect(not reopened.abandon_reopened_collar(),"Abandonment cannot apply twice")
		saved(reopened)
	var initial:=setup()
	expect(not initial.abandon_reopened_collar(),"Closing before first deal is not abandonment")
	var lost_organ:=setup();deal(lost_organ,[10,10,7,10],true);RunFixtures.settle(lost_organ)
	expect(lost_organ.abandon_reopened_collar() and lost_organ.lost_organs.size()==1 and lost_organ.engine.balance==18,"Abandonment preserves a confirmed organ/chip loss")
	saved(lost_organ)
	var impossible:=config();impossible.dealers[0].encounter_definition.objective.sudden_wager_units=22
	expect(not RunFixtures.lobby().start(impossible),"Unfunded sudden death rejected before start")
	var bad:=config();bad.dealers[0].encounter_definition.objective.duration_ms=0
	expect(not bad.validation_errors().is_empty(),"Missing timer rejected")
	print("H9 COLLAR RESULT: %d checks, %d failures"%[checks,failures])
	quit(0 if failures==0 else 1)
