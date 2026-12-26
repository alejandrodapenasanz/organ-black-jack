extends SceneTree

var checks:int=0
var failures:int=0
var review:Node
var c:GameController
var ui:TableUI
var hub:WorldHub

func _initialize() -> void:
	create_timer(180).timeout.connect(func() -> void:push_error("H10 UI timeout");quit(1))
	_run.call_deferred()
func expect(value:bool,message:String) -> void:
	checks+=1
	if not value:failures+=1;push_error(message)
func idle() -> void:
	for i:int in range(1400):
		if ui.presentation.sequences.active:ui.presentation.sequences.finish()
		if not c.busy and not hub._transitioning:break
		if not c.save_error.is_empty():break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(),"UI action completed: "+c.save_error)
	await process_frame;await process_frame
func open(resume:bool=false) -> void:
	review=(load("res://tests/casino_review.tscn") as PackedScene).instantiate()
	review.resume_saved=resume;review.fast_tests=true;review.review_directory="res://.godot/h10-ui"
	root.add_child(review);c=review.controller;ui=review.ui;hub=review.hub
	await idle()
func close() -> void:
	review.queue_free();await process_frame;await process_frame
func capture(name:String) -> void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h10-"+name+".png")==OK,"Captured "+name)
func saved() -> void:
	var result:=SaveCodec.decode(SaveStore.new(c.save_path).read().data)
	expect(not result.has("error"),"Controller snapshot valid: "+str(result.get("error","")))
func play(fail_final_write: bool = false) -> void:
	if c.run.encounter.state==EncounterController.State.SPECIAL_OFFER:
		expect(ui.encounter_offer_panel.accept.get_global_rect().end.y<=root.get_visible_rect().end.y,"Offer acceptance fits portrait")
		expect("Sin depósito adicional" in ui.encounter_offer_panel.terms.text and not "RESERVADOS:" in ui.encounter_offer_panel.terms.text,"Actual consequences without fictional zero-resource wallet")
		await capture("offer-"+String(c.run.encounter.offer.definition.offer_id))
		if fail_final_write:
			root.size=Vector2i(360,640);await process_frame;await process_frame;await process_frame
			expect(ui.encounter_offer_panel.reject.get_global_rect().end.y<=root.get_visible_rect().end.y,"Boss decisive buttons fit smallest phone window")
			await capture("offer-boss-360x640")
			root.size=Vector2i(390,844);await process_frame
		ui.encounter_offer_panel.accept.pressed.emit();ui.encounter_offer_panel.accept.pressed.emit();await idle()
	if c.organs.decisive_id!=&"":c.request_organ_selection(true);await idle()
	review.prepare_hand(0)
	var before:=c.engine.round_number
	c.request_deal();c.request_deal()
	if fail_final_write:
		# Hold the real collection animation after the settled result checkpoint.
		for i:int in range(1400):
			if c.engine.state==BlackjackEngine.State.RESOLUTION and ui.resolution_phase==TableUI.ResolutionPhase.RESULT:break
			if ui.presentation.sequences.active:ui.presentation.sequences.finish()
			await create_timer(.005).timeout
		var previous:=FileAccess.get_file_as_bytes(c.save_path)
		var blocked:="res://.godot/h10-ui/write-block"
		DirAccess.make_dir_recursive_absolute(blocked);c._store.path=blocked
		for i:int in range(1400):
			if not c.save_error.is_empty():break
			if ui.presentation.sequences.active:ui.presentation.sequences.finish()
			await create_timer(.005).timeout
		expect(c._failed_write and c.busy and c.run.phase==RunSession.Phase.COMPLETED,"Failure occurs on first-clear save, input stays blocked")
		var credits:=c.profile.credits
		var organs:=c.profile.inventory.units().size()
		expect(FileAccess.get_file_as_bytes(c.save_path)==previous,"Failed bonus write preserves last confirmed snapshot")
		c.request_run_extract();c.request_run_continue();c.request_deal()
		c._store.path=c.save_path;c.request_recovery_retry();await idle()
		expect(c.profile.credits==credits and c.profile.inventory.units().size()==organs and c.run.summary.first_clear_bonus==75,"Retry persists same bonus and organs exactly once")
	else:await idle()
	if c.run.risk.status==RunRiskOffer.Status.PENDING:c.request_risk(false);await idle()
	if c.engine.state==BlackjackEngine.State.PLAYER_TURN:c.request_stand();c.request_stand();await idle()
	expect(c.engine.round_number==before+1,"Double click deals only once")
	expect(ui.presentation.player_cards.is_empty() and ui.presentation.dealer_cards.is_empty(),"Collected cards removed")
	saved()
func _run() -> void:
	root.content_scale_size=Vector2i(1080,1920);root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS;root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND;root.size=Vector2i(390,844)
	await open()
	expect(hub.navigation_state()==WorldHub.Navigation.WORLD_MAP,"Starts on real hub")
	hub.select_location(&"casino_01");await process_frame;await capture("entry")
	expect(hub._confirm.visible and not hub._confirm.disabled,"Entry confirmation available")
	hub.activate_selected();hub.activate_selected();await idle()
	expect(c.run.config.content_id==&"casino01_h10" and c.run.serial==1,"Production H10 config, one run")
	for dealer:int in range(4):
		expect(c.run.dealer_index==dealer,"Sequential dealer order")
		expect(ui.casino_dialogue.visible and not ui.casino_dialogue.text.is_empty(),"Nonblocking character dialogue")
		await capture("dealer-%d"%dealer)
		for size:Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(768,1024),Vector2i(1280,720)]:
			root.size=size;await process_frame;await process_frame;await process_frame
			var bounds:=root.get_visible_rect()
			expect(ui.encounter_hud.get_global_rect().end.y<bounds.end.y,"Objective HUD within viewport "+str(size))
			expect(ui._primary.get_global_rect().end.y<=bounds.end.y+1,"Deal control within viewport "+str(size))
			if dealer==3:await capture("boss-%dx%d"%[size.x,size.y])
		root.size=Vector2i(390,844);await process_frame
		for i:int in range(30):
			if c.run.phase!=RunSession.Phase.PLAYING:break
			var final_write:=dealer==3 and c.run.encounter.offer.status==EncounterOffer.Status.PRESENTED
			if final_write:ui.result_hold_seconds=.25
			await play(final_write)
			if dealer==2 and c.run.encounter.objective is DismantlementObjective and int(c.run.encounter.objective.states.get("auxiliary",0))==2:
				expect(not ui.presentation.room.dealer._variant_details.get_node("auxiliary").visible,"Extracted component removed visually")
				await capture("butcher-component")
		expect(c.run.phase==(RunSession.Phase.COMPLETED if dealer==3 else RunSession.Phase.DECISION),"Configured encounter reaches outcome")
		await capture("result-%d"%dealer)
		if dealer<3:
			ui.run_panel.secondary.pressed.emit();ui.run_panel.secondary.pressed.emit();await idle()
	var credits:=c.profile.credits
	expect(c.run.summary.first_clear_bonus==75 and c.profile.casino_progress.has("casino_01"),"Boss reward settled once")
	await close();await open(true)
	expect(c.profile.credits==credits and c.run.phase==RunSession.Phase.COMPLETED,"Reopen final keeps reward")
	ui.run_panel.primary.pressed.emit();await idle()
	expect(hub.navigation_state()==WorldHub.Navigation.WORLD_MAP,"Return to map through result button")
	hub.select_location(&"casino_01");await process_frame
	expect("SUPERADO" in hub._dialog_text.text,"Persistent completion visible on map")
	await capture("completed-map")
	ui.presentation.room.camera.set_reduced(true);c._render()
	expect(ui.presentation.room.dealer.reduced_motion,"Reduced movement propagates to character")
	ui.presentation.room.dealer.reduced_motion=false;ui.presentation.room.dealer.react(-1)
	ui.presentation.room.dealer.reduced_motion=true
	expect(not ui.presentation.room.dealer._gesture.is_running() and ui.presentation.room.dealer.head.rotation==Vector3.ZERO,"Reduced movement cancels an already running gesture")
	var audio:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://resources/casino_01/audio_events.json"))
	var before_audio:=JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability,c.run))
	for event:String in audio:
		var stream:=load(audio[event]) as AudioStreamWAV
		expect(stream!=null and stream.get_length()>0,"Actual audio clip for "+event)
		ui.presentation.casino_event(StringName(event))
	ui.presentation.set_sound(false)
	expect(not ui.presentation.sounds.casino_events.playing,"Mute stops the new event voice")
	expect(JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability,c.run))==before_audio,"Presentation/audio never mutates saved gameplay")
	for id:StringName in CasinoDealerStyle.IDS:
		expect(not CasinoDialogue.line(id,&"intro",0,"es").is_empty() and not CasinoDialogue.line(id,&"intro",0,"en").is_empty(),"ES/EN lines available")
	saved();await close()
	print("H10 CASINO UI: %d checks, %d failures"%[checks,failures]);quit(1 if failures else 0)
