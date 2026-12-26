extends SceneTree

var _checks: int = 0
var _failures: int = 0
var _capture: bool = false
const EYE = preload("res://resources/organs/cybernetic_eye.tres")


func _initialize() -> void:
	_capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _run() -> void:
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var cases: Array[Dictionary] = [
		{"name": "peek-win", "ranks": [10, 9, 6, 8, 4], "use": true, "hit": true, "result": OrganWagerSystem.Result.WIN_COOLDOWN, "balance": 120},
		{"name": "unused-win", "ranks": [10, 9, 9, 8], "result": OrganWagerSystem.Result.WIN_COOLDOWN, "balance": 120},
		{"name": "loss", "ranks": [10, 10, 7, 9], "result": OrganWagerSystem.Result.LOST, "balance": 80},
		{"name": "push-keep", "ranks": [10, 9, 8, 9], "keep": true, "result": OrganWagerSystem.Result.PUSH_AVAILABLE, "balance": 100},
		{"name": "push-lose", "ranks": [10, 9, 8, 9], "keep": false, "result": OrganWagerSystem.Result.PUSH_LOST, "balance": 100},
		{"name": "natural", "ranks": [1, 10, 13, 8], "result": OrganWagerSystem.Result.WIN_COOLDOWN, "balance": 130},
		{"name": "dealer-natural", "ranks": [10, 1, 8, 13], "result": OrganWagerSystem.Result.LOST, "balance": 80},
		{"name": "double-natural", "ranks": [1, 1, 10, 13], "keep": true, "result": OrganWagerSystem.Result.PUSH_AVAILABLE, "balance": 100},
		{"name": "game-over", "ranks": [10, 10, 7, 9], "result": OrganWagerSystem.Result.LOST, "start": 20, "balance": 0},
		{"name": "late-peek-win", "late": true, "ranks": [10, 9, 6, 8, 4], "use": true, "hit": true, "result": OrganWagerSystem.Result.WIN_COOLDOWN, "balance": 120},
		{"name": "late-loss-game-over", "late": true, "ranks": [10, 10, 7, 9], "result": OrganWagerSystem.Result.LOST, "start": 20, "balance": 0},
		{"name": "late-push-keep", "late": true, "ranks": [10, 9, 8, 9], "keep": true, "result": OrganWagerSystem.Result.PUSH_AVAILABLE, "balance": 100},
		{"name": "late-push-lose", "late": true, "ranks": [10, 9, 8, 9], "keep": false, "result": OrganWagerSystem.Result.PUSH_LOST, "balance": 100},
		{"name": "late-after-hit", "late": true, "hit_before_commit": true, "ranks": [10, 9, 2, 8, 2, 6], "use": true, "hit": true, "result": OrganWagerSystem.Result.WIN_COOLDOWN, "balance": 120},
	]
	var sizes: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(450, 800), Vector2i(768, 1024), Vector2i(1280, 720)]
	for index: int in range(cases.size()):
		root.size = sizes[index % sizes.size()]
		await _scenario(cases[index])
	await _review_scene_smoke()
	print("ORGAN UI RESULT: %d scenarios, %d checks, %d failures" % [cases.size(), _checks, _failures])
	quit(0 if _failures == 0 else 1)


func _scenario(data: Dictionary) -> void:
	var before := _failures
	var scene: PackedScene = load("res://casino_table.tscn")
	var table := scene.instantiate()
	var controller: GameController = table.get_node("GameController")
	controller.runs_enabled = false # Preserve this pre-H6 fixture.
	controller.development_controls = true
	controller.persistence_enabled = false
	var ui: TableUI = table.get_node("Interface/TableUI")
	var ranks: Array[int] = []
	ranks.assign(data.ranks)
	controller.engine = BlackjackEngine.new(_deck(ranks))
	var engine := controller.engine
	engine.balance = data.get("start", 100)
	engine.select_bet(20)
	var random := RandomNumberGenerator.new()
	random.seed = _seed_for(data.get("keep", true))
	var inventory := OrganInventory.new()
	var eye := inventory.add(EYE)
	controller.organs = OrganWagerSystem.new(inventory, EncounterContext.new(), random)
	if not _capture:
		controller.deal_delay = 0.04
		controller.dealer_delay = 0.04
		ui.result_hold_seconds = 0.18
		ui.collection_seconds = 0.12
		ui.collection_fade_seconds = 0.06
	root.add_child(table)
	await _frames()
	var panel: OrganPanel = ui.get_node("%OrganPanel")
	var action: Button = panel.get_node("%OrganAction")
	var state: Label = panel.get_node("%OrganState")
	var detail: Label = panel.get_node("%OrganDetail")
	var primary: Button = ui.get_node("%PrimaryAction")
	var development: Button = ui.get_node("%DevelopmentEncounter")
	_expect(controller.organs.selected_id == &"" and not action.disabled, "Starts without selected organ")
	_expect(detail.text.contains("50% conservar") and detail.text.contains("50% perder"), "Risk is visible before commitment")
	_check_layout(ui)
	if data.name == "peek-win":
		await _screenshot("available")
	controller.request_organ_ability()
	_expect(controller.ability.used_hand_id == -1, "BETTING cannot activate")
	if not data.get("late", false):
		_click(action)
		await _until(func() -> bool: return not controller.busy, "Organ sequence finishes")
		_expect(controller.organs.selected_id == eye.instance_id and state.text.begins_with("SELECCIONADO"), "Mouse selects eye")
		_click(action)
		await _until(func() -> bool: return not controller.busy, "Organ sequence finishes")
		_expect(controller.organs.selected_id == &"", "Mouse can reserve eye instead")
		_click(action)
		await _until(func() -> bool: return not controller.busy, "Organ sequence finishes")
	await _frames()
	_check_layout(ui)
	if data.name == "peek-win":
		await _screenshot("selected")
	_click(primary)
	_click(primary)
	if data.get("late", false):
		_expect(controller.organs.committed == null and eye.state == OrganInstance.State.AVAILABLE, "Deal without selection keeps organ available")
	else:
		_expect(controller.organs.committed == eye and eye.state == OrganInstance.State.COMMITTED, "Deal commits exactly once")
	_spam(controller)
	if data.get("late", false):
		_expect(controller.organs.committed == null and action.disabled, "Cannot commit during dealing")
	_expect(engine.round_number == 1 and controller.organs.encounter.current_id == 1, "Busy blocks duplicate deal and dealer change")
	_expect(controller.ability.used_hand_id == -1, "Busy does not use ability")
	await _until(func() -> bool: return engine.state != BlackjackEngine.State.DEALING, "Deal completes")
	if engine.state == BlackjackEngine.State.PLAYER_TURN:
		await _until(func() -> bool: return not controller.busy, "Player input unlocks")
		if data.get("late", false):
			_expect(not action.disabled and action.text == "APOSTAR OJO", "Eye can be wagered after seeing initial cards")
			controller.request_organ_ability()
			_expect(controller.ability.used_hand_id == -1, "No query before late commitment")
			if data.get("hit_before_commit", false):
				_click(ui.get_node("%Hit"))
				controller.request_organ_selection(true)
				_expect(controller.organs.committed == null and action.disabled, "Hit animation blocks organ wager")
				await _until(func() -> bool: return not controller.busy, "Uncommitted hit completes")
				_expect(engine.state == BlackjackEngine.State.PLAYER_TURN and not action.disabled, "Can still wager after hit when turn continues")
			await _frames()
			_check_layout(ui)
			await _screenshot(data.name + "-can-wager")
			var balance_before := engine.balance
			var remaining_before := engine.deck.remaining()
			var next_before := engine.peek_next_card()
			_click(action)
			_expect(controller.organs.committed == eye and eye.state == OrganInstance.State.COMMITTED, "One mouse click immediately commits late wager")
			_expect(controller.ability.used_hand_id == -1 and controller.ability.revealed_card == null, "Commit click does not activate ability")
			controller.request_organ_selection(true)
			_expect(engine.balance == balance_before and engine.deck.remaining() == remaining_before and engine.peek_next_card() == next_before, "Late and duplicate wagers preserve cash and deck")
		await _until(func() -> bool: return not controller.busy, "Organ sequence finishes")
		_expect(not action.disabled and state.text.contains("LISTA"), "Manual ability ready")
		controller.request_organ_selection(false)
		controller.request_development_encounter()
		_expect(controller.organs.committed == eye and controller.organs.encounter.current_id == 1, "Commitment cannot change mid-hand")
		if data.get("use", false):
			var next := engine.peek_next_card()
			var count := engine.deck.remaining()
			_click(action)
			_click(action)
			_expect(controller.ability.revealed_card == next and action.disabled, "Mouse reveals real card once")
			_expect(engine.deck.remaining() == count, "UI ability consumes no card")
			_expect(detail.text.contains("SIGUIENTE CARTA: %s %s" % [next.rank_text(), next.suit_symbol()]), "Preview shows real rank and suit")
			await _frames()
			_check_layout(ui)
			await _screenshot(data.name + "-peek")
			await _until(func() -> bool: return not controller.busy, "Organ sequence finishes")
			if data.get("hit", false):
				var cards_before := engine.player_hand.count()
				_click(ui.get_node("%Hit"))
				_click(ui.get_node("%Hit"))
				await _until(func() -> bool: return not controller.busy, "Hit completes")
				_expect(engine.player_hand.card_at(cards_before) == next and engine.player_hand.count() == cards_before + 1, "Hit uses peeked card; double input blocked")
				_expect(controller.ability.revealed_card == null and not detail.text.contains("SIGUIENTE CARTA"), "Peek removed after consumption")
		_click(ui.get_node("%Stand"))
	await _until(func() -> bool: return ui.resolution_phase == TableUI.ResolutionPhase.RESULT, "Result animation starts")
	_expect(controller.organs.last_result == data.result, "Correct organ resolution: %s" % data.name)
	_expect(engine.balance == data.balance, "Correct cash result: %s" % data.name)
	var draw_count := controller.organs.push_draws
	var remaining := engine.deck.remaining()
	var next_id := engine.peek_next_card().id()
	_expect(action.disabled and development.disabled and not primary.visible, "No actions during result")
	if engine.outcome == BlackjackEngine.Outcome.PUSH:
		_expect(draw_count == 1 and state.text.contains("PUSH"), "PUSH result visible with one random draw")
		_expect(state.text.contains("DESFAVORABLE") != data.get("keep", true), "PUSH branch visibly identified")
	for i: int in range(5):
		_spam(controller)
		engine.changed.emit()
		controller.organs.settle(engine.round_number, engine.outcome)
	_expect(controller.organs.push_draws == draw_count and engine.balance == data.balance, "Repeated callbacks do not reroll or pay again")
	_check_layout(ui)
	await _screenshot(data.name + "-result")
	await _until(func() -> bool: return ui.resolution_phase == TableUI.ResolutionPhase.COLLECTING, "Cards begin collecting")
	_spam(controller)
	await _until(func() -> bool: return not controller.busy, "Collection finishes")
	_expect(ui.get_node("%PlayerCards").get_child_count() == 0 and ui.get_node("%DealerCards").get_child_count() == 0 and ui.get_node("%CollectionLayer").get_child_count() == 0, "All old card visuals removed")
	_expect(engine.deck.remaining() == remaining and engine.peek_next_card().id() == next_id, "Animations do not consume or reorder cards")
	_expect(controller.organs.selected_id == &"" and not controller.organs.hand_open, "No automatically selected organ after hand")
	await _frames()
	_check_layout(ui)
	await _screenshot(data.name + "-cleared")
	if data.balance < BlackjackEngine.MIN_BET:
		_expect(engine.state == BlackjackEngine.State.GAME_OVER and ui.get_node("%GameOver").visible, "Insufficient chips routes to game over")
		_expect(not primary.visible and action.disabled and development.disabled, "Game over cannot start another bet or restore eye")
		_expect(state.text.contains("PERDIDO") and ui.get_node("%FinalResult").text.contains("Órgano perdido"), "Game over retains eye loss feedback")
		_click(ui.get_node("%Restart"))
		_expect(controller.engine.round_number == 0 and controller.engine.balance == 100, "Restart is a fresh independent game")
		_expect(controller.eye == null and controller.profile.inventory.units().is_empty(), "APP-007: new game preserves loss and grants no special")
	else:
		_expect(engine.state == BlackjackEngine.State.BETTING and primary.visible and not primary.disabled, "Direct return to BETTING and manual deal")
		_expect(engine.round_number == 1 and engine.selected_bet == 20, "No automatic deal and chip bet retained")
		if data.result == OrganWagerSystem.Result.PUSH_AVAILABLE:
			_click(action)
			_expect(controller.organs.selected_id == eye.instance_id, "Favorable PUSH can select same eye against same dealer")
			await _until(func() -> bool: return not controller.busy, "Organ sequence finishes")
			_click(primary)
			_expect(controller.organs.committed == eye and controller.organs.encounter.current_id == 1, "Same eye committed again without changing dealer")
			await _until(func() -> bool: return not controller.busy, "Second deal completes")
		else:
			controller.request_organ_selection(true)
			_expect(controller.organs.selected_id == &"", "Lost or cooldown unit cannot be selected")
			_click(development)
			_expect(controller.organs.encounter.current_id == 2, "Development transition advances encounter")
			_expect(engine.balance == data.balance and engine.deck.remaining() == remaining, "Development transition does not touch money or deck")
			if data.result == OrganWagerSystem.Result.WIN_COOLDOWN:
				_expect(eye.state == OrganInstance.State.AVAILABLE and not action.disabled, "Next dealer makes same eye available")
				await _screenshot(data.name + "-cooldown-released")
			else:
				_expect(eye.state == OrganInstance.State.LOST and inventory.units().is_empty() and action.disabled, "Lost eye never restored by next dealer")
			_click(primary)
			await _until(func() -> bool: return not controller.busy, "Next hand works with no organ selected")
			_expect(controller.organs.committed == null and controller.organs.push_draws == draw_count, "No organ automatically committed or rerolled")
	_expect(engine.round_number <= 2, "No duplicate hand starts")
	table.queue_free()
	await process_frame
	print("%s %s (%s)" % ["PASS" if before == _failures else "FAIL", data.name, root.size])


func _spam(controller: GameController) -> void:
	controller.request_deal()
	controller.request_hit()
	controller.request_stand()
	controller.request_bet(40)
	controller.request_organ_selection(true)
	controller.request_organ_selection(false)
	controller.request_organ_ability()
	controller.request_development_encounter()
	controller.request_restart()


func _review_scene_smoke() -> void:
	var scene: PackedScene = load("res://tests/organ_review.tscn")
	var review := scene.instantiate()
	root.add_child(review)
	await _frames()
	var controller: GameController = review.get_node("CasinoTable/GameController")
	_expect(controller.engine.selected_bet == 20 and controller.engine.deck.remaining() == 52, "F6 review scene starts ready for manual betting")
	controller.deal_delay = 0.001
	controller.request_deal()
	await _until(func() -> bool: return not controller.busy, "F6 review fixture deals")
	controller.request_organ_selection(true)
	_expect(controller.organs.committed == controller.eye and controller.ability.used_hand_id == -1, "F6 default allows wagering after seeing cards")
	await _until(func() -> bool: return not controller.busy, "Organ sequence finishes")
	controller.request_organ_ability()
	_expect(controller.ability.revealed_card != null and controller.ability.revealed_card.rank == 4, "F6 default scenario exposes the promised next card")
	review.queue_free()
	await process_frame


func _check_layout(ui: TableUI) -> void:
	var bounds := ui.get_global_rect()
	var panel: OrganPanel = ui.get_node("%OrganPanel")
	_expect(panel.get_node("%OrganAction").size.y >= 132, "Eye touch target has at least 44 pixels at 360x640")
	for path: String in ["%DealerCards", "%PlayerCards", "%BetValue", "%OrganPanel", "%DevelopmentEncounter", "%DeckInfo"]:
		_expect(bounds.encloses(ui.get_node(path).get_global_rect()), "%s inside viewport %s" % [path, root.size])
	for path: String in ["%OrganName", "%OrganState", "%OrganDetail", "%OrganAction"]:
		var control: Control = panel.get_node(path)
		_expect(panel.get_global_rect().encloses(control.get_global_rect()), "%s inside organ panel" % path)
	var actions: Control = ui.get_node("ContentMargin/Layout/Actions")
	_expect(not panel.get_global_rect().intersects(actions.get_global_rect()), "Organ panel does not cover hand controls")
	_expect(not panel.get_global_rect().intersects(ui.get_node("%PlayerCards").get_global_rect()), "Organ panel does not cover cards")
	_expect(not panel.get_node("%OrganState").get_global_rect().intersects(panel.get_node("%OrganAction").get_global_rect()), "Organ state and action do not overlap")


func _click(button: Button) -> void:
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)


func _seed_for(keep: bool) -> int:
	for value: int in range(100):
		var random := RandomNumberGenerator.new()
		random.seed = value
		if (random.randf() < 0.5) == keep:
			return value
	return -1


func _deck(ranks: Array[int]) -> Deck:
	var order: Array[PlayingCard] = []
	var used: Dictionary = {}
	for rank: int in ranks:
		for suit: int in range(4):
			var card := PlayingCard.new(rank, suit as PlayingCard.Suit)
			if not used.has(card.id()):
				order.append(card)
				used[card.id()] = true
				break
	var rest := Deck.new()
	while rest.remaining() > 0:
		var card := rest.draw()
		if not used.has(card.id()):
			order.append(card)
	return Deck.new(order)


func _frames() -> void:
	for i: int in range(4):
		await process_frame


func _until(condition: Callable, message: String) -> void:
	var deadline := Time.get_ticks_msec() + 6000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await process_frame
	_expect(condition.call(), message)


func _screenshot(label: String) -> void:
	if not _capture:
		return
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	_expect(picture.save_png("res://.godot/h2-t07-%s.png" % label) == OK, "Screenshot saved: %s" % label)


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		push_error(message)
