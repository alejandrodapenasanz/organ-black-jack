extends "res://tests/run_h10_tests.gd"

var casino_number:int=2

func settings()->RunCasinoConfig:
	return WorldCatalog.production().casino(StringName("casino_%02d"%casino_number)).copy_configuration()

func _initialize()->void:
	create_timer(90).timeout.connect(func()->void:push_error("H11 content timeout");quit(1))
	_run.call_deferred()

func win_dealer(run:RunSession)->void:
	if run.encounter.objective is PriceOfFreedomObjective:
		RunFixtures.acknowledge_encounter(run)
		expect(run.family_action(&"pay_exit"),"Explicit run-chip payment")
		expect(not run.family_action(&"pay_exit"),"No duplicate price payment")
	elif run.clock()!=null:
		hand(run)
		run.advance_clock(60000)
	else:
		for i:int in range(90):
			if run.phase!=RunSession.Phase.PLAYING:break
			hand(run)
		restored(run)
	expect(run.phase in [RunSession.Phase.DECISION,RunSession.Phase.COMPLETED],"H11 rival legally defeated")

func _run()->void:
	var world:=WorldCatalog.production()
	expect(world.locations.size()==5 and world.validation_errors().is_empty(),"Five valid locations")
	var previous:RunSession
	for tier:int in range(2,5):
		casino_number=tier
		var config:=settings()
		for dealer:RunDealerDefinition in config.dealers:
			expect(not dealer.encounter_definition.development_only and dealer.appearance_id!=&"" and not dealer.personality.is_empty(),"Real configured identity and content")
		var full:=start()
		full.profile.credits=71
		var eye:=full.profile.equipment.unit_at(&"eye").instance_id
		reach(full,3);win_dealer(full)
		expect(full.phase==RunSession.Phase.COMPLETED,"Four encounters completed at casino%d"%tier)
		expect(full.summary.first_clear_bonus==config.first_clear_credits and full.profile.credits==71+full.estimated_credits()+config.first_clear_credits,"Approved bonus plus separate extraction")
		expect(full.profile.world_flags==[config.completion_flag] and full.profile.casino_progress.has(String(config.casino_id)),"Completion and narrative receipt")
		var credits:=full.profile.credits
		full=restored(full);full=restored(full)
		expect(full.profile.credits==credits and full.profile.inventory.find(eye)!=null,"Reopen preserves exact wallet and eye")
		expect(full.start(settings()) and full.enter_table(),"Replay same casino")
		reach(full,3);win_dealer(full)
		expect(full.summary.first_clear_bonus==0 and full.profile.credits==credits+full.estimated_credits(),"Repeat boss gives extraction only")
		restored(full)
		for exit_index:int in range(3):
			var run:=start();reach(run,exit_index);win_dealer(run)
			var payout:=run.estimated_credits()
			expect(run.extract() and not run.extract(),"Extraction exactly once after each eligible encounter")
			expect(run.profile.credits==payout and run.profile.casino_progress.is_empty() and run.profile.world_flags.is_empty(),"Early extraction cannot complete a casino")
			restored(run)
		for losing_index:int in range(4):
			var run:=start();reach(run,losing_index);run.profile.credits=71
			for i:int in range(160):
				if run.phase!=RunSession.Phase.PLAYING:break
				hand(run,"lose")
				if run.clock()!=null:run.advance_clock(60000)
			expect(run.phase==RunSession.Phase.LOST and run.profile.credits==71,"Lose at every rival keeps permanent wallet")
			expect(run.profile.casino_progress.is_empty(),"Loss cannot claim completion")
			restored(run)
		# Missing critical blocks continuation while leaving extraction available.
		if tier>=3:
			var missing:=start();win_dealer(missing)
			missing.profile.inventory.lose(missing.profile.equipment.unit_at(&"eye").instance_id)
			expect(not missing.continue_run() and missing.extract(),"Missing critical eye is never gifted")
		var broken:=snapshot(full);broken.run.config.casino_id="unknown_casino"
		expect(SaveCodec.decode(broken).has("error"),"Unknown casino cannot select external resources")
		broken=snapshot(full);broken.run.config.completion_flag="forged_flag"
		expect(SaveCodec.decode(broken).has("error"),"Forged completion flag rejected")
		broken=snapshot(full);broken.version=9
		expect(SaveCodec.decode(broken).has("error"),"Expansion cannot masquerade as v9")
		if previous!=null:
			var access:=world.find(config.casino_id);var before:=previous.profile.credits
			expect(WorldUnlocks.purchase(previous.profile,access).is_empty(),"Previous completion unlocks next casino")
			expect(previous.profile.credits==before-access.unlock_cost and not WorldUnlocks.purchase(previous.profile,access).is_empty(),"Configured debit once")
			expect(previous.start(config) and previous.enter_table(),"Same profile crosses casino boundary")
			restored(previous)
		previous=full
	print("H11 CONTENT RESULT: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
