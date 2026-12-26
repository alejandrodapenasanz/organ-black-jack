extends SceneTree

var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func cards(ranks: Array[int], full: bool = true) -> Array[PlayingCard]:
	var result: Array[PlayingCard] = []
	var seen: Dictionary = {}
	for rank: int in ranks:
		for suit: int in range(4):
			var card := PlayingCard.new(rank, suit as PlayingCard.Suit)
			if not seen.has(card.id()):
				result.append(card)
				seen[card.id()] = true
				break
	if full:
		for card: PlayingCard in Deck.new()._cards:
			if not seen.has(card.id()): result.append(card)
	return result

func round_from(ranks: Array[int], full: bool = true) -> CompetitiveRound:
	var model := CompetitiveRound.new()
	check(model.begin(["a", "b"], cards(ranks, full)), "valid round begins")
	return model

func stand_all(model: CompetitiveRound) -> void:
	for _i: int in range(2):
		if model.phase == CompetitiveRound.Phase.PLAYING:
			check(model.submit(model.actor(), "stand", model.revision), "stand accepted")

func outcomes(ranks: Array[int], first: int, second: int) -> void:
	var model := round_from(ranks)
	stand_all(model)
	check(model.phase == CompetitiveRound.Phase.RESOLVED, "resolved")
	check(model.outcomes.a == first and model.outcomes.b == second, "independent outcomes")

func _run() -> void:
	var win := BlackjackEngine.Outcome.PLAYER_WIN
	var loss := BlackjackEngine.Outcome.DEALER_WIN
	var push := BlackjackEngine.Outcome.PUSH
	var natural := BlackjackEngine.Outcome.BLACKJACK
	outcomes([10, 10, 10, 9, 8, 7], win, win)
	outcomes([10, 10, 10, 6, 5, 9], loss, loss)
	outcomes([10, 10, 10, 9, 5, 8], win, loss)
	outcomes([10, 10, 10, 8, 7, 8], push, loss)
	outcomes([1, 10, 10, 10, 9, 8], natural, win)
	outcomes([1, 10, 1, 10, 9, 10], push, loss)
	outcomes([1, 1, 10, 10, 10, 6, 5], natural, natural)
	var model := round_from([10, 10, 1, 8, 9, 6])
	stand_all(model)
	check(model.dealer.total() == 17 and model.dealer.count() == 2, "common bank stands on soft17")
	model = round_from([10, 10, 10, 9, 8, 6, 10])
	stand_all(model)
	check(model.dealer.count() == 3 and model.outcomes.a == win and model.outcomes.b == win, "single dealer bust benefits both")
	model = round_from([10, 10, 10, 6, 7, 7, 10])
	check(model.submit("a", "hit", model.revision) and model.actor() == "b", "bust does not end opponent turn")
	stand_all(model)
	check(model.outcomes.a == loss and model.outcomes.b == push, "bust then independent push")
	model = round_from([10, 10, 10, 5, 7, 7, 6])
	check(model.submit("a", "hit", model.revision) and model.actor() == "b", "three-card21 advances only own turn")
	stand_all(model)
	check(model.outcomes.a == win, "three-card21 is not natural")
	model = round_from([10, 10, 10, 6, 7, 7])
	var before := model.snapshot()
	check(not model.submit("b", "hit", model.revision), "out of turn rejected")
	check(not model.submit("a", "hit", model.revision - 1), "stale command rejected")
	check(not model.submit("a", "pay", model.revision), "unknown command rejected")
	check(before == model.snapshot(), "invalid commands are atomic")
	var view := model.observation("a")
	check(view.hands.b.cards.is_empty() and view.hands.b.total == -1 and view.dealer.size() == 1, "private hands absent")
	check(not view.has("deck") and not view.has("discard"), "no authority snapshot in observation")
	view.hands.a.cards.clear()
	check(model.hands.a.count() == 2, "observations do not alias hands")
	check(model.observation("stranger").is_empty(), "unknown observer denied")
	var rev := model.revision
	check(model.submit("a", "stand", rev), "first action accepted")
	check(not model.submit("a", "stand", rev), "repeated command rejected")
	stand_all(model)
	before = model.snapshot()
	check(not model.submit("b", "hit", model.revision) and before == model.snapshot(), "terminal action cannot change result")
	model = round_from([10, 10, 10, 6, 7, 7], false)
	check(model.submit("a", "hit", model.revision) and model.phase == CompetitiveRound.Phase.CANCELLED, "empty deck cancels without crash or reshuffle")
	check(model.outcomes.a == 0 and model.outcomes.b == 0, "cancelled round has no losses")
	var source := cards([10, 10, 10, 6, 7, 7])
	model = CompetitiveRound.new()
	check(not model.begin(["a", "a"], source), "duplicate participant denied")
	var duplicate := source.duplicate()
	duplicate[1] = duplicate[0]
	check(not model.begin(["a", "b"], duplicate), "duplicate physical card denied")
	check(model.begin(["a", "b"], source), "valid input after rejection")
	source[0].rank = 2
	check(model.hands.a.card_at(0).rank == 10, "input cards copied")
	model = round_from([10, 10, 10, 6, 7, 7, 1])
	check(model.switch_card("a", 1), "valid switch")
	stand_all(model)
	check(model.outcomes.a == win and model.discard.size() == 1, "switch21 not natural; discard preserved")
	for seed_value: int in range(500):
		var deck := Deck.new()
		deck.shuffle(seed_value)
		var first := CompetitiveRound.new()
		var second := CompetitiveRound.new()
		check(first.begin(["human", "remote"], deck._cards) and second.begin(["human", "remote"], deck._cards), "seeded begin")
		var guard: int = 0
		while first.phase == CompetitiveRound.Phase.PLAYING and guard < 30:
			var id := first.actor()
			var action := "hit" if first.observation(id).hands[id].total < 17 else "stand"
			check(first.submit(id, action, first.revision), "legal simulation action")
			check(second.submit(id, action, second.revision), "replay action")
			guard += 1
		check(first.phase == CompetitiveRound.Phase.RESOLVED and first.snapshot() == second.snapshot(), "deterministic terminal")
		var dealt: Array[int] = CompetitiveRound.card_ids(first.dealer)
		for id: String in first.order: dealt.append_array(CompetitiveRound.card_ids(first.hands[id]))
		var unique: Dictionary = {}
		for value: int in dealt: unique[value] = true
		check(dealt.size() == unique.size() and dealt.size() == first.deck._cursor, "physical card conservation")
	print("COMPETITIVE ROUND: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
