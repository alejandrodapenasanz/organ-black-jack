extends SceneTree

const PATH: String = "res://.godot/h6-process/profile.json"
var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func idle(c: GameController) -> void:
	for i: int in range(1000):
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(0.001).timeout
	expect(not c.busy and c.save_error.is_empty(), "Process resumes without recovery: " + c.save_error)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if "--prepare" in args:
		var config := RunFixtures.fast_config()
		config.credit_numerator = 100 # Explicit test rate, enough to buy using extracted funds.
		config.chip_denominator = 1
		var run := RunFixtures.start(config)
		run.profile.credits = 41
		RunFixtures.prime(run, [10, 10, 7, 8, 2])
		run.begin_hand()
		for i: int in range(4): run.engine.deal_next_card()
		run.organs.commit_during_turn(run.engine, run.profile.equipment.unit_at(&"eye").instance_id, false)
		var ability := OrganAbilitySystem.new()
		ability.activate(run.engine, run.organs, false)
		run.risk.consider(run.engine)
		expect(run.risk.status == RunRiskOffer.Status.PENDING, "Prepared pending offer after real peek")
		expect(SaveStore.new(PATH).write(SaveCodec.encode(run.profile, run.engine, run.organs, ability, run)) == "", "Prepared atomic process checkpoint")
	else:
		var c := GameController.new()
		c.table_path = NodePath("")
		c.runs_enabled = true
		c.persistence_enabled = true
		c.save_path = PATH
		c.run_config = RunFixtures.fast_config()
		c.deal_delay = 0.001
		c.dealer_delay = 0.001
		c.intro_seconds = 0.001
		root.add_child(c)
		await idle(c)
		if "--accept" in args:
			expect(c.run.risk.status == RunRiskOffer.Status.PENDING and c.run.risk.draws == 1, "New process retains one offer evaluation")
			var next := c.ability.revealed_card.id()
			var cursor := c.engine.deck._cursor
			c.request_risk(true)
			c.request_risk(true)
			await idle(c)
			expect(c.engine.deck._cursor == cursor + 1 and c.engine.player_hand.card_at(2).id() == next, "Required card equals saved peek exactly once")
			c.request_stand()
			await idle(c)
			expect(c.run.phase == RunSession.Phase.DECISION and c.profile.credits == 41, "Decision not yet converted to credits")
		elif "--extract" in args:
			expect(c.run.phase == RunSession.Phase.DECISION and c.engine.balance == 24, "New process retains collected victory")
			c.request_run_extract()
			c.request_run_extract()
			expect(c.profile.credits == 241 and c.run.summary.credits == 200, "Extraction credits add once to prior wallet")
			c.request_shop_selection(&"cybernetic_eye")
			var token: int = c.shop._pending.token
			c.request_shop_confirmation(token)
			c.request_shop_confirmation(token)
			expect(c.profile.credits == 166 and c.profile.inventory.units().size() == 2, "Extracted credits buy a real organ once")
		elif "--verify" in args:
			expect(c.run.phase == RunSession.Phase.EXTRACTED and c.profile.credits == 166 and c.profile.inventory.units().size() == 2, "Purchase and final reward persist into fourth process")
			c.request_run_extract()
			expect(c.profile.credits == 166, "Reopening never repays extraction")
			c.request_run_start()
			await idle(c)
			c.request_organ_selection(true)
			while c.run.phase == RunSession.Phase.PLAYING:
				RunFixtures.prime(c.run, [10, 1, 7, 13])
				c.request_bet(c.engine.maximum_bet())
				c.request_deal()
				await idle(c)
			expect(c.run.phase == RunSession.Phase.LOST and c.profile.credits == 166, "Next run defeat cannot erase permanent credits")
			expect(c.profile.inventory.units().size() == 1 and c.run.lost_organs.size() == 1, "Only wagered eye lost, stored purchase retained")
			c.request_replacement(&"eye")
			expect(c.profile.equipment.unit_at(&"eye").definition.is_basic and c.profile.credits == 166, "Free basic remains available outside defeated run")
		else:
			expect(false, "Specify --prepare, --accept, --extract or --verify")
		expect(not SaveCodec.decode(SaveStore.new(PATH).read().data).has("error"), "Final saved state valid")
		c.queue_free()
		await process_frame
	print("RUN PROCESS RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
