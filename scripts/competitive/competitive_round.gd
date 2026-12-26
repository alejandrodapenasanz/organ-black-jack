class_name CompetitiveRound
extends RefCounted

# Authority-only model. Clients and policies receive observation(), never this object.
enum Phase { READY, PLAYING, RESOLVED, CANCELLED }
var phase: Phase = Phase.READY
var revision: int = 0
var order: Array[String] = []
var hands: Dictionary = {}
var natural_allowed: Dictionary = {}
var outcomes: Dictionary = {}
var dealer: Hand = Hand.new()
var deck: Deck
var discard: Array[int] = []
var actor_index: int = 0
var cancellation: String = ""


func begin(ids: Array[String], draw_order: Array[PlayingCard]) -> bool:
	if phase != Phase.READY or ids.size() != 2 or ids[0].is_empty() or ids[1].is_empty() or ids[0] == ids[1] or draw_order.size() < 6:
		return false
	var seen: Dictionary = {}
	var owned: Array[PlayingCard] = []
	for card: PlayingCard in draw_order:
		if card == null or card.rank < 1 or card.rank > 13 or int(card.suit) < 0 or int(card.suit) > 3 or seen.has(card.id()):
			return false
		seen[card.id()] = true
		owned.append(PlayingCard.new(card.rank, card.suit))
	order.assign(ids)
	deck = Deck.new(owned)
	for id: String in order:
		hands[id] = Hand.new()
		natural_allowed[id] = true
		outcomes[id] = BlackjackEngine.Outcome.NONE
	for _pass: int in range(2):
		for id: String in order:
			hands[id].add(deck.draw())
		dealer.add(deck.draw())
	phase = Phase.PLAYING
	revision = 1
	if dealer.is_blackjack():
		_resolve()
	else:
		_advance()
	return true


func actor() -> String:
	return order[actor_index] if phase == Phase.PLAYING and actor_index < order.size() else ""


func legal_actions(id: String) -> Array[String]:
	return ["hit", "stand"] if actor() == id and not id.is_empty() else []


func submit(id: String, action: String, expected_revision: int) -> bool:
	if expected_revision != revision or action not in legal_actions(id):
		return false
	revision += 1
	if action == "hit":
		if not _draw(hands[id]):
			return true
		if hands[id].total() < 21:
			return true
	actor_index += 1
	_advance()
	return true


func switch_card(id: String, index: int) -> bool:
	if actor() != id or index < 0 or index >= hands[id].count() or hands[id].is_blackjack() or deck.remaining() == 0:
		return false
	discard.append(hands[id].card_at(index).id())
	hands[id].replace(index, deck.draw())
	natural_allowed[id] = false
	revision += 1
	if hands[id].total() >= 21:
		actor_index += 1
		_advance()
	return true


func cancel(reason: String) -> bool:
	if phase != Phase.PLAYING:
		return false
	phase = Phase.CANCELLED
	cancellation = reason
	revision += 1
	return true


func _draw(target: Hand) -> bool:
	if deck.remaining() == 0:
		cancel("deck_exhausted")
		return false
	target.add(deck.draw())
	return true


func _advance() -> void:
	while actor_index < order.size() and hands[order[actor_index]].total() >= 21:
		actor_index += 1
	if actor_index < order.size():
		return
	var needs_dealer: bool = false
	for id: String in order:
		needs_dealer = needs_dealer or (not hands[id].is_bust() and not _natural(id))
	while needs_dealer and dealer.total() < 17:
		if not _draw(dealer):
			return
	_resolve()


func _natural(id: String) -> bool:
	return natural_allowed[id] and hands[id].is_blackjack()


func _resolve() -> void:
	for id: String in order:
		var result := BlackjackEngine.compare_hands(hands[id], dealer)
		# A two-card 21 created by SWITCH is not an initial natural.
		if hands[id].is_blackjack() and not _natural(id):
			result = BlackjackEngine.Outcome.DEALER_WIN if dealer.is_blackjack() else (BlackjackEngine.Outcome.PUSH if dealer.total() == 21 else BlackjackEngine.Outcome.PLAYER_WIN)
		outcomes[id] = result
	phase = Phase.RESOLVED


func observation(viewer: String) -> Dictionary:
	if viewer not in order:
		return {}
	var visible: Dictionary = {}
	for id: String in order:
		var reveal := id == viewer or phase == Phase.RESOLVED
		visible[id] = {"count": hands[id].count(), "cards": card_ids(hands[id]) if reveal else [],
			"total": hands[id].total() if reveal else -1, "outcome": int(outcomes[id])}
	var bank_cards := card_ids(dealer)
	if phase != Phase.RESOLVED:
		bank_cards.resize(1)
	return {"phase": int(phase), "revision": revision, "actor": actor(), "hands": visible,
		"dealer": bank_cards, "legal_actions": legal_actions(viewer)}


static func card_ids(hand: Hand) -> Array[int]:
	var ids: Array[int] = []
	for card: PlayingCard in hand.cards():
		ids.append(card.id())
	return ids


func snapshot() -> Dictionary:
	# Trusted persistence/debugging only. Never merge this into an observation.
	var saved_hands: Dictionary = {}
	for id: String in order:
		saved_hands[id] = card_ids(hands[id])
	var cards: Array[int] = []
	if deck != null:
		for card: PlayingCard in deck._cards:
			cards.append(card.id())
	return {"phase": int(phase), "revision": revision, "order": order.duplicate(), "hands": saved_hands,
		"natural_allowed": natural_allowed.duplicate(), "outcomes": outcomes.duplicate(), "dealer": card_ids(dealer),
		"deck": cards, "cursor": deck._cursor if deck != null else 0, "discard": discard.duplicate(),
		"actor_index": actor_index, "cancellation": cancellation}
