extends SceneTree

var checks: int = 0
var failures: int = 0
var review: Node
var c: GameController
func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func idle() -> void:
	for i: int in range(1500):
		if review.hub.table_ui.presentation.sequences.active: review.hub.table_ui.presentation.sequences.finish()
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(),"Action completes: " + c.save_error)
	await process_frame
	await process_frame
func open(resume: bool = false) -> void:
	review = load("res://tests/encounter_review.gd").new()
	review.scenario = 1
	review.resume_saved = resume
	review.fast_tests = true
	review.review_directory = "res://.godot/h8-review-check"
	root.add_child(review)
	c = review.controller
	await idle()
func close() -> void:
	expect(not SaveCodec.decode(SaveStore.new(c.save_path).read().data).has("error"),"Saved checkpoint valid")
	review.queue_free()
	await process_frame
	await process_frame
func capture(label: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h8-"+label+".png")==OK,"Real render capture " + label)
func _run() -> void:
	root.content_scale_size = Vector2i(1080,1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(450,800)
	await open()
	expect(c.can_use_encounter_development() and c.run.can_play(),"Isolated DEV authorized")
	var e := c.run.encounter
	var sequence := e.event_sequence
	expect(c.request_encounter_pressure(40),"Pressure command accepted")
	expect(e.pressure.value==40 and e.pressure.fired==[30],"Threshold reached")
	var hud: EncounterHUD = review.hub.table_ui.encounter_hud
	expect(hud.visible and hud.pressure_row.visible and "40" in hud.pressure_label.text,"HUD follows actual pressure")
	await idle()
	await capture("pressure-450")
	root.size = Vector2i(390,844)
	await idle()
	expect(hud.get_global_rect().end.x<=root.get_visible_rect().end.x+1,"Portrait HUD fits")
	await capture("pressure-390")
	sequence = e.event_sequence
	await close()
	await open(true)
	expect(c.run.encounter.event_sequence==sequence and c.run.encounter.pressure.value==40,"Resume silent and preserves pressure")
	c.development_encounters = false
	expect(not c.request_encounter_pressure(20),"Normal controller rejects DEV")
	c.development_encounters = true
	expect(c.request_encounter_pressure(10,true) and c.run.encounter.pressure.value==30,"UI consumption persisted")
	expect(c.request_encounter_phase(),"Phase change via controller")
	await idle()
	expect(c.request_encounter_ability(),"Ability available in phase2")
	await idle()
	await capture("phase-ability")
	c.request_encounter_pressure(20)
	expect(c.request_encounter_offer(),"Offer appears explicitly")
	var panel:EncounterOfferPanel=review.hub.table_ui.encounter_offer_panel
	expect(panel.visible and "PUSH" in panel.terms.text and "Rechazar" in panel.terms.text,"All offer consequences visible")
	var round_id:=c.engine.round_number
	c.request_deal()
	expect(c.engine.round_number==round_id,"Cannot deal before decision")
	for size:Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(600,960),Vector2i(720,1280)]:
		root.size=size
		await idle()
		expect(panel.accept.get_global_rect().end.y<=root.get_visible_rect().end.y and panel.reject.get_global_rect().end.x<=root.get_visible_rect().end.x,"Offer buttons fit portrait "+str(size))
		await capture("offer-%dx%d" % [size.x,size.y])
	await close()
	await open(true)
	expect(review.hub.table_ui.encounter_offer_panel.visible and not c.run.can_play(),"Presented offer survives restart")
	panel=review.hub.table_ui.encounter_offer_panel
	panel.accept.pressed.emit()
	panel.accept.pressed.emit()
	expect(c.run.encounter.offer.reserved==1 and not panel.visible and c.engine.state==BlackjackEngine.State.BETTING,"Accept reserves once, no auto deal")
	await close()
	await open(true)
	expect(c.run.encounter.offer.reserved==1 and c.run.encounter.offer.available==2,"Accepted reservation restored once")
	review.prepare_hand(2)
	c.request_deal()
	await idle()
	if c.run.risk.status==RunRiskOffer.Status.PENDING:
		c.request_risk(false)
		await idle()
	c.request_stand()
	await idle()
	expect(c.run.encounter.offer.status==EncounterOffer.Status.RESOLVED and c.run.encounter.offer.available==3,"PUSH settles real hand and returns trial stake")
	expect(c.engine.state==BlackjackEngine.State.BETTING and c.engine.player_hand.cards().size()==2,"Logical hand retained, manual next deal")
	expect(review.hub.table_ui.presentation.player_cards.is_empty() and review.hub.table_ui.presentation.dealer_cards.is_empty(),"Previous visual cards removed")
	await capture("decisive-push-collected")
	await close()
	await open()
	c.request_encounter_pressure(40)
	c.request_encounter_phase()
	await idle()
	c.request_encounter_offer()
	review.hub.table_ui.encounter_offer_panel.reject.pressed.emit()
	expect(c.run.can_play() and c.run.encounter.offer.available==3,"Reject resumes play without cost")
	await close()
	await open()
	c.request_encounter_pressure(40)
	c.request_encounter_phase()
	await idle()
	c.request_encounter_offer()
	c.request_encounter_decision(true)
	expect(c.request_encounter_cancel() and not c.request_encounter_cancel() and c.run.encounter.offer.available==3,"Controller cancel refunds once")
	await close()
	print("ENCOUNTER UI RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
