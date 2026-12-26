extends SceneTree

const PATH: String="res://.godot/h8-process/profile.json"
var checks:int=0
var failures:int=0
var review: Node
var c:GameController
func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func idle() -> void:
	for i:int in range(1000):
		if review.hub.table_ui.presentation.sequences.active: review.hub.table_ui.presentation.sequences.finish()
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(),"Independent process ready: "+c.save_error)
func _run() -> void:
	var args:=OS.get_cmdline_user_args()
	var path:="res://.godot/h8-process/case-1.json"
	if "--prepare" in args:
		var snapshot:Dictionary=load("res://tests/encounter_review.gd").create_snapshot(1)
		expect(SaveStore.new(path).write(snapshot).is_empty(),"Prepare isolated profile")
	review=load("res://tests/encounter_review.gd").new()
	review.scenario=1
	review.resume_saved=true
	review.fast_tests=true
	review.review_directory="res://.godot/h8-process"
	root.add_child(review)
	c=review.controller
	await idle()
	match args[0]:
		"--prepare":
			c.request_encounter_pressure(40)
			c.request_encounter_phase()
			await idle()
			c.request_encounter_offer()
			expect(c.run.encounter.offer.status==EncounterOffer.Status.PRESENTED,"Persist modal decision")
		"--accept":
			expect(c.run.encounter.offer.status==EncounterOffer.Status.PRESENTED,"Restart retains optional decision")
			c.request_encounter_decision(true)
			c.request_encounter_decision(true)
			expect(c.run.encounter.offer.available==2 and c.run.encounter.offer.reserved==1,"Reserve once across process")
		"--deal":
			expect(c.run.encounter.offer.status==EncounterOffer.Status.ACCEPTED and c.engine.round_number==0,"No auto hand on restart")
			review.prepare_hand(2)
			c.request_deal()
			await idle()
			if c.run.risk.status==RunRiskOffer.Status.PENDING:
				c.request_risk(false)
				await idle()
			expect(c.engine.state==BlackjackEngine.State.PLAYER_TURN and c.run.encounter.offer.status==EncounterOffer.Status.IN_HAND,"Persist actual decisive player turn")
		"--resolve":
			expect(c.engine.state==BlackjackEngine.State.PLAYER_TURN and c.engine.player_hand.total()==18,"Resume same cards and turn")
			c.request_stand()
			await idle()
			expect(c.engine.balance==20 and c.run.encounter.offer.available==3,"PUSH pays normal bankroll and trial stake once")
		"--verify":
			var sequence:=c.run.encounter.event_sequence
			c.run.encounter.observe()
			expect(not c.run.encounter.offer.resolve(c.engine.round_number,int(c.engine.outcome)),"Resolved reward cannot replay")
			expect(c.run.encounter.event_sequence==sequence and c.engine.balance==20 and c.run.encounter.offer.available==3,"Final process retains receipt/events/resources")
		_:
			expect(false,"Specify --prepare / --accept / --deal / --resolve / --verify")
	expect(not SaveCodec.decode(SaveStore.new(path).read().data).has("error"),"Final checkpoint valid")
	review.queue_free()
	await process_frame
	await process_frame
	print("ENCOUNTER PROCESS RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
