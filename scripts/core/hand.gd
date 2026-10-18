class_name Hand
extends RefCounted

var _cards: Array[PlayingCard] = []


func add(card: PlayingCard) -> void:
	assert(card != null, "Cannot add an empty card to a hand.")
	_cards.append(card)


func cards() -> Array[PlayingCard]:
	return _cards.duplicate()


func count() -> int:
	return _cards.size()


func card_at(index: int) -> PlayingCard:
	return _cards[index]


func replace(index: int, card: PlayingCard) -> bool:
	if index < 0 or index >= _cards.size() or card == null:
		return false
	_cards[index] = card
	return true


func total() -> int:
	var score: int = 0
	var aces: int = 0
	for card: PlayingCard in _cards:
		score += card.value()
		if card.rank == 1:
			aces += 1
	while score > 21 and aces > 0:
		score -= 10
		aces -= 1
	return score


func is_soft() -> bool:
	var low_total: int = 0
	var has_ace: bool = false
	for card: PlayingCard in _cards:
		low_total += 1 if card.rank == 1 else card.value()
		has_ace = has_ace or card.rank == 1
	return has_ace and low_total + 10 <= 21


func is_blackjack() -> bool:
	return count() == 2 and total() == 21


func is_bust() -> bool:
	return total() > 21
