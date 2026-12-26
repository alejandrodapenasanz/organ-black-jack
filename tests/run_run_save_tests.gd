extends SceneTree

var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func snapshot(run: RunSession, ability: OrganAbilitySystem = null) -> Dictionary:
	return SaveCodec.encode(run.profile, run.engine, run.organs, ability if ability != null else OrganAbilitySystem.new(), run)

func check_save(run: RunSession, label: String, ability: OrganAbilitySystem = null) -> RunSession:
	var data := snapshot(run, ability)
	var decoded := SaveCodec.decode(JSON.parse_string(JSON.stringify(data)))
	expect(not decoded.has("error"), label + ": " + str(decoded.get("error", "OK")))
	if decoded.has("error"): return run
	var again := SaveCodec.encode(decoded.profile, decoded.engine, decoded.organs, decoded.ability, decoded.run)
	expect(data == again, label + " roundtrip exact, including RNG/deck/receipt")
	return decoded.run

func _run() -> void:
	check_save(RunFixtures.lobby(), "Empty lobby")
	var run := RunFixtures.start()
	run = check_save(run, "Initial betting")
	for rival: int in range(4):
		run.engine.deck = RunFixtures.deck([1, 10, 13, 7])
		run.engine.select_bet(run.engine.maximum_bet())
		var unit := run.profile.equipment.unit_at(&"eye")
		run.organs.select([unit.instance_id])
		run.begin_hand()
		for card: int in range(4):
			run = check_save(run, "Deal %d/%d" % [rival, card])
			run.engine.deal_next_card()
		run.organs.settle(run.engine.round_number, run.engine.outcome)
		run = check_save(run, "Resolved before collection")
		run.after_collection()
		run = check_save(run, "After collection")
		if rival < 3:
			expect(run.continue_run(), "Restored decision continues")
			run = check_save(run, "Next intro")
			run.enter_table()
	expect(run.profile.credits == 10 and not run.extract(), "Restored boss cannot pay twice")
	var store := SaveStore.new("user://tests/h6_codec_run.json")
	expect(store.write(snapshot(run)) == "", "Real atomic run write")
	var loaded := SaveCodec.decode(store.read().data)
	expect(not loaded.has("error") and loaded.run.phase == RunSession.Phase.COMPLETED, "Real run file reopens completed")
	run.start(RunFixtures.fast_config())
	run = check_save(run, "New run preserves old wallet")
	expect(run.profile.credits == 10 and run.engine.balance == 20, "Starting capital never copied from last receipt")
	_test_risk()
	_test_legacy()
	_test_corruption()
	_test_defeat_and_push()
	print("RUN SAVE RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _test_risk() -> void:
	for accept: bool in [false, true]:
		var run := RunFixtures.start()
		run.engine.deck = RunFixtures.deck([10, 10, 7, 8, 2])
		run.begin_hand()
		for i: int in range(4): run.engine.deal_next_card()
		var eye := run.profile.equipment.unit_at(&"eye")
		run.organs.commit_during_turn(run.engine, eye.instance_id, false)
		var ability := OrganAbilitySystem.new()
		ability.activate(run.engine, run.organs, false)
		run = check_save(run, "Peek before offer", ability)
		run.risk.consider(run.engine)
		run = check_save(run, "Pending risk", ability)
		var cursor := run.engine.deck._cursor
		var rng := run.risk.random.state
		expect(not run.risk.consider(run.engine) and run.risk.random.state == rng, "Resume never repeats evaluation")
		ability.clear_reveal()
		run.risk.decide(run.engine, accept)
		run = check_save(run, "Risk decision and required card", ability)
		expect(run.engine.deck._cursor == cursor + (1 if accept else 0), "Resume never repeats required draw")
		RunFixtures.settle(run)
		run = check_save(run, "Risk settlement")
		run.after_collection()
		check_save(run, "Risk collected")
		if run.phase == RunSession.Phase.DECISION:
			run.extract()
			check_save(run, "Voluntary extraction")

func _test_legacy() -> void:
	var run := RunFixtures.lobby()
	run.engine = BlackjackEngine.new(RunFixtures.deck([10, 10, 7, 8, 2]))
	run.phase = RunSession.Phase.LEGACY
	run.engine.begin_hand()
	run.organs.begin_hand(1)
	for i: int in range(4): run.engine.deal_next_card()
	var before := SaveCodec.encode(run.profile, run.engine, run.organs, OrganAbilitySystem.new())
	expect(before.version == 2, "Legacy writer remains compatible")
	var restored := SaveCodec.decode(before)
	expect(not restored.has("error"), "H5 save validated unchanged")
	run.attach(restored.profile, restored.engine, restored.organs, true)
	run = check_save(run, "Legacy v3 mid-hand")
	expect(not run.start(RunFixtures.fast_config(), true), "Cannot abandon active legacy hand")
	RunFixtures.settle(run)
	run.engine.next_hand()
	expect(not run.start(RunFixtures.fast_config()), "Legacy abandonment requires confirmation")
	expect(run.start(RunFixtures.fast_config(), true) and run.profile.credits == 0, "Confirmed migration adds no credits")
	check_save(run, "Confirmed first run")

func _test_corruption() -> void:
	var run := RunFixtures.start()
	run.engine.deck = RunFixtures.deck([1, 10, 13, 7])
	run.engine.select_bet(run.engine.maximum_bet())
	run.begin_hand()
	for i: int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run)
	run.after_collection()
	run.extract()
	var original := snapshot(run)
	var mutations: Array[Callable] = [
		func(d: Dictionary) -> void: d.run.phase = RunSession.Phase.PLAYING,
		func(d: Dictionary) -> void: d.run.economy.reserve = 1,
		func(d: Dictionary) -> void: d.run.economy.receipt.returned += 2,
		func(d: Dictionary) -> void: d.run.summary.credits += 1,
		func(d: Dictionary) -> void: d.run.initial_units += 2,
		func(d: Dictionary) -> void: d.run.collected_round = 0,
		func(d: Dictionary) -> void: d.run.defeated = 4,
		func(d: Dictionary) -> void: d.run.risk.status = RunRiskOffer.Status.PENDING,
		func(d: Dictionary) -> void: d.run.economy.multiplier = 2,
		func(d: Dictionary) -> void: d.session.table.balance += 2,
		func(d: Dictionary) -> void: d.run.config.dealers[1].chips = 1,
		func(d: Dictionary) -> void: d.run.economy.receipt.wager = 0,
		func(d: Dictionary) -> void: d.run.risk.erase("rng")]
	for mutation: Callable in mutations:
		var changed := original.duplicate(true)
		mutation.call(changed)
		expect(SaveCodec.decode(changed).has("error"), "Malformed run rejected atomically")
	expect(snapshot(run) == original, "Decoding never mutates live state")

func _test_defeat_and_push() -> void:
	for keep: bool in [false, true]:
		var run := RunFixtures.start()
		run.organs.push_keep_probability = 1.0 if keep else 0.0
		run.organs.select([run.profile.equipment.unit_at(&"eye").instance_id])
		run.engine.deck = RunFixtures.deck([10, 10, 8, 8])
		run.begin_hand()
		for i: int in range(4): run.engine.deal_next_card()
		RunFixtures.settle(run)
		run = check_save(run, "PUSH settled")
		run.after_collection()
		run = check_save(run, "PUSH returned to bets")
		expect(run.organs.push_draws == 1 and run.lost_organs.size() == (0 if keep else 1), "PUSH draw and loss history unique")
	var run := RunFixtures.start()
	run.profile.credits = 81
	run.organs.select([run.profile.equipment.unit_at(&"eye").instance_id])
	while run.phase == RunSession.Phase.PLAYING:
		run.engine.deck = RunFixtures.deck([10, 1, 7, 13])
		run.engine.select_bet(run.engine.maximum_bet())
		run.begin_hand()
		for i: int in range(4): run.engine.deal_next_card()
		RunFixtures.settle(run)
		run.after_collection()
		run = check_save(run, "Loss and game over")
	expect(run.phase == RunSession.Phase.LOST and run.profile.credits == 81, "Defeat preserves existing permanent wallet")
