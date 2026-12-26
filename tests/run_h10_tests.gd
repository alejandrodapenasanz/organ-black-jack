extends SceneTree

var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	create_timer(30).timeout.connect(func() -> void: push_error("H10 suite timeout");quit(1))
	_run.call_deferred()

func expect(value: bool, message: String) -> bool:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
	return value

func settings() -> RunCasinoConfig:
	return (load("res://resources/casino_01/casino_01.tres") as RunCasinoConfig).copy_configuration()

func snapshot(run: RunSession) -> Dictionary:
	return SaveCodec.encode(run.profile, run.engine, run.organs, OrganAbilitySystem.new(), run)

func restored(run: RunSession) -> RunSession:
	var decoded := SaveCodec.decode(JSON.parse_string(JSON.stringify(snapshot(run))))
	if not expect(not decoded.has("error"), "H10 snapshot: " + str(decoded.get("error", ""))): return run
	return decoded.run

func prepare_decision(run: RunSession) -> void:
	RunFixtures.acknowledge_encounter(run)
	var limit := 0
	while run.encounter.offer.status == EncounterOffer.Status.PRESENTED and limit < 8:
		limit += 1
		expect(run.encounter.decide_offer(true), "Explicitly accept announced offer")
		RunFixtures.acknowledge_encounter(run)
	if run.organs.decisive_id != &"": expect(run.organs.select([run.organs.decisive_id]), "Explicitly risk actual critical unit")
	var terms := run.encounter.objective.wager_constraint(run.encounter.public_state())
	var amount := int(terms.amount) if not terms.is_empty() else run.engine.minimum_bet()
	if run.encounter.offer.status == EncounterOffer.Status.ACCEPTED and run.encounter.offer.definition.wager_units > 0:
		amount = run.encounter.offer.definition.wager_units
	expect(run.engine.select_bet(amount), "Legal affordable wager")

func hand(run: RunSession, outcome: String = "win") -> void:
	prepare_decision(run)
	var ranks: Array[int] = []
	ranks.assign([1,10,13,7] if outcome == "win" else ([10,1,7,13] if outcome == "lose" else [10,10,8,8]))
	RunFixtures.prime(run, ranks)
	if not expect(run.begin_hand(), "Commit hand once: " + str(run.dealer_index)): return
	expect(not run.begin_hand(), "Duplicate deal rejected")
	for i: int in range(4): run.engine.deal_next_card()
	RunFixtures.settle(run)
	run.encounter.observe()
	restored(run)
	expect(run.after_collection(), "Collect confirmed result")
	RunFixtures.acknowledge_encounter(run)
	expect(not run.after_collection(), "Repeated collection rejected")

func win_dealer(run: RunSession) -> void:
	for i: int in range(35):
		if run.phase != RunSession.Phase.PLAYING: break
		hand(run)
		restored(run)
	expect(run.phase in [RunSession.Phase.DECISION, RunSession.Phase.COMPLETED], "Configured rival legally defeated")

func start() -> RunSession:
	var run := RunFixtures.lobby()
	expect(run.start(settings()) and run.enter_table(), "Casino starts with actual H10 content")
	RunFixtures.acknowledge_encounter(run)
	return run

func reach(run: RunSession, dealer: int) -> void:
	while run.dealer_index < dealer:
		win_dealer(run)
		if run.phase != RunSession.Phase.DECISION: return
		expect(run.continue_run() and run.enter_table(), "Continue to next configured dealer")
		expect(run.encounter.pressure.value == 0, "Pressure resets for next dealer")
		RunFixtures.acknowledge_encounter(run)

func _run() -> void:
	var config := settings()
	expect(config.validation_errors().is_empty(), "Four non-DEV configurations valid")
	for i: int in range(4):
		expect(String(config.dealers[i].encounter_definition.objective.objective_id) == ["bankruptcy","forced_wager","dismantlement","last_organ"][i], "Configured family/order")
		expect(not config.dealers[i].encounter_definition.development_only, "Production content has no DEV currency")
	var full := start()
	reach(full, 3)
	if full.dealer_index != 3: quit(1);return
	var critical := full.profile.equipment.unit_at(&"eye").instance_id
	expect((full.encounter.objective as LastOrganObjective).critical_id == critical, "Boss bound to real equipped eye")
	win_dealer(full)
	expect(full.phase == RunSession.Phase.COMPLETED, "Boss automatically ends run")
	expect(full.profile.casino_progress.has("casino_01") and full.summary.first_clear_bonus == 75, "First clear progression and exact approved reward")
	expect(full.profile.credits == full.estimated_credits() + 75, "Extraction separate from first-clear bonus")
	var credits := full.profile.credits
	expect(not full.extract() and not full.continue_run(), "No double extraction/advance after boss")
	full = restored(full)
	full = restored(full)
	expect(full.profile.credits == credits and full.profile.inventory.find(critical) != null, "Reopen never pays again or loses retained eye")
	expect(full.start(settings()) and full.enter_table(), "Replay starts retaining profile")
	reach(full, 3);win_dealer(full)
	expect(full.summary.first_clear_bonus == 0 and full.profile.credits == credits + full.estimated_credits(), "Later boss victory has no first-clear duplication")
	restored(full)
	for exit_index: int in range(3):
		var run := start();reach(run, exit_index);win_dealer(run)
		var expected := run.estimated_credits()
		expect(run.extract() and not run.extract(), "Extract exactly once after dealer%d" % (exit_index+1))
		expect(run.profile.credits == expected and run.profile.casino_progress.is_empty(), "Early extraction has no first-clear reward")
		restored(run)
	for losing_index: int in range(4):
		var run := start();reach(run, losing_index)
		for i: int in range(70):
			if run.phase != RunSession.Phase.PLAYING: break
			hand(run, "lose")
		expect(run.phase == RunSession.Phase.LOST, "Loss path for dealer%d" % (losing_index+1))
		expect(run.profile.credits == 0 and run.profile.casino_progress.is_empty(), "Defeat pays no reward")
		restored(run)
	# Critical entry handles a real replacement ID and refuses a missing/basic eye.
	var replacement := start();reach(replacement,2)
	var old := replacement.profile.equipment.unit_at(&"eye").instance_id
	replacement.profile.inventory.lose(old)
	var new_eye := replacement.profile.inventory.add(replacement.profile.definitions[&"cybernetic_eye"])
	replacement.profile.equipment.equip(new_eye.instance_id,&"eye")
	win_dealer(replacement)
	expect(replacement.continue_run(), "Newly owned equipped eye permits boss")
	expect((replacement.encounter.objective as LastOrganObjective).critical_id == new_eye.instance_id, "No hard-coded initial organ ID")
	restored(replacement)
	var missing := start();reach(missing,2)
	missing.profile.inventory.lose(missing.profile.equipment.unit_at(&"eye").instance_id)
	win_dealer(missing)
	expect(not missing.entry_error(missing.config,3,missing.engine.balance).is_empty(), "Missing critical is explained before continue")
	expect(not missing.continue_run() and missing.extract(), "Missing critical still allows extraction")
	# Decode rejects forged reward/config rather than applying commands.
	var data := snapshot(full);data.version=8
	expect(SaveCodec.decode(data).has("error"), "H10 cannot masquerade as v8")
	data=snapshot(full);data.profile.erase("casino_progress")
	expect(SaveCodec.decode(data).has("error"), "v9 cannot forget completion history")
	data=snapshot(full);data.run.summary.first_clear_bonus=75
	expect(SaveCodec.decode(data).has("error"), "Repeated completion cannot forge another first reward")
	for malformed: Variant in [null, [], "casino01_h10", 3]:
		data=snapshot(full);data.run.config=malformed
		expect(SaveCodec.decode(data).has("error"), "Malformed nested config rejected without throwing")
	var invalid_dealer:=RunDealerDefinition.new()
	invalid_dealer.critical_slot=&"eye";invalid_dealer.encounter_definition=null
	expect(not invalid_dealer.validation_errors().is_empty(), "Incomplete critical definition fails safely")
	var forced:=start();reach(forced,1)
	var steps_before: Array=(forced.encounter.objective as ForcedWagerObjective).completed.duplicate()
	hand(forced,"push")
	expect((forced.encounter.objective as ForcedWagerObjective).completed==steps_before,"Collector PUSH repeats same obligation")
	var push_boss:=start();reach(push_boss,3)
	for i:int in range(10):
		if push_boss.encounter.offer.status==EncounterOffer.Status.PRESENTED:break
		hand(push_boss)
	var eye_id:=push_boss.profile.equipment.unit_at(&"eye").instance_id
	var draws:=push_boss.organs.push_draws
	hand(push_boss,"push")
	expect(push_boss.phase==RunSession.Phase.PLAYING and push_boss.profile.inventory.find(eye_id)!=null and push_boss.organs.push_draws==draws,"Boss decisive PUSH preserves eye and retry without lottery")
	push_boss=restored(push_boss)
	win_dealer(push_boss)
	expect(push_boss.phase==RunSession.Phase.COMPLETED,"Boss retry after reopened PUSH succeeds")
	print("H10 model: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
