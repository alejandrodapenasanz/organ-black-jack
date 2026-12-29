class_name HorrorMatch
extends RefCounted

## One arcade match against a rival: a 1v1 duel of 21, hand after hand.
##   1. Each side wagers one organ; its power is active for this hand.
##   2. Two cards each; the second card of each side is secret to the other.
##   3. The player acts, then the rival, then both hands are revealed.
##   4. Win: your organ goes back to your body and the rival's goes to your
##      inventory. Lose: yours is torn out. Every organ torn out costs life.
## The match ends in VICTORY (rival without life or organs) or DEFEAT (you
## without life or organs, or you surrender). Everything won is kept.
##
## Pure logic, no nodes: the UI reads state and calls the request methods; it
## replays rival_log and player_events, which are already settled.

enum Phase { BETTING, PLAYER_TURN, ENDED }
enum Outcome { NONE, WIN, NATURAL, LOSE, PUSH }
enum EndReason { NONE, VICTORY, DEFEAT }

## Index of the secret card in each two-card starting hand.
const HIDDEN_INDEX := 1
## What the rival assumes is under the player's secret card.
const HIDDEN_ESTIMATE := 7

var profile: HorrorProfile
var arena_index: int
var rival: Dictionary
var rival_organs: Array[HorrorOrgan] = []
## Organs won this match. They go to the inventory when the match ends.
var loot: Array[HorrorOrgan] = []
var max_hp: int = HorrorRules.MAX_HP
var rival_max_hp: int = HorrorRules.MAX_HP
var hp: int = HorrorRules.MAX_HP
var rival_hp: int = HorrorRules.MAX_HP
var phase: Phase = Phase.BETTING
var end_reason: EndReason = EndReason.NONE
## "dead", "no_organs", "surrender" or "" for a victory.
var defeat_cause: String = ""
var hand_number: int = 0
var hands_won: int = 0
var naturals: int = 0

var player_hand := Hand.new()
var rival_hand := Hand.new()
var wager_slot: StringName = &""
## The organs on the table this hand (their powers are active).
var wager_organ: HorrorOrgan
var rival_wager_organ: HorrorOrgan
## Tests can fix the rival's wager instead of letting it choose, or switch its
## powers off to check plain blackjack decisions.
var forced_rival_wager: StringName = &""
var rival_powers_enabled: bool = true

## Player powers this hand.
var rival_revealed: bool = false
var rival_power_cancelled: bool = false
var swaps_left: int = 0
var saves_left: int = 0
## What happened on the player's last action: [{"kind": "saved", "card", "index"}].
var player_events: Array[Dictionary] = []

## Rival per-hand state. rival_log lists what the rival did, in order:
## {"kind": "hit"|"stand"|"swap"|"saved", "index", "card"}: the card drawn,
## swapped in, or spat out by the lung, and where it sits in the hand then.
var rival_log: Array[Dictionary] = []
var rival_knows_total: bool = false
var rival_risk: float = 0.4

## Internal only, never displayed to the player.
var tension: int = 0

## Settled summary of the previous hand for presentation.
var last_result: Dictionary = {}
## Filled when the match ends.
var xp_gained: int = 0
var credits_gained: int = 0
var levels_reached: Array[int] = []

var _rival_swaps: int = 0
var _rival_saves: int = 0
var _deck: Deck
var _stacked: bool = false
var _rng := RandomNumberGenerator.new()


func _init(owner_profile: HorrorProfile, arena: int, random_seed: int = -1) -> void:
	profile = owner_profile
	arena_index = arena
	if random_seed < 0: _rng.randomize()
	else: _rng.seed = random_seed
	rival = HorrorArenas.rival_for(arena, _rng)
	rival_risk = float(rival.get("risk", 0.4))
	rival_organs = HorrorArenas.organs_for(arena, _rng)
	max_hp = HorrorRules.MAX_HP + HorrorRules.passive_total(profile.body.values(), "max_hp")
	rival_max_hp = HorrorRules.MAX_HP + HorrorRules.passive_total(rival_organs, "max_hp")
	hp = max_hp
	rival_hp = rival_max_hp
	_new_deck()
	_default_wager()


## Deterministic tests can stack the deck; the list is drawn front to back.
## Deal order: player, rival, player, rival; then player draws, then rival.
func stack_deck(cards: Array[PlayingCard]) -> void:
	_deck = Deck.new(cards)
	_stacked = true


func is_rage() -> bool:
	return tension >= HorrorRules.RAGE_TENSION


func rival_organ(slot: StringName) -> HorrorOrgan:
	for organ: HorrorOrgan in rival_organs:
		if organ.type == slot: return organ
	return null


## Cards the player's eye shows right now (empty without an eye on the table).
func eye_preview() -> Array[PlayingCard]:
	var cards: Array[PlayingCard] = []
	if phase != Phase.PLAYER_TURN or wager_organ == null or wager_organ.type != &"eye": return cards
	for i: int in range(wager_organ.power_level()):
		var card := _deck.peek_at(i)
		if card != null: cards.append(card)
	return cards


## Level of the rival's power for a slot this hand, 0 if inactive.
func rival_power(slot: StringName) -> int:
	if not rival_powers_enabled or rival_wager_organ == null or rival_wager_organ.type != slot or rival_power_cancelled: return 0
	return rival_wager_organ.power_level()


func player_visible_total() -> int:
	return _visible_total(player_hand)


func rival_visible_total() -> int:
	return rival_hand.total() if rival_revealed else _visible_total(rival_hand)


# --- Requests -------------------------------------------------------------

func select_wager(slot: StringName) -> bool:
	if phase != Phase.BETTING or profile.organ(slot) == null: return false
	wager_slot = slot
	return true


func deal() -> bool:
	if phase != Phase.BETTING or profile.organ(wager_slot) == null or rival_organs.is_empty(): return false
	if not _stacked and _deck.remaining() < HorrorRules.RESHUFFLE_BELOW: _new_deck()
	hand_number += 1
	player_hand = Hand.new()
	rival_hand = Hand.new()
	rival_log.clear()
	player_events.clear()
	last_result = {}
	wager_organ = profile.organ(wager_slot)
	rival_wager_organ = _choose_rival_wager()
	var mine := wager_organ.power_level()
	rival_power_cancelled = wager_organ.type == &"brain" and mine >= 2
	rival_revealed = wager_organ.type == &"brain"
	swaps_left = mine if wager_organ.type == &"hand" else 0
	saves_left = mine if wager_organ.type == &"lung" else 0
	rival_knows_total = rival_power(&"brain") > 0
	_rival_swaps = rival_power(&"hand")
	_rival_saves = rival_power(&"lung")
	player_hand.add(_draw())
	rival_hand.add(_draw())
	player_hand.add(_draw())
	rival_hand.add(_draw())
	phase = Phase.PLAYER_TURN
	if player_hand.is_blackjack() or rival_hand.is_blackjack():
		_resolve()
	return true


func hit() -> bool:
	if phase != Phase.PLAYER_TURN: return false
	player_events.clear()
	player_hand.add(_draw())
	_after_player_card(player_hand.count() - 1)
	return true


## Hand power: replace one of your cards with the next one from the deck.
func swap(index: int) -> bool:
	if phase != Phase.PLAYER_TURN or swaps_left <= 0 or index < 0 or index >= player_hand.count(): return false
	player_events.clear()
	swaps_left -= 1
	player_hand.replace(index, _draw())
	_after_player_card(index)
	return true


func stand() -> bool:
	if phase != Phase.PLAYER_TURN: return false
	_rival_turn()
	_resolve()
	return true


## Give up between hands: a defeat that keeps what was already won.
func surrender() -> bool:
	if phase != Phase.BETTING: return false
	defeat_cause = "surrender"
	_finish(EndReason.DEFEAT)
	return true


func _after_player_card(index: int) -> void:
	if player_hand.is_bust() and saves_left > 0:
		# Lung: the card that broke you is spat back out.
		saves_left -= 1
		player_events.append({"kind": "saved", "card": player_hand.card_at(index), "index": index})
		player_hand = _without(player_hand, index)
	if player_hand.is_bust():
		_resolve()  # The rival need not play: a bust loses on the spot.
	elif player_hand.total() == 21:
		stand()


# --- Rival ----------------------------------------------------------------

func _choose_rival_wager() -> HorrorOrgan:
	if forced_rival_wager != &"" and rival_organ(forced_rival_wager) != null:
		return rival_organ(forced_rival_wager)
	return rival_organs[_rng.randi_range(0, rival_organs.size() - 1)]


## The rival plays with what it can see and with its wagered organ's power.
func _rival_turn() -> void:
	var risk := rival_risk + (0.15 if is_rage() else 0.0)
	var known := player_hand.total() if rival_knows_total else -1
	var sight := rival_power(&"eye")
	while rival_hand.total() < 21:
		var total := rival_hand.total()
		if _rival_swaps > 0 and total >= 12 and total <= 16 and (known < 0 or total <= known):
			var low := _lowest_card(rival_hand)
			_rival_swaps -= 1
			rival_hand.replace(low, _draw())
			rival_log.append({"kind": "swap", "index": low, "card": rival_hand.card_at(low)})
			_rival_bust_saved(low)
			continue
		var want := _rival_wants_card(total, known, risk)
		if want and sight > 0:
			var next := _deck.peek()
			if next != null and _total_with(rival_hand, next) > 21 and (known < 0 or total >= known) and _rival_saves == 0:
				want = false
		if not want: break
		rival_hand.add(_draw())
		rival_log.append({"kind": "hit", "index": rival_hand.count() - 1, "card": rival_hand.card_at(rival_hand.count() - 1)})
		_rival_bust_saved(rival_hand.count() - 1)
	if not rival_hand.is_bust():
		rival_log.append({"kind": "stand"})


func _rival_bust_saved(index: int) -> bool:
	if not rival_hand.is_bust() or _rival_saves <= 0: return false
	_rival_saves -= 1
	rival_log.append({"kind": "saved", "card": rival_hand.card_at(index), "index": index})
	rival_hand = _without(rival_hand, index)
	return true


func _rival_wants_card(total: int, known: int, risk: float) -> bool:
	if known >= 0:
		# Exact knowledge: draw only while behind, accept a push from 17 up.
		if known > 21 or total > known: return false
		return not (total == known and total >= 17)
	if total < 12: return true
	if total >= 19: return false
	var estimate := player_visible_total() + HIDDEN_ESTIMATE
	var bust := 0.0 if rival_hand.is_soft() or _rival_saves > 0 else _bust_chance(total)
	return total < estimate and bust <= risk or total < 15 and bust <= risk + 0.15


# --- Resolution -----------------------------------------------------------

func _resolve() -> void:
	rival_revealed = true
	var player_total := player_hand.total()
	var rival_total := rival_hand.total()
	var outcome := Outcome.PUSH
	if player_hand.is_bust():
		outcome = Outcome.LOSE
	elif player_hand.is_blackjack() and not rival_hand.is_blackjack():
		outcome = Outcome.NATURAL
	elif rival_hand.is_blackjack() and not player_hand.is_blackjack():
		outcome = Outcome.LOSE
	elif rival_hand.is_bust() or player_total > rival_total and not player_hand.is_blackjack():
		outcome = Outcome.WIN
	elif player_total < rival_total:
		outcome = Outcome.LOSE
	# Passives are read before any organ changes hands.
	var player_armor := HorrorRules.passive_total(profile.body.values(), "armor")
	var player_leech := HorrorRules.passive_total(profile.body.values(), "leech")
	var rival_armor := HorrorRules.passive_total(rival_organs, "armor")
	var rival_leech := HorrorRules.passive_total(rival_organs, "leech")
	var won: Array[HorrorOrgan] = []
	var lost: Array[HorrorOrgan] = []
	var lost_slots: Array[StringName] = []
	var hp_change := 0
	var rival_change := 0
	match outcome:
		Outcome.WIN, Outcome.NATURAL:
			var taken := HorrorRules.organs_taken(wager_organ, rival_wager_organ)
			won.append(rival_wager_organ)
			rival_organs.erase(rival_wager_organ)
			while won.size() < taken and not rival_organs.is_empty():
				won.append(rival_organs.pop_at(_rng.randi_range(0, rival_organs.size() - 1)))
			loot.append_array(won)
			hands_won += 1
			rival_change = -maxi(HorrorRules.MIN_LOSS_HP, HorrorRules.LOSS_HP_PER_ORGAN * won.size() - rival_armor)
			hp_change = player_leech
			if outcome == Outcome.NATURAL:
				naturals += 1
				hp_change += HorrorRules.NATURAL_HEAL_HP
				_add_tension(HorrorRules.TENSION_NATURAL)
			else:
				_add_tension(HorrorRules.TENSION_WIN)
			hp_change = mini(hp_change, max_hp - hp)
		Outcome.LOSE:
			var taken := HorrorRules.organs_taken(rival_wager_organ, wager_organ)
			lost_slots.append(wager_slot)
			var others: Array[StringName] = []
			for slot: StringName in HorrorOrgan.TYPES:
				if slot != wager_slot and profile.organ(slot) != null: others.append(slot)
			while lost_slots.size() < taken and not others.is_empty():
				lost_slots.append(others.pop_at(_rng.randi_range(0, others.size() - 1)))
			for slot: StringName in lost_slots:
				lost.append(profile.organ(slot))
				profile.body[slot] = null
			hp_change = -maxi(HorrorRules.MIN_LOSS_HP, HorrorRules.LOSS_HP_PER_ORGAN * lost.size() - player_armor)
			rival_change = mini(rival_leech, rival_max_hp - rival_hp)
			_add_tension(HorrorRules.TENSION_LOSS)
	hp = clampi(hp + hp_change, 0, max_hp)
	rival_hp = clampi(rival_hp + rival_change, 0, rival_max_hp)
	var taunts: Array = rival["taunts"]
	last_result = {"outcome": outcome, "hp_change": hp_change, "rival_hp_change": rival_change,
		"won": won, "lost": lost, "lost_slots": lost_slots, "kept_slot": wager_slot,
		"player_total": player_total, "rival_total": rival_total,
		"taunt": taunts[_rng.randi_range(0, taunts.size() - 1)]}
	phase = Phase.BETTING
	if profile.organ(wager_slot) == null: _default_wager()
	if hp <= 0:
		defeat_cause = "dead"
		_finish(EndReason.DEFEAT)
	elif profile.organ_count() == 0:
		defeat_cause = "no_organs"
		_finish(EndReason.DEFEAT)
	elif rival_hp <= 0 or rival_organs.is_empty():
		_finish(EndReason.VICTORY)


func _finish(reason: EndReason) -> void:
	phase = Phase.ENDED
	end_reason = reason
	profile.matches_played += 1
	var credits_before := profile.credits
	xp_gained = hands_won * HorrorRules.XP_PER_HAND_WON + naturals * HorrorRules.XP_PER_NATURAL
	if reason == EndReason.VICTORY:
		# A rival bled dry leaves everything it still had on the table.
		loot.append_array(rival_organs)
		rival_organs.clear()
		profile.credits += int(rival["reward"])
		if rival["id"] not in profile.defeated: profile.defeated.append(rival["id"])  # Arena id.
		xp_gained += HorrorRules.XP_VICTORY_PER_ARENA * (arena_index + 1)
	else:
		xp_gained += HorrorRules.XP_DEFEAT
	profile.stash.append_array(loot)
	levels_reached = profile.add_xp(xp_gained)
	credits_gained = profile.credits - credits_before


# --- Helpers --------------------------------------------------------------

func _default_wager() -> void:
	wager_slot = &""
	for slot: StringName in HorrorOrgan.TYPES:
		if profile.organ(slot) != null:
			wager_slot = slot
			return


func _visible_total(hand: Hand) -> int:
	var visible := Hand.new()
	for i: int in range(hand.count()):
		if i != HIDDEN_INDEX: visible.add(hand.card_at(i))
	return visible.total()


func _total_with(hand: Hand, card: PlayingCard) -> int:
	var probe := Hand.new()
	for existing: PlayingCard in hand.cards(): probe.add(existing)
	probe.add(card)
	return probe.total()


func _without(hand: Hand, index: int) -> Hand:
	var kept := Hand.new()
	for i: int in range(hand.count()):
		if i != index: kept.add(hand.card_at(i))
	return kept


func _lowest_card(hand: Hand) -> int:
	var low := 0
	for i: int in range(hand.count()):
		if hand.card_at(i).value() < hand.card_at(low).value(): low = i
	return low


## Fraction of ranks that would bust a hard total.
func _bust_chance(total: int) -> float:
	var busting := 0
	for rank: int in range(1, 14):
		var value := 1 if rank == 1 else mini(rank, 10)
		if total + value > 21: busting += 1
	return busting / 13.0


func _draw() -> PlayingCard:
	if _deck.remaining() == 0: _new_deck()
	return _deck.draw()


func _new_deck() -> void:
	_deck = Deck.new()
	_deck.shuffle(_rng.randi() & 0x7fffffff)


func _add_tension(amount: int) -> void:
	tension = clampi(tension + amount, 0, HorrorRules.MAX_TENSION)
