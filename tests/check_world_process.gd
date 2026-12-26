extends SceneTree

const PATH := "res://.godot/h7-process/profile.json"
var checks: int = 0
var failures: int = 0
var hub: WorldHub
var c: GameController

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func idle() -> void:
	for i: int in range(1000):
		if hub.table_ui.presentation.sequences.active: hub.table_ui.presentation.sequences.finish()
		if (not c.busy and not hub._transitioning) or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(), "Resumable process: " + c.save_error)
	await process_frame
	await process_frame

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if "--prepare" in args:
		var run := RunFixtures.lobby()
		run.profile.credits = 300 # Explicit isolated fixture; never production funds.
		expect(SaveStore.new(PATH).write(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)).is_empty(), "Prepare v3 profile")
	hub = (load("res://world_hub.tscn") as PackedScene).instantiate()
	hub.transition_seconds = .001
	hub.save_path = PATH
	hub.catalog = load("res://tests/run_world_tests.gd").development_catalog()
	root.add_child(hub)
	c = hub.controller
	c.deal_delay = .001
	c.dealer_delay = .001
	c.intro_seconds = .001
	hub.table_ui.result_hold_seconds = .05
	hub.table_ui.collection_seconds = .05
	hub.table_ui.collection_fade_seconds = .01
	await idle()
	if "--prepare" in args:
		expect(hub.map_view.visible and c.profile.credits == 300 and c.run.serial == 0, "Launch map, no automatic run")
	elif "--shop" in args:
		hub.select_location(&"workshop")
		hub.activate_selected()
		await idle()
		c.request_shop_open()
		c.request_shop_selection(&"cybernetic_eye")
		var token: int = c.shop._pending.token
		c.request_shop_confirmation(token)
		c.request_shop_confirmation(token)
		c.request_shop_back()
		c.request_equip(c.profile.inventory.units().back().instance_id, &"eye")
		hub.return_to_map()
		await idle()
		hub.select_location(&"dev_workshop_access")
		hub.confirm_unlock()
		hub.confirm_unlock()
		expect(c.profile.credits == 125 and c.profile.inventory.units().size() == 2 and c.profile.equipment.unit_at(&"eye").instance_id == &"organ_000002", "Buy, equip and unlock once")
	elif "--start" in args:
		expect(hub.map_view.visible and c.profile.credits == 125 and &"dev_workshop_access" in c.profile.world_unlocked, "New process retains world and wallet")
		c.run_config = RunFixtures.fast_config()
		c.run_config.credit_numerator = 100
		c.run_config.chip_denominator = 1
		hub.select_location(&"casino_01")
		hub.activate_selected()
		await idle()
		hub.select_location(&"casino_01")
		hub.activate_selected()
		await idle()
		await idle()
		RunFixtures.prime(c.run, [10,10,3,8,4,2])
		c.request_deal()
		await idle()
		c.request_organ_selection(true)
		await idle()
		c.request_organ_ability()
		await idle()
		expect(c.run.serial == 1 and c.organs.committed != null and c.organs.committed.instance_id == &"organ_000002", "Exactly one run uses purchased equipped eye")
		expect(c.ability.revealed_card != null, "Late committed eye reveals a real card")
		if c.ability.revealed_card == null:
			quit(1)
			return
		var peek := c.ability.revealed_card.id()
		c.request_hit()
		await idle()
		expect(c.engine.player_hand.card_at(2).id() == peek, "X-RAY matches actual next draw")
		expect(c.run.risk.status == RunRiskOffer.Status.PENDING and c.ability.used_hand_id == c.engine.round_number, "Active hand persists pending risk and already-used eye")
	elif "--accept" in args:
		expect(hub.screen == WorldHub.Screen.TABLE and c.run.risk.status == RunRiskOffer.Status.PENDING and c.run.risk.draws == 1, "Active run resumes single evaluated offer")
		expect(c.ability.used_hand_id == c.engine.round_number and c.organs.committed != null, "Used ability and wager survive process")
		var next := c.engine.peek_next_card().id()
		var cursor := c.engine.deck._cursor
		c.request_risk(true)
		c.request_risk(true)
		await idle()
		expect(c.engine.deck._cursor == cursor + 1 and c.engine.player_hand.card_at(3).id() == next, "Required draw consumes saved next card once")
		c.request_stand()
		await idle()
		expect(c.run.phase == RunSession.Phase.DECISION and c.profile.credits == 125, "Victory awaits player decision without converting credits")
	elif "--extract" in args:
		c.request_run_extract()
		c.request_run_extract()
		hub.table_ui.run_panel.primary.pressed.emit()
		await idle()
		expect(hub.map_view.visible and c.profile.credits == 325 and c.run.summary.credits == 200, "Extract once, return map")
	elif "--loss" in args:
		expect(hub.map_view.visible and c.profile.credits == 325 and c.profile.inventory.units().size() == 2, "Terminal reload preserves receipt and both eyes")
		c.run_config = RunFixtures.fast_config()
		hub.select_location(&"casino_01")
		hub.activate_selected()
		await idle()
		await idle()
		c.request_organ_selection(true)
		await idle()
		while c.run.phase == RunSession.Phase.PLAYING:
			RunFixtures.prime(c.run, [10,1,7,13])
			c.request_bet(c.engine.maximum_bet())
			c.request_deal()
			await idle()
		hub.return_to_map()
		await idle()
		hub.select_location(&"workshop")
		hub.activate_selected()
		await idle()
		c.request_replacement(&"eye")
		expect(c.profile.inventory.find(&"organ_000002") == null and c.profile.inventory.units().size() == 2 and c.profile.equipment.unit_at(&"eye").definition.is_basic, "Only wagered purchase lost, stored eye retained, basic installed")
	elif "--verify" in args:
		expect(hub.map_view.visible and c.profile.credits == 325 and c.run.serial == 2, "Seventh process retains credits and no automatic third run")
		expect(c.profile.inventory.find(&"organ_000002") == null and c.profile.equipment.unit_at(&"eye").definition.is_basic, "No resurrection across processes")
		expect(&"dev_workshop_access" in c.profile.world_unlocked, "Permanent unlock survives loss and restart")
	else:
		expect(false, "Specify process stage")
	expect(not SaveCodec.decode(SaveStore.new(PATH).read().data).has("error"), "Final v4 checkpoint valid")
	hub.queue_free()
	await process_frame
	print("WORLD PROCESS RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
