extends SceneTree

var checks: int = 0
var failures: int = 0
const POLICIES: PackedStringArray = ["minimum_critical_only", "maximum_critical_only", "maximum_risk_eye"]

func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1; push_error(message)

func _run() -> void:
	var started := Time.get_ticks_msec()
	var rows: Array[Dictionary] = []
	for tier: int in range(1,5):
		for policy: String in POLICIES:
			for seed_id: int in range(1,33): rows.append(simulate(tier, policy, seed_id))
	expect(simulate(1, POLICIES[2], 7) == simulate(1, POLICIES[2], 7), "Independent deck/organ/risk seeds reproduce the full run")
	var report := {"date":"2026-11-04", "runs":rows, "runs_count":rows.size(),
		"method":"32 seeds per casino/policy; standard52 shuffled, hit below17; decline x2, accept encounter offers, pay freedom explicitly; risky policy wagers available eye, no lookahead; no configuration changes",
		"clock":"Collar advances5000ms per settled hand: simulation, not human play duration",
		"seed_rule":"deck=tier*1000000+seed*1000+reshuffle; organ=base+701; risk=base+702",
		"duration":"hands per encounter; wall_execution_ms is simulation runtime, not player time",
		"wall_execution_ms":Time.get_ticks_msec()-started}
	var file := FileAccess.open("res://.godot/h12-balance.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")); file.close()
	print("H12 BALANCE RESULT: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

func simulate(tier: int, policy: String, seed_id: int) -> Dictionary:
	var config := WorldCatalog.production().casino(StringName("casino_%02d" % tier))
	var run := RunFixtures.start(config)
	var base_seed := tier*1000000 + seed_id*1000
	run.engine.deck = Deck.new(); run.engine.deck.shuffle(base_seed)
	run.organs._random.seed = base_seed+701; run.risk.random.seed = base_seed+702
	var reshuffles := 0
	var hands: Array[int] = [0,0,0,0]
	var won: Array[bool] = [false,false,false,false]
	var outcomes := {"win":0,"natural":0,"loss":0,"push":0}
	var cause := ""
	for iteration: int in range(3000):
		RunFixtures.acknowledge_encounter(run)
		if run.phase == RunSession.Phase.DECISION:
			won[run.dealer_index] = true
			var error := run.entry_error(run.config,run.dealer_index+1,run.engine.balance)
			if not error.is_empty():
				cause = "extracted_missing_next_requirement: " + error
				expect(run.extract(), "Missing next requirement still permits explicit extraction")
				break
			expect(run.continue_run() and run.enter_table(), "Legal single continuation")
			continue
		if run.phase != RunSession.Phase.PLAYING: break
		if run.family_action_available(&"pay_exit"):
			expect(run.family_action(&"pay_exit"), "Policy pays freedom using actual funds")
			continue
		if run.encounter.offer.status == EncounterOffer.Status.PRESENTED:
			expect(run.encounter.decide_offer(true), "Offer explicitly accepted")
			RunFixtures.acknowledge_encounter(run)
		if run.organs.decisive_id != &"":
			expect(run.organs.select([run.organs.decisive_id]), "Critical organ real and eligible")
		elif policy == "maximum_risk_eye":
			var eye := run.profile.equipment.unit_at(&"eye")
			if eye != null: run.organs.select([eye.instance_id])
		var terms := run.encounter.objective.wager_constraint(run.encounter.public_state())
		var amount := int(terms.amount) if not terms.is_empty() else (run.engine.minimum_bet() if policy.begins_with("minimum") else run.engine.maximum_bet())
		if run.encounter.offer.status == EncounterOffer.Status.ACCEPTED and run.encounter.offer.definition.wager_units > 0: amount = run.encounter.offer.definition.wager_units
		expect(run.engine.select_bet(amount), "Legal configured wager")
		if run.engine.deck.remaining() < BlackjackEngine.RESHUFFLE_THRESHOLD:
			reshuffles += 1
			run.engine.deck = Deck.new(); run.engine.deck.shuffle(base_seed+reshuffles)
		if not run.begin_hand():
			cause = "unexplained_begin_hand_rejection"
			expect(false, "Simulation cannot start legal hand: " + config.display_name)
			break
		hands[run.dealer_index] += 1
		for draw: int in range(4): run.engine.deal_next_card()
		if run.risk.consider(run.engine): run.risk.decide(run.engine,false)
		while run.engine.state == BlackjackEngine.State.PLAYER_TURN and run.engine.player_hand.total() < 17: run.engine.hit()
		RunFixtures.settle(run)
		match run.engine.outcome:
			BlackjackEngine.Outcome.PLAYER_WIN: outcomes.win += 1
			BlackjackEngine.Outcome.BLACKJACK: outcomes.natural += 1
			BlackjackEngine.Outcome.DEALER_WIN: outcomes.loss += 1
			BlackjackEngine.Outcome.PUSH: outcomes.push += 1
		run.encounter.observe()
		expect(run.after_collection(), "Settled hand collected once")
		if run.clock() != null: run.advance_clock(5000)
		if run.engine.round_number % 25 == 0: check_save(run)
	var truncated := run.phase not in [RunSession.Phase.COMPLETED,RunSession.Phase.LOST,RunSession.Phase.EXTRACTED]
	if run.phase == RunSession.Phase.COMPLETED: won[3] = true
	if cause.is_empty():
		cause = "iteration_cap" if truncated else str(run.encounter.objective.progress(run.encounter.public_state()).get("text", "terminal"))
	check_save(run)
	return {"casino":String(config.casino_id),"policy":policy,"seed":seed_id,"base_seed":base_seed,
		"hands":hands,"won":won,"phase":RunSession.Phase.keys()[run.phase],"truncated":truncated,"cause":cause,
		"final_chips_units":run.engine.balance,"permanent_credits":run.profile.credits,"lost_organs":run.lost_organs.size(),
		"family_at_end":String(run.encounter.objective.objective_id),"organ_push_draws":run.organs.push_draws,"outcomes":outcomes}

func check_save(run: RunSession) -> void:
	var state := SaveCodec.decode(JSON.parse_string(JSON.stringify(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run))))
	expect(not state.has("error"), "Simulation snapshot restores: " + str(state.get("error", "")))
