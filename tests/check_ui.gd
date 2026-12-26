extends SceneTree

var _failures: int = 0
var _checks: int = 0
var _capture: bool = false


func _initialize() -> void:
	_capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _run() -> void:
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(450, 800)
	var scene: PackedScene = load("res://casino_table.tscn")
	var table := scene.instantiate()
	var controller: GameController = table.get_node("GameController")
	controller.runs_enabled = false # Preserve this pre-H6 fixture.
	controller.development_controls = true
	controller.persistence_enabled = false
	controller.engine = BlackjackEngine.new(_preview_deck())
	controller.deal_delay = 0.08
	controller.dealer_delay = 0.12
	root.add_child(table)
	var ui: TableUI = table.get_node("Interface/TableUI")
	await _layout_frames()
	_check_layout(ui)
	await _screenshot("betting")
	_click(ui.get_node("%IncreaseBet"))
	_expect(controller.engine.selected_bet == 12, "Mouse input increases bet")
	_click(ui.get_node("%PrimaryAction"))
	await _wait_idle(controller)
	_expect(controller.engine.state == BlackjackEngine.State.PLAYER_TURN, "Mouse input deals cards")
	_expect(ui.get_node("%DealerTotal").text == "9 + ?", "Hidden score during turn")
	_check_layout(ui)
	await _screenshot("player-turn")
	_click(ui.get_node("%Hit"))
	_click(ui.get_node("%Hit"))
	await _wait_idle(controller)
	_expect(controller.engine.player_hand.count() == 3, "Mouse double-click blocked during animation")
	_click(ui.get_node("%Stand"))
	await _wait_idle(controller)
	_expect(controller.engine.outcome == BlackjackEngine.Outcome.PLAYER_WIN, "Complete hand through real button input")
	await _screenshot("resolution")
	for dimensions: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(768, 1024), Vector2i(1280, 720)]:
		root.size = dimensions
		await _layout_frames()
		_check_layout(ui)
		print("LAYOUT %s: checked" % dimensions)
		await _screenshot("size-%dx%d" % [dimensions.x, dimensions.y])
	root.size = Vector2i(450, 800)
	await _layout_frames()
	# Stress layout with a legal eleven-card hand (four aces, four twos, three threes).
	var large_hand := Hand.new()
	for rank: int in [1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3]:
		large_hand.add(PlayingCard.new(rank))
	var hand_view: HandView = ui.get_node("%PlayerCards")
	hand_view.show_hand(large_hand, false, 999)
	await create_timer(0.3).timeout
	for card: Control in hand_view.get_children():
		_expect(Rect2(Vector2.ZERO, hand_view.size).encloses(card.get_rect()), "Long hand stays inside its panel")
	await _screenshot("long-hand")
	# Rebind by replacing the scene, as controller startup owns its signal wiring.
	table.queue_free()
	await process_frame
	table = scene.instantiate()
	controller = table.get_node("GameController")
	controller.runs_enabled = false # Preserve this pre-H6 fixture.
	controller.development_controls = true
	controller.persistence_enabled = false
	controller.engine = BlackjackEngine.new(_losing_deck())
	controller.engine.balance = 10
	controller.deal_delay = 0.001
	controller.dealer_delay = 0.001
	root.add_child(table)
	ui = table.get_node("Interface/TableUI")
	await _layout_frames()
	_click(ui.get_node("%PrimaryAction"))
	await _wait_idle(controller)
	_click(ui.get_node("%Stand"))
	await _wait_idle(controller)
	_expect(ui.get_node("%GameOver").visible, "Game over blocks the table")
	await _screenshot("game-over")
	print("UI RESULT: %d checks, %d failures" % [_checks, _failures])
	table.queue_free()
	await process_frame
	quit(0 if _failures == 0 else 1)


func _preview_deck() -> Deck:
	var cards: Array[PlayingCard] = [
		PlayingCard.new(10, PlayingCard.Suit.HEARTS),
		PlayingCard.new(9, PlayingCard.Suit.CLUBS),
		PlayingCard.new(6, PlayingCard.Suit.SPADES),
		PlayingCard.new(7, PlayingCard.Suit.DIAMONDS),
		PlayingCard.new(4, PlayingCard.Suit.DIAMONDS),
		PlayingCard.new(13, PlayingCard.Suit.CLUBS),
	]
	return _complete_deck(cards)


func _losing_deck() -> Deck:
	var cards: Array[PlayingCard] = [
		PlayingCard.new(10, PlayingCard.Suit.HEARTS),
		PlayingCard.new(10, PlayingCard.Suit.CLUBS),
		PlayingCard.new(7, PlayingCard.Suit.SPADES),
		PlayingCard.new(9, PlayingCard.Suit.DIAMONDS),
	]
	return _complete_deck(cards)


func _complete_deck(cards: Array[PlayingCard]) -> Deck:
	var ids: Dictionary = {}
	for card: PlayingCard in cards:
		ids[card.id()] = true
	var source := Deck.new()
	while source.remaining() > 0:
		var card := source.draw()
		if not ids.has(card.id()):
			cards.append(card)
	return Deck.new(cards)


func _click(button: Button) -> void:
	var position: Vector2 = button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = position
	root.push_input(motion, true)
	var press := InputEventMouseButton.new()
	press.position = position
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	root.push_input(press, true)
	var release := InputEventMouseButton.new()
	release.position = position
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	root.push_input(release, true)


func _layout_frames() -> void:
	for frame: int in range(4):
		await process_frame


func _check_layout(ui: TableUI) -> void:
	var bounds := ui.get_global_rect()
	for path: String in ["%Title", "%Balance", "%DealerCards", "%PlayerCards", "%InventoryAction", "%BetValue", "%IncreaseBet"]:
		var control: Control = ui.get_node(path)
		_expect(bounds.encloses(control.get_global_rect()), "%s inside viewport at %s" % [path, root.size])
	var actions: Control = ui.get_node("%PrimaryAction") if ui.get_node("%PrimaryAction").visible else ui.get_node("%TurnActions")
	_expect(bounds.encloses(actions.get_global_rect()), "Actions stay inside viewport")
	_expect(ui.get_node("%DealerCards").size.y >= 240, "Dealer cards have sufficient height")
	_expect(ui.get_node("%PlayerCards").size.y >= 240, "Player cards have sufficient height")
	var brand: Control = ui.get_node("%Title")
	var balance: Control = ui.get_node("%Balance")
	_expect(not brand.get_global_rect().intersects(balance.get_global_rect()), "Title and balance do not overlap")


func _screenshot(label: String) -> void:
	if not _capture:
		return
	await RenderingServer.frame_post_draw
	var picture: Image = root.get_texture().get_image()
	var path: String = "res://.godot/preview-%s.png" % label
	_expect(picture.save_png(path) == OK, "Save screenshot %s" % path)


func _wait_idle(controller: GameController) -> void:
	var deadline: int = Time.get_ticks_msec() + 6000
	while controller.busy and Time.get_ticks_msec() < deadline:
		await process_frame
	_expect(not controller.busy, "Controller does not hang")
	await _layout_frames()


func _expect(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error(message)
