extends SceneTree

## Headless rules tests for the arcade horror organ mode.
## godot --headless --path . --script res://tests/run_horror_tests.gd

var checks: int = 0
var failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


## Deal order is player, rival, player, rival, then player draws, then rival.
func cards(ranks: Array) -> Array[PlayingCard]:
	var out: Array[PlayingCard] = []
	for i: int in range(ranks.size()): out.append(PlayingCard.new(ranks[i], (i % 4) as PlayingCard.Suit))
	return out


## A match with a stacked deck, a rival that wagers its eye and whose powers
## stay off unless a test turns them on, so blackjack decisions are predictable.
func fresh(ranks: Array, arena: int = 0, profile: HorrorProfile = null) -> HorrorMatch:
	var m := HorrorMatch.new(profile if profile != null else HorrorProfile.new(""), arena, 7)
	m.stack_deck(cards(ranks))
	m.rival_powers_enabled = false
	m.forced_rival_wager = &"eye"
	m.rival_risk = 0.4
	return m


func _run() -> void:
	test_win_returns_organ_and_takes_rivals()
	test_loss_tears_out_organ()
	test_push_and_natural()
	test_eye()
	test_brain()
	test_hand()
	test_lung()
	test_heart()
	test_rival_powers()
	test_rival_ai()
	test_victory()
	test_defeat_keeps_loot()
	test_passives()
	test_xp()
	test_shop_and_inventory()
	test_save_roundtrip()
	print("HORROR TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)


func test_win_returns_organ_and_takes_rivals() -> void:
	var m := fresh([10, 10, 9, 8])  # Player 19, rival 18.
	expect(m.select_wager(&"brain") and m.deal() and m.stand(), "Wager, deal, stand")
	expect(m.last_result["outcome"] == HorrorMatch.Outcome.WIN, "19 beats 18")
	expect(m.profile.organ(&"brain") != null, "Your wagered organ goes back to your body")
	expect(m.loot.size() == 1 and m.loot[0].type == &"eye" and m.rival_organs.size() == 4, "The rival's wagered organ is won")
	expect(m.hp == 100 and m.rival_hp == 75, "Each organ torn out costs 25 life")
	expect(m.phase == HorrorMatch.Phase.BETTING and m.hands_won == 1, "Next hand")


func test_loss_tears_out_organ() -> void:
	var m := fresh([10, 10, 7, 9])
	m.select_wager(&"heart")
	m.forced_rival_wager = &"brain"
	m.select_wager(&"eye")
	m.deal(); m.stand()
	expect(m.last_result["outcome"] == HorrorMatch.Outcome.LOSE, "17 loses to 19")
	expect(m.profile.organ(&"eye") == null and m.last_result["lost"].size() == 1, "Lost organ is torn out")
	expect(m.hp == 75 and m.rival_hp == 100, "Loss costs 25 life")
	expect(m.wager_slot == &"brain", "Wager moves to an organ you still have")
	expect(not m.select_wager(&"eye"), "Cannot wager a missing organ")


func test_push_and_natural() -> void:
	var push := fresh([10, 10, 8, 8])
	push.deal(); push.stand()
	expect(push.last_result["outcome"] == HorrorMatch.Outcome.PUSH and push.loot.is_empty() and push.profile.organ_count() == 5, "Push changes nothing")
	var m := fresh([10, 10, 7, 9, 1, 10, 10, 8])
	m.select_wager(&"brain"); m.deal(); m.stand()
	m.select_wager(&"eye"); m.deal()
	expect(m.last_result["outcome"] == HorrorMatch.Outcome.NATURAL and m.hp == 85 and m.naturals == 1, "Natural wins on the deal and heals 10")


func test_eye() -> void:
	var deck := [10, 10, 2, 7, 5, 3, 2, 4]  # Player 12, rival 17.
	var m := fresh(deck)
	expect(m.eye_preview().is_empty(), "No preview before the deal")
	m.select_wager(&"eye"); m.deal()
	var preview := m.eye_preview()
	expect(preview.size() == 1 and preview[0].rank == 5, "Organic eye: next card")
	m.hit()
	expect(m.eye_preview().size() == 1 and m.eye_preview()[0].rank == 3, "Preview follows the deck")
	var p := HorrorProfile.new("")
	p.body[&"eye"] = HorrorOrgan.new("eye_cyber")
	var c := fresh(deck, 0, p)
	c.select_wager(&"eye"); c.deal()
	expect(c.eye_preview().size() == 2, "Cybernetic eye: two cards")
	var g := HorrorProfile.new("")
	g.body[&"eye"] = HorrorOrgan.new("eye_beast")
	var goat := fresh(deck, 0, g)
	goat.select_wager(&"eye"); goat.deal()
	expect(goat.eye_preview().size() == 3, "Goat eye: three cards")
	var none := fresh(deck)
	none.select_wager(&"hand"); none.deal()
	expect(none.eye_preview().is_empty(), "No eye on the table, no preview")


func test_brain() -> void:
	var m := fresh([10, 10, 6, 7])
	m.select_wager(&"brain"); m.deal()
	expect(m.rival_revealed and m.rival_visible_total() == 17, "Brain shows the rival's secret card")
	expect(not m.rival_power_cancelled, "Organic brain does not cancel")
	var p := HorrorProfile.new("")
	p.body[&"brain"] = HorrorOrgan.new("brain_cyber")
	var c := fresh([10, 10, 6, 7], 0, p)
	c.rival_powers_enabled = true
	c.select_wager(&"brain"); c.deal()
	expect(c.rival_power_cancelled and c.rival_power(&"eye") == 0, "Cybernetic brain cancels the rival's power")
	var blind := fresh([10, 10, 6, 7])
	blind.select_wager(&"eye"); blind.deal()
	expect(not blind.rival_revealed and blind.rival_visible_total() == 10, "Without brain the card stays secret")


func test_hand() -> void:
	var m := fresh([10, 10, 6, 9, 4])  # Player 16 swaps the 6 for a 4.
	expect(not m.swap(0), "No swapping before the deal")
	m.select_wager(&"hand"); m.deal()
	expect(m.swaps_left == 1, "Organic hand: one swap")
	expect(m.swap(1) and m.player_hand.card_at(1).rank == 4 and m.player_hand.total() == 14, "Swap replaces the chosen card")
	expect(not m.swap(0) and m.swaps_left == 0, "Only once")
	var other := fresh([10, 10, 6, 9, 4])
	other.select_wager(&"eye"); other.deal()
	expect(not other.swap(0), "Only with the hand on the table")


func test_lung() -> void:
	var m := fresh([10, 10, 6, 7, 10, 4])  # 16; the 10 would bust, then a 4.
	m.select_wager(&"lung"); m.deal()
	expect(m.saves_left == 1, "Organic lung: one save")
	m.hit()
	expect(m.player_events.size() == 1 and m.player_events[0]["kind"] == "saved", "Bust card spat out")
	expect(m.player_hand.total() == 16 and m.phase == HorrorMatch.Phase.PLAYER_TURN, "Still playing on 16")
	m.hit()
	expect(m.player_hand.total() == 20, "Next card kept")
	var dead := fresh([10, 10, 6, 7, 10])
	dead.select_wager(&"eye"); dead.deal(); dead.hit()
	expect(dead.last_result["outcome"] == HorrorMatch.Outcome.LOSE, "Without lung a bust loses")


func test_heart() -> void:
	var win := fresh([10, 10, 9, 8])
	win.select_wager(&"heart"); win.deal(); win.stand()
	expect(win.loot.size() == 2 and win.rival_hp == 50, "Heart win takes two organs, 50 life")
	var lose := fresh([10, 10, 7, 9])
	lose.select_wager(&"heart"); lose.deal(); lose.stand()
	expect(lose.last_result["lost"].size() == 2 and lose.profile.organ(&"heart") == null and lose.hp == 50, "Organic heart loss: two organs, 50 life")
	var p := HorrorProfile.new("")
	p.body[&"heart"] = HorrorOrgan.new("heart_cyber")
	var safe := fresh([10, 10, 7, 9], 0, p)
	safe.select_wager(&"heart"); safe.deal(); safe.stand()
	expect(safe.last_result["lost"].size() == 1 and safe.profile.organ_count() == 4, "Cybernetic heart loss: only the heart")
	var q := HorrorProfile.new("")
	q.body[&"heart"] = HorrorOrgan.new("heart_abyss")
	var big := fresh([10, 10, 9, 8], 0, q)
	big.select_wager(&"heart"); big.deal(); big.stand()
	expect(big.loot.size() == 3, "Abyssal heart win: three organs")


func test_rival_powers() -> void:
	var heart := fresh([10, 10, 7, 9])
	heart.rival_powers_enabled = true
	heart.forced_rival_wager = &"heart"
	heart.select_wager(&"eye"); heart.deal(); heart.stand()
	expect(heart.last_result["lost"].size() == 2 and heart.hp == 50, "Rival heart win takes two of yours")
	var lung := fresh([10, 10, 9, 6, 10, 2])  # Player 19; rival 16 draws 10 (saved), then 2.
	lung.rival_powers_enabled = true
	lung.forced_rival_wager = &"lung"
	lung.rival_risk = 1.0
	lung.select_wager(&"eye"); lung.deal(); lung.stand()
	var kinds := PackedStringArray()
	for entry: Dictionary in lung.rival_log: kinds.append(entry["kind"])
	expect("saved" in kinds and not lung.rival_hand.is_bust() and lung.rival_hand.total() == 18, "Rival lung saves it from a bust")
	var hand := fresh([10, 10, 9, 3, 1])  # Rival 13 swaps the 3 for an ace.
	hand.rival_powers_enabled = true
	hand.forced_rival_wager = &"hand"
	hand.select_wager(&"eye"); hand.deal(); hand.stand()
	expect(hand.rival_log[0]["kind"] == "swap" and hand.rival_hand.total() == 21, "Rival hand swaps a low card")
	var brain := fresh([10, 10, 9, 8, 2, 3])  # Rival 18 knows your 19 and draws.
	brain.rival_powers_enabled = true
	brain.forced_rival_wager = &"brain"
	brain.select_wager(&"eye"); brain.deal(); brain.stand()
	expect(brain.rival_knows_total and brain.rival_hand.count() == 3 and brain.rival_hand.total() == 20, "Rival brain knows your total and chases it")


func test_rival_ai() -> void:
	var m := fresh([10, 10, 9, 2, 5])  # Player 19 (shows 10), rival 12.
	m.deal(); m.stand()
	expect(m.rival_hand.count() == 3 and m.rival_hand.total() == 17, "Rival draws on 12 against a visible 10")
	expect(m.rival_log.size() == 2 and m.rival_log[1]["kind"] == "stand", "Rival turn is logged")
	var bust := fresh([10, 10, 7, 6, 10])
	bust.rival_risk = 1.0
	bust.deal(); bust.stand()
	expect(bust.rival_hand.is_bust() and bust.last_result["outcome"] == HorrorMatch.Outcome.WIN, "Rival bust loses")
	var early := fresh([10, 10, 6, 8, 10])
	early.deal(); early.hit()
	expect(early.rival_log.is_empty() and early.last_result["outcome"] == HorrorMatch.Outcome.LOSE, "Player bust ends before the rival plays")


func test_victory() -> void:
	var ranks: Array = []
	for i: int in range(4): ranks.append_array([10, 10, 9, 8])
	var m := fresh(ranks)
	for slot: StringName in [&"eye", &"brain", &"lung", &"hand"]:
		m.forced_rival_wager = slot
		m.deal(); m.stand()
	expect(m.end_reason == HorrorMatch.EndReason.VICTORY and m.rival_hp == 0, "Four organs torn out: rival bleeds dry")
	expect(m.loot.size() == 5 and m.profile.stash.size() == 5, "Victory: everything won goes to the inventory")
	expect(m.profile.credits == 40 and m.profile.is_defeated(0), "Arena reward")
	expect(m.xp_gained == 4 * 10 + 50 and m.credits_gained == 40 and m.levels_reached.is_empty(), "Experience and credits reported")


func test_defeat_keeps_loot() -> void:
	var ranks: Array = [10, 10, 9, 8]
	for i: int in range(4): ranks.append_array([10, 10, 7, 9])
	var m := fresh(ranks)
	for i: int in range(5):
		m.deal(); m.stand()
	expect(m.end_reason == HorrorMatch.EndReason.DEFEAT and m.defeat_cause == "dead", "Zero life is a defeat")
	expect(m.profile.stash.size() == 1, "Defeat keeps what was won")
	expect(m.profile.organ_count() == 0, "Organs torn out stay lost (the heart, wagered last, takes two)")
	var s := fresh([10, 10, 9, 8])
	s.deal(); s.stand()
	expect(s.surrender() and s.end_reason == HorrorMatch.EndReason.DEFEAT and s.defeat_cause == "surrender", "Surrender is a defeat")
	expect(s.profile.stash.size() == 1 and s.xp_gained == 20, "Surrender keeps loot and some experience")
	var busy := fresh([10, 10, 9, 8])
	busy.deal()
	expect(not busy.surrender(), "Cannot surrender mid-hand")


func test_passives() -> void:
	var bull := HorrorProfile.new("")
	bull.body[&"heart"] = HorrorOrgan.new("heart_beast")
	bull.body[&"lung"] = HorrorOrgan.new("lung_beast")
	bull.body[&"hand"] = HorrorOrgan.new("hand_beast")
	var b := fresh([10, 10, 9, 8, 10, 10, 7, 9], 0, bull)
	expect(b.max_hp == 125 and b.hp == 125, "Bull heart adds 25 max life")
	b.select_wager(&"brain"); b.deal(); b.stand()
	expect(b.hp == 125 and b.last_result["hp_change"] == 0, "Leech never exceeds max life")
	b.deal(); b.stand()
	expect(b.hp == 125 - 15, "Whale lung armor 10 reduces the loss")
	var rich := fresh([10, 10, 9, 8], 3)
	var ids := PackedStringArray()
	for organ: HorrorOrgan in rich.rival_organs: ids.append(organ.id)
	expect(rich.rival_organs.size() == 5 and ",".join(ids).contains("abyss"), "Arena 4 rivals carry abyssal organs")


func test_xp() -> void:
	var p := HorrorProfile.new("")
	expect(p.level == 1 and p.add_xp(50).is_empty() and p.xp == 50, "Below the first level")
	var reached := p.add_xp(100)
	expect(reached == [2] and p.level == 2 and p.xp == 50 and p.credits == 50, "Level 2 at 100 xp pays 50 credits")
	expect(p.add_xp(550) == [3, 4] and p.credits == 50 + 75 + 100, "Several levels at once")
	expect(HorrorRules.xp_to_next(2) == 200, "Next level needs 200")


func test_shop_and_inventory() -> void:
	var p := HorrorProfile.new("")
	p.stash.append(HorrorOrgan.new("heart_cyber"))
	p.stash.append(HorrorOrgan.new("hand_organic"))
	expect(p.implant(0) == "" and p.organ(&"heart").id == "heart_cyber", "Implant a won organ")
	expect(p.stash.size() == 2 and p.stash[1].id == "heart_organic", "The replaced organ goes to the inventory")
	expect(p.implant(5) != "", "Implant needs an inventory organ")
	expect(p.sell(1) == 39 and p.sell_all() == 27 and p.credits == 66, "Sell")
	p.credits = 1000
	expect(p.buy("eye_cyber") != "" and p.credits == 1000, "Locked arena organs are not for sale")
	expect(p.unlock_arena(2) != "", "Arenas unlock in order")
	expect(p.unlock_arena(1) == "" and p.credits == 850, "Arena 2 bought for 150")
	expect(p.buy("eye_cyber") == "" and p.organ(&"eye").id == "eye_cyber" and p.credits == 690, "Cyber eye bought")
	var broke := HorrorProfile.new("")
	for slot: StringName in HorrorOrgan.TYPES: broke.body[slot] = null
	expect(broke.needs_donor() and broke.accept_donor() == &"hand" and broke.organ_count() == 1, "Morgue donor prevents soft-lock")
	expect(HorrorCatalog.power_level("heart_abyss") == 3 and HorrorCatalog.power_level("lung_cyber") == 2, "Power levels by family")


func test_save_roundtrip() -> void:
	var path := "res://.godot/horror_test_profile.json"
	var p := HorrorProfile.new(path)
	p.credits = 321
	p.unlocked_arenas = 3
	p.level = 4
	p.xp = 77
	p.body[&"brain"] = null
	p.body[&"heart"] = HorrorOrgan.new("heart_abyss")
	p.stash.append(HorrorOrgan.new("lung_beast"))
	p.defeated.append("operating_room")
	expect(p.save() == "", "Saves")
	var q := HorrorProfile.new(path)
	q.load_or_create()
	expect(q.credits == 321 and q.organ(&"brain") == null and q.organ(&"heart").id == "heart_abyss", "Body restored")
	expect(q.stash[0].id == "lung_beast" and q.is_defeated(0) and q.unlocked_arenas == 3 and q.level == 4 and q.xp == 77, "Inventory, arenas and level restored")
	var old := HorrorProfile.new("")
	var ok := old.from_dict({"version": 1, "credits": 50, "body": {"brain": {"type": "brain", "tier": 2}, "eye": {"type": "eye", "tier": 1}, "lung": null},
		"stash": [{"type": "heart", "tier": 0}], "defeated": ["orderly"]})
	expect(ok and old.organ(&"brain").id == "brain_abyss" and old.organ(&"eye").id == "eye_cyber" and old.organ(&"lung") == null, "v1 body migrated")
	expect(old.stash[0].id == "heart_organic" and old.unlocked_arenas == 1 and old.level == 1, "v1 starts at level 1")
	DirAccess.remove_absolute(path)
