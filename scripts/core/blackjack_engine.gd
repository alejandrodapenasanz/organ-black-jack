class_name BlackjackEngine
extends RefCounted

signal changed
signal state_changed(previous: State, current: State)

enum State { BETTING, DEALING, PLAYER_TURN, DEALER_TURN, RESOLUTION, GAME_OVER, CANCELLED }
enum Outcome { NONE, PLAYER_WIN, DEALER_WIN, PUSH, BLACKJACK }

const STARTING_CHIPS: int = 100
const MIN_BET: int = 10
const MAX_BET: int = 40
const BET_STEP: int = 2
# At most 12 cards per hand including a bust card in a single standard deck.
# Reserve both hands' capacity, and only reshuffle BETWEEN rounds.
const RESHUFFLE_THRESHOLD: int = 24
const TRANSITIONS: Dictionary = {
	State.BETTING: [State.DEALING, State.GAME_OVER],
	State.DEALING: [State.PLAYER_TURN, State.RESOLUTION, State.CANCELLED],
	State.PLAYER_TURN: [State.DEALER_TURN, State.RESOLUTION, State.CANCELLED],
	State.DEALER_TURN: [State.RESOLUTION, State.CANCELLED],
	State.RESOLUTION: [State.BETTING, State.GAME_OVER],
	State.GAME_OVER: [State.BETTING],
	State.CANCELLED: [State.BETTING,State.GAME_OVER],
}

var state: State = State.BETTING
var balance: int = STARTING_CHIPS
var selected_bet: int = MIN_BET
var committed_bet: int = 0
var last_bet: int = 0
var last_return: int = 0
var outcome: Outcome = Outcome.NONE
var round_number: int = 0
var dealer_revealed: bool = false
var reshuffled: bool = false
var player_hand: Hand = Hand.new()
var dealer_hand: Hand = Hand.new()
var deck: Deck
var _dealt: int = 0
var economy: RunEconomy # Null preserves the exact pre-H6 table contract.


func _init(initial_deck: Deck = null) -> void:
	deck = initial_deck
	if deck == null:
		deck = Deck.new()
		deck.shuffle()


func is_valid_bet(amount: int) -> bool:
	if economy != null:
		return economy.valid_bet(amount, balance)
	return amount >= MIN_BET and amount <= MAX_BET and amount <= balance \
		and amount % BET_STEP == 0


func minimum_bet() -> int:
	return MIN_BET if economy == null else economy.minimum()


func maximum_bet() -> int:
	return mini(MAX_BET, balance - balance % BET_STEP) if economy == null else economy.maximum(balance)


func bet_increment() -> int:
	return BET_STEP if economy == null else economy.increment()


func format_chips(amount: int) -> String:
	return str(amount) if economy == null else RunEconomy.format_chips(amount)


func select_bet(amount: int) -> bool:
	if state != State.BETTING or not is_valid_bet(amount):
		return false
	selected_bet = amount
	changed.emit()
	return true


func begin_hand() -> bool:
	if state != State.BETTING or not is_valid_bet(selected_bet):
		return false
	reshuffled = deck.remaining() < RESHUFFLE_THRESHOLD
	if reshuffled:
		deck = Deck.new()
		deck.shuffle()
	player_hand = Hand.new()
	dealer_hand = Hand.new()
	dealer_revealed = false
	outcome = Outcome.NONE
	last_return = 0
	if economy != null:
		economy.win_multiplier = 1
	_dealt = 0
	round_number += 1
	committed_bet = selected_bet
	last_bet = committed_bet
	balance -= committed_bet
	_transition(State.DEALING)
	changed.emit()
	return true


func deal_next_card() -> bool:
	if state != State.DEALING:
		return false
	if _dealt % 2 == 0:
		player_hand.add(deck.draw())
	else:
		dealer_hand.add(deck.draw())
	_dealt += 1
	if _dealt == 4:
		if player_hand.is_blackjack() or dealer_hand.is_blackjack():
			_resolve()
		else:
			_transition(State.PLAYER_TURN)
	changed.emit()
	return true


func hit() -> bool:
	if state != State.PLAYER_TURN:
		return false
	player_hand.add(deck.draw())
	if player_hand.is_bust():
		_resolve()
	elif player_hand.total() == 21:
		dealer_revealed = true
		_transition(State.DEALER_TURN)
	changed.emit()
	return true


func stand() -> bool:
	if state != State.PLAYER_TURN:
		return false
	dealer_revealed = true
	_transition(State.DEALER_TURN)
	changed.emit()
	return true


func advance_dealer() -> bool:
	if state != State.DEALER_TURN:
		return false
	if dealer_hand.total() < 17:
		dealer_hand.add(deck.draw())
	if dealer_hand.total() >= 17:
		_resolve()
	changed.emit()
	return true


func next_hand() -> bool:
	if state not in [State.RESOLUTION,State.CANCELLED]:
		return false
	# An empty counterparty cannot finance another wager. Victory itself is
	# evaluated by the encounter objective; this guard is only economic.
	if economy != null and economy.reserve == 0:
		return false
	if balance < minimum_bet():
		_transition(State.GAME_OVER)
	else:
		selected_bet = mini(selected_bet, balance - balance % BET_STEP) if economy == null \
			else economy.normalize_bet(selected_bet, balance)
		_transition(State.BETTING)
	changed.emit()
	return true


func peek_next_card() -> PlayingCard:
	return deck.peek()

func cancel_unresolved() -> bool:
	if economy==null or state not in [State.DEALING,State.PLAYER_TURN,State.DEALER_TURN] or outcome!=Outcome.NONE or committed_bet<=0: return false
	if not economy.cancel(round_number,committed_bet): return false
	last_return=committed_bet
	balance+=committed_bet
	committed_bet=0
	_transition(State.CANCELLED)
	changed.emit()
	return true

func refresh_family_betting() -> bool:
	# Only after collection or a confirmed between-hand cost. GAME_OVER here
	# means no funded blackjack wager; the encounter may still offer an exit.
	if economy==null or committed_bet!=0 or state not in [State.BETTING,State.GAME_OVER,State.RESOLUTION,State.CANCELLED]: return false
	selected_bet=economy.normalize_bet(selected_bet,balance)
	var next_state:=State.BETTING if selected_bet>0 else State.GAME_OVER
	if state!=next_state: _transition(next_state)
	return true


func reveal_dealer_card() -> void:
	dealer_revealed = true
	changed.emit()


# No ability is attached to this hook yet. Its caller will supply the card
# and its source/discard policy when organ mechanics are designed.
func replace_player_card(index: int, replacement: PlayingCard) -> bool:
	if state != State.PLAYER_TURN or not player_hand.replace(index, replacement):
		return false
	if player_hand.is_bust():
		_resolve()
	elif player_hand.total() == 21:
		dealer_revealed = true
		_transition(State.DEALER_TURN)
	changed.emit()
	return true


static func compare_hands(player: Hand, dealer: Hand) -> Outcome:
	if player.is_bust():
		return Outcome.DEALER_WIN
	if player.is_blackjack() and dealer.is_blackjack():
		return Outcome.PUSH
	if dealer.is_blackjack():
		return Outcome.DEALER_WIN
	if player.is_blackjack():
		return Outcome.BLACKJACK
	if dealer.is_bust() or player.total() > dealer.total():
		return Outcome.PLAYER_WIN
	if player.total() == dealer.total():
		return Outcome.PUSH
	return Outcome.DEALER_WIN


# Return includes the original stake, which was deducted at begin_hand().
static func payout(result: Outcome, wager: int) -> int:
	assert(wager >= 0 and wager % BET_STEP == 0, "Payout requires an even, nonnegative stake.")
	match result:
		Outcome.PLAYER_WIN: return wager * 2
		Outcome.BLACKJACK: return wager * 2 + (wager >> 1)
		Outcome.PUSH: return wager
	return 0


func _resolve() -> void:
	if state not in [State.DEALING, State.PLAYER_TURN, State.DEALER_TURN] or committed_bet == 0:
		return
	dealer_revealed = true
	outcome = compare_hands(player_hand, dealer_hand)
	if economy == null:
		last_return = payout(outcome, committed_bet)
	else:
		var settlement := economy.settle(round_number, outcome, committed_bet)
		assert(not settlement.is_empty(), "Run settlement requires a funded, unique hand.")
		last_return = int(settlement.returned)
	balance += last_return
	committed_bet = 0
	_transition(State.RESOLUTION)


func _transition(next_state: State) -> void:
	assert(next_state in TRANSITIONS[state], "Invalid blackjack state transition.")
	var previous := state
	state = next_state
	state_changed.emit(previous, state)
