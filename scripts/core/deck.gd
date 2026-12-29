class_name Deck
extends RefCounted

var _cards: Array[PlayingCard] = []
var _cursor: int = 0


# An explicit draw order allows deterministic tests without changing the rules.
func _init(draw_order: Array[PlayingCard] = []) -> void:
	if not draw_order.is_empty():
		_cards.assign(draw_order)
		return
	for suit: int in range(4):
		for rank: int in range(1, 14):
			_cards.append(PlayingCard.new(rank, suit as PlayingCard.Suit))


func shuffle(random_seed: int = -1) -> void:
	var random := RandomNumberGenerator.new()
	if random_seed < 0:
		random.randomize()
	else:
		random.seed = random_seed
	for index: int in range(_cards.size() - 1, 0, -1):
		var other := random.randi_range(0, index)
		var card := _cards[index]
		_cards[index] = _cards[other]
		_cards[other] = card
	_cursor = 0


func remaining() -> int:
	return _cards.size() - _cursor


func peek() -> PlayingCard:
	return null if remaining() == 0 else _cards[_cursor]


## The card `offset` positions after the next one, without drawing it.
func peek_at(offset: int) -> PlayingCard:
	return null if offset < 0 or offset >= remaining() else _cards[_cursor + offset]


func draw() -> PlayingCard:
	var card := peek()
	if card != null:
		_cursor += 1
	return card
