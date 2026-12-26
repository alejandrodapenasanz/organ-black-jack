extends SceneTree

var checks: int = 0
var failures: int = 0
var review: Node
var c: GameController
var ui: TableUI

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func load_case(index: int, rival: int = 1) -> void:
	review = load("res://tests/run_review.gd").new()
	review.scenario = index
	review.starting_dealer = rival
	review.review_directory = "res://.godot/h6-review-check"
	review.fast_tests = true
	root.add_child(review)
	c = review.controller
	ui = c._table
	await idle()
	expect(c.save_path != SaveStore.DEFAULT_PATH, "Review uses isolated profile")

func idle() -> void:
	for i: int in range(1500):
		if ui.presentation.sequences.active: ui.presentation.sequences.finish()
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(0.005).timeout
	expect(not c.busy and c.save_error.is_empty(), "Review action finished: " + c.save_error)
	await process_frame

func close_case() -> void:
	var saved := SaveCodec.decode(SaveStore.new(c.save_path).read().data)
	expect(not saved.has("error"), "Review leaves valid resumable state: " + str(saved.get("error", "OK")))
	review.queue_free()
	await process_frame

func capture(name: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h6-review-%s.png" % name) == OK, "Rendered review capture " + name)

func _run() -> void:
	root.size = Vector2i(360, 640)
	await load_case(0)
	ui.run_panel.primary.pressed.emit()
	await idle()
	for index: int in range(4):
		await capture("rival-%d" % (index + 1))
		var hands: int = 0
		while c.run.phase == RunSession.Phase.PLAYING and hands < 10:
			hands += 1
			review.prepare_hand(true)
			ui.get_node("%PrimaryAction").pressed.emit()
			await idle()
		if c.run.phase == RunSession.Phase.PLAYING:
			expect(false, "Development fixture failed to finish rival within ten hands")
			review.queue_free()
			await process_frame
			quit(1)
			return
		if index < 3:
			expect(c.run.phase == RunSession.Phase.DECISION, "Complete real-balance demo reaches each decision")
			ui.run_panel.secondary.pressed.emit()
			await idle()
	expect(c.run.phase == RunSession.Phase.COMPLETED and c.engine.balance == 900 \
		and c.profile.credits == 175, "Real provisional balance: 450 final chips, 175 credits")
	await capture("boss-result")
	for dimensions: Vector2i in [Vector2i(360,640), Vector2i(390,844), Vector2i(450,800), Vector2i(768,1024), Vector2i(1280,720)]:
		root.size = dimensions
		await process_frame
		await process_frame
		var bounds := Rect2(Vector2.ZERO, ui.size)
		expect(bounds.encloses(ui.run_panel.panel.get_rect()), "Run panel fits " + str(dimensions))
		expect(ui.run_panel.primary.size.x <= ui.run_panel.panel.size.x and ui.run_panel.primary.size.y >= 100, "Accessible controls fit " + str(dimensions))
		await capture("layout-%dx%d" % [dimensions.x, dimensions.y])
	root.size = Vector2i(360,640)
	c.request_run_workshop()
	c.request_shop_open()
	c.request_shop_selection(&"cybernetic_eye")
	var token: int = c.shop._pending.token
	c.request_shop_confirmation(token)
	expect(c.profile.credits == 100 and c.profile.inventory.units().size() == 2, "Boss extraction buys real eye in shared shop")
	await capture("shop-earned-credits")
	await close_case()
	for index: int in range(1, 8):
		await load_case(index)
		if index == 7:
			expect(c.run.phase == RunSession.Phase.LEGACY and c.ability.revealed_card != null, "Legacy demo resumes actual used eye")
			c.request_stand()
			await idle()
			ui.run_panel.legacy_start.pressed.emit()
			await capture("legacy-confirmation")
			ui.run_panel.secondary.pressed.emit()
			expect(c.run.phase == RunSession.Phase.LEGACY and not ui.run_panel._confirm_legacy, "Cancelling migration preserves table")
			ui.run_panel.legacy_start.pressed.emit()
			ui.run_panel.primary.pressed.emit()
			await idle()
			expect(c.run.phase == RunSession.Phase.PLAYING and c.profile.inventory.units().is_empty(), "Confirmed migration preserves loss")
		else:
			if index in [3, 4, 5, 6]:
				c.request_organ_selection(true)
				await idle()
			if index == 1:
				expect(ui.get_node("%DecreaseBet").disabled and ui.get_node("%IncreaseBet").disabled, "Forced rival residual locks both bet buttons")
				await capture("residual")
			c.request_deal()
			await idle()
			if index == 4:
				expect(c.run.risk.status == RunRiskOffer.Status.PENDING and ui.run_panel.detail.text.contains("17"), "Risk decision shows current public total")
				await capture("risk-total")
				c.request_risk(true)
				await idle()
				var cursor := c.engine.deck._cursor
				c.request_organ_ability()
				await idle()
				expect(c.ability.revealed_card == c.engine.peek_next_card() and c.engine.deck._cursor == cursor, "Eye usable after required draw, real non-consuming peek")
			if c.engine.state == BlackjackEngine.State.PLAYER_TURN:
				c.request_stand()
				await idle()
			match index:
				1: expect(c.run.phase == RunSession.Phase.DECISION and c.engine.balance == 206, "3-chip residual victory")
				2: expect(c.run.phase == RunSession.Phase.DECISION and c.engine.balance == 224 and c.engine.economy.receipt.capped, "11-chip natural capped to rival's 12")
				3:
					expect(c.run.phase == RunSession.Phase.LOST and c.profile.credits == 81 and c.profile.inventory.units().is_empty(), "Run loss retains credits and lost eye")
					await capture("lost")
					c.request_replacement(&"eye")
					expect(c.profile.equipment.unit_at(&"eye").definition.is_basic, "Defeated run permits free replacement")
					c.request_run_workshop()
					await capture("replacement")
				4: expect(c.organs.last_result == OrganWagerSystem.Result.WIN_COOLDOWN, "Risk win preserves ordinary organ cooldown")
				5: expect(c.organs.last_result == OrganWagerSystem.Result.PUSH_AVAILABLE and c.organs.push_draws == 1, "Fair PUSH fixture keeps once without cooldown")
				6: expect(c.organs.last_result == OrganWagerSystem.Result.PUSH_LOST and c.organs.push_draws == 1, "Fair PUSH fixture loses once")
		await close_case()
	await load_case(0, 4)
	expect(c.run.dealer_index == 3 and c.run.defeated == 3 and c.engine.balance == 600, "Selecting boss fixture simulates prior real transfers")
	await close_case()
	print("RUN REVIEW RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
