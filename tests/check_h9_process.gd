extends SceneTree
var checks:int=0
var failures:int=0
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok: failures+=1;push_error(label)
func _run() -> void:
	var args:=OS.get_cmdline_user_args()
	var review=(load("res://tests/family_review.tscn") as PackedScene).instantiate()
	review.scenario=6;review.resume_saved="--prepare" not in args;review.fast_tests=true
	review.review_directory="res://.godot/h9-process";root.add_child(review)
	var c:GameController=review.controller
	for i:int in range(500):
		if not c.busy: break
		await create_timer(.01).timeout
	expect(c.save_error.is_empty(),"Separate process restores valid profile")
	if "--prepare" in args:
		RunFixtures.prime(c.run,[10,10,7,8]);c.request_deal()
		for i:int in range(500):
			if not c.busy: break
			await create_timer(.01).timeout
		c.request_collar_pause(true)
		expect(c.engine.state==BlackjackEngine.State.PLAYER_TURN and c.run.clock().paused,"Persist active paused duel before actual process exit")
	else:
		expect(c.run.phase==RunSession.Phase.LOST and c.run.clock().abandoned,"New process applies durable abandonment")
		expect(c.profile.credits==0 and c.engine.balance==200 and c.engine.economy.cancellations.size()==1,"Refund unique, no extraction or replay")
		expect(c.profile.inventory.units().size()==1 and c.organs.push_draws==0,"No fabricated organ loss or lottery")
	var copy:=SaveCodec.decode(SaveStore.new(c.save_path).read().data)
	expect(not copy.has("error"),"Checkpoint valid after process operation")
	review.queue_free();await process_frame;await process_frame
	print("H9 PROCESS RESULT: %d checks, %d failures"%[checks,failures]);quit(0 if failures==0 else 1)
