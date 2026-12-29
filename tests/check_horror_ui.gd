extends SceneTree

## Drives the real HorrorGame scene through menu → arcade match → end screen →
## shop with an isolated profile under .godot. Headless-safe.
## godot --headless --path . --script res://tests/check_horror_ui.gd

const PROFILE := "res://.godot/horror_ui_profile.json"

var checks: int = 0
var failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


## Stacked deck and a rival without powers, so every hand is predictable.
func stack(game: HorrorGame, ranks: Array) -> void:
	var cards: Array[PlayingCard] = []
	for i: int in range(ranks.size()): cards.append(PlayingCard.new(ranks[i], (i % 4) as PlayingCard.Suit))
	game.match_state.stack_deck(cards)
	game.match_state.rival_powers_enabled = false
	game.match_state.rival_risk = 0.4


func _click(x: float, pressed: bool) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = Vector2(x, 400)
	return event


func settle(game: HorrorGame) -> void:
	for i: int in range(2000):
		if not game.busy: break
		await process_frame
	for i: int in range(3): await process_frame


## Deals with the rival wagering an organ that is not its heart (a heart would
## change how many organs change hands).
func deal(game: HorrorGame) -> void:
	for organ: HorrorOrgan in game.match_state.rival_organs:
		if organ.type != &"heart":
			game.match_state.forced_rival_wager = organ.type
			break
	game.request_deal()


func play_hand(game: HorrorGame) -> void:
	deal(game)
	await settle(game)
	if game.match_state.phase == HorrorMatch.Phase.PLAYER_TURN:
		game.request_stand()
		await settle(game)


func _run() -> void:
	DirAccess.remove_absolute(PROFILE)
	var game: HorrorGame = (load("res://horror_game.tscn") as PackedScene).instantiate()
	game.save_path = PROFILE
	game.time_scale = 0.001
	root.add_child(game)
	await process_frame
	expect(game._menu.visible and not game._table.visible, "Starts on the menu")
	expect(game._arena_name.text == "EL QUIRÓFANO" and game._play_button.text == "JUGAR", "First arena open")
	expect(game._menu_level.text.begins_with("NIVEL 1"), "Level badge on the menu")
	game.show_arena(1)
	expect(game._arena_lock.visible and game._play_button.disabled, "Second arena locked without credits")
	game._on_menu_swipe(_click(600.0, true)); game._on_menu_swipe(_click(900.0, false))
	expect(game.arena == 0, "Swipe right goes back to the first arena")
	expect(game._menu_bar["cards"].size() == 5, "Menu bar shows five organs")
	game.start_match(1)
	expect(game.match_state == null, "Locked rival cannot be started")

	# --- Arena 1: win four hands, the rival bleeds dry. -------------------
	game.start_match(0)
	expect(game._table.visible and game.match_state != null, "Match opens the table")
	expect(game._deal_button.visible and game._surrender_button.visible and not game._hit_button.visible, "Betting controls")
	var heart: HorrorHeart = game._table_bar["heart"]
	expect(heart.hp == HorrorRules.MAX_HP, "Heart shows full life")
	var ranks: Array = []
	for i: int in range(4): ranks.append_array([10, 10, 9, 8])
	stack(game, ranks)
	game.on_table_organ(&"eye")
	expect(game.match_state.wager_slot == &"eye" and game._table_bar["cards"][&"eye"].wagered, "Tap selects wager")
	expect(game._detail.text.begins_with("MIRADA"), "Selecting shows the organ's power")
	deal(game)
	await settle(game)
	expect(game._hit_button.visible and game._player_row.get_child_count() == 2 and game._rival_row.get_child_count() == 2, "Dealt two cards each")
	expect(game._rival_row.get_child(1).get_meta("hidden"), "Rival secret card face down")
	expect(game._peek_box.visible and game._peek_cards[0].visible and not game._peek_cards[1].visible, "Eye shows the next card")
	expect(game._subtitle.text.contains("apuesta su"), "Rival wager announced")
	expect(game._table_bar["cards"][&"brain"].locked, "Organs locked during the hand")
	game.request_stand()
	await settle(game)
	expect(game.match_state.loot.size() == 1 and game._loot_label.text == "BOTÍN 1", "Won organ flies to the loot counter")
	expect(game.profile.organ(&"eye") != null and game._rival_organs.get_child_count() == 5, "Your organ came back; rival row shows the gap")
	game.on_table_organ(&"brain")
	deal(game)
	await settle(game)
	expect(not game._rival_row.get_child(1).get_meta("hidden"), "Brain reveals the rival secret card")
	expect(game._rival_total.text.ends_with("17") or not game._rival_total.text.contains("?"), "Revealed total has no question mark")
	game.request_stand()
	await settle(game)
	for i: int in range(2): await play_hand(game)
	expect(game.match_state.end_reason == HorrorMatch.EndReason.VICTORY, "Victory")
	expect(game._result.visible and game._result.finished and game._result.title_text() == "VICTORIA", "End screen: VICTORIA")
	expect(game._result.loot_shown == 5, "Every organ won pops out")
	expect(game.profile.stash.size() == 5 and game.profile.credits == 40, "Loot and reward banked")
	var saved := HorrorProfile.new(PROFILE)
	saved.load_or_create()
	expect(saved.stash.size() == 5 and saved.is_defeated(0) and saved.xp == 90, "Profile persisted with experience")
	game._result.shop_pressed.emit()
	expect(game._shop.visible and not game._result.visible, "End screen opens the shop")

	# --- Shop: implant, sell, buy. -----------------------------------------
	var implanted := game.profile.stash[0]
	game._on_implant(0)
	expect(game.profile.organ(implanted.type) == implanted and game.profile.stash.size() == 5, "Implant from the inventory")
	game._on_sell_all()
	expect(game.profile.stash.is_empty() and game.profile.credits > 40, "Sell all from the shop")
	game._on_buy("eye_cyber")
	expect(game.profile.organ(&"eye").id == "eye_organic", "Shop refuses organs of locked arenas")
	game.show_menu()
	game.show_arena(1)
	expect(not game._play_button.disabled, "Enough credits to buy arena 2")
	game._on_play_pressed()
	expect(game.profile.is_unlocked(1) and game._play_button.text == "JUGAR" and not game._arena_lock.visible, "Arena 2 bought")
	game.profile.credits += 300  # Isolated profile: fund the purchase under test.
	game.show_shop()
	var credits := game.profile.credits
	game._on_buy("heart_cyber")
	expect(game.profile.organ(&"heart").id == "heart_cyber" and game.profile.credits == credits - 208, "Arena 2 organ bought")
	game.show_menu()

	# --- Arena 2: lose every hand until death. -----------------------------
	game.start_match(1)
	var losing: Array = []
	for i: int in range(5): losing.append_array([10, 10, 7, 9])
	stack(game, losing)
	expect(game.match_state.max_hp == 110 and (game._table_bar["heart"] as HorrorHeart).max_hp == 110, "Piston heart: 110 life")
	await play_hand(game)
	expect(game.profile.organ(&"brain") == null and game._table_bar["cards"][&"brain"].organ == null, "Lost organ leaves the bar")
	expect(heart.hp == 85, "Heart drops 25")
	for i: int in range(4): await play_hand(game)
	expect(game.match_state.end_reason == HorrorMatch.EndReason.DEFEAT and game.match_state.defeat_cause == "dead", "Five lost hands kill a 110-life body")
	expect(game._result.title_text() == "DERROTA" and game._result.finished, "End screen: DERROTA")
	expect(game.profile.organ_count() == 0, "Lost organs leave the body")
	game.profile.stash.clear()  # Broke and empty: the morgue steps in.
	game.profile.credits = 0
	game._result.continue_pressed.emit()
	expect(game._menu.visible and game.profile.organ(&"hand") != null, "Back to menu; the morgue sews a hand")

	# --- Hand power by tapping a card, then surrender. ---------------------
	game.start_match(0)
	stack(game, [10, 10, 2, 9, 9, 10, 10, 9, 8])  # 12 → swap the 2 for a 9 → push.
	deal(game)
	await settle(game)
	expect(game.match_state.swaps_left == 1 and game._detail.text.begins_with("TRUCO"), "Hand power hint")
	game._on_player_card_input(_click(0, false), game._player_row.get_child(1))
	await settle(game)
	expect(game.match_state.player_hand.total() == 19 and game.match_state.swaps_left == 0, "Tapping a card swaps it")
	game.request_stand()
	await settle(game)
	expect(game.match_state.last_result["outcome"] == HorrorMatch.Outcome.PUSH and game._status.text == "EMPATE", "Push")
	await play_hand(game)
	expect(game.match_state.loot.size() == 1, "Then a win")
	game.request_surrender()
	await settle(game)
	for i: int in range(400):
		if game._result.finished: break
		await process_frame
	expect(game.match_state.defeat_cause == "surrender" and game._result.title_text() == "DERROTA", "Surrender ends as a defeat")
	expect(game.profile.stash.size() == 1, "Surrender keeps the loot")
	DirAccess.remove_absolute(PROFILE)
	print("HORROR UI RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
