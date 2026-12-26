extends SceneTree
var checks:int=0
var failures:int=0
var review:Node
var c:GameController
var ui:TableUI
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok: failures+=1;push_error(label)
func idle() -> void:
	for i:int in range(1200):
		if ui.presentation.sequences.active: ui.presentation.sequences.finish()
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(),"Family action completes: "+c.save_error)
	await process_frame;await process_frame
func saved() -> void:
	var copy:=SaveCodec.decode(SaveStore.new(c.save_path).read().data)
	expect(not copy.has("error"),"Family controller snapshot: "+str(copy.get("error","")))
func open(index:int,resume:bool=false) -> void:
	review=(load("res://tests/family_review.tscn") as PackedScene).instantiate();review.scenario=index;review.resume_saved=resume
	review.fast_tests=true;review.review_directory="res://.godot/h9-families-ui"
	root.add_child(review);c=review.controller;ui=review.ui;await idle()
func close() -> void:
	saved();review.queue_free();await process_frame;await process_frame
func capture(label:String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h9-family-"+label+".png")==OK,"Real screenshot "+label)
func play(result:int=0) -> void:
	if c.run.encounter.state==EncounterController.State.SPECIAL_OFFER:
		ui.encounter_offer_panel.accept.pressed.emit();ui.encounter_offer_panel.accept.pressed.emit()
		await idle()
	if c.run.encounter.objective is LastOrganObjective:
		c.request_organ_selection(true);await idle()
	review.prepare_hand(result);var id:=c.engine.round_number
	c.request_deal();c.request_deal();await idle()
	if c.engine.state==BlackjackEngine.State.PLAYER_TURN:
		c.request_stand();c.request_stand();await idle()
	expect(c.engine.round_number==id+1,"Double clicks cannot commit twice")
	expect(ui.presentation.player_cards.is_empty() and ui.presentation.dealer_cards.is_empty(),"Collection leaves no old cards")
	saved()
func _run() -> void:
	root.content_scale_size=Vector2i(1080,1920);root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS;root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size=Vector2i(390,844)
	for family:int in range(7):
		await open(family)
		expect(ui.encounter_hud.visible and not ui.encounter_hud.objective_label.text.is_empty(),"Configured family objective shown")
		for size:Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(768,1024),Vector2i(1280,720)]:
			root.size=size;await process_frame;await process_frame;await process_frame
			var hud:=ui.encounter_hud.get_global_rect()
			expect(hud.end.x<=root.get_visible_rect().end.x+1 and hud.end.y<root.get_visible_rect().end.y,"Family HUD fits "+str(size))
			if ui.encounter_offer_panel.visible:
				expect(ui.encounter_offer_panel.accept.get_global_rect().end.y<=root.get_visible_rect().end.y,"Decisive action remains accessible")
			if family in [2,6]: await capture("%d-%dx%d"%[family,size.x,size.y])
		root.size=Vector2i(390,844);await process_frame;await process_frame
		await capture("%d-initial"%family)
		if family==FamilyFixtures.Family.COLLAR:
			await play();c._advance_clock_elapsed(60000);await idle()
		else:
			for attempt:int in range(8):
				if c.run.phase!=RunSession.Phase.PLAYING: break
				if family==FamilyFixtures.Family.PRICE_OF_FREEDOM and c.run.family_action_available(&"pay_exit"):
					ui.encounter_hud.family_action.pressed.emit();ui.encounter_hud.family_action.pressed.emit();await idle();break
				await play(2 if family==FamilyFixtures.Family.LAST_ORGAN and attempt==1 else 0)
			expect(c.run.phase==RunSession.Phase.DECISION,"Family reaches confirmed victory: "+str(family))
		await capture("%d-terminal"%family)
		if family==FamilyFixtures.Family.LAST_ORGAN:
			expect(not ui.run_panel.secondary.disabled,"Next Last Organ releases cooldown on entry, continuation enabled")
		if family==FamilyFixtures.Family.COLLAR:
			expect(("reserva "+RunEconomy.format_chips(c.engine.balance)) in ui.run_panel.detail.text,"Next Collar announces actual matching funds")
		var balance:=c.engine.balance;var credits:=c.profile.credits
		await close();await open(family,true)
		expect(c.run.phase==RunSession.Phase.DECISION and c.engine.balance==balance and c.profile.credits==credits,"Resume terminal without duplicate payments")
		c.request_run_extract();c.request_run_extract();await idle()
		expect(c.run.phase==RunSession.Phase.EXTRACTED,"Existing extraction flow retained")
		await close()
	print("H9 FAMILIES UI RESULT: %d checks, %d failures"%[checks,failures]);quit(0 if failures==0 else 1)
