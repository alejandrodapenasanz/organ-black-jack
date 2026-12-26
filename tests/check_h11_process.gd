extends "res://tests/check_h10_process.gd"

const WORLD_PATH:="res://.godot/h11-process/profile.json"

func save(run:RunSession)->void:
	expect(SaveStore.new(WORLD_PATH).write(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)).is_empty(),"Atomic world checkpoint")

func settle(run:RunSession)->void:
	while run.engine.state==BlackjackEngine.State.DEALING:run.engine.deal_next_card()
	RunFixtures.settle(run);expect(run.after_collection(),"Collect confirmed hand across processes");RunFixtures.acknowledge_encounter(run)

func advance(run:RunSession,stop_at:int=4)->void:
	for i:int in range(200):
		if run.dealer_index==stop_at:break
		RunFixtures.acknowledge_encounter(run)
		if run.phase==RunSession.Phase.DECISION:
			expect(run.continue_run() and run.enter_table(),"Continue same run");continue
		if run.phase!=RunSession.Phase.PLAYING:break
		if run.family_action_available(&"pay_exit"):
			expect(run.family_action(&"pay_exit"),"Explicit freedom payment");continue
		prepare(run);settle(run)
		if run.clock()!=null:run.advance_clock(60000)

func unlock_start(run:RunSession,tier:int)->void:
	var location:=WorldCatalog.production().find(StringName("casino_%02d"%tier))
	var before:=run.profile.credits
	expect(WorldUnlocks.purchase(run.profile,location).is_empty(),"Prerequisite and funds permit unlock")
	expect(not WorldUnlocks.purchase(run.profile,location).is_empty() and run.profile.credits==before-location.unlock_cost,"One permanent debit")
	expect(run.start(location.casino_config) and run.enter_table(),"New selected casino shares profile")

func _run()->void:
	var args:=OS.get_cmdline_user_args();var run:RunSession
	if "--prepare" in args:
		run=RunFixtures.start(load("res://resources/casino_01/casino_01.tres"));run.profile.world_enabled=true;run.profile.world_progress_enabled=true
		advance(run);expect(run.phase==RunSession.Phase.COMPLETED,"Actual Casino01 first clear")
	else:
		var decoded:=SaveCodec.decode(SaveStore.new(WORLD_PATH).read().get("data"))
		expect(not decoded.has("error"),"Fresh process restores: "+str(decoded.get("error","")))
		if decoded.has("error"):quit(1);return
		run=decoded.run
		if "--unlock2" in args:
			unlock_start(run,2);prepare(run);run.engine.deal_next_card();run.engine.deal_next_card()
		elif "--finish2" in args:
			settle(run);advance(run);expect(run.phase==RunSession.Phase.COMPLETED and run.summary.first_clear_bonus==100,"Casino02 completion100")
		elif "--unlock3" in args:
			unlock_start(run,3);advance(run,1)
			for i:int in range(4):
				RunFixtures.acknowledge_encounter(run)
				if run.encounter.offer.status==EncounterOffer.Status.PRESENTED:break
				prepare(run);settle(run)
			prepare(run);run.engine.deal_next_card();run.engine.deal_next_card()
			expect(run.organs.hand_open and run.organs.committed!=null,"Critical organ persisted mid deal")
		elif "--resolve3" in args:
			while run.engine.state==BlackjackEngine.State.DEALING:run.engine.deal_next_card()
			RunFixtures.settle(run);run.encounter.observe()
			expect(run.encounter.result==EncounterEvent.Result.VICTORY and run.summary.is_empty(),"Critical victory settled before collection")
		elif "--finish3" in args:
			expect(run.after_collection(),"Critical collection once");advance(run)
			expect(run.phase==RunSession.Phase.COMPLETED and run.summary.first_clear_bonus==150,"Casino03 completion150")
		elif "--unlock4" in args:
			unlock_start(run,4);advance(run,3);prepare(run);run.engine.deal_next_card();run.engine.deal_next_card();run.clock().paused=true
			expect(run.clock()!=null and run.organs.hand_open,"Active Collar paused between processes")
		elif "--abandon4" in args:
			var before:=run.profile.credits
			expect(run.abandon_reopened_collar() and run.phase==RunSession.Phase.LOST,"Reopened active Collar abandons under existing policy")
			expect(run.profile.credits==before and &"casino_04" in run.profile.world_unlocked,"Abandonment keeps paid access and credits")
		elif "--finish4" in args:
			expect(run.start(WorldCatalog.production().casino(&"casino_04")) and run.enter_table(),"Retry unlocked Casino04")
			advance(run);expect(run.phase==RunSession.Phase.COMPLETED and run.summary.first_clear_bonus==200,"Casino04 completion200")
		else:
			expect(run.profile.casino_progress.size()==4 and run.profile.world_flags.size()==3 and run.profile.world_unlocked.size()==5,"All progression persists across ten processes")
			var before:=run.profile.credits
			for tier:int in range(1,5):
				expect(CasinoProgress.award_first_clear(run.profile,WorldCatalog.production().casino(StringName("casino_%02d"%tier)),run.serial)==0,"First reward cannot replay")
			expect(run.profile.credits==before,"Read/replay never changes wallet")
	save(run)
	var verified:=SaveCodec.decode(SaveStore.new(WORLD_PATH).read().data)
	expect(not verified.has("error"),"Saved process checkpoint validates: "+str(verified.get("error","")))
	print("H11 PROCESS: %d checks, %d failures"%[checks,failures]);quit(1 if failures else 0)
