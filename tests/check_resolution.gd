extends SceneTree

var _checks: int = 0
var _failures: int = 0
var _capture: bool = false


func _initialize() -> void:
	_capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _run() -> void:
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var cases: Array[Dictionary] = [
		{"name": "win", "ranks": [10, 9, 9, 8], "title": "WIN", "net": 20, "size": Vector2i(450, 800)},
		{"name": "lose", "ranks": [10, 10, 7, 9], "title": "LOSE", "net": -20, "size": Vector2i(360, 640)},
		{"name": "push", "ranks": [10, 9, 8, 9], "title": "PUSH", "net": 0, "size": Vector2i(390, 844)},
		{"name": "blackjack", "ranks": [1, 10, 13, 8], "title": "BLACKJACK", "net": 30, "size": Vector2i(768, 1024)},
		{"name": "dealer-natural", "ranks": [10, 1, 8, 13], "title": "LOSE", "net": -20, "size": Vector2i(1280, 720)},
		{"name": "both-naturals", "ranks": [1, 1, 10, 13], "title": "PUSH", "net": 0, "size": Vector2i(450, 800)},
		{"name": "bust", "ranks": [10, 9, 8, 7, 5], "title": "LOSE", "net": -20, "size": Vector2i(450, 800), "hit": true},
		{"name": "game-over", "ranks": [10, 10, 7, 9], "title": "LOSE", "net": -20, "size": Vector2i(450, 800), "balance": 20},
		{"name": "clamped-bet", "ranks": [10, 10, 7, 9], "title": "LOSE", "net": -20, "size": Vector2i(450, 800), "balance": 35, "expected_bet": 14, "next_bet": 12},
	]
	for scenario: Dictionary in cases:
		await _check_round(scenario)
	print("RESOLUTION RESULT: %d scenarios, %d checks, %d failures" % [cases.size(), _checks, _failures])
	quit(0 if _failures == 0 else 1)


func _check_round(scenario: Dictionary) -> void:
	var failures_before: int = _failures
	root.size = scenario.size
	var order: Array[PlayingCard] = _draw_order(scenario.ranks)
	var engine := BlackjackEngine.new(Deck.new(order))
	var starting_balance: int = scenario.get("balance", 100)
	engine.balance = starting_balance
	engine.select_bet(20)
	var settlements: Array[int] = [0]
	engine.state_changed.connect(func(_old: int, current: int) -> void:
		if current == BlackjackEngine.State.RESOLUTION:
			settlements[0] += 1
	)
	var scene: PackedScene = load("res://casino_table.tscn")
	var table := scene.instantiate()
	var controller: GameController = table.get_node("GameController")
	controller.runs_enabled = false # Preserve this pre-H6 fixture.
	controller.development_controls = true
	controller.persistence_enabled = false
	var ui: TableUI = table.get_node("Interface/TableUI")
	controller.engine = engine
	controller.deal_delay = 0.03
	controller.dealer_delay = 0.03
	_expect(is_equal_approx(ui.result_hold_seconds, 1.0), "Default result reading time is one second")
	if not _capture:
		ui.result_hold_seconds = 0.18
		ui.collection_seconds = 0.12
		ui.collection_fade_seconds = 0.06
	root.add_child(table)
	await _frames()
	var primary: Button = ui.get_node("%PrimaryAction")
	var bank: Label = ui.get_node("%Balance")
	var dealer: HandView = ui.get_node("%DealerCards")
	var player: HandView = ui.get_node("%PlayerCards")
	var stack: Control = ui.get_node("%CollectionLayer")
	_expect(bank.text.to_int() == starting_balance, "Counter starts at total bankroll")
	primary.pressed.emit()
	await _until(func() -> bool: return engine.state != BlackjackEngine.State.DEALING, "Opening deal completes")
	if engine.state == BlackjackEngine.State.PLAYER_TURN:
		await _until(func() -> bool: return not controller.busy, "Deal unlocks player actions")
		_expect(bank.text.to_int() == starting_balance, "Reserved stake remains in displayed total")
		if scenario.get("hit", false):
			controller.request_hit()
		else:
			controller.request_stand()
	await _until(func() -> bool: return ui.resolution_phase == TableUI.ResolutionPhase.RESULT, "Result animation begins")
	var net: int = scenario.net
	var final_balance: int = starting_balance + net
	var remaining: int = engine.deck.remaining()
	var next_card_id: int = engine.peek_next_card().id()
	var player_ids: Array[int] = _ids(engine.player_hand.cards())
	var dealer_ids: Array[int] = _ids(engine.dealer_hand.cards())
	var delta: Label = ui.get_node("%NetChange")
	var expected_delta: String = "+%d" % net if net > 0 else ("−%d" % -net if net < 0 else "0")
	_expect(delta.text == expected_delta, "Floating chips show net gain/loss, including zero on pushes")
	_expect(ui.get_node("%Status").text == scenario.title, "Correct WIN/LOSE/PUSH/BLACKJACK title")
	var expected_color: Color = TableUI.GREEN if net > 0 else (TableUI.RED if net < 0 else TableUI.GOLD)
	_expect(delta.get_theme_color("font_color") == expected_color, "Win, loss and push have distinct colors")
	_expect(engine.balance == final_balance and settlements[0] == 1, "Economy settles exactly once before animation")
	_expect(controller.busy and not primary.visible, "Deal is hidden while result is shown")
	_expect(dealer.get_child_count() == dealer_ids.size() and player.get_child_count() == player_ids.size(), "Both hands remain readable during result")
	_expect(not dealer.get_child(1).face_down, "Dealer hole card revealed during result")
	_spam(controller)
	engine.changed.emit()
	await create_timer(ui.result_hold_seconds * 0.35).timeout
	var displayed: int = bank.text.to_int()
	if net == 0:
		_expect(displayed == starting_balance, "Push counter remains unchanged")
	else:
		_expect(displayed > mini(starting_balance, final_balance) and displayed < maxi(starting_balance, final_balance), "Bank counter passes through intermediate integer values")
	_expect(ui.resolution_phase == TableUI.ResolutionPhase.RESULT, "Cards held before collection begins")
	_check_bounds(ui)
	await _screenshot(scenario.name + "-result")
	await _until(func() -> bool: return ui.resolution_phase == TableUI.ResolutionPhase.COLLECTING, "Collection begins after result")
	_expect(stack.get_child_count() == player_ids.size() + dealer_ids.size(), "Existing card nodes move into one collection layer")
	_expect(dealer.get_child_count() == 0 and player.get_child_count() == 0, "Cards leave both hand containers")
	_expect(controller.busy and not primary.visible, "Deal stays hidden throughout collection")
	_spam(controller)
	engine.changed.emit()
	_expect(stack.get_child_count() == player_ids.size() + dealer_ids.size(), "Rendering during collection cannot duplicate cards")
	if scenario.name == "push":
		root.size = Vector2i(450, 800)
		await _frames()
	await create_timer(ui.collection_seconds + 0.10).timeout
	await _screenshot(scenario.name + "-collection")
	await _until(func() -> bool: return not controller.busy, "Collection and fade finish")
	_expect(ui.resolution_phase == TableUI.ResolutionPhase.CLEARED, "Presentation completes before controls unlock")
	_expect(stack.get_child_count() == 0 and dealer.get_child_count() == 0 and player.get_child_count() == 0, "No card nodes remain anywhere on table")
	_expect(bank.text.to_int() == final_balance and engine.balance == final_balance, "Counter reaches the settled balance exactly")
	_expect(settlements[0] == 1, "Input spam cannot duplicate settlement")
	_expect(engine.deck.remaining() == remaining and engine.peek_next_card().id() == next_card_id, "Presentation consumes no cards")
	_expect(_ids(engine.player_hand.cards()) == player_ids and _ids(engine.dealer_hand.cards()) == dealer_ids, "Visual cleanup preserves the engine's hands")
	engine.changed.emit()
	await ui.play_resolution(engine)
	_expect(stack.get_child_count() == 0 and player.get_child_count() == 0 and dealer.get_child_count() == 0, "Repeated rendering/animation request cannot resurrect cards")
	_check_bounds(ui)
	await _screenshot(scenario.name + "-cleared")
	if final_balance < BlackjackEngine.MIN_BET:
		_expect(engine.state == BlackjackEngine.State.GAME_OVER and ui.get_node("%GameOver").visible, "Game over appears only after collection")
		_expect(not primary.visible, "No deal action when bankrupt")
		controller.request_deal()
		_expect(engine.balance == final_balance, "Game-over actions cannot pay again")
		ui.get_node("%Restart").pressed.emit()
		_expect(controller.engine.balance == 100 and controller.engine.round_number == 0, "Restart creates a fresh game")
		_expect(not ui.get_node("%NetChangeMotion").visible and stack.get_child_count() == 0, "Restart clears presentation state")
	else:
		_expect(engine.state == BlackjackEngine.State.BETTING and primary.visible and not primary.disabled, "Betting and Deal appear automatically after cleanup")
		_expect(primary.text == "REPARTIR   →", "Primary action is always Deal")
		var expected_bet: int = scenario.get("expected_bet", 20)
		_expect(engine.selected_bet == expected_bet and engine.is_valid_bet(expected_bet), "Previous wager is preserved or clamped to an affordable even amount")
		_expect(ui.get_node("%BetValue").text == str(expected_bet), "Selector displays the retained or adjusted wager")
		await _frames()
		_expect(engine.state == BlackjackEngine.State.BETTING and engine.round_number == 1, "Betting waits for explicit player input")
		_expect(dealer.get_child_count() == 0 and player.get_child_count() == 0, "Betting table stays empty")
		var next_bet: int = scenario.get("next_bet", 22)
		controller.request_bet(next_bet)
		_expect(engine.selected_bet == next_bet and not ui.get_node("%IncreaseBet").disabled, "Player can edit next bet before dealing")
		_expect(engine.deck.remaining() == remaining, "Returning to betting does not draw")
		primary.pressed.emit()
		primary.pressed.emit()
		controller.request_deal()
		_expect(player.get_child_count() == 1 and player.get_child(0).modulate.a < 1.0, "Explicit deal starts existing card-entry animation")
		await _until(func() -> bool: return not controller.busy, "Second opening deal finishes")
		_expect(engine.round_number == 2 and player.get_child_count() == 2 and dealer.get_child_count() == 2, "New hand contains only four fresh opening visuals")
		_expect(engine.balance == final_balance - next_bet and settlements[0] == 1, "Double-click charges the second stake once; first result never pays twice")
	# Drain only the test fixture, after all interactions, to check every remaining ID.
	for index: int in range(52 - engine.deck.remaining(), 52):
		_expect(engine.deck.draw().id() == order[index].id(), "Entire remaining deck order is unchanged")
	table.queue_free()
	await process_frame
	print("%s %s (%s)" % ["PASS" if failures_before == _failures else "FAIL", scenario.name, scenario.size])


func _draw_order(ranks: Array) -> Array[PlayingCard]:
	var cards: Array[PlayingCard] = []
	var used: Dictionary = {}
	for rank: int in ranks:
		for suit: int in range(4):
			var card := PlayingCard.new(rank, suit as PlayingCard.Suit)
			if not used.has(card.id()):
				cards.append(card)
				used[card.id()] = true
				break
	var rest := Deck.new()
	while rest.remaining() > 0:
		var card := rest.draw()
		if not used.has(card.id()):
			cards.append(card)
	return cards


func _ids(cards: Array[PlayingCard]) -> Array[int]:
	var result: Array[int] = []
	for card: PlayingCard in cards:
		result.append(card.id())
	return result


func _spam(controller: GameController) -> void:
	for attempt: int in range(3):
		controller.request_deal()
		controller.request_hit()
		controller.request_stand()
		controller.request_bet(40)
		controller.request_restart()


func _check_bounds(ui: TableUI) -> void:
	for path: String in ["%Status", "%NetChange", "%Balance", "%InventoryAction", "%BetValue"]:
		var control: Control = ui.get_node(path)
		_expect(ui.get_global_rect().encloses(control.get_global_rect()), "%s inside viewport" % path)


func _until(condition: Callable, message: String) -> void:
	var deadline: int = Time.get_ticks_msec() + 6000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await process_frame
	_expect(condition.call(), message)


func _frames() -> void:
	for frame: int in range(4):
		await process_frame


func _screenshot(label: String) -> void:
	if _capture:
		await RenderingServer.frame_post_draw
		var picture: Image = root.get_texture().get_image()
		_expect(picture.save_png("res://.godot/polish-%s.png" % label) == OK, "Save animation capture")


func _expect(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error(message)
