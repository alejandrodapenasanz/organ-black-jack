extends SceneTree
var failures: int=0
var checks: int=0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size=Vector2i(450,800)
	root.content_scale_size=Vector2i(1080,1920)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var review: Node=(load("res://tests/shop_review.tscn") as PackedScene).instantiate()
	review.review_directory="res://.godot/h5-preview"
	root.add_child(review)
	var c: GameController=review.controller
	await create_timer(.4).timeout
	_check(c._table.presentation!=null,"physical presentation attached")
	if c._table.presentation==null:
		quit(1);return
	await _capture("betting")
	c.request_deal()
	await _idle(c)
	c.request_organ_selection(true)
	await _idle(c)
	c.request_organ_ability()
	await _idle(c)
	await create_timer(.6).timeout
	_check(c._table.presentation.dealer_cards.size()==2,"two dealer cards in 3D")
	_check(c._table.presentation.player_cards.size()==2,"two player cards in 3D")
	_check(c._table.presentation.dealer_cards[1].face_down,"dealer hole card hidden")
	_check(c._table.presentation.physical_organ.visible,"committed organ on tray")
	await _capture("player")
	c.request_stand()
	await _idle(c)
	_check(c._table.presentation.player_cards.is_empty(),"physical cards collected")
	_check(c.engine.balance==80,"same single blackjack payment")
	await _capture("cleared")
	review.queue_free()
	await process_frame
	await process_frame
	print("H5 PREVIEW RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)

func _idle(c: GameController) -> void:
	for i: int in range(2000):
		await process_frame
		if not c.busy:return
	_check(false,"controller idle timeout")

func _capture(label: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/h5-preview-"+label+".png")

func _check(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

