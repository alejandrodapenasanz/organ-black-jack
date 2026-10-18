class_name PlayingCard
extends RefCounted

enum Suit { CLUBS, DIAMONDS, HEARTS, SPADES }

const SUIT_SYMBOLS: Array[String] = ["♣", "♦", "♥", "♠"]

var rank: int
var suit: Suit


func _init(card_rank: int = 1, card_suit: Suit = Suit.CLUBS) -> void:
	assert(card_rank >= 1 and card_rank <= 13, "Card rank must be between 1 and 13.")
	rank = card_rank
	suit = card_suit


func value() -> int:
	return 11 if rank == 1 else mini(rank, 10)


func rank_text() -> String:
	match rank:
		1: return "A"
		11: return "J"
		12: return "Q"
		13: return "K"
	return str(rank)


func suit_symbol() -> String:
	return SUIT_SYMBOLS[suit]


func is_red() -> bool:
	return suit == Suit.DIAMONDS or suit == Suit.HEARTS


func id() -> int:
	return int(suit) * 13 + rank - 1
