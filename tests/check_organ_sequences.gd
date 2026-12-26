extends SceneTree

var checks: int=0
var failures: int=0
var review: Node
var c: GameController
var capture: bool=false
var directory: String

func _initialize() -> void:
	capture="--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	directory="res://.godot/h5-sequences-%d"%Time.get_ticks_usec()
	_run.call_deferred()

func _run() -> void:
	root.content_scale_size=Vector2i(1080,1920)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size=Vector2i(450,800)
	for index: int in [0,2,3,4,5,7]:await _round(index)
	await _interruptions()
	print("ORGAN SEQUENCES RESULT: %d checks, %d failures"%[checks,failures])
	quit(0 if failures==0 else 1)

func _open(index: int, resume: bool=false) -> void:
	review=(load("res://tests/visual_review.tscn") as PackedScene).instantiate()
	review.scenario=index
	review.review_directory=directory
	review.resume_saved=resume
	root.add_child(review)
	c=review.controller
	await process_frame
	await process_frame

func _close() -> void:
	review.queue_free()
	await process_frame
	await process_frame

func _round(index: int) -> void:
	await _open(index)
	var seq:=c._table.presentation.sequences
	var id: StringName=c.eye.instance_id
	var balance: int=c.engine.balance
	if index!=7:
		c.request_deal()
		await _idle()
	c.request_organ_selection(true)
	_check(seq.active and c.busy,"accepted wager locks incompatible actions")
	var before:=_snapshot()
	for i: int in range(3):
		c.request_organ_selection(true)
		c.request_organ_ability()
		c.request_deal()
		c.request_hit()
		c.request_stand()
	_check(_snapshot()==before and seq.played_count==1,"duplicate inputs cannot change accepted command or start another sequence")
	if index==0:
		for frame: int in range(3):
			await create_timer(.3).timeout
			await _shot("wager-%d"%frame)
	await _idle()
	_check(seq.blood.visible and c._table.presentation.physical_organ.visible,"eye and localized stain remain on tray")
	if index==0 and capture:
		var camera:=c._table.presentation.room.camera
		camera.position=c._table.presentation.room.eye_tray.global_position+Vector3(0,.95,1.05)
		camera._target=c._table.presentation.room.eye_tray.global_position+Vector3(0,.12,0)
		await process_frame
		await _shot("eye-tray-detail")
		camera.reset()
	_check(c._table.presentation.room.camera.position.is_equal_approx(c._table.presentation.room.camera.base_position),"wager camera returns")
	if index==7:
		c.request_deal()
	else:
		var next: int=c.engine.deck.peek().id()
		var remaining: int=c.engine.deck.remaining()
		c.request_organ_ability()
		_check(seq.active and seq.kind==&"ability" and seq.revealed_card_id==next,"X-RAY uses the actual activated card")
		before=_snapshot()
		c.request_organ_ability()
		c.request_hit()
		c.request_stand()
		_check(before==_snapshot() and remaining==c.engine.deck.remaining(),"X-RAY and duplicate actions never draw or change RNG")
		if index==0:
			await create_timer(.65).timeout
			await _shot("xray")
		if index==3:
			await process_frame
			for pressed: bool in [true,false]:
				var event:=InputEventMouseButton.new()
				event.position=seq._skip.get_global_rect().get_center()
				event.button_index=MOUSE_BUTTON_LEFT
				event.pressed=pressed
				root.push_input(event,true)
			_check(not seq.active,"real OMITIR click ends sequence once")
		if index==4:seq.cancel()
		await _idle()
		_check(not seq._vision.visible and not seq._skip.visible,"X-RAY cleans up after normal skip or cancellation")
		if index==2:
			c.request_hit()
			await _idle()
			_check(c.engine.player_hand.card_at(2).id()==next,"next draw matches X-RAY prediction")
		c.request_stand()
	await _until(func() -> bool:return seq.active and seq.kind in [&"loss",&"keep"])
	before=_snapshot()
	var result: int=c.organs.last_result
	_check(c.organs.committed==null and not c.organs.hand_open,"organ result is already settled before cinematic")
	c.request_deal()
	c.request_organ_selection(true)
	c._table.presentation.result(c.engine)
	_check(before==_snapshot(),"resolution visuals cannot settle twice")
	if index in [0,3,4]:
		await create_timer(.3).timeout
		await _shot("resolution-%d"%index)
	if index==4:seq.finish()
	await _idle()
	_check(c.engine.balance==balance+c.engine.last_return-c.engine.last_bet,"net payout exactly once")
	_check(not c._table.presentation.physical_organ.visible and c._table.presentation.player_cards.is_empty(),"table clears cards and organ before next bet")
	if result in [OrganWagerSystem.Result.LOST,OrganWagerSystem.Result.PUSH_LOST]:
		_check(c.profile.inventory.find(id)==null and c.profile.equipment.unit_at(&"eye")==null,"loss removes real unit and equipment")
	else:
		_check(c.profile.inventory.find(id)!=null,"conservation retains real owned instance")
		_check(c.eye.state==OrganInstance.State.AVAILABLE if index==3 else c.eye.state==OrganInstance.State.COOLDOWN,"PUSH keeps availability; win applies cooldown")
	_check(c.organs.push_draws==(1 if index in [3,4] else 0),"PUSH toss occurs once only")
	_check(c.engine.state==(BlackjackEngine.State.GAME_OVER if index==5 else BlackjackEngine.State.BETTING),"automatic betting or GAME OVER after animations")
	before=_snapshot()
	await _close()
	await _open(index,true)
	_check(_snapshot()==before and not c._table.presentation.sequences.active,"reload cannot replay rewards or transient sequences")
	await _close()

func _interruptions() -> void:
	await _open(0)
	c.request_organ_selection(true)
	var before:=_snapshot()
	await create_timer(.18).timeout
	await _close()
	await _open(0,true)
	_check(_snapshot()==before and not c.busy,"close during wager preserves selected instance and releases transient lock")
	c.request_organ_selection(false)
	await _idle()
	_check(c.organs.selected_id==&"" and c.profile.inventory.units().size()==1,"pre-deal return remains reversible without duplicate")
	c.request_deal()
	await _idle()
	c.request_organ_selection(true)
	await _idle()
	c.request_organ_ability()
	before=_snapshot()
	await create_timer(.18).timeout
	await _close()
	await _open(0,true)
	_check(_snapshot()==before and not c.busy and c.ability.revealed_card!=null,"close during X-RAY preserves used ability and actual card without replay")
	c.request_organ_ability()
	_check(not c._table.presentation.sequences.active and before==_snapshot(),"reopened ability cannot activate twice")
	await _close()

func _snapshot() -> String:
	return JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))

func _idle() -> void:
	await _until(func() -> bool:return not c.busy)

func _until(predicate: Callable) -> void:
	var end: int=Time.get_ticks_msec()+12000
	while not predicate.call() and Time.get_ticks_msec()<end:await process_frame
	_check(predicate.call(),"sequence completes within deadline")

func _shot(label: String) -> void:
	if not capture:return
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://.godot/h5-ref-"+label+".png")==OK,"capture "+label)

func _check(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
