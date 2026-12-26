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

func config() -> RunCasinoConfig:
	var settings := (load("res://resources/runs/casino_01.tres") as RunCasinoConfig).copy_configuration()
	settings.bet_step = 1
	return settings

func deck(ranks: Array[int]) -> Deck:
	var cards: Array[PlayingCard] = []
	var used: Dictionary = {}
	for rank: int in ranks:
		for suit: int in range(4):
			var card := PlayingCard.new(rank, suit as PlayingCard.Suit)
			if not used.has(card.id()):
				cards.append(card)
				used[card.id()] = true
				break
	for card: PlayingCard in Deck.new()._cards:
		if not used.has(card.id()): cards.append(card)
	return Deck.new(cards)

func dealt(ranks: Array[int], wager: int, bank: int, balance: int = 200) -> BlackjackEngine:
	var engine := BlackjackEngine.new(deck(ranks))
	engine.economy = RunEconomy.new(config(), bank)
	engine.balance = balance
	engine.selected_bet = wager
	expect(engine.begin_hand(), "Funded hand starts")
	for i: int in range(4): engine.deal_next_card()
	return engine

func finish(engine: BlackjackEngine) -> void:
	if engine.state == BlackjackEngine.State.PLAYER_TURN: engine.stand()
	while engine.state == BlackjackEngine.State.DEALER_TURN: engine.advance_dealer()

func _run() -> void:
	_test_money()
	_test_risk()
	_test_run()
	print("RUN ECONOMY RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _test_money() -> void:
	for bank: int in [1, 3, 6, 19, 20, 24, 40, 100, 1000]:
		for funds: int in [1, 4, 10, 20, 22, 200]:
			var economy := RunEconomy.new(config(), bank)
			var bet := economy.normalize_bet(22, funds)
			expect((bet == 0) == (funds < economy.minimum()), "Applicable minimum including residual")
			if bet == 0: continue
			expect(economy.valid_bet(bet, funds), "Normalized bet funded by both")
			for result: int in range(1, 5):
				for multiplier: int in [1, 2]:
					var account := RunEconomy.new(config(), bank)
					account.win_multiplier = multiplier
					var paid := account.settle(1, result as BlackjackEngine.Outcome, bet)
					var returned: int = paid.returned
					expect(funds - bet + returned + account.reserve == funds + bank, "Conservation for every outcome/multiplier")
					expect(account.reserve >= 0 and funds - bet + returned >= 0, "No negative funds")
					var after := account.reserve
					expect(account.settle(1, result as BlackjackEngine.Outcome, bet) == paid and account.reserve == after, "Repeated settlement does not transfer again")
	var natural := dealt([1, 10, 13, 7], 22, 100)
	expect(natural.balance == 233 and natural.last_return == 55 and natural.economy.reserve == 67, "11-chip natural profits exactly 16.5")
	natural._resolve()
	expect(natural.balance == 233, "Repeated resolution never credits player twice")
	var capped := dealt([1, 10, 13, 7], 22, 24)
	expect(capped.balance == 224 and capped.economy.reserve == 0, "Natural profit capped at 12 chips")
	expect(not capped.next_hand(), "Defeated rival cannot start another hand")
	var residual := dealt([1, 10, 13, 7], 3, 3, 10)
	expect(residual.balance == 13 and residual.last_return == 6, "Residual half-chip natural never creates quarter units")
	var e := RunEconomy.new(config(), 6)
	expect(e.valid_bet(6, 10) and not e.valid_bet(4, 10) and not e.valid_bet(6, 4), "Only full rival residual is legal, no player all-in")
	expect(e.extraction_credits(206, 200) == 1 and e.extraction_credits(199, 200) == 0, "Only net profit converts, one floor")
	expect(RunEconomy.format_chips(33) == "16,5" and RunEconomy.format_chips(-33) == "−16,5", "Readable exact amounts")

func _test_risk() -> void:
	for accepted: bool in [false, true]:
		var engine := dealt([10, 10, 7, 8, 2], 40, 120)
		engine.economy.config.risk_probability = 1.0
		var offer := RunRiskOffer.new()
		offer.begin_hand(engine.round_number)
		var next := engine.peek_next_card()
		var cursor := engine.deck._cursor
		expect(offer.consider(engine) and offer.status == RunRiskOffer.Status.PENDING, "15-19 triggers offer")
		expect(not offer.consider(engine) and offer.draws == 1 and engine.deck._cursor == cursor, "One independent evaluation, no card consumed")
		expect(offer.decide(engine, accepted), "Offer decision accepted once")
		expect(engine.deck._cursor == cursor + (1 if accepted else 0), "Acceptance consumes exactly one real card; rejection none")
		if accepted: expect(engine.player_hand.cards().back() == next, "Required draw matches real peek")
		expect(not offer.decide(engine, accepted), "Duplicate decision refused")
		finish(engine)
		expect(engine.balance == (280 if accepted else 160), "Accepted win pays x2; rejected ordinary loss")
	var natural := dealt([1, 10, 13, 7], 20, 120)
	var absent := RunRiskOffer.new()
	absent.begin_hand(1)
	expect(not absent.consider(natural), "Naturals never offered risk")
	for result: Array in [[10, 10, 7, 8, 10], [10, 10, 7, 9, 2]]:
		var ranks: Array[int] = []
		ranks.assign(result)
		var engine := dealt(ranks, 40, 120)
		engine.economy.config.risk_probability = 1.0
		var offer := RunRiskOffer.new()
		offer.begin_hand(1)
		offer.consider(engine)
		offer.decide(engine, true)
		finish(engine)
		expect(engine.balance == (160 if ranks[4] == 10 else 200), "Risk loss costs normal wager, push net zero")

func session() -> RunSession:
	var run := RunSession.new()
	var profile := PlayerProfile.create_initial()
	var wager := OrganWagerSystem.new(profile.inventory, EncounterContext.new(), null, profile.equipment)
	run.attach(profile, BlackjackEngine.new(), wager, false)
	expect(run.start(config()), "Valid run starts")
	expect(run.phase == RunSession.Phase.INTRO and not run.can_play(), "Intro blocks gameplay")
	run.enter_table()
	return run

func win_rival(run: RunSession) -> void:
	while run.phase == RunSession.Phase.PLAYING:
		run.engine.deck = deck([1, 10, 13, 7])
		run.engine.selected_bet = run.engine.maximum_bet()
		expect(run.begin_hand(), "Run funded hand commits organ and money")
		for i: int in range(4): run.engine.deal_next_card()
		expect(not run.after_collection(), "Cannot finish before organ settlement")
		run.organs.settle(run.engine.round_number, run.engine.outcome)
		expect(run.after_collection(), "Collected complete hand advances run")
		expect(not run.after_collection(), "Collection callback cannot be applied twice")

func _test_run() -> void:
	var run := session()
	var eye := run.profile.equipment.unit_at(&"eye")
	run.organs.select([eye.instance_id])
	win_rival(run)
	expect(run.phase == RunSession.Phase.DECISION and run.defeated == 1, "Rival defeat offers choice")
	expect(eye.state == OrganInstance.State.COOLDOWN, "Win keeps eye cooldown through encounter")
	var player := run.engine.balance
	var next := run.engine.peek_next_card()
	expect(run.continue_run() and run.engine.balance == player and run.engine.peek_next_card() == next, "Continue preserves all chips and exact deck order")
	expect(eye.state == OrganInstance.State.AVAILABLE, "New encounter releases cooldown")
	expect(not run.continue_run(), "No duplicated encounter")
	run.enter_table()
	for i: int in range(1, 4):
		win_rival(run)
		if i < 3:
			expect(run.continue_run(), "Continue to next configured rival")
			run.enter_table()
	expect(run.phase == RunSession.Phase.COMPLETED and run.defeated == 4, "Boss automatically extracts, no fifth rival")
	expect(run.profile.credits == 175 and run.summary.credits == 175, "Whole run extracts only 350-chip profit")
	expect(not run.extract() and not run.continue_run() and run.profile.credits == 175, "No repeated final reward")
	expect(run.start(config()) and run.engine.balance == 200 and run.profile.credits == 175, "New run resets temporary funds only")
	for stop_after: int in range(1, 4):
		var early := session()
		early.profile.credits = 7
		for rival: int in range(stop_after):
			win_rival(early)
			if rival + 1 < stop_after:
				expect(early.continue_run(), "Continue before chosen extraction point")
				early.enter_table()
		var expected: int = [20, 50, 100][stop_after - 1]
		expect(early.estimated_credits() == expected, "Estimate uses net profit at every extraction point")
		expect(early.extract() and early.profile.credits == 7 + expected, "Extraction adds net reward to existing credits")
		expect(early.summary.defeated == stop_after and early.summary.credits == expected, "Receipt identifies the chosen rival and reward")
		expect(not early.extract() and not early.continue_run() and early.profile.credits == 7 + expected, "No duplicate extraction or continuation after final receipt")
	var lost := session()
	lost.engine.balance = 20
	lost.engine.deck = deck([10, 1, 7, 13])
	eye = lost.profile.equipment.unit_at(&"eye")
	lost.organs.select([eye.instance_id])
	lost.begin_hand()
	for i: int in range(4): lost.engine.deal_next_card()
	lost.organs.settle(lost.engine.round_number, lost.engine.outcome)
	lost.after_collection()
	expect(lost.phase == RunSession.Phase.LOST and lost.summary.credits == 0, "Insufficient funds ends run without credit")
	expect(lost.lost_organs.size() == 1 and lost.profile.inventory.find(eye.instance_id) == null, "Loss records real removed unit")
	lost.start(config())
	expect(lost.profile.inventory.units().is_empty(), "New run never replaces a lost special")
