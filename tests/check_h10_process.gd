extends SceneTree

const PATH := "res://.godot/h10-process/profile.json"
var checks: int = 0
var failures: int = 0

func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures += 1; push_error(label)
func save(run: RunSession) -> void:
	expect(SaveStore.new(PATH).write(SaveCodec.encode(run.profile, run.engine, run.organs, OrganAbilitySystem.new(), run)).is_empty(), "Atomic checkpoint")
func prepare(run: RunSession) -> void:
	RunFixtures.acknowledge_encounter(run)
	if run.encounter.offer.status == EncounterOffer.Status.PRESENTED:
		expect(run.encounter.decide_offer(true), "Explicit offer acceptance")
		RunFixtures.acknowledge_encounter(run)
	if run.organs.decisive_id != &"": expect(run.organs.select([run.organs.decisive_id]), "Real eye selected explicitly")
	var terms := run.encounter.objective.wager_constraint(run.encounter.public_state())
	var amount := int(terms.amount) if not terms.is_empty() else run.engine.minimum_bet()
	if run.encounter.offer.status == EncounterOffer.Status.ACCEPTED and run.encounter.offer.definition.wager_units > 0:
		amount = run.encounter.offer.definition.wager_units
	expect(run.engine.select_bet(amount), "Affordable configured wager")
	RunFixtures.prime(run, [1, 10, 13, 7])
	expect(run.begin_hand(), "Begin legal hand")
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var run: RunSession
	if "--prepare" in args:
		run = RunFixtures.start(load("res://resources/casino_01/casino_01.tres"))
		for i: int in range(90):
			if run.dealer_index == 3 and run.encounter.offer.status == EncounterOffer.Status.PRESENTED: break
			if run.phase == RunSession.Phase.DECISION:
				expect(run.continue_run() and run.enter_table(), "Next actual rival")
				continue
			prepare(run)
			for card: int in range(4): run.engine.deal_next_card()
			RunFixtures.settle(run); expect(run.after_collection(), "Collect legal result")
			RunFixtures.acknowledge_encounter(run)
		expect(run.dealer_index == 3 and run.encounter.offer.definition.decisive, "Real boss decisive reached")
		prepare(run)
		run.engine.deal_next_card(); run.engine.deal_next_card()
		expect(run.engine.state == BlackjackEngine.State.DEALING and run.organs.hand_open, "Interrupt active critical wager mid deal")
	else:
		var decoded := SaveCodec.decode(SaveStore.new(PATH).read().get("data"))
		expect(not decoded.has("error"), "New process decoded checkpoint: " + str(decoded.get("error", "")))
		if decoded.has("error"): quit(1); return
		run = decoded.run
		if "--resolve" in args:
			expect(run.engine.state == BlackjackEngine.State.DEALING and run.organs.hand_open, "Resume active hand, not a new wager")
			while run.engine.state == BlackjackEngine.State.DEALING: run.engine.deal_next_card()
			RunFixtures.settle(run); run.encounter.observe()
			expect(run.encounter.result == EncounterEvent.Result.VICTORY and run.summary.is_empty(), "Victory settled before collection/reward")
		elif "--collect" in args:
			expect(run.engine.state == BlackjackEngine.State.RESOLUTION, "Resume confirmed resolution")
			expect(run.after_collection(), "Collect once in another process")
			expect(run.summary.first_clear_bonus == 75, "Exactly one first clear bonus")
		else:
			var credits := run.profile.credits
			expect(run.phase == RunSession.Phase.COMPLETED and not run.after_collection() and not run.extract(), "Final result rejects repeated collection")
			expect(run.profile.credits == credits and credits == run.estimated_credits() + 75, "No duplicate extraction or bonus")
			expect(not run.profile.equipment.unit_at(&"eye").definition.is_basic and run.organs.push_draws == 0, "Original eye retained without fabricated lottery")
	save(run)
	var verified:=SaveCodec.decode(SaveStore.new(PATH).read().data)
	expect(not verified.has("error"), "Checkpoint remains valid: " + str(verified.get("error", "")))
	print("H10 PROCESS: %d checks, %d failures" % [checks, failures]); quit(1 if failures else 0)
