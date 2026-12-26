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

func open_controller(path: String) -> GameController:
	var controller := GameController.new()
	controller.table_path = NodePath("")
	controller.runs_enabled = true
	controller.persistence_enabled = true
	controller.save_path = path
	controller.run_config = RunFixtures.fast_config()
	controller.deal_delay = 0.001
	controller.dealer_delay = 0.001
	controller.intro_seconds = 0.001
	root.add_child(controller)
	return controller

func idle(c: GameController) -> void:
	for i: int in range(1000):
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(0.001).timeout
	expect(not c.busy and c.save_error.is_empty(), "Controller becomes playable: " + c.save_error)

func _run() -> void:
	await _migration()
	await _write_failure()
	await _residual()
	await _resume_cuts()
	print("RUN RECOVERY RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _migration() -> void:
	const PATH := "res://.godot/h6-recovery/legacy.json"
	var source: Dictionary = load("res://tests/run_review.gd").create_snapshot(7)
	expect(SaveStore.new(PATH).write(source) == "", "Seed v2 legacy fixture")
	var digest := FileAccess.get_sha256(PATH)
	var c := open_controller(PATH)
	await idle(c)
	expect(c.run.phase == RunSession.Phase.LEGACY and c.engine.balance == 90 and c.engine.round_number == 1, "Migration preserves legacy economic state")
	expect(c.ability.revealed_card.id() == c.engine.peek_next_card().id() and c.organs.committed != null, "Migration preserves committed organ and used peek")
	expect(FileAccess.get_sha256(PATH + ".v2-" + digest + ".bak") == digest, "Original v2 preserved byte-for-byte")
	expect(SaveStore.new(PATH).read().data.version == 3, "Controller migrates envelope once to v3")
	c.request_run_start(true)
	expect(c.run.phase == RunSession.Phase.LEGACY, "Active legacy hand cannot be abandoned")
	c.request_hit()
	await idle(c)
	c.request_stand()
	await idle(c)
	expect(c.engine.state == BlackjackEngine.State.BETTING and c.profile.inventory.units().is_empty(), "Legacy hand finishes with real loss")
	c.request_run_start()
	expect(c.run.phase == RunSession.Phase.LEGACY, "Confirmation mandatory for legacy chips")
	c.request_run_start(true)
	await idle(c)
	expect(c.run.phase == RunSession.Phase.PLAYING and c.engine.balance == 20 \
		and c.profile.credits == 0 and c.profile.inventory.units().is_empty(), "New run uses config with no credit conversion or special replacement")
	expect(not SaveCodec.decode(SaveStore.new(PATH).read().data).has("error"), "Migrated new run valid")
	c.queue_free()
	await process_frame

func _write_failure() -> void:
	const PATH := "res://.godot/h6-recovery/extraction.json"
	var run := RunFixtures.start()
	RunFixtures.prime(run, [1, 10, 13, 7])
	run.engine.select_bet(run.engine.maximum_bet())
	run.begin_hand()
	for i: int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run)
	run.after_collection()
	SaveStore.new(PATH).write(SaveCodec.encode(run.profile, run.engine, run.organs, OrganAbilitySystem.new(), run))
	var c := open_controller(PATH)
	await idle(c)
	var blocked := "res://.godot/h6-recovery/write-block"
	DirAccess.make_dir_recursive_absolute(blocked)
	c._store.path = blocked
	c.request_run_extract()
	expect(c.busy and not c.save_error.is_empty() and c.profile.credits == 1, "Failed write blocks after a single economic transaction")
	c.request_run_extract()
	c.request_run_start()
	expect(c.profile.credits == 1 and c.run.phase == RunSession.Phase.EXTRACTED, "Blocked controls cannot repay or replace run")
	c._store.path = PATH
	c.request_recovery_retry()
	await idle(c)
	var saved := SaveCodec.decode(SaveStore.new(PATH).read().data)
	expect(not saved.has("error") and saved.profile.credits == 1 and saved.run.summary.credits == 1, "Retry persists the same receipt without a second payment")
	c.queue_free()
	await process_frame

func _residual() -> void:
	var config := RunFixtures.fast_config()
	config.starting_chips = 5
	config.minimum_bet = 5
	config.dealers[0].starting_chips = 3
	var run := RunFixtures.start(config)
	RunFixtures.prime(run, [1, 10, 13, 7])
	var c := GameController.new()
	c.table_path = NodePath("")
	c.run = run
	c.runs_enabled = true
	c.profile = run.profile
	c.engine = run.engine
	c.organs = run.organs
	c.deal_delay = 0.001
	c.dealer_delay = 0.001
	c.intro_seconds = 0.001
	root.add_child(c)
	expect(c.engine.selected_bet == 6, "Residual wager is the rival's whole reserve")
	c.request_deal()
	await idle(c)
	expect(c.run.phase == RunSession.Phase.DECISION and c.engine.balance == 16, "Residual win takes priority over normal minimum")
	c.request_run_continue()
	await idle(c)
	expect(c.run.phase == RunSession.Phase.PLAYING and c.engine.selected_bet == 8, "Next rival residual re-normalizes previous wager")
	c.queue_free()
	await process_frame

func _resume_cuts() -> void:
	for cut: int in range(5):
		var run := RunFixtures.start()
		RunFixtures.prime(run, [1, 10, 13, 7])
		run.engine.select_bet(run.engine.maximum_bet())
		run.organs.select([run.profile.equipment.unit_at(&"eye").instance_id])
		run.begin_hand()
		for i: int in range(cut): run.engine.deal_next_card()
		if cut == 4: run.organs.settle(run.engine.round_number, run.engine.outcome)
		var path := "res://.godot/h6-recovery/cut-%d.json" % cut
		SaveStore.new(path).write(SaveCodec.encode(run.profile, run.engine, run.organs, OrganAbilitySystem.new(), run))
		var c := open_controller(path)
		await idle(c)
		expect(c.run.phase == RunSession.Phase.DECISION and c.engine.balance == 24 and c.engine.economy.reserve == 0, "Resume cut %d settles/collects exactly once" % cut)
		expect(c.organs.last_result == OrganWagerSystem.Result.WIN_COOLDOWN and c.engine.deck._cursor == 4, "Resume cut %d retains organ and exact deck" % cut)
		c.queue_free()
		await process_frame
