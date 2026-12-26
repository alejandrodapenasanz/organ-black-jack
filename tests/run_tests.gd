extends SceneTree

var _checks: int = 0
var _failures: int = 0
var _cases: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_case("Flexible aces and face cards", _test_values)
	_case("Natural blackjack and precedence", _test_naturals)
	_case("Comparison: tie, player, dealer, busts", _test_comparison)
	_case("Integer payouts including returned stake", _test_payouts)
	_case("Bet limits, odd bets, insufficient funds", _test_invalid_bets)
	_case("52 unique cards, exhaustion, non-consuming peek", _test_deck)
	_case("Seeded shuffle preserves a standard deck", _test_shuffle)
	_case("Initial deal and hidden dealer card", _test_deal)
	_case("Normal win and committed stake", _test_normal_win)
	_case("Natural blackjack pays 3:2", _test_blackjack_payment)
	_case("Dealer natural and double natural", _test_dealer_naturals)
	_case("Push refunds exactly the committed stake", _test_push)
	_case("Player bust ends the round immediately", _test_player_bust)
	_case("Dealer bust and multi-card dealer turn", _test_dealer_bust)
	_case("Dealer stands on soft and hard 17", _test_stand_17)
	_case("Hit to 21 starts the dealer turn", _test_hit_21)
	_case("State transitions and invalid commands", _test_states)
	_case("No duplicate settlement or double deal", _test_duplicate_actions)
	_case("Game over and affordable even bet clamping", _test_game_over)
	_case("Deck persistence and between-round reshuffle", _test_reshuffle)
	_case("Future card inspection and replacement hooks", _test_hooks)
	_case("500 seeded rounds preserve money and card invariants", _test_simulation)
	await _test_controller_lock()
	await _test_scene()
	print("\nRESULT: %d cases, %d checks, %d failures" % [_cases, _checks, _failures])
	quit(0 if _failures == 0 else 1)


func _case(title: String, test: Callable) -> void:
	var before: int = _failures
	_cases += 1
	test.call()
	print("%s %s" % ["PASS" if before == _failures else "FAIL", title])


func _expect(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error(message)


func _hand(ranks: Array[int]) -> Hand:
	var hand := Hand.new()
	for rank: int in ranks:
		hand.add(PlayingCard.new(rank))
	return hand


# Complete single deck with requested ranks first; all IDs remain unique.
func _deck(ranks: Array[int]) -> Deck:
	var cards: Array[PlayingCard] = []
	var used: Dictionary = {}
	for rank: int in ranks:
		for suit: int in range(4):
			var card := PlayingCard.new(rank, suit as PlayingCard.Suit)
			if not used.has(card.id()):
				cards.append(card)
				used[card.id()] = true
				break
	for suit: int in range(4):
		for rank: int in range(1, 14):
			var card := PlayingCard.new(rank, suit as PlayingCard.Suit)
			if not used.has(card.id()):
				cards.append(card)
	return Deck.new(cards)


func _dealt(ranks: Array[int], wager: int = 10) -> BlackjackEngine:
	var engine := BlackjackEngine.new(_deck(ranks))
	engine.select_bet(wager)
	engine.begin_hand()
	for index: int in range(4):
		engine.deal_next_card()
	return engine


func _finish_dealer(engine: BlackjackEngine) -> void:
	var steps: int = 0
	while engine.state == BlackjackEngine.State.DEALER_TURN and steps < 20:
		engine.advance_dealer()
		steps += 1
	_expect(engine.state == BlackjackEngine.State.RESOLUTION, "Dealer must terminate in resolution.")


func _test_values() -> void:
	_expect(_hand([1, 1, 9]).total() == 21, "A,A,9 = 21")
	_expect(_hand([1, 1, 9]).is_soft(), "A,A,9 is soft")
	_expect(_hand([1, 1, 9, 10]).total() == 21, "A,A,9,10 = 21")
	_expect(not _hand([1, 1, 9, 10]).is_soft(), "All aces can become 1")
	_expect(_hand([1, 1, 1, 1]).total() == 14, "Four aces = 14")
	_expect(_hand([1, 6]).total() == 17 and _hand([1, 6]).is_soft(), "A,6 is soft 17")
	_expect(_hand([1, 6, 10]).total() == 17 and not _hand([1, 6, 10]).is_soft(), "A,6,10 is hard 17")
	for rank: int in [11, 12, 13]:
		_expect(PlayingCard.new(rank).value() == 10, "Face cards are worth 10")
	_expect(_hand([2, 3, 4, 5]).total() == 14, "Number cards retain their value")
	_expect(Hand.new().total() == 0, "Empty hand has zero score")


func _test_naturals() -> void:
	_expect(_hand([1, 13]).is_blackjack(), "A,K is a natural")
	_expect(not _hand([1, 5, 5]).is_blackjack(), "Three-card 21 is not a natural")
	_expect(BlackjackEngine.compare_hands(_hand([1, 10]), _hand([7, 7, 7])) == BlackjackEngine.Outcome.BLACKJACK, "Natural beats non-natural 21")
	_expect(BlackjackEngine.compare_hands(_hand([7, 7, 7]), _hand([1, 10])) == BlackjackEngine.Outcome.DEALER_WIN, "Dealer natural beats non-natural 21")


func _test_comparison() -> void:
	_expect(BlackjackEngine.compare_hands(_hand([10, 8]), _hand([9, 9])) == BlackjackEngine.Outcome.PUSH, "Equal scores push")
	_expect(BlackjackEngine.compare_hands(_hand([10, 9]), _hand([10, 8])) == BlackjackEngine.Outcome.PLAYER_WIN, "Higher player wins")
	_expect(BlackjackEngine.compare_hands(_hand([10, 8]), _hand([10, 9])) == BlackjackEngine.Outcome.DEALER_WIN, "Higher dealer wins")
	_expect(BlackjackEngine.compare_hands(_hand([10, 8, 5]), _hand([10, 7])) == BlackjackEngine.Outcome.DEALER_WIN, "Player bust loses")
	_expect(BlackjackEngine.compare_hands(_hand([10, 8]), _hand([10, 8, 5])) == BlackjackEngine.Outcome.PLAYER_WIN, "Dealer bust loses")


func _test_payouts() -> void:
	for wager: int in range(10, 41, 2):
		_expect(BlackjackEngine.payout(BlackjackEngine.Outcome.PLAYER_WIN, wager) == wager * 2, "Normal payout is exact 1:1")
		_expect(BlackjackEngine.payout(BlackjackEngine.Outcome.BLACKJACK, wager) == wager + wager * 3 / 2, "Blackjack payout is exact 3:2")
		_expect(BlackjackEngine.payout(BlackjackEngine.Outcome.PUSH, wager) == wager, "Push returns original bet")
		_expect(BlackjackEngine.payout(BlackjackEngine.Outcome.DEALER_WIN, wager) == 0, "Loss returns nothing")


func _test_invalid_bets() -> void:
	var engine := BlackjackEngine.new()
	for amount: int in [-10, 0, 8, 9, 11, 39, 41, 42, 100]:
		_expect(not engine.select_bet(amount), "Reject invalid wager %d" % amount)
	_expect(engine.balance == 100 and engine.selected_bet == 10, "Invalid bets leave state intact")
	engine.balance = 17
	_expect(not engine.select_bet(18), "Cannot wager more than balance")
	_expect(engine.select_bet(16), "Can wager an affordable even amount")
	engine.begin_hand()
	_expect(engine.balance == 1 and engine.committed_bet == 16, "Stake removed once")
	_expect(not engine.select_bet(10), "Cannot change committed bet")
	var poor := BlackjackEngine.new()
	poor.balance = 9
	_expect(not poor.begin_hand() and poor.balance == 9, "Cannot overdraw balance")


func _test_deck() -> void:
	var deck := Deck.new()
	var seen: Dictionary = {}
	_expect(deck.remaining() == 52, "Standard deck size")
	var first := deck.peek()
	_expect(deck.peek() == first and deck.remaining() == 52, "Peek consumes nothing")
	for index: int in range(52):
		var card := deck.draw()
		_expect(card != null and not seen.has(card.id()), "Each card is unique")
		seen[card.id()] = true
	_expect(deck.remaining() == 0 and deck.draw() == null and deck.peek() == null, "Empty deck is safe")


func _test_shuffle() -> void:
	var first := Deck.new()
	var second := Deck.new()
	first.shuffle(1729)
	second.shuffle(1729)
	var seen: Dictionary = {}
	var reordered: bool = false
	for index: int in range(52):
		var card := first.draw()
		reordered = reordered or card.id() != index
		_expect(card.id() == second.draw().id(), "Seeded shuffle is reproducible")
		_expect(not seen.has(card.id()), "Shuffle cannot duplicate cards")
		seen[card.id()] = true
	_expect(reordered, "Shuffle changes deck order")


func _test_deal() -> void:
	var engine := _dealt([10, 9, 7, 8])
	_expect(engine.player_hand.total() == 17 and engine.dealer_hand.total() == 17, "Deal alternates player, dealer")
	_expect(engine.player_hand.count() == 2 and engine.dealer_hand.count() == 2, "Two initial cards each")
	_expect(not engine.dealer_revealed, "Dealer hole card stays hidden during player turn")
	_expect(engine.state == BlackjackEngine.State.PLAYER_TURN and engine.deck.remaining() == 48, "Initial deal advances turn")


func _test_normal_win() -> void:
	var engine := _dealt([10, 10, 9, 8], 40)
	_expect(engine.balance == 60 and engine.committed_bet == 40, "40 chips held while playing")
	engine.stand()
	_finish_dealer(engine)
	_expect(engine.outcome == BlackjackEngine.Outcome.PLAYER_WIN, "Player 19 beats dealer 18")
	_expect(engine.balance == 140 and engine.last_return == 80 and engine.committed_bet == 0, "Normal win adds net 40")


func _test_blackjack_payment() -> void:
	var engine := _dealt([1, 10, 13, 8], 10)
	_expect(engine.outcome == BlackjackEngine.Outcome.BLACKJACK, "Natural resolves immediately")
	_expect(engine.state == BlackjackEngine.State.RESOLUTION and engine.dealer_revealed, "Natural reveals dealer")
	_expect(engine.balance == 115 and engine.last_return == 25, "10-chip blackjack returns 25, net +15")


func _test_dealer_naturals() -> void:
	var dealer := _dealt([10, 1, 8, 13])
	_expect(dealer.outcome == BlackjackEngine.Outcome.DEALER_WIN and dealer.balance == 90, "Dealer-only natural wins")
	var both := _dealt([1, 1, 10, 13])
	_expect(both.outcome == BlackjackEngine.Outcome.PUSH and both.balance == 100, "Two naturals push")


func _test_push() -> void:
	var engine := _dealt([10, 9, 8, 9], 22)
	engine.stand()
	_finish_dealer(engine)
	_expect(engine.outcome == BlackjackEngine.Outcome.PUSH and engine.balance == 100, "Push restores balance")
	_expect(engine.last_return == 22, "Returns held wager only")


func _test_player_bust() -> void:
	var engine := _dealt([10, 9, 8, 7, 5])
	engine.hit()
	_expect(engine.player_hand.total() == 23 and engine.balance == 90, "Bust loses bet")
	_expect(engine.state == BlackjackEngine.State.RESOLUTION and engine.dealer_hand.count() == 2, "Dealer does not draw after player bust")
	_expect(not engine.stand() and not engine.hit(), "No actions after bust")


func _test_dealer_bust() -> void:
	var engine := _dealt([10, 9, 8, 7, 10])
	engine.stand()
	_finish_dealer(engine)
	_expect(engine.dealer_hand.total() == 26 and engine.balance == 110, "Dealer bust pays player")
	var multiple := _dealt([10, 2, 8, 3, 4, 6, 5])
	multiple.stand()
	_finish_dealer(multiple)
	_expect(multiple.dealer_hand.count() == 5 and multiple.dealer_hand.total() == 20, "Dealer keeps drawing below 17")


func _test_stand_17() -> void:
	var soft := _dealt([10, 1, 8, 6])
	soft.stand()
	_finish_dealer(soft)
	_expect(soft.dealer_hand.is_soft() and soft.dealer_hand.count() == 2, "Dealer stands on soft 17")
	var hard := _dealt([10, 10, 8, 7])
	hard.stand()
	_finish_dealer(hard)
	_expect(hard.dealer_hand.count() == 2, "Dealer stands on hard 17")


func _test_hit_21() -> void:
	var engine := _dealt([5, 10, 6, 8, 10])
	engine.hit()
	_expect(engine.state == BlackjackEngine.State.DEALER_TURN and engine.player_hand.total() == 21, "21 automatically stands")
	_finish_dealer(engine)
	_expect(engine.outcome == BlackjackEngine.Outcome.PLAYER_WIN and engine.balance == 110, "Three-card 21 only pays 1:1")


func _test_states() -> void:
	var engine := BlackjackEngine.new(_deck([10, 9, 8, 8]))
	var states: Array[int] = [engine.state]
	engine.state_changed.connect(func(_old: int, current: int) -> void: states.append(current))
	_expect(not engine.hit() and not engine.stand() and not engine.deal_next_card(), "Reject actions while betting")
	_expect(not engine.advance_dealer() and not engine.next_hand(), "Reject wrong phases while betting")
	engine.begin_hand()
	_expect(not engine.hit() and not engine.stand() and not engine.next_hand(), "Reject actions while dealing")
	for index: int in range(4):
		engine.deal_next_card()
	_expect(not engine.advance_dealer() and not engine.next_hand(), "Reject dealer/next commands during player turn")
	engine.stand()
	_expect(not engine.hit() and not engine.stand() and not engine.begin_hand(), "Reject player commands during dealer turn")
	_finish_dealer(engine)
	engine.next_hand()
	_expect(states == [0, 1, 2, 3, 4, 0], "Expected BETTING → DEALING → PLAYER → DEALER → RESOLUTION → BETTING")


func _test_duplicate_actions() -> void:
	var engine := BlackjackEngine.new(_deck([10, 9, 8, 8]))
	engine.begin_hand()
	_expect(not engine.begin_hand() and engine.balance == 90, "Double deal cannot deduct twice")
	for index: int in range(4):
		engine.deal_next_card()
	_expect(not engine.deal_next_card(), "Cannot deal a fifth opening card")
	engine.stand()
	_finish_dealer(engine)
	var settled: int = engine.balance
	for index: int in range(10):
		_expect(not engine.advance_dealer() and not engine.stand() and not engine.hit(), "Repeated resolution actions rejected")
	_expect(engine.balance == settled, "Settlement happens exactly once")


func _test_game_over() -> void:
	var engine := BlackjackEngine.new(_deck([10, 10, 7, 9]))
	engine.balance = 15
	engine.begin_hand()
	for index: int in range(4):
		engine.deal_next_card()
	engine.stand()
	_finish_dealer(engine)
	engine.next_hand()
	_expect(engine.state == BlackjackEngine.State.GAME_OVER and engine.balance == 5, "Fewer than ten chips ends game")
	_expect(not engine.begin_hand() and not engine.next_hand() and not engine.select_bet(10), "Game over is terminal")
	var clamp := BlackjackEngine.new(_deck([10, 10, 7, 9]))
	clamp.balance = 55
	clamp.select_bet(40)
	clamp.begin_hand()
	for index: int in range(4):
		clamp.deal_next_card()
	clamp.stand()
	_finish_dealer(clamp)
	clamp.next_hand()
	_expect(clamp.state == BlackjackEngine.State.BETTING and clamp.selected_bet == 14, "Next wager clamps to affordable even amount")
	_expect(clamp.balance == 15, "Odd balance remains valid")


func _test_reshuffle() -> void:
	var engine := _dealt([10, 9, 8, 8])
	var original: Deck = engine.deck
	engine.stand()
	_finish_dealer(engine)
	engine.next_hand()
	engine.begin_hand()
	_expect(engine.deck == original and engine.deck.remaining() == 48, "Keep undealt cards across hands")
	var short_deck := Deck.new()
	for index: int in range(29):
		short_deck.draw()
	var short_engine := BlackjackEngine.new(short_deck)
	short_engine.begin_hand()
	_expect(short_engine.reshuffled and short_engine.deck.remaining() == 52, "Rebuild only before a hand below safety reserve")
	_expect(short_engine.deck != short_deck, "New full single deck after reshuffle")


func _test_hooks() -> void:
	var engine := _dealt([5, 9, 6, 8, 10])
	var remaining: int = engine.deck.remaining()
	_expect(engine.peek_next_card().rank == 10 and engine.deck.remaining() == remaining, "Engine can inspect next card")
	engine.reveal_dealer_card()
	_expect(engine.dealer_revealed and engine.state == BlackjackEngine.State.PLAYER_TURN, "Reveal does not change turn")
	_expect(not engine.replace_player_card(-1, PlayingCard.new(2)), "Invalid replacement index rejected")
	_expect(engine.replace_player_card(0, PlayingCard.new(7)), "Player card can be replaced by a future ability")
	_expect(engine.player_hand.total() == 13, "Replacement updates scoring")
	engine.replace_player_card(1, PlayingCard.new(8))
	engine.replace_player_card(0, PlayingCard.new(13))
	engine.hit()
	_expect(not engine.replace_player_card(0, PlayingCard.new(2)), "Replacement forbidden outside player turn")


func _test_simulation() -> void:
	for random_seed: int in range(500):
		var deck := Deck.new()
		deck.shuffle(random_seed)
		var engine := BlackjackEngine.new(deck)
		var before: int = engine.balance
		var wager: int = 10 + 2 * (random_seed % 16)
		engine.select_bet(wager)
		_expect(engine.begin_hand(), "Simulation can start a legal round")
		while engine.state == BlackjackEngine.State.DEALING:
			engine.deal_next_card()
		var player_steps: int = 0
		while engine.state == BlackjackEngine.State.PLAYER_TURN and player_steps < 12:
			if engine.player_hand.total() < 17:
				engine.hit()
			else:
				engine.stand()
			player_steps += 1
		if engine.state == BlackjackEngine.State.DEALER_TURN:
			_finish_dealer(engine)
		_expect(engine.balance == before - wager + engine.last_return, "Money conservation each round")
		_expect(engine.balance >= 0 and engine.committed_bet == 0, "No negative balances or stuck stakes")
		var seen: Dictionary = {}
		for card: PlayingCard in engine.player_hand.cards() + engine.dealer_hand.cards():
			_expect(not seen.has(card.id()), "No duplicate cards across both hands")
			seen[card.id()] = true
		_expect(engine.deck.remaining() >= 0, "No deck underflow")
		engine.next_hand()


func _wait_idle(controller: GameController) -> void:
	var deadline: int = Time.get_ticks_msec() + 6000
	while controller.busy and Time.get_ticks_msec() < deadline:
		await process_frame
	_expect(not controller.busy, "Controller finishes its animation sequence")


func _test_controller_lock() -> void:
	_cases += 1
	var before: int = _failures
	var controller := GameController.new()
	controller.table_path = NodePath("")
	controller.engine = BlackjackEngine.new(_deck([5, 9, 6, 8, 2, 10]))
	controller.deal_delay = 0.001
	controller.dealer_delay = 0.001
	root.add_child(controller)
	controller.request_deal()
	controller.request_deal()
	controller.request_bet(40)
	controller.request_hit()
	controller.request_stand()
	_expect(controller.busy and controller.engine.balance == 90, "Deal locks controls before first await")
	await _wait_idle(controller)
	_expect(controller.engine.player_hand.count() == 2 and controller.engine.selected_bet == 10, "Spam cannot add opening cards or change bet")
	controller.request_hit()
	controller.request_hit()
	controller.request_stand()
	_expect(controller.engine.player_hand.count() == 3, "Double hit during animation draws once")
	await _wait_idle(controller)
	_expect(controller.engine.state == BlackjackEngine.State.PLAYER_TURN, "Stand during hit animation ignored")
	controller.request_stand()
	controller.request_stand()
	controller.request_deal()
	_expect(controller.engine.state == BlackjackEngine.State.DEALER_TURN, "Deal cannot interrupt the dealer animation")
	await _wait_idle(controller)
	_expect(controller.engine.state == BlackjackEngine.State.BETTING, "Betting resumes automatically after resolution")
	_expect(controller.engine.round_number == 1, "Returning to betting never automatically deals")
	controller.queue_free()
	await process_frame
	print("%s Controller animation locks" % ["PASS" if before == _failures else "FAIL"])


func _test_scene() -> void:
	_cases += 1
	var before: int = _failures
	var scene: PackedScene = load("res://casino_table.tscn")
	_expect(scene != null, "Main scene loads")
	var table := scene.instantiate()
	var controller: GameController = table.get_node("GameController")
	controller.runs_enabled = false # Preserve this pre-H6 fixture.
	controller.development_controls = true
	controller.persistence_enabled = false
	controller.engine = BlackjackEngine.new(_deck([10, 10, 7, 9]))
	controller.engine.balance = 10
	controller.deal_delay = 0.001
	controller.dealer_delay = 0.001
	root.add_child(table)
	await process_frame
	var ui: TableUI = table.get_node("Interface/TableUI")
	var primary: Button = ui.get_node("%PrimaryAction")
	var hit: Button = ui.get_node("%Hit")
	var stand: Button = ui.get_node("%Stand")
	_expect(primary.visible and not primary.disabled, "Deal button starts enabled")
	primary.pressed.emit()
	_expect(primary.disabled, "Deal disabled during animation")
	await _wait_idle(controller)
	_expect(hit.is_visible_in_tree() and not hit.disabled and not stand.disabled, "Player controls enabled on player turn")
	_expect(ui.get_node("%DealerTotal").text == "10 + ?", "Hole card score hidden")
	var dealer_view: HandView = ui.get_node("%DealerCards")
	_expect(dealer_view.get_child(1).face_down, "Hole card face hidden")
	stand.pressed.emit()
	_expect(hit.disabled and stand.disabled, "Turn controls disabled synchronously")
	while controller.engine.state == BlackjackEngine.State.DEALER_TURN:
		await process_frame
	_expect(not dealer_view.get_child(1).face_down, "Hole card revealed while showing the result")
	await _wait_idle(controller)
	_expect(controller.engine.state == BlackjackEngine.State.GAME_OVER, "Controller automatically shows game over")
	_expect(ui.get_node("%GameOver").visible, "Game-over overlay visible")
	_expect(dealer_view.get_child_count() == 0, "Cards collected before game over")
	ui.get_node("%Restart").pressed.emit()
	_expect(controller.engine.balance == 100 and controller.engine.round_number == 0, "Restart creates a separate fresh game")
	_expect(not ui.get_node("%GameOver").visible and not primary.disabled, "Restart resets interface")
	_expect(ui.get_node("%DealerCards").get_child_count() == 0, "Restart clears previous cards")
	table.queue_free()
	await process_frame
	print("%s Full scene, buttons, hidden card, game over and restart" % ["PASS" if before == _failures else "FAIL"])
