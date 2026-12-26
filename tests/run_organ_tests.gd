extends SceneTree

var _checks: int = 0
var _failures: int = 0
var _cases: int = 0
const EYE = preload("res://resources/organs/cybernetic_eye.tres")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_case("H2-01 hand without organ", _without_organ)
	_case("H2-02 available organ can be committed", _selection)
	_case("H2-03 reject two units and mid-hand changes", _multiple)
	_case("H2-04 real next card", _peek)
	_case("H2-05 hit receives the peeked card", _peek_hit)
	_case("H2-06 peek preserves entire remaining deck", _deck_integrity)
	_case("H2-07 win keeps unit in encounter cooldown", _win)
	_case("H2-08 cooldown cannot be wagered", _reject_cooldown)
	_case("H2-09 next encounter unlocks cooldown", _unlock)
	_case("H2-10 loss removes unit from inventory", _loss)
	_case("H2-11 next encounter cannot restore loss", _no_restore)
	_case("H2-12 favorable PUSH keeps unit available", _push_keep)
	_case("H2-13 same unit can be wagered after favorable PUSH", _push_reuse)
	_case("H2-14 unfavorable PUSH removes unit", _push_lose)
	_case("H2-15 both PUSH branches refund chips", _push_money)
	_case("H2-16 no organ means no PUSH random draw", _no_random)
	_case("H2-17 resolution is idempotent", _duplicate)
	_case("H2-18 cooldown survives multiple hands", _many_hands)
	_case("H2-19 next hand never restores lost unit", _next_hand_loss)
	_case("H2-20 organ effect preserves blackjack accounting", _accounting)
	_case("APP-003 one use, unused and immediate naturals", _approved_cases)
	_case("Ability guards every forbidden phase and busy lock", _ability_guards)
	_case("Configured probability and separate RNG state", _probability)
	_case("Unique inventory IDs survive removals", _identity)
	_case("H2-T07 commit after dealing or after a hit; manual ability", _turn_commit)
	_case("H2-T07 commitment guards and irreversible single organ", _turn_commit_guards)
	_case("H2-T07 late settlement preserves cash, deck and one PUSH draw", _turn_settlement)
	_case("H2-T07 immediate naturals cannot wager an unselected organ", _turn_naturals)
	print("ORGAN RESULT: %d cases, %d checks, %d failures" % [_cases, _checks, _failures])
	quit(0 if _failures == 0 else 1)


func _case(title: String, test: Callable) -> void:
	var before := _failures
	_cases += 1
	test.call()
	print("%s %s" % ["PASS" if before == _failures else "FAIL", title])


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		push_error(message)


func _system(seed_value: int = 1) -> OrganWagerSystem:
	var owned := OrganInventory.new()
	owned.add(EYE)
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	return OrganWagerSystem.new(owned, EncounterContext.new(), random)


func _commit(wager: OrganWagerSystem, id: int = 1) -> OrganInstance:
	var unit: OrganInstance = wager.inventory.units()[0]
	_expect(wager.select([unit.instance_id]), "Select available organ")
	_expect(wager.begin_hand(id), "Commit one hand")
	return unit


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


func _engine(ranks: Array[int] = [10, 9, 6, 8, 4]) -> BlackjackEngine:
	var engine := BlackjackEngine.new(_deck(ranks))
	engine.select_bet(20)
	engine.begin_hand()
	for i: int in range(4):
		engine.deal_next_card()
	return engine


func _finish(engine: BlackjackEngine) -> void:
	if engine.state == BlackjackEngine.State.PLAYER_TURN:
		engine.stand()
	while engine.state == BlackjackEngine.State.DEALER_TURN:
		engine.advance_dealer()


func _seed_for(keep: bool) -> int:
	for number: int in range(100):
		var random := RandomNumberGenerator.new()
		random.seed = number
		if (random.randf() < 0.5) == keep:
			return number
	assert(false, "Deterministic PUSH seed must exist")
	return -1


func _without_organ() -> void:
	var wager := _system()
	var unit := wager.inventory.units()[0]
	_expect(wager.begin_hand(1), "No selection is a valid hand")
	var engine := _engine()
	var ability := OrganAbilitySystem.new()
	_expect(ability.activate(engine, wager, false) == null, "No ability without commitment")
	_finish(engine)
	_expect(wager.settle(1, engine.outcome) == OrganWagerSystem.Result.NO_ORGAN, "No organ result")
	_expect(unit.state == OrganInstance.State.AVAILABLE and engine.balance == 80, "Unused eye survives ordinary loss")


func _selection() -> void:
	var wager := _system()
	var unit := _commit(wager)
	_expect(wager.committed == unit and unit.state == OrganInstance.State.COMMITTED, "Commit exact instance")
	_expect(wager.selected_id == &"", "Selection consumed by commitment")
	_expect(not wager.begin_hand(2), "No overlapping hands")


func _multiple() -> void:
	var wager := _system()
	var first := wager.inventory.units()[0]
	var second := wager.inventory.add(EYE)
	_expect(not wager.select([first.instance_id, second.instance_id]), "Reject two organs")
	_commit(wager)
	_expect(not wager.select([second.instance_id]) and not wager.select([]), "Cannot replace or remove committed organ")
	_expect(not wager.advance_encounter(), "Cannot switch encounter mid-hand")


func _peek() -> void:
	var engine := _engine()
	var wager := _system()
	_commit(wager)
	var ability := OrganAbilitySystem.new()
	var real_card := engine.peek_next_card()
	_expect(ability.activate(engine, wager, false) == real_card, "Peek returns the actual next card object")
	_expect(real_card.rank == 4, "Expected known next card")


func _peek_hit() -> void:
	var engine := _engine()
	var wager := _system()
	_commit(wager)
	var ability := OrganAbilitySystem.new()
	var seen := ability.activate(engine, wager, false)
	engine.hit()
	_expect(engine.player_hand.card_at(2) == seen, "Hit receives exact peeked card")
	ability.clear_reveal()
	_expect(ability.revealed_card == null, "Consumed peek is cleared")
	_expect(ability.activate(engine, wager, false) == null, "No second consultation after hit")


func _deck_integrity() -> void:
	var actual := _engine()
	var control := _engine()
	var wager := _system()
	_commit(wager)
	var ability := OrganAbilitySystem.new()
	ability.activate(actual, wager, false)
	_expect(actual.deck.remaining() == control.deck.remaining(), "Peek consumes zero cards")
	while control.deck.remaining() > 0:
		_expect(actual.deck.draw().id() == control.deck.draw().id(), "Full deck order unchanged")


func _win() -> void:
	var wager := _system()
	var unit := _commit(wager)
	_expect(wager.settle(1, BlackjackEngine.Outcome.PLAYER_WIN) == OrganWagerSystem.Result.WIN_COOLDOWN, "Win result")
	_expect(wager.inventory.find(unit.instance_id) == unit, "Keeps same unit")
	_expect(unit.state == OrganInstance.State.COOLDOWN and unit.cooldown_encounter_id == wager.encounter.current_id, "Cooldown bound to encounter")


func _reject_cooldown() -> void:
	var wager := _system()
	var unit := _commit(wager)
	wager.settle(1, BlackjackEngine.Outcome.PLAYER_WIN)
	_expect(not wager.select([unit.instance_id]), "Cannot wager cooldown unit")
	_expect(wager.begin_hand(2) and wager.committed == null, "Can continue without organ")


func _unlock() -> void:
	var wager := _system()
	var unit := _commit(wager)
	wager.settle(1, BlackjackEngine.Outcome.PLAYER_WIN)
	var old_id := wager.encounter.current_id
	_expect(wager.advance_encounter(), "Change encounter after settlement")
	_expect(wager.encounter.current_id != old_id and unit.state == OrganInstance.State.AVAILABLE, "New encounter releases cooldown")
	_expect(wager.select([unit.instance_id]), "Same unit selectable again")


func _loss() -> void:
	var wager := _system()
	var unit := _commit(wager)
	wager.settle(1, BlackjackEngine.Outcome.DEALER_WIN)
	_expect(wager.inventory.units().is_empty() and unit.state == OrganInstance.State.LOST, "Loss removes unit")
	_expect(not wager.select([unit.instance_id]), "Lost unit cannot be selected")


func _no_restore() -> void:
	var wager := _system()
	var unit := _commit(wager)
	wager.settle(1, BlackjackEngine.Outcome.DEALER_WIN)
	for i: int in range(4):
		wager.advance_encounter()
	_expect(wager.inventory.find(unit.instance_id) == null and unit.state == OrganInstance.State.LOST, "No resurrection between encounters")


func _push_keep() -> void:
	var wager := _system(_seed_for(true))
	var unit := _commit(wager)
	_expect(wager.settle(1, BlackjackEngine.Outcome.PUSH) == OrganWagerSystem.Result.PUSH_AVAILABLE, "Favorable PUSH")
	_expect(unit.state == OrganInstance.State.AVAILABLE and unit.cooldown_encounter_id == -1, "No cooldown on favorable PUSH")
	_expect(wager.inventory.find(unit.instance_id) == unit and wager.push_draws == 1, "One draw keeps exact unit")


func _push_reuse() -> void:
	var wager := _system(_seed_for(true))
	var unit := _commit(wager)
	wager.settle(1, BlackjackEngine.Outcome.PUSH)
	_expect(wager.selected_id == &"", "No automatic organ wager next hand")
	_expect(_commit(wager, 2) == unit and wager.encounter.current_id == 1, "Rewager same unit against same dealer")


func _push_lose() -> void:
	var wager := _system(_seed_for(false))
	var unit := _commit(wager)
	_expect(wager.settle(1, BlackjackEngine.Outcome.PUSH) == OrganWagerSystem.Result.PUSH_LOST, "Unfavorable PUSH")
	_expect(wager.inventory.find(unit.instance_id) == null and unit.state == OrganInstance.State.LOST, "Unfavorable removes unit")
	wager.advance_encounter()
	_expect(wager.inventory.units().is_empty(), "Unfavorable loss persists across dealers")


func _push_money() -> void:
	for keep: bool in [true, false]:
		var engine := _engine([10, 9, 8, 9])
		var wager := _system(_seed_for(keep))
		_commit(wager)
		_finish(engine)
		wager.settle(1, engine.outcome)
		_expect(engine.outcome == BlackjackEngine.Outcome.PUSH, "Actual PUSH engine result")
		_expect(engine.balance == 100 and engine.last_return == 20, "Both organ branches refund cash once")


func _no_random() -> void:
	var wager := _system()
	wager.begin_hand(1)
	wager.settle(1, BlackjackEngine.Outcome.PUSH)
	_expect(wager.push_draws == 0, "No random draw without an organ")


func _duplicate() -> void:
	for keep: bool in [true, false]:
		var wager := _system(_seed_for(keep))
		var unit := _commit(wager)
		var result := wager.settle(1, BlackjackEngine.Outcome.PUSH)
		var state := unit.state
		for i: int in range(30):
			_expect(wager.settle(1, BlackjackEngine.Outcome.DEALER_WIN) == result, "Repeated event returns original result")
		_expect(unit.state == state and wager.push_draws == 1, "No reroll or second loss")
		_expect(not wager.begin_hand(1), "Cannot replay settled hand token")
		wager.begin_hand(2)
		_expect(wager.settle(1, BlackjackEngine.Outcome.PUSH) == OrganWagerSystem.Result.NONE and wager.hand_open, "Stale event cannot settle next hand")


func _many_hands() -> void:
	var wager := _system()
	var unit := _commit(wager)
	wager.settle(1, BlackjackEngine.Outcome.PLAYER_WIN)
	for id: int in range(2, 20):
		wager.begin_hand(id)
		wager.settle(id, BlackjackEngine.Outcome.PUSH)
		_expect(unit.state == OrganInstance.State.COOLDOWN and unit.cooldown_encounter_id == 1, "Hands do not expire cooldown")


func _next_hand_loss() -> void:
	var wager := _system()
	_commit(wager)
	wager.settle(1, BlackjackEngine.Outcome.DEALER_WIN)
	for id: int in range(2, 8):
		_expect(wager.begin_hand(id), "Next hand remains playable")
		wager.settle(id, BlackjackEngine.Outcome.PLAYER_WIN)
		_expect(wager.inventory.units().is_empty(), "Next hand does not grant another eye")


func _accounting() -> void:
	for ranks: Array in [[10, 9, 9, 8], [10, 10, 7, 9], [10, 9, 8, 9], [1, 10, 13, 8]]:
		var typed: Array[int] = []
		typed.assign(ranks)
		var actual := _engine(typed)
		var control := _engine(typed)
		var wager := _system()
		_commit(wager)
		OrganAbilitySystem.new().activate(actual, wager, false)
		_finish(actual)
		_finish(control)
		wager.settle(1, actual.outcome)
		_expect(actual.balance == control.balance and actual.outcome == control.outcome and actual.last_return == control.last_return, "Organ has no cash effect or blackjack rule change")
		_expect(actual.deck.remaining() == control.deck.remaining() and actual.peek_next_card().id() == control.peek_next_card().id(), "Organ preserves deck")


func _approved_cases() -> void:
	var engine := _engine()
	var wager := _system()
	_commit(wager)
	var ability := OrganAbilitySystem.new()
	_expect(ability.activate(engine, wager, false) != null, "First use allowed")
	_expect(ability.activate(engine, wager, false) == null, "Duplicate use rejected")
	for ranks: Array in [[1, 10, 13, 8], [10, 1, 8, 13], [1, 1, 10, 13], [10, 9, 9, 8]]:
		var typed: Array[int] = []
		typed.assign(ranks)
		engine = _engine(typed)
		wager = _system(_seed_for(true))
		var unit := _commit(wager)
		_finish(engine)
		var result := wager.settle(1, engine.outcome)
		match engine.outcome:
			BlackjackEngine.Outcome.BLACKJACK, BlackjackEngine.Outcome.PLAYER_WIN:
				_expect(unit.state == OrganInstance.State.COOLDOWN, "Unused or immediate winner still risks eye")
			BlackjackEngine.Outcome.DEALER_WIN:
				_expect(unit.state == OrganInstance.State.LOST, "Dealer natural loses unused eye")
			BlackjackEngine.Outcome.PUSH:
				_expect(result == OrganWagerSystem.Result.PUSH_AVAILABLE and wager.push_draws == 1, "Double natural draws once")


func _ability_guards() -> void:
	var engine := _engine()
	var wager := _system()
	_commit(wager)
	var ability := OrganAbilitySystem.new()
	_expect(ability.activate(engine, wager, true) == null and ability.used_hand_id == -1, "Busy blocks without consuming use")
	for state: int in [BlackjackEngine.State.BETTING, BlackjackEngine.State.DEALING, BlackjackEngine.State.DEALER_TURN, BlackjackEngine.State.RESOLUTION, BlackjackEngine.State.GAME_OVER]:
		engine.state = state as BlackjackEngine.State
		_expect(ability.activate(engine, wager, false) == null, "Forbidden phase blocks ability")
	engine.state = BlackjackEngine.State.PLAYER_TURN
	_expect(ability.activate(engine, wager, false) != null, "Invalid attempts do not consume the use")


func _probability() -> void:
	for chance: float in [0.0, 1.0]:
		var wager := _system()
		wager.push_keep_probability = chance
		_commit(wager)
		var result := wager.settle(1, BlackjackEngine.Outcome.PUSH)
		_expect((result == OrganWagerSystem.Result.PUSH_AVAILABLE) == (chance == 1.0), "Probability is configurable")
	var first := _system(76)
	var second := _system(76)
	_commit(first)
	_commit(second)
	var unrelated := Deck.new()
	unrelated.shuffle(9876)
	unrelated.draw()
	_expect(first.settle(1, BlackjackEngine.Outcome.PUSH) == second.settle(1, BlackjackEngine.Outcome.PUSH), "Deck RNG cannot alter organ RNG")
	_expect(is_equal_approx(first.push_keep_probability, 0.5), "Default remains 50/50")


func _identity() -> void:
	var wager := _system()
	var first := wager.inventory.units()[0]
	wager.inventory.lose(first.instance_id)
	var second := wager.inventory.add(EYE)
	_expect(first.instance_id != second.instance_id and first.definition == second.definition, "New unit of same type has different ID")
	_expect(not wager.inventory.lose(first.instance_id), "Removing same lost ID is harmless")


func _turn_commit() -> void:
	for after_hit: bool in [false, true]:
		var engine := _engine([10, 9, 2, 8, 2, 6])
		var wager := _system()
		var unit := wager.inventory.units()[0]
		wager.begin_hand(engine.round_number)
		var ability := OrganAbilitySystem.new()
		_expect(ability.activate(engine, wager, false) == null, "Cannot consult before wagering")
		if after_hit:
			engine.hit()
		var balance := engine.balance
		var remaining := engine.deck.remaining()
		var next := engine.peek_next_card()
		_expect(wager.commit_during_turn(engine, unit.instance_id, false), "Can first wager while choosing whether to hit")
		_expect(wager.committed == unit and unit.state == OrganInstance.State.COMMITTED, "Exact unit immediately at risk")
		_expect(ability.used_hand_id == -1 and ability.revealed_card == null, "Wagering does not automatically consult")
		_expect(engine.state == BlackjackEngine.State.PLAYER_TURN and engine.balance == balance, "Commitment preserves turn and chips")
		_expect(engine.deck.remaining() == remaining and engine.peek_next_card() == next, "Commitment leaves next card untouched")
		_expect(ability.activate(engine, wager, false) == next, "Manual consultation still available")
		_expect(ability.activate(engine, wager, false) == null, "Only one consultation")
		engine.hit()
		_expect(engine.player_hand.card_at(engine.player_hand.count() - 1) == next, "Hit receives exact consulted card")


func _turn_commit_guards() -> void:
	var engine := _engine()
	var wager := _system()
	var first := wager.inventory.units()[0]
	var second := wager.inventory.add(EYE)
	_expect(not wager.commit_during_turn(engine, first.instance_id, false), "No commitment without open organ hand")
	wager.begin_hand(engine.round_number)
	_expect(not wager.commit_during_turn(engine, first.instance_id, true), "Busy animation blocks wager")
	_expect(not wager.commit_during_turn(engine, &"missing", false), "Missing unit cannot be wagered")
	for phase: int in [BlackjackEngine.State.BETTING, BlackjackEngine.State.DEALING, BlackjackEngine.State.DEALER_TURN, BlackjackEngine.State.RESOLUTION, BlackjackEngine.State.GAME_OVER]:
		engine.state = phase as BlackjackEngine.State
		_expect(not wager.commit_during_turn(engine, first.instance_id, false), "Only player turn permits immediate commitment")
	engine.state = BlackjackEngine.State.PLAYER_TURN
	engine.round_number += 1
	_expect(not wager.commit_during_turn(engine, first.instance_id, false), "Reject mismatched hand token")
	engine.round_number -= 1
	first.state = OrganInstance.State.COOLDOWN
	_expect(not wager.commit_during_turn(engine, first.instance_id, false), "Cooldown blocks late commitment")
	wager.inventory.lose(first.instance_id)
	_expect(not wager.commit_during_turn(engine, first.instance_id, false), "Lost unit blocks late commitment")
	_expect(wager.commit_during_turn(engine, second.instance_id, false), "Rejected attempts did not consume opportunity")
	var third := wager.inventory.add(EYE)
	_expect(not wager.commit_during_turn(engine, second.instance_id, false), "Duplicate commitment rejected")
	_expect(not wager.commit_during_turn(engine, third.instance_id, false), "Cannot replace or add another unit")
	_expect(not wager.select([]) and not wager.select([third.instance_id]), "Cannot remove or replace through predeal selector")
	_expect(wager.committed == second and third.state == OrganInstance.State.AVAILABLE, "Original wager preserved")


func _turn_settlement() -> void:
	for ranks: Array in [[10, 9, 9, 8], [10, 10, 7, 9], [10, 9, 8, 9]]:
		for keep: bool in [true, false]:
			var typed: Array[int] = []
			typed.assign(ranks)
			var engine := _engine(typed)
			var control := _engine(typed)
			var wager := _system(_seed_for(keep))
			var unit := wager.inventory.units()[0]
			wager.begin_hand(engine.round_number)
			_expect(wager.commit_during_turn(engine, unit.instance_id, false), "Late wager accepted before unused settlement")
			_finish(engine)
			_finish(control)
			var result := wager.settle(engine.round_number, engine.outcome)
			match engine.outcome:
				BlackjackEngine.Outcome.PLAYER_WIN:
					_expect(result == OrganWagerSystem.Result.WIN_COOLDOWN and unit.state == OrganInstance.State.COOLDOWN, "Unused late winner enters cooldown")
				BlackjackEngine.Outcome.DEALER_WIN:
					_expect(result == OrganWagerSystem.Result.LOST and wager.inventory.units().is_empty(), "Unused late loser removed")
				BlackjackEngine.Outcome.PUSH:
					_expect(result == (OrganWagerSystem.Result.PUSH_AVAILABLE if keep else OrganWagerSystem.Result.PUSH_LOST), "Late PUSH preserves approved branch")
			for i: int in range(5):
				_expect(wager.settle(engine.round_number, engine.outcome) == result, "Duplicate late resolution idempotent")
			_expect(wager.push_draws == (1 if engine.outcome == BlackjackEngine.Outcome.PUSH else 0), "Late PUSH draws exactly once")
			_expect(not wager.commit_during_turn(engine, unit.instance_id, false), "Cannot wager after settlement")
			_expect(engine.balance == control.balance and engine.last_return == control.last_return, "Late wager does not change cash payment")
			while control.deck.remaining() > 0:
				_expect(engine.deck.draw().id() == control.deck.draw().id(), "Full remaining deck order preserved")


func _turn_naturals() -> void:
	for ranks: Array in [[1, 10, 13, 8], [10, 1, 8, 13], [1, 1, 10, 13]]:
		var typed: Array[int] = []
		typed.assign(ranks)
		var engine := _engine(typed)
		var wager := _system()
		var unit := wager.inventory.units()[0]
		wager.begin_hand(engine.round_number)
		_expect(not wager.commit_during_turn(engine, unit.instance_id, false), "Natural resolves without a player-turn wager opportunity")
		_expect(wager.settle(engine.round_number, engine.outcome) == OrganWagerSystem.Result.NO_ORGAN, "Uncommitted eye has no result")
		_expect(unit.state == OrganInstance.State.AVAILABLE and wager.push_draws == 0, "Natural without preselection leaves eye intact and no RNG draw")
