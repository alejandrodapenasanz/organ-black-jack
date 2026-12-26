class_name RunFixtures
extends RefCounted

# Explicit development fixtures, never referenced by production scripts.
static func fast_config() -> RunCasinoConfig:
	var config := (load("res://resources/runs/casino_01.tres") as RunCasinoConfig).copy_configuration()
	config.starting_chips = 10
	config.minimum_bet = 1
	config.maximum_bet = 10
	config.bet_step = 1
	config.risk_probability = 1.0
	for i: int in range(4): config.dealers[i].starting_chips = 2 + i * 2
	return config

static func deck(ranks: Array[int]) -> Deck:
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

static func lobby() -> RunSession:
	var run := RunSession.new()
	var profile := PlayerProfile.create_initial()
	run.attach(profile, BlackjackEngine.new(), OrganWagerSystem.new(profile.inventory, EncounterContext.new(), null, profile.equipment), false)
	return run

static func start(config: RunCasinoConfig = null) -> RunSession:
	var run := lobby()
	run.start(config if config != null else fast_config())
	run.enter_table()
	return run

static func settle(run: RunSession) -> void:
	if run.engine.state == BlackjackEngine.State.PLAYER_TURN: run.engine.stand()
	while run.engine.state == BlackjackEngine.State.DEALER_TURN: run.engine.advance_dealer()
	run.organs.settle(run.engine.round_number, run.engine.outcome)

static func prime(run: RunSession, ranks: Array[int]) -> void:
	# Explicit test-only deck setup preserves the last hand's consumed cards,
	# keeping the complete snapshot valid even before the next deal begins.
	assert(run.engine.state == BlackjackEngine.State.BETTING)
	var cards: Array[PlayingCard] = run.engine.player_hand.cards()
	cards.append_array(run.engine.dealer_hand.cards())
	var cursor := cards.size()
	var used: Dictionary = {}
	for card: PlayingCard in cards: used[card.id()] = true
	for rank: int in ranks:
		var found := false
		for suit: int in range(4):
			var card := PlayingCard.new(rank, suit as PlayingCard.Suit)
			if not used.has(card.id()):
				cards.append(card)
				used[card.id()] = true
				found = true
				break
		assert(found, "Fixture exhausted a rank; choose a different explicit order.")
	for card: PlayingCard in Deck.new()._cards:
		if not used.has(card.id()): cards.append(card)
	run.engine.deck = Deck.new(cards)
	run.engine.deck._cursor = cursor

static func acknowledge_encounter(run: RunSession) -> void:
	# Model suites explicitly acknowledge presentation without pretending to
	# render it. UI suites exercise the real panel and frame boundaries.
	while run.encounter!=null and run.encounter.presentation_pending():
		assert(run.encounter.acknowledge_notice(run.encounter.notice_cursor))
