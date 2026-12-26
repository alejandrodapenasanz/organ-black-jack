class_name DuelBotPolicy
extends RefCounted

enum Difficulty { EASY, NORMAL, HARD }
var difficulty: Difficulty = Difficulty.NORMAL

func _init(level: Difficulty = Difficulty.NORMAL) -> void:
	difficulty = level

# Only detached participant observations enter the policy. No model/RNG access.
func choose(view: Dictionary) -> Dictionary:
	var selected := _choose(view)
	if selected.is_empty() or selected in view.get("commands", []): return selected
	# The rules own legality. Fallback stays in the supplied public action set.
	for command: Dictionary in view.get("commands", []):
		if command.action in ["ready", "pass", "confirm", "next"]: return command.duplicate(true)
	return {}

func _choose(view: Dictionary) -> Dictionary:
	if view.is_empty(): return {}
	var id: String = view.self
	var phase: int = view.phase
	var cards: Array = view.cards
	if phase == DuelSession.Phase.PREPARATION:
		if view.ready: return {}
		if not view.cards_enabled: return command("ready")
		var wanted: Array = ["peek"] if difficulty == Difficulty.EASY else (["peek", "switch", "shield"] if difficulty == Difficulty.NORMAL else ["lock", "shield", "cleanup"])
		for card: String in wanted:
			if card not in cards and cards.size() < 3 and int(view.budget) >= int(SpecialCardCatalog.CARDS[card].cost): return command("buy", {"card": card})
		return command("ready")
	if phase == DuelSession.Phase.BETTING:
		if int(view.players[id].wager) != 0: return {}
		var amount: int = view.rules.minimum
		if difficulty == Difficulty.HARD and int(view.round) >= int(view.rules.rounds) - 3 and int(view.players[id].credits) < int(view.players[view.opponent].credits):
			amount = mini(int(view.rules.maximum), int(view.players[id].credits))
		return command("bet", {"amount": amount - amount % 2})
	if phase == DuelSession.Phase.RESULT: return command("next")
	if view.active != id: return {}
	if phase == DuelSession.Phase.DEFENSE:
		return command("use", {"card": "shield"}) if "shield" in cards else command("pass")
	if phase == DuelSession.Phase.BEFORE_TURN:
		if not view.used_card:
			for card: String in SpecialCardCatalog.ATTACKS:
				if card in cards: return command("use", {"card": card})
		return command("pass")
	if phase != DuelSession.Phase.TURN: return {}
	var total: int = view.table.hands[id].total
	if not view.intent.is_empty():
		if view.intent.action == "hit" and not view.used_card and "second_chance" in cards and int(view.peek) >= 0 and _would_bust(view, int(view.peek)):
			return command("use", {"card": "second_chance"})
		return command("confirm")
	if not view.used_card and not view.moved and view.negative_effect and "cleanup" in cards: return command("use", {"card": "cleanup"})
	if difficulty == Difficulty.HARD and total >= 12 and total <= 16 and str(view.committed).is_empty():
		for organ: String in view.organs:
			if view.organs[organ] == "available": return command("organ", {"organ": organ})
	if not str(view.committed).is_empty() and not view.eye_used: return command("eye")
	if not view.used_card:
		if "peek" in cards and total >= 12 and total <= 16: return command("use", {"card": "peek"})
		if "switch" in cards and not view.moved and total >= 12 and total <= 16:
			var values: Array = view.table.hands[id].cards
			return command("use", {"card": "switch", "index": 0 if int(values[0]) % 13 < int(values[1]) % 13 else 1})
	var hit: bool = total < (15 if difficulty == Difficulty.EASY else 17)
	if difficulty != Difficulty.EASY:
		var bank_rank: int = int(view.table.dealer[0]) % 13 + 1
		if total >= 12 and bank_rank >= 4 and bank_rank <= 6: hit = false
		if difficulty == Difficulty.HARD and _soft(view) and total == 17: hit = true
	if int(view.peek) >= 0: hit = not _would_bust(view, int(view.peek)) and total < 20
	return command("prepare", {"action": "hit" if hit and not view.hit_locked else "stand"})

static func command(action: String, data: Dictionary = {}) -> Dictionary:
	return {"action": action, "data": data}

static func _hand(view: Dictionary) -> Hand:
	var hand := Hand.new()
	for value: int in view.table.hands[view.self].cards:
		hand.add(PlayingCard.new(value % 13 + 1, (value / 13) as PlayingCard.Suit))
	return hand

static func _soft(view: Dictionary) -> bool:
	return _hand(view).is_soft()

static func _would_bust(view: Dictionary, value: int) -> bool:
	var hand := _hand(view)
	hand.add(PlayingCard.new(value % 13 + 1, (value / 13) as PlayingCard.Suit))
	return hand.is_bust()
