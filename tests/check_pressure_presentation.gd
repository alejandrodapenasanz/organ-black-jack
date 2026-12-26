extends SceneTree

var checks:int=0
var failures:int=0
var review:Node
var c:GameController
var ui:TableUI
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func idle() -> void:
	for i:int in range(1800):
		if ui.presentation.sequences.active: ui.presentation.sequences.finish()
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(),"UI finishes safely: "+c.save_error)
	await process_frame
	await process_frame
func capture(name:String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h8x-"+name+".png")==OK,"Rendered evidence "+name)
func _run() -> void:
	root.content_scale_size=Vector2i(1080,1920)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size=Vector2i(450,800)
	review=load("res://tests/encounter_review.gd").new()
	review.scenario=2;review.fast_tests=true;review.review_directory="res://.godot/h8x-pressure-ui"
	root.add_child(review)
	c=review.controller;ui=review.hub.table_ui
	await idle()
	var e:=c.run.encounter
	expect(ui.encounter_hud.visible and ui.encounter_hud.bar.visible and "DEV" not in ui.encounter_hud.pressure_label.text,"Universal pressure bar, normal player wording")
	expect(ui.encounter_hud.bar.marks.is_empty(),"No undiscovered threshold marks")
	await capture("pressure-initial")
	RunFixtures.prime(c.run,[10,10,10,7]);c._checkpoint()
	c.request_deal();await idle()
	ui.result_hold_seconds=.3
	ui.encounter_notice.hold_seconds=.3
	c.request_stand()
	for i:int in range(800):
		if ui.resolution_phase==TableUI.ResolutionPhase.RESULT: break
		await process_frame
	expect("+10" in ui.encounter_hud.pressure_label.text and e.pressure.value==10,"Actual hand delta during result")
	await capture("pressure-result")
	for i:int in range(800):
		if ui.encounter_notice.visible: break
		await process_frame
	expect(ui.encounter_notice.visible and c.busy and not c.run.can_play(),"Notice follows card collection and locks next bet")
	expect(ui.presentation.player_cards.is_empty() and ui.presentation.dealer_cards.is_empty(),"Cards cleared before special reaction")
	await capture("pressure-notice")
	await idle()
	expect(e.queue.discovered==[10] and ui.encounter_hud.bar.marks==[10],"Visible reaction discovers one threshold value")
	expect(c.engine.state==BlackjackEngine.State.BETTING and c.run.can_play() and c.engine.round_number==1,"Manual next deal only")
	for size:Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(768,1024),Vector2i(1280,720)]:
		root.size=size
		await process_frame;await process_frame
		var rect:=ui.encounter_hud.get_global_rect()
		expect(rect.position.x>=0 and rect.end.x<=root.get_visible_rect().end.x+1 and rect.end.y<ui._primary.get_global_rect().position.y,"HUD bounds "+str(size))
		await capture("pressure-%dx%d" % [size.x,size.y])
	ui.presentation.room.camera.set_reduced(true)
	e.pressure.adjust(20,e.pressure.last_command+1);c._checkpoint()
	expect(ui.encounter_hud.bar.displayed==e.pressure.value,"Reduced motion updates bar immediately")
	expect(ui.encounter_hud.bar.marks==[10],"Unpresented second threshold remains hidden")
	root.size=Vector2i(450,800)
	ui.encounter_notice.hold_seconds=.01
	RunFixtures.prime(c.run,[12,12,8,8]);c._checkpoint()
	c.request_deal();await idle();c.request_stand();await idle()
	expect(e.phases.active().phase_id==&"stress" and e.abilities.entries.size()==2,"Phase and multiple ability integration")
	expect(e.queue.discovered==[10,30] and not e.presentation_pending(),"Sequential reactions acknowledged without replay")
	await capture("pressure-phase-reduced")
	RunFixtures.prime(c.run,[11,11,9,9]);c._checkpoint()
	c.request_deal();await idle();c.request_stand();await idle()
	var panel:=ui.encounter_offer_panel
	expect(panel.visible and e.offer.definition.offer_id==&"priority_trial" and not c.run.can_play(),"Multiple offers use real decision panel and priority")
	await capture("offers-priority")
	panel.reject.pressed.emit()
	expect(panel.visible and e.offer.definition.offer_id==&"second_trial","Reject presents next candidate without cost")
	await capture("offers-second")
	panel.accept.pressed.emit();panel.accept.pressed.emit()
	expect(e.offer.reserved==1 and e.offer.acceptances==1 and c.engine.round_number==3,"Accept once and never auto deal")
	expect(not SaveCodec.decode(SaveStore.new(c.save_path).read().data).has("error"),"Rendered checkpoint valid")
	review.queue_free();await process_frame;await process_frame
	print("PRESSURE UI RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
