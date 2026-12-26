extends SceneTree

class TestObjective extends EncounterObjective:
	func evaluate(_view: Dictionary) -> EncounterEvent.Result:
		return EncounterEvent.Result.VICTORY

var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func count(encounter: EncounterController, kind: EncounterEvent.Kind) -> int:
	var total: int = 0
	for event: Dictionary in encounter.journal:
		if int(event.kind) == int(kind): total += 1
	return total

func payload(run: RunSession) -> Dictionary:
	return SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)

func roundtrip(run: RunSession) -> RunSession:
	var saved := payload(run)
	var loaded := SaveCodec.decode(JSON.parse_string(JSON.stringify(saved)))
	expect(not loaded.has("error"),"Encounter snapshot valid: " + str(loaded.get("error","OK")))
	if loaded.has("error"): return run
	expect(payload(loaded.run) == saved,"Restoration does not replay events or change snapshot")
	return loaded.run

func deal(run: RunSession, ranks: Array[int], maximum: bool = true) -> void:
	RunFixtures.prime(run,ranks)
	if maximum: run.engine.select_bet(run.engine.maximum_bet())
	expect(run.begin_hand(),"One funded hand starts")
	for i: int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run)

func _run() -> void:
	var transaction := HandTransaction.new()
	expect(transaction.begin(1) and not transaction.begin(1),"Active hand has unique ID")
	expect(transaction.cancel(1) and not transaction.confirm(1,1) and not transaction.applied({"hand_id":1,"outcome":1}),"Cancellation before confirmation prevents settlement record")
	expect(transaction.begin(2) and transaction.confirm(2,1) and not transaction.cancel(2),"Confirmed result cannot be cancelled")
	expect(not transaction.applied({"hand_id":2,"outcome":2}),"Receipt must match logical result")
	expect(transaction.applied({"hand_id":2,"outcome":1}) and not transaction.applied({"hand_id":2,"outcome":1}),"Economic fact applied once")
	var run := RunFixtures.lobby()
	expect(run.start(RunFixtures.fast_config()) and not run.can_play(),"Introduction blocks actions")
	expect(run.encounter.state == EncounterController.State.INTRODUCTION,"Encounter introduction explicit")
	expect(run.enter_table() and not run.enter_table(),"Enter one time")
	var total := run.engine.balance + run.engine.economy.reserve
	var eye := run.profile.equipment.unit_at(&"eye")
	run.organs.select([eye.instance_id])
	deal(run,[1,10,13,7])
	var e := run.encounter
	expect(e.result == EncounterEvent.Result.VICTORY and run.phase == RunSession.Phase.PLAYING,"Logical victory precedes animation/collection")
	expect(not run.begin_hand() and not run.can_play(),"Victory blocks further hands before collection")
	expect(run.engine.balance + run.engine.economy.reserve == total,"Single authoritative transfer conserves chips")
	expect(e.objective.progress(e.public_state()).remaining == 0,"Objective progress shows real reserve")
	expect(e.objective.resolved_hands == 1 and eye.state == OrganInstance.State.COOLDOWN,"Objective receives confirmed hand after organ settlement")
	for i: int in range(3):
		run.organs.settle(run.engine.round_number,run.engine.outcome)
		e.observe()
		e.evaluate_objective()
	expect(count(e,EncounterEvent.Kind.HAND_STARTED) == 1 and count(e,EncounterEvent.Kind.HAND_RESOLVED) == 1,"Started/resolved events unique")
	expect(count(e,EncounterEvent.Kind.CHIPS_TRANSFERRED) == 1 and count(e,EncounterEvent.Kind.ENCOUNTER_WON) == 1,"Transfer and victory events unique")
	expect(count(e,EncounterEvent.Kind.ORGAN_WAGERED) == 1 and count(e,EncounterEvent.Kind.ORGAN_RETAINED) == 1,"Wager and retention events unique")
	run = roundtrip(run)
	var sequence := run.encounter.event_sequence
	run.encounter.observe()
	expect(run.encounter.event_sequence == sequence,"Resume cannot emit a settled hand again")
	expect(run.after_collection() and not run.after_collection(),"Collection acknowledgement one time")
	expect(run.phase == RunSession.Phase.DECISION and count(run.encounter,EncounterEvent.Kind.ENCOUNTER_FINISHED) == 1,"Normalized victory reaches run once")
	run = roundtrip(run)
	var funds := run.engine.balance
	expect(run.continue_run() and run.engine.balance == funds,"Progression preserves actual funds")
	expect(run.encounter.state == EncounterController.State.INTRODUCTION and run.encounter.result == EncounterEvent.Result.NONE,"Next encounter resets terminal state")
	run = roundtrip(run)
	for keep: bool in [false,true]:
		run = RunFixtures.start()
		run.organs.push_keep_probability = 1.0 if keep else 0.0
		run.organs.select([run.profile.equipment.unit_at(&"eye").instance_id])
		funds = run.engine.balance
		deal(run,[10,10,8,8])
		expect(run.engine.balance == funds and count(run.encounter,EncounterEvent.Kind.HAND_PUSHED) == 1,"PUSH zero net and unique event")
		expect(run.organs.push_draws == 1 and run.profile.inventory.units().size() == (1 if keep else 0),"Both approved organ PUSH outcomes remain real")
		run = roundtrip(run)
		expect(run.after_collection() and run.phase == RunSession.Phase.PLAYING,"PUSH resumes betting")
	run = RunFixtures.start()
	run.engine.balance = 2 # Isolated funded defeat; never persist this non-conserving test setup.
	run.engine.select_bet(2)
	deal(run,[10,1,7,13],false)
	expect(run.encounter.result == EncounterEvent.Result.DEFEAT and not run.can_play(),"Defeat blocks gameplay before animation")
	expect(count(run.encounter,EncounterEvent.Kind.ENCOUNTER_LOST) == 1 and run.after_collection(),"Defeat notified once")
	expect(run.phase == RunSession.Phase.LOST and run.profile.credits == 0 and not run.begin_hand(),"Run consumes defeat with no reward")
	# A test-only objective proves controller/progression do not infer victory
	# from funds. No alternative mode, economy or asset enters production.
	run = RunFixtures.start()
	run.encounter.objective = TestObjective.new()
	deal(run,[10,10,8,8])
	expect(run.engine.economy.reserve > 0 and run.encounter.result == EncounterEvent.Result.VICTORY,"Objective and money independent")
	expect(run.after_collection() and run.phase == RunSession.Phase.DECISION,"Run receives normalized result without objective details")
	_test_migration_and_corruption()
	print("ENCOUNTER MODEL RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures == 0 else 1)

func _test_migration_and_corruption() -> void:
	for resolved: bool in [false,true]:
		var run := RunFixtures.start()
		if resolved: deal(run,[1,10,13,7])
		var old := payload(run)
		old.version = 3
		old.run.erase("encounter")
		var decoded := SaveCodec.decode(old)
		expect(not decoded.has("error"),"Real v3 economics migrate to BANKRUPTCY")
		if decoded.has("error"): continue
		expect(decoded.run.encounter.event_sequence == 0 and decoded.run.engine.deck._cursor == run.engine.deck._cursor,"Migration does not replay events or draw")
		roundtrip(decoded.run)
	var run := RunFixtures.start()
	deal(run,[1,10,13,7])
	var original := payload(run)
	var mutations: Array[Callable] = [
		func(d: Dictionary) -> void: d.run.encounter.result = 0,
		func(d: Dictionary) -> void: d.run.encounter.hand.stage = HandTransaction.Stage.CANCELLED,
		func(d: Dictionary) -> void: d.run.encounter.hand.outcome = 2,
		func(d: Dictionary) -> void: d.run.encounter.state = EncounterController.State.PLAYING,
		func(d: Dictionary) -> void: d.run.encounter.event_sequence += 1,
		func(d: Dictionary) -> void: d.run.encounter.objective.finished = false,
		func(d: Dictionary) -> void: d.run.erase("encounter")]
	for mutation: Callable in mutations:
		var data := original.duplicate(true)
		mutation.call(data)
		expect(SaveCodec.decode(data).has("error"),"Invalid encounter snapshot rejected atomically")
	expect(payload(run) == original,"Failed restore cannot mutate live state")
