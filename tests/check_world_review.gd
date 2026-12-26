extends SceneTree

var checks: int = 0
var failures: int = 0
var review: Node
var hub: WorldHub
var c: GameController

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func open(index: int, resume: bool = false) -> void:
	review = load("res://tests/world_review.gd").new()
	review.scenario = index
	review.resume_saved = resume
	review.review_directory = "res://.godot/h7-review-check"
	review.fast_tests = true
	root.add_child(review)
	hub = review.hub
	c = review.controller
	await idle()
	expect(c.save_path != SaveStore.DEFAULT_PATH, "F6 uses isolated profile")

func idle() -> void:
	for i: int in range(1500):
		if hub.table_ui.presentation.sequences.active: hub.table_ui.presentation.sequences.finish()
		if (not c.busy and not hub._transitioning) or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(), "Review action completes: " + c.save_error)
	await process_frame
	await process_frame

func close() -> void:
	expect(not SaveCodec.decode(SaveStore.new(c.save_path).read().data).has("error"), "Review checkpoint valid")
	review.queue_free()
	await process_frame
	await process_frame

func capture(name: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h7-review-" + name + ".png") == OK, "Real review capture " + name)

func _run() -> void:
	root.content_scale_size = Vector2i(1080,1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(450,800)
	await open(0)
	expect(hub.map_view.visible and c.run.serial == 0 and c.profile.credits == 0, "Normal review map starts with no gifts or run")
	await capture("map-production")
	hub.select_location(&"casino_01")
	hub.activate_selected()
	await idle()
	await idle()
	for rival: int in range(4):
		var hands := 0
		while c.run.phase == RunSession.Phase.PLAYING and hands < 10:
			hands += 1
			review.prepare_hand(true)
			c.request_deal()
			await idle()
		if rival < 3:
			expect(c.run.phase == RunSession.Phase.DECISION, "Production-balance rival defeated")
			c.request_run_continue()
			await idle()
	expect(c.run.phase == RunSession.Phase.COMPLETED and c.engine.balance == 900 and c.profile.credits == 175, "Unchanged H6 balance: 450 final chips, 175 credits")
	await capture("boss-result")
	hub.table_ui.run_panel.primary.pressed.emit()
	await idle()
	expect(hub.map_view.visible and c.profile.credits == 175, "Boss result returns to map once")
	await capture("map-earned-credits")
	hub.select_location(&"workshop")
	hub.activate_selected()
	await idle()
	c.request_shop_open()
	c.request_shop_selection(&"cybernetic_eye")
	c.request_shop_confirmation(c.shop._pending.token)
	expect(c.profile.credits == 100 and c.profile.inventory.units().size() == 2, "Real earned credits buy persistent eye")
	await capture("shop-earned-credits")
	await close()
	await open(0,true)
	expect(hub.map_view.visible and c.profile.credits == 100 and c.profile.inventory.units().size() == 2, "Resume Saved preserves purchase and map")
	await close()
	for scenario: int in range(1,9):
		await open(scenario)
		match scenario:
			1:
				hub.select_location(&"dev_workshop_access")
				await idle()
				await capture("unlock-dev")
				hub.confirm_unlock()
				hub.confirm_unlock()
				expect(c.profile.credits == 75 and c.profile.world_unlocked.size() == 3, "DEV unlock paid once")
				review.reset_unlocks()
				expect(c.profile.credits == 75 and c.profile.world_unlocked == WorldUnlocks.INITIAL and c.profile.inventory.units().size() == 1, "DEV reset only access, never refund or replace inventory")
			2:
				hub.select_location(&"dev_workshop_access")
				expect(hub._confirm.disabled and c.profile.credits == 50, "Insufficient-funds review blocked")
				await capture("insufficient")
			3:
				hub.select_location(&"casino_01")
				hub.activate_selected()
				await idle()
				await idle()
				c.request_organ_selection(true)
				await idle()
				review.prepare_hand(false)
				c.request_deal()
				await idle()
				expect(c.run.phase == RunSession.Phase.LOST and c.profile.inventory.units().is_empty() and c.profile.credits == 81, "Loss removes only special, preserves previous credits")
				hub.return_to_map()
				await idle()
				hub.select_location(&"workshop")
				hub.activate_selected()
				await idle()
				c.request_replacement(&"eye")
				expect(c.profile.equipment.unit_at(&"eye").definition.is_basic, "Free basic works in map workshop")
				await capture("basic-after-loss")
			4:
				expect(hub.screen == WorldHub.Screen.TABLE and c.run.phase == RunSession.Phase.LEGACY and c.ability.revealed_card != null, "Legacy review retains used eye")
				await capture("legacy-eye")
			5:
				expect(hub.screen == WorldHub.Screen.TABLE and c.run.phase == RunSession.Phase.PLAYING and c.engine.player_hand.total() == 13, "Active review resumes actual hand")
				var peek := c.ability.revealed_card.id()
				c.request_hit()
				await idle()
				expect(c.engine.player_hand.card_at(2).id() == peek and c.run.risk.status == RunRiskOffer.Status.PENDING, "Real next card then H6 offer")
				await capture("risk-resumed")
			6:
				expect(hub.map_view.visible and c.profile.credits == 1 and c.run.phase == RunSession.Phase.EXTRACTED, "Terminal restart map, no duplicate credit")
			7:
				expect(hub.map_view.visible and c.run.phase == RunSession.Phase.COMPLETED and c.profile.credits == 10, "Final victory fixture starts on map with single receipt")
			8:
				expect(hub.map_view.visible and c.run.phase == RunSession.Phase.LOST and c.profile.inventory.units().is_empty(), "Saved loss fixture keeps actual lost eye absent")
		await close()
	print("WORLD REVIEW RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
