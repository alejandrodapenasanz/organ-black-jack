extends SceneTree

const PATH:String="res://.godot/h8-recovery/profile.json"
var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _run() -> void:
	var snapshot:Dictionary=load("res://tests/encounter_review.gd").create_snapshot(1)
	expect(SaveStore.new(PATH).write(snapshot).is_empty(),"Isolated DEV snapshot")
	var before:=FileAccess.get_file_as_bytes(PATH)
	var hub:WorldHub=(load("res://world_hub.tscn") as PackedScene).instantiate()
	hub.save_path=PATH
	root.add_child(hub)
	await process_frame
	expect(not hub.controller.save_error.is_empty(),"Production hub rejects DEV profile")
	expect(before==FileAccess.get_file_as_bytes(PATH),"Rejected profile preserved byte for byte")
	expect(hub.controller.profile==null and hub.controller.busy,"No silent reset or gifts")
	hub.queue_free()
	await process_frame
	await process_frame
	var restored:=SaveCodec.decode(snapshot)
	expect(not restored.has("error"),"Native snapshot valid: "+str(restored.get("error","OK")))
	if restored.has("error"):
		quit(1)
		return
	var run:RunSession=restored.run
	run.encounter.pressure.adjust(80,1)
	run.encounter.change_phase(&"stress")
	RunFixtures.acknowledge_encounter(run)
	run.encounter.present_offer()
	snapshot=SaveCodec.encode(run.profile,run.engine,run.organs,restored.ability,run)
	for field:String in ["pressure","phase","offer","state","ability"]:
		var bad:=snapshot.duplicate(true)
		match field:
			"pressure":bad.run.encounter.pressure.fired=[]
			"phase":bad.run.encounter.phases={"current":0,"visited":["observation"]}
			"offer":bad.run.encounter.offer.reserved=1
			"state":bad.run.encounter.state=EncounterController.State.PLAYING
			"ability":bad.run.encounter.ability.remaining=99
		expect(SaveCodec.decode(bad).has("error"),"Invalid "+field+" rejected atomically")
	var final:=SaveCodec.decode(snapshot)
	expect(not final.has("error"),"Valid source remains valid after rejected copies: "+str(final.get("error","OK")))
	await _notice_write_failure()
	print("ENCOUNTER RECOVERY RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)

func _notice_write_failure() -> void:
	var review:Node=load("res://tests/encounter_review.gd").new()
	review.scenario=2
	review.fast_tests=true
	review.review_directory="res://.godot/h8x-notice-recovery"
	root.add_child(review)
	var c:GameController=review.controller
	var ui:TableUI=review.hub.table_ui
	await _idle(c,ui)
	ui.encounter_notice.hold_seconds=30
	RunFixtures.prime(c.run,[1,10,13,7])
	c._checkpoint()
	c.request_deal()
	for i:int in range(1800):
		if ui.presentation.sequences.active: ui.presentation.sequences.finish()
		if ui.encounter_notice.visible: break
		await create_timer(.005).timeout
	expect(ui.encounter_notice.visible and c.busy,"Notice reached after one settled natural")
	var balance:int=c.engine.balance
	var cursor:int=c.run.encounter.notice_cursor
	var original:=FileAccess.get_file_as_bytes(c.save_path)
	var blocked:="res://.godot/h8x-notice-recovery/write-block"
	DirAccess.make_dir_recursive_absolute(blocked)
	c._store.path=blocked
	ui.encounter_notice.next.pressed.emit()
	for i:int in range(300):
		if not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	await process_frame
	expect(c.busy and c._failed_write and not c.save_error.is_empty(),"Failed acknowledgement write keeps all actions blocked")
	c.request_deal();c.request_stand()
	expect(c.engine.balance==balance and c.engine.round_number==1,"Blocked input cannot replay settlement or begin another hand")
	expect(FileAccess.get_file_as_bytes(c.save_path)==original,"Failed write preserves previous valid profile")
	c._store.path=c.save_path
	c.request_recovery_retry()
	await _idle(c,ui)
	var decoded:=SaveCodec.decode(SaveStore.new(c.save_path).read().data)
	expect(not decoded.has("error"),"Retry writes a valid current snapshot")
	if not decoded.has("error"):
		expect(decoded.engine.balance==balance and decoded.engine.round_number==1 and decoded.run.encounter.notice_cursor==cursor+1,"Retry stores the same payment and one acknowledgement")
		expect(decoded.run.encounter.queue.discovered==[10] and decoded.run.encounter.can_play(),"Discovery survives recovery and manual deal is unlocked")
	review.queue_free()
	await process_frame
	await process_frame

func _idle(c:GameController,ui:TableUI) -> void:
	for i:int in range(1800):
		if ui.presentation.sequences.active: ui.presentation.sequences.finish()
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(),"Recovery completes without unlocking on a save error")
