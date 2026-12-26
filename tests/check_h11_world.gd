extends "res://tests/check_h10_casino.gd"

func _initialize()->void:
	create_timer(240).timeout.connect(func()->void:push_error("H11 UI timeout");quit(1))
	_run.call_deferred()

func open(resume:bool=false)->void:
	review=(load("res://tests/casino_review.tscn") as PackedScene).instantiate()
	review.resume_saved=resume;review.fast_tests=true;review.review_directory="res://.godot/h11-ui"
	root.add_child(review);c=review.controller;ui=review.ui;hub=review.hub
	await idle()

func capture(name:String)->void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h11-"+name+".png")==OK,"Captured "+name)

func failed_bonus()->void:
	ui.result_hold_seconds=.3
	review.prepare_hand(0);c.request_deal()
	for i:int in range(1600):
		if c.engine.state==BlackjackEngine.State.RESOLUTION and ui.resolution_phase==TableUI.ResolutionPhase.RESULT:break
		await create_timer(.005).timeout
	expect(c.run.encounter.result==EncounterEvent.Result.VICTORY,"Boss victory is confirmed before collection")
	var old_bytes:=FileAccess.get_file_as_bytes(c.save_path)
	var blocked:="res://.godot/h11-ui/bonus-block";DirAccess.make_dir_recursive_absolute(blocked);c._store.path=blocked
	for i:int in range(1600):
		if not c.save_error.is_empty():break
		await create_timer(.005).timeout
	expect(c._failed_write and c.run.phase==RunSession.Phase.COMPLETED and c.busy,"Bonus write failure blocks actions")
	expect(FileAccess.get_file_as_bytes(c.save_path)==old_bytes,"Failed completion keeps confirmed pre-bonus file")
	var wallet:=c.profile.credits;var progress:=c.profile.casino_progress.duplicate(true);var flags:=c.profile.world_flags.duplicate()
	c.request_run_extract();c.request_run_continue()
	c._store.path=c.save_path;c.request_recovery_retry();await idle()
	expect(c.profile.credits==wallet and c.profile.casino_progress==progress and c.profile.world_flags==flags and c.run.summary.first_clear_bonus==100,"Retry persists the same bonus and flag exactly once")
	ui.result_hold_seconds=.02;saved()

func _run()->void:
	root.content_scale_size=Vector2i(1080,1920);root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS;root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND;root.size=Vector2i(390,844)
	await open()
	expect(hub.catalog.locations.size()==5,"Real expanded world")
	hub.select_location(&"casino_02");await process_frame
	expect(hub._confirm.disabled and "PENDIENTE" in hub._dialog_text.text,"Locked destination explains prerequisite")
	var before:=c.profile.credits;hub.activate_selected();hub.activate_selected()
	expect(c.profile.credits==before and c.run.phase==RunSession.Phase.LOBBY,"Locked activation cannot charge or start")
	await capture("locked");hub.close_dialog()
	for size:Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(768,1024),Vector2i(1280,720)]:
		root.size=size;await process_frame;await process_frame;await process_frame
		var safe:=hub.map_view.safe_bounds(0)
		for id:StringName in hub.map_view.points:
			var point:Button=hub.map_view.points[id]
			expect(safe.encloses(point.get_rect()),"Map target inside safe area "+str(size))
			for other:StringName in hub.map_view.points:
				if id<other:expect(not point.get_rect().intersects(hub.map_view.points[other].get_rect()),"Map targets do not overlap: %s/%s at %s"%[id,other,size])
		await capture("map-%dx%d"%[size.x,size.y])
	root.size=Vector2i(390,844);await process_frame
	for tier:int in range(1,5):
		var id:=StringName("casino_%02d"%tier)
		hub.select_location(id);await process_frame
		if tier>1:
			expect(not hub._confirm.disabled,"Previous boss enables paid unlock")
			before=c.profile.credits
			if tier==2:
				var old_bytes:=FileAccess.get_file_as_bytes(c.save_path)
				var blocked:="res://.godot/h11-ui/write-block";DirAccess.make_dir_recursive_absolute(blocked);c._store.path=blocked
				hub.activate_selected();hub.activate_selected()
				expect(c._failed_write and c.busy and FileAccess.get_file_as_bytes(c.save_path)==old_bytes,"Failed unlock write retains previous disk state")
				c._store.path=c.save_path;c.request_recovery_retry();await idle()
			else:hub.activate_selected();hub.activate_selected();await idle()
			expect(c.profile.credits==before-hub.catalog.find(id).unlock_cost and id in c.profile.world_unlocked,"Exact one-time unlock debit")
			hub.close_dialog();hub.select_location(id);await process_frame
		await capture("entry-%d"%tier)
		hub.activate_selected();hub.activate_selected();await idle()
		expect(c.run.config.casino_id==id,"Location selects its actual casino")
		expect(ui.get_node("%Title").text==c.run.config.display_name,"Header identifies the selected casino")
		for rival:int in range(4):
			expect(c.run.dealer_index==rival,"Four ordered rivals")
			expect(not ui.casino_dialogue.text.is_empty(),"Configured dialogue shown")
			if tier>1:expect(ui.presentation.room.environment_id==c.run.config.environment_id and ui.presentation.room.dealer._variant_details.name=="WorldExpansionCharacter","Own environment and character")
			await capture("casino-%d-rival-%d"%[tier,rival+1])
			for attempt:int in range(100):
				if c.run.phase!=RunSession.Phase.PLAYING:break
				if c.run.encounter.objective is PriceOfFreedomObjective:
					c.request_family_action(&"pay_exit");c.request_family_action(&"pay_exit");await idle()
				elif tier==2 and rival==3 and attempt==0:
					await failed_bonus()
				else:
					await play()
					if c.run.clock()!=null:
						# Model clock adapter; real wall-clock behavior has its own H9 test.
						c.run.advance_clock(60000);c._checkpoint();c._render();await idle()
				expect(ui._primary.get_global_rect().end.y<=root.get_visible_rect().end.y+1,"Primary action fits")
			expect(c.run.phase==(RunSession.Phase.COMPLETED if rival==3 else RunSession.Phase.DECISION),"Encounter reaches decision/result")
			if rival<3:ui.run_panel.secondary.pressed.emit();ui.run_panel.secondary.pressed.emit();await idle()
		var credits:=c.profile.credits
		await capture("result-%d"%tier)
		await close();await open(true)
		expect(c.run.config.casino_id==id and c.profile.credits==credits and c.profile.casino_progress.has(String(id)),"Reopen preserves casino, reward and progress")
		ui.run_panel.primary.pressed.emit();await idle()
		expect(hub.navigation_state()==WorldHub.Navigation.WORLD_MAP,"Return to world after each casino")
		for previous_id:String in c.profile.casino_progress:expect(not previous_id.is_empty(),"Earlier progress retained")
	for id:StringName in WorldExpansionDealerStyle.IDS:
		for language:String in ["es","en","ca"]:expect(not CasinoDialogue.line(id,&"intro",0,language).is_empty(),"Localized line or explicit fallback")
	var wallet:=c.profile.credits
	hub.select_location(&"casino_02")
	expect(hub.catalog.find(&"casino_02").narrative in hub._dialog_text.text,"Completed location exposes its narrative result")
	hub.close_dialog()
	hub.select_location(&"workshop");hub.activate_selected();await idle()
	expect(ui.inventory_panel.visible and c.profile.credits==wallet,"Same workshop and permanent wallet after all casinos")
	ui.inventory_panel.hide();hub.screen=WorldHub.Screen.MAP;hub._sync()
	hub.select_location(&"casino_01");hub.activate_selected();await idle()
	expect(c.run.config.casino_id==&"casino_01" and ui.presentation.room.environment_id==&"operating_room","Return to Casino01 restores its room and configuration")
	saved();await close()
	print("H11 WORLD UI: %d checks, %d failures"%[checks,failures]);quit(1 if failures else 0)
