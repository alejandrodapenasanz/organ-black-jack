extends SceneTree

var checks: int = 0
var failures: int = 0
var table: Node
var c: GameController
var ui: TableUI
const PATH: String = "res://.godot/h6-check/profile.json"

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _load_table() -> void:
	table = (load("res://casino_table.tscn") as PackedScene).instantiate()
	c = table.get_node("GameController")
	c.save_path = PATH
	c.run_config = RunFixtures.fast_config()
	c.deal_delay = 0.01
	c.dealer_delay = 0.01
	c.intro_seconds = 0.03
	ui = table.get_node("Interface/TableUI")
	ui.result_hold_seconds = 0.1
	ui.collection_seconds = 0.1
	ui.collection_fade_seconds = 0.05
	root.add_child(table)
	await _idle()

func _idle() -> void:
	for i: int in range(1800):
		if ui.presentation.sequences.active: ui.presentation.sequences.finish()
		if not c.busy: break
		if not c.save_error.is_empty(): break
		await create_timer(0.01).timeout
	expect(not c.busy and c.save_error.is_empty(), "Action finishes without recovery or deadlock: " + c.save_error)
	await process_frame

func _checkpoint(label: String) -> void:
	var decoded := SaveCodec.decode(SaveStore.new(PATH).read().data)
	expect(not decoded.has("error"), label + " persisted valid: " + str(decoded.get("error", "OK")))
	if decoded.has("error"): return
	expect(decoded.run.phase == c.run.phase and decoded.engine.balance == c.engine.balance \
		and decoded.profile.credits == c.profile.credits and decoded.engine.deck._cursor == c.engine.deck._cursor, label + " atomic model snapshot")

func _reopen() -> void:
	table.queue_free()
	await process_frame
	await _load_table()

func _run() -> void:
	root.size = Vector2i(360, 640)
	var lobby := RunFixtures.lobby()
	expect(SaveStore.new(PATH).write(SaveCodec.encode(lobby.profile, lobby.engine, lobby.organs, OrganAbilitySystem.new(), lobby)) == "", "Seed isolated lobby")
	await _load_table()
	expect(c.run.phase == RunSession.Phase.LOBBY and ui.run_panel.primary.text == "INICIAR RUN", "New profile opens lobby")
	await _capture("lobby")
	c.request_deal()
	expect(c.engine.round_number == 0 and c.profile.credits == 0, "Lobby cannot deal or pay")
	ui.run_panel.primary.pressed.emit()
	c.request_run_start()
	c.request_deal()
	expect(c.run.serial == 1 and c.busy, "Double start guarded during intro")
	await _idle()
	expect(c.engine.balance == 20 and c.engine.economy.reserve == 4, "First dealer uses config")
	for rival: int in range(4):
		await _capture("dealer-%d" % (rival + 1))
		RunFixtures.prime(c.run, [1, 10, 13, 7])
		c.request_bet(c.engine.maximum_bet())
		if rival == 0:
			c.request_organ_selection(true)
			await _idle()
		c.request_deal()
		c.request_deal()
		c.request_run_extract()
		c.request_run_continue()
		expect(c.run.phase == RunSession.Phase.PLAYING and c.busy, "No decision before deal/resolution/collection finishes")
		await _idle()
		expect(ui.presentation.dealer_cards.is_empty() and ui.presentation.player_cards.is_empty(), "Physical cards fully removed")
		expect(c.engine.economy.reserve == 0 and c.run.defeated == rival + 1, "Exactly zero defeats rival once")
		_checkpoint("Rival %d" % rival)
		await _capture("defeated-%d" % (rival + 1))
		await _reopen()
		expect(ui.presentation.dealer_cards.is_empty() and not ui.presentation.physical_organ.visible, "Reopening collected state never restores old cards/organ")
		if rival < 3:
			expect(c.run.phase == RunSession.Phase.DECISION and ui.run_panel.secondary.visible, "Choice after rivals 1-3")
			var balance := c.engine.balance
			ui.run_panel.secondary.pressed.emit()
			c.request_run_continue()
			await _idle()
			expect(c.run.dealer_index == rival + 1 and c.engine.balance == balance, "One encounter advancement, all chips preserved")
			expect(c.profile.equipment.unit_at(&"eye").state == OrganInstance.State.AVAILABLE, "Cooldown released at new rival")
	expect(c.run.phase == RunSession.Phase.COMPLETED and c.profile.credits == 10, "Boss pays only net profit automatically")
	c.request_run_extract()
	c.request_run_continue()
	c.request_deal()
	expect(c.profile.credits == 10 and c.run.dealer_index == 3, "Final commands cannot duplicate payment or fifth dealer")
	c.request_run_workshop()
	expect(ui.inventory_panel.visible and c.can_manage_equipment(), "Outside run workshop available")
	c.request_shop_open()
	expect(ui.shop_panel.visible and c.shop.profile == c.profile, "Shop uses same permanent wallet")
	ui.shop_panel.hide()
	c.request_run_start()
	await _idle()
	expect(c.engine.balance == 20 and c.profile.credits == 10, "New run keeps earned credits")
	await _risk()
	table.queue_free()
	await process_frame
	print("RUN UI RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _risk() -> void:
	RunFixtures.prime(c.run, [10, 10, 7, 8, 2])
	c.request_deal()
	await _idle()
	expect(c.run.risk.status == RunRiskOffer.Status.PENDING and ui.run_panel.primary.visible, "Risk modal appears at first eligible total")
	await _capture("risk")
	var cursor := c.engine.deck._cursor
	c.request_hit()
	c.request_stand()
	c.request_organ_selection(true)
	c.request_organ_ability()
	expect(c.engine.deck._cursor == cursor and c.organs.committed == null, "Risk modal blocks incompatible commands")
	_checkpoint("Pending offer")
	await _reopen()
	expect(c.run.risk.status == RunRiskOffer.Status.PENDING and c.run.risk.draws == 1, "Reopening preserves offer without reroll")
	var next := c.engine.peek_next_card().id()
	ui.run_panel.primary.pressed.emit()
	c.request_risk(true)
	c.request_organ_ability()
	await _idle()
	expect(c.engine.deck._cursor == cursor + 1 and c.engine.player_hand.card_at(2).id() == next, "Accept draws exactly next real card once")
	_checkpoint("Accepted offer")
	await _reopen()
	c.request_stand()
	await _idle()
	expect(c.run.phase == RunSession.Phase.DECISION and c.engine.balance == 24, "x2 win capped by four-unit reserve")
	ui.run_panel.primary.pressed.emit()
	c.request_run_extract()
	expect(c.profile.credits == 11 and c.run.phase == RunSession.Phase.EXTRACTED, "Voluntary extraction adds one credit once")
	_checkpoint("Voluntary extraction")
	await _capture("extracted")

func _capture(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h6-run-%s.png" % label) == OK, "Real rendered evidence " + label)
