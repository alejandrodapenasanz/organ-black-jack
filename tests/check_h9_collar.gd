extends SceneTree
const PATH:String="res://.godot/h9-collar-ui/profile.json"
var checks:int=0
var failures:int=0
var table:Node
var c:GameController
var ui:TableUI
func _initialize() -> void: _run.call_deferred()
func expect(ok:bool,label:String) -> void:
	checks+=1
	if not ok: failures+=1;push_error(label)
func open_table(fresh:bool=true) -> void:
	if fresh: expect(SaveStore.new(PATH).write(FamilyFixtures.snapshot(FamilyFixtures.Family.COLLAR)).is_empty(),"Isolated Collar profile seeded")
	table=(load("res://casino_table.tscn") as PackedScene).instantiate()
	c=table.get_node("GameController");ui=table.get_node("Interface/TableUI")
	c.save_path=PATH;c.development_encounters=true;c.intro_seconds=.01;c.deal_delay=.02;c.dealer_delay=.02
	ui.result_hold_seconds=.1;ui.collection_seconds=.1;ui.collection_fade_seconds=.05
	root.add_child(table)
	await idle()
func idle() -> void:
	for i:int in range(500):
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(.01).timeout
	expect(not c.busy and c.save_error.is_empty(),"Controller finishes without recovery: "+c.save_error)
func checked_save() -> void:
	var copy:=SaveCodec.decode(SaveStore.new(PATH).read().data)
	expect(not copy.has("error"),"Controller snapshot valid: "+str(copy.get("error","")))
func close_table() -> void:
	table.queue_free();await process_frame;await process_frame
func capture(name:String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h9-collar-"+name+".png")==OK,"Real rendered capture "+name)
func _run() -> void:
	root.size=Vector2i(390,844);root.content_scale_size=Vector2i(1080,1920);root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	await open_table()
	RunFixtures.prime(c.run,[10,10,7,8]);c.request_deal();await idle()
	expect(c.engine.state==BlackjackEngine.State.PLAYER_TURN and ui.encounter_hud.clock_label.visible,"Clock and legal player decision visible")
	c.request_collar_pause(true)
	var ms:=c.run.clock().remaining_ms;var decision:=c.run.clock().decision_ms
	await create_timer(.15).timeout
	c.request_hit()
	expect(c.run.clock().remaining_ms==ms and c.run.clock().decision_ms==decision and c.engine.player_hand.count()==2,"Paused tree freezes timers and rejects HIT")
	await capture("paused")
	ui.encounter_hud.family_action.pressed.emit()
	expect(not paused and not c.run.clock().paused,"Resume button works while tree paused")
	# Actual wall-clock wait, not a shortened duration in the configuration.
	await create_timer(5.2).timeout
	await idle()
	expect(c.engine.round_number==1 and c.engine.outcome==BlackjackEngine.Outcome.DEALER_WIN,"Five real seconds trigger exactly one stand and settlement")
	checked_save()
	await create_timer(2.1).timeout
	await idle()
	expect(c.engine.round_number==2 and c.organs.committed==null,"Two-second automatic next hand; no automatic organ commitment")
	c.request_collar_pause(true);await capture("clock");checked_save()
	await close_table();await open_table(false)
	expect(c.run.phase==RunSession.Phase.LOST and c.run.clock().abandoned,"Reopening active paused Collar applies abandonment")
	checked_save();var credits:=c.profile.credits
	await close_table();await open_table(false)
	expect(c.run.phase==RunSession.Phase.LOST and c.profile.credits==credits,"Second reopen does not repeat abandonment or grant credits")
	await close_table();await open_table()
	c.deal_delay=.25;RunFixtures.prime(c.run,[10,10,7,8]);c.request_deal()
	c._advance_clock_elapsed(60000)
	expect(c.run.clock().mode==CollarObjective.ClockMode.SUDDEN_DEATH and c.engine.balance==200,"Timeout in deal refunds and reaches sudden death")
	c.request_collar_pause(true);await create_timer(.4).timeout
	expect(c.engine.round_number==1 and c.engine.committed_bet==0 and not c.busy,"Old deal coroutine cannot act after timeout")
	expect(ui.presentation.player_cards.is_empty() and ui.presentation.dealer_cards.is_empty(),"Timeout removes all visual cards")
	checked_save();await capture("sudden")
	await close_table();await open_table()
	RunFixtures.prime(c.run,[1,9,13,7]);ui.result_hold_seconds=1
	c.request_deal()
	for i:int in range(100):
		if ui.resolution_phase==TableUI.ResolutionPhase.RESULT: break
		await create_timer(.01).timeout
	c._advance_clock_elapsed(60000)
	await create_timer(.2).timeout
	expect(c.run.phase==RunSession.Phase.DECISION and c.engine.balance==230,"Timeout during result preserves natural payout once")
	expect(not c.busy and ui.presentation.player_cards.is_empty(),"Interrupted result animation leaves no deadlock or cards")
	checked_save();await capture("terminal")
	await close_table()
	await open_table()
	RunFixtures.prime(c.run,[10,10,3,8,2]);c.request_deal();await idle()
	c.request_organ_selection(true);await idle()
	var cursor:=c.engine.deck._cursor;var remaining:=c.run.clock().remaining_ms
	c.request_organ_ability()
	await create_timer(.15).timeout
	expect(c.run.clock().remaining_ms<remaining and c.engine.deck._cursor==cursor,"X-RAY consumes real time without consuming a card")
	expect(c.ability.revealed_card==c.engine.deck.peek(),"X-RAY shows actual next card during Collar")
	c.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	expect(c.run.clock().paused and paused,"Background requires explicit resume")
	c.request_collar_pause();c._advance_clock_elapsed(60000)
	await create_timer(.1).timeout
	expect(not c.busy and not ui.presentation.sequences.active,"Timeout safely cancels active X-RAY")
	checked_save();await close_table()
	if "--wall-clock" in OS.get_cmdline_user_args():
		await open_table();c.deal_delay=65.0
		RunFixtures.prime(c.run,[10,10,7,8]);c.request_deal()
		await create_timer(60.2).timeout
		expect(c.run.clock().mode==CollarObjective.ClockMode.SUDDEN_DEATH and c.engine.balance==200 and c.engine.round_number==1,"Sixty real seconds during long animation refund once, then sudden death")
		checked_save();await close_table()
	print("H9 COLLAR UI RESULT: %d checks, %d failures"%[checks,failures]);quit(0 if failures==0 else 1)
