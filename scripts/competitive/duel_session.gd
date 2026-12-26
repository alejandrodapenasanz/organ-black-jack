class_name DuelSession
extends RefCounted

# Offline authority. Persistence replays validated commands, not client balances.
enum Phase { PREPARATION, BETTING, BEFORE_TURN, TURN, DEFENSE, RESULT, FINISHED }
const RULES: Dictionary = {"credits": 100, "rounds": 10, "sudden_rounds": 20, "minimum": 10, "maximum": 40, "step": 2, "preparation": 30}
var phase: Phase = Phase.PREPARATION
var revision: int = 0
var ids: Array[String] = []
var participants: Dictionary = {}
var round_model: CompetitiveRound
var round_number: int = 0
var completed_rounds: int = 0
var bank_net: int = 0
var winner: String = ""
var finish_reason: String = ""
var pending_attack: Dictionary = {}
var pending_intent: Dictionary = {}
var effects: Array[Dictionary] = []
var receipts: Array[Dictionary] = []
var audit: Array[Dictionary] = []
var _setup: Dictionary = {}
var _commands: Array[Dictionary] = []
var _deck_remaining: Array[int] = []
var _first: int = 0
var _acting: String = ""
var _rule: Dictionary = RULES.duplicate()


func configure(settings: Dictionary) -> bool:
	if not _setup.is_empty(): return false
	if not settings.get("seed") is int or not settings.get("participants") is Array or settings.participants.size() != 2: return false
	if settings.has("cards_enabled") and not settings.cards_enabled is bool: return false
	var seen: Dictionary = {}
	for p: Variant in settings.participants:
		if not p is Dictionary or not p.get("id") is String or p.id.is_empty() or seen.has(p.id) or p.get("kind") not in ["HUMAN", "BOT", "REMOTE"]: return false
		if not p.get("organs") is Array: return false
		for organ: Variant in p.organs:
			if not organ is String or organ.is_empty() or seen.has("organ:" + organ): return false
			seen["organ:" + organ] = true
		seen[p.id] = true
	if settings.has("rules"):
		if not settings.rules is Dictionary: return false
		for key: String in settings.rules:
			if not RULES.has(key) or not settings.rules[key] is int or settings.rules[key] < 1 or settings.rules[key] > 10000: return false
		_rule.merge(settings.rules, true)
	if _rule.minimum % 2 != 0 or _rule.maximum % 2 != 0 or _rule.step != 2 or _rule.minimum > _rule.maximum or _rule.credits < _rule.minimum: return false
	_setup = settings.duplicate(true)
	for p: Dictionary in settings.participants:
		ids.append(p.id)
		var organs: Dictionary = {}
		for organ: String in p.organs: organs[organ] = "available"
		participants[p.id] = {"kind": p.kind, "credits": int(_rule.credits), "budget": int(_rule.preparation),
			"cards": [], "ready": false, "wager": 0, "organs": organs, "committed": "", "eye_used": false,
			"used_card": false, "moved": false, "peek": -1, "peek_cursor": -1, "organ_result": ""}
	var random := RandomNumberGenerator.new()
	random.seed = int(settings.seed) ^ 0x6A09E667
	_first = random.randi_range(0, 1)
	return true


func opponent(id: String) -> String:
	return ids[1] if ids.size() == 2 and id == ids[0] else (ids[0] if ids.size() == 2 and id == ids[1] else "")


func active_participant() -> String:
	if phase == Phase.DEFENSE: return str(pending_attack.target)
	if phase == Phase.BEFORE_TURN: return opponent(_acting)
	return _acting if phase == Phase.TURN else ""


func apply(id: String, action: String, data: Dictionary, expected_revision: int) -> bool:
	if not participants.has(id) or expected_revision != revision or phase == Phase.FINISHED: return false
	if not _execute(id, action, data): return false
	_commands.append({"id": id, "action": action, "data": data.duplicate(true)})
	revision += 1
	audit.append({"sequence": revision, "participant": id, "action": action, "data": data.duplicate(true)})
	return true


func _execute(id: String, action: String, data: Dictionary) -> bool:
	var p: Dictionary = participants[id]
	if action == "abandon":
		if round_model != null and round_model.phase == CompetitiveRound.Phase.PLAYING:
			round_model.cancel("abandoned")
			_cancel_round()
		_finish(opponent(id), "abandoned")
		return true
	if phase == Phase.PREPARATION:
		if p.ready: return false
		if action == "buy":
			if not _setup.get("cards_enabled", true): return false
			var card: String = str(data.get("card", ""))
			var definition := SpecialCardCatalog.find(card)
			if definition.is_empty() or p.cards.size() >= 3 or p.cards.count(card) >= 2 or int(definition.cost) > int(p.budget): return false
			p.cards.append(card)
			p.budget -= int(definition.cost)
			return true
		if action == "remove":
			var card: String = str(data.get("card", ""))
			if card not in p.cards: return false
			p.cards.erase(card)
			p.budget += int(SpecialCardCatalog.CARDS[card].cost)
			return true
		if action == "ready":
			p.ready = true
			if participants[opponent(id)].ready: phase = Phase.BETTING
			return true
		return false
	if action == "organ" and (phase == Phase.BETTING or (phase == Phase.TURN and _acting == id and pending_intent.is_empty())):
		var organ: String = str(data.get("organ", ""))
		if not p.committed.is_empty() or p.organs.get(organ) != "available" or (phase == Phase.BETTING and int(p.wager) > 0): return false
		p.committed = organ
		p.organs[organ] = "committed"
		return true
	if action == "unselect_organ" and phase == Phase.BETTING and int(p.wager) == 0 and not p.committed.is_empty():
		p.organs[p.committed] = "available"
		p.committed = ""
		return true
	if phase == Phase.BETTING and action == "bet":
		if not data.get("amount") is int: return false
		var amount: int = data.amount
		if int(p.wager) != 0 or amount < int(_rule.minimum) or amount > int(_rule.maximum) or amount > int(p.credits) or amount % int(_rule.step) != 0: return false
		p.wager = amount
		if int(participants[opponent(id)].wager) > 0: _start_round()
		return true
	if phase == Phase.RESULT and action == "next":
		for participant: Dictionary in participants.values():
			participant.wager = 0
			participant.organ_result = ""
		phase = Phase.BETTING
		return true
	if phase == Phase.BEFORE_TURN and id == active_participant():
		if action == "pass":
			phase = Phase.TURN
			return true
		if action == "use": return _attack(id, str(data.get("card", "")), int(data.get("signal", 0)))
	if phase == Phase.DEFENSE and id == active_participant():
		if action == "pass":
			effects.append(pending_attack.duplicate(true))
			pending_attack.clear()
			phase = Phase.TURN
			return true
		if action == "use" and data.get("card") == "shield" and "shield" in p.cards:
			p.cards.erase("shield")
			pending_attack.clear()
			phase = Phase.TURN
			return true
	if phase != Phase.TURN or id != _acting: return false
	if action == "use": return _utility(id, data)
	if action == "eye" and not p.eye_used and not p.committed.is_empty() and pending_intent.is_empty():
		p.eye_used = true
		_reveal_next(id)
		return true
	if action == "prepare" and pending_intent.is_empty():
		var requested: String = str(data.get("action", ""))
		if requested not in round_model.legal_actions(id) or (requested == "hit" and _has_effect(id, "lock")): return false
		pending_intent = {"id": id, "action": requested}
		return true
	if action == "confirm" and pending_intent.get("id") == id:
		var requested: String = pending_intent.action
		if not round_model.submit(id, requested, round_model.revision): return false
		pending_intent.clear()
		p.moved = true
		_after_round_action()
		return true
	return false


func _attack(id: String, card: String, signal_index: int) -> bool:
	var p: Dictionary = participants[id]
	if card not in SpecialCardCatalog.ATTACKS or card not in p.cards or p.used_card or signal_index < 0 or signal_index >= SpecialCardCatalog.SIGNALS.size(): return false
	p.cards.erase(card)
	p.used_card = true
	pending_attack = {"kind": card, "source": id, "target": _acting, "signal": signal_index}
	phase = Phase.DEFENSE
	return true


func _utility(id: String, data: Dictionary) -> bool:
	var p: Dictionary = participants[id]
	var card: String = str(data.get("card", ""))
	if card not in p.cards or p.used_card: return false
	if not pending_intent.is_empty():
		if card != "second_chance": return false
		pending_intent.clear()
	elif card == "peek":
		var sabotage := _effect_index(id, "sabotage")
		if sabotage >= 0:
			effects.remove_at(sabotage)
			p.peek = -1
		else:
			_reveal_next(id)
	elif card == "switch":
		if p.moved or not data.get("index") is int or not round_model.switch_card(id, int(data.index)): return false
	elif card == "cleanup":
		if p.moved: return false
		var found: int = -1
		for i: int in range(effects.size()):
			if effects[i].target == id:
				found = i
				break
		if found < 0: return false
		effects.remove_at(found)
	else:
		return false
	p.cards.erase(card)
	p.used_card = true
	_after_round_action()
	return true


func _reveal_next(id: String) -> void:
	var card := round_model.deck.peek()
	participants[id].peek = card.id() if card != null else -1
	participants[id].peek_cursor = round_model.deck._cursor


func _effect_index(id: String, kind: String) -> int:
	for i: int in range(effects.size()):
		if effects[i].target == id and effects[i].kind == kind: return i
	return -1

func _has_effect(id: String, kind: String) -> bool:
	return _effect_index(id, kind) >= 0


func _start_round() -> void:
	round_number += 1
	for p: Dictionary in participants.values():
		p.credits -= int(p.wager)
		p.eye_used = false
		p.used_card = false
		p.moved = false
		p.peek = -1
		p.peek_cursor = -1
		p.organ_result = ""
	effects.clear()
	pending_intent.clear()
	pending_attack.clear()
	if _deck_remaining.size() < 36:
		var shuffled := Deck.new()
		shuffled.shuffle(int(_setup.seed) + round_number * 104729)
		_deck_remaining.clear()
		for card: PlayingCard in shuffled._cards: _deck_remaining.append(card.id())
	var draw_order: Array[PlayingCard] = []
	for value: int in _deck_remaining: draw_order.append(PlayingCard.new(value % 13 + 1, (value / 13) as PlayingCard.Suit))
	var first := (_first + round_number - 1) % 2
	round_model = CompetitiveRound.new()
	var turn_order: Array[String] = [ids[first], ids[1 - first]]
	assert(round_model.begin(turn_order, draw_order))
	_acting = ""
	_after_round_action()


func _after_round_action() -> void:
	if round_model.phase == CompetitiveRound.Phase.CANCELLED:
		_cancel_round()
		return
	if round_model.phase == CompetitiveRound.Phase.RESOLVED:
		_settle()
		return
	if round_model.actor() != _acting:
		var previous := _acting
		effects = effects.filter(func(effect: Dictionary) -> bool: return effect.target != previous)
		_acting = round_model.actor()
		phase = Phase.BEFORE_TURN


func _save_remainder() -> void:
	_deck_remaining.clear()
	for i: int in range(round_model.deck._cursor, round_model.deck._cards.size()):
		_deck_remaining.append(round_model.deck._cards[i].id())


func _cancel_round() -> void:
	for p: Dictionary in participants.values():
		p.credits += int(p.wager)
		if not p.committed.is_empty(): p.organs[p.committed] = "available"
		p.committed = ""
		p.organ_result = "cancelled"
	_save_remainder()
	phase = Phase.RESULT


func _settle() -> void:
	var receipt := {"round": round_number, "participants": {}, "bank_before": bank_net}
	for id: String in ids:
		var p: Dictionary = participants[id]
		var outcome: int = round_model.outcomes[id]
		var returned := BlackjackEngine.payout(outcome as BlackjackEngine.Outcome, int(p.wager))
		p.credits += returned
		bank_net += int(p.wager) - returned
		var organ: String = p.committed
		if not organ.is_empty():
			p.organ_result = "lost" if outcome == BlackjackEngine.Outcome.DEALER_WIN else ("available" if outcome == BlackjackEngine.Outcome.PUSH else "cooldown")
			p.organs[organ] = p.organ_result
		p.committed = ""
		receipt.participants[id] = {"outcome": outcome, "wager": int(p.wager), "returned": returned, "organ": organ, "organ_result": p.organ_result}
	receipt["bank_after"] = bank_net
	receipts.append(receipt)
	completed_rounds += 1
	_save_remainder()
	phase = Phase.RESULT
	var a: int = participants[ids[0]].credits
	var b: int = participants[ids[1]].credits
	if completed_rounds >= int(_rule.rounds) and a != b:
		_finish(ids[0] if a > b else ids[1], "credits")
	elif a < int(_rule.minimum) or b < int(_rule.minimum):
		_finish("" if a < int(_rule.minimum) and b < int(_rule.minimum) else (ids[0] if a >= int(_rule.minimum) else ids[1]), "insolvency")
	elif completed_rounds >= int(_rule.rounds) + int(_rule.sudden_rounds):
		_finish("", "sudden_limit")


func _finish(victor: String, reason: String) -> void:
	winner = victor
	finish_reason = reason
	phase = Phase.FINISHED
	pending_attack.clear()
	pending_intent.clear()
	for p: Dictionary in participants.values():
		for organ: String in p.organs:
			if p.organs[organ] in ["cooldown", "committed"]: p.organs[organ] = "available"
		p.committed = ""


func observation(viewer: String) -> Dictionary:
	if viewer not in ids: return {}
	var p: Dictionary = participants[viewer]
	var public_players: Dictionary = {}
	for id: String in ids:
		var player: Dictionary = participants[id]
		public_players[id] = {"credits": int(player.credits), "wager": int(player.wager) if phase != Phase.BETTING or id == viewer else -1}
	var visible_peek: int = int(p.peek)
	if round_model == null or int(p.peek_cursor) != round_model.deck._cursor: visible_peek = -1
	var signal_index := _effect_index(viewer, "false_signal")
	return {"phase": int(phase), "revision": revision, "round": round_number, "completed_rounds": completed_rounds,
		"rules": _rule.duplicate(), "active": active_participant(), "self": viewer, "opponent": opponent(viewer),
		"cards_enabled": bool(_setup.get("cards_enabled", true)), "commands": legal_requests(viewer),
		"players": public_players, "cards": p.cards.duplicate(), "budget": int(p.budget), "ready": bool(p.ready),
		"organs": p.organs.duplicate(), "committed": p.committed, "eye_used": bool(p.eye_used), "used_card": bool(p.used_card),
		"moved": bool(p.moved), "peek": visible_peek, "hit_locked": _has_effect(viewer, "lock"),
		"interference": phase == Phase.DEFENSE and pending_attack.get("target") == viewer,
		"negative_effect": effects.any(func(effect: Dictionary) -> bool: return effect.target == viewer),
		"signal": SpecialCardCatalog.SIGNALS[int(effects[signal_index].signal)] if signal_index >= 0 else "",
		"intent": pending_intent.duplicate() if pending_intent.get("id") == viewer else {},
		"table": round_model.observation(viewer) if round_model != null else {},
		"winner": winner, "finish_reason": finish_reason, "organ_result": p.organ_result}


func legal_requests(id: String) -> Array[Dictionary]:
	var commands: Array[Dictionary] = []
	if not participants.has(id) or phase == Phase.FINISHED: return commands
	var p: Dictionary = participants[id]
	if phase == Phase.PREPARATION and not p.ready:
		if _setup.get("cards_enabled", true):
			for card: String in SpecialCardCatalog.CARDS:
				if p.cards.size() < 3 and p.cards.count(card) < 2 and int(p.budget) >= int(SpecialCardCatalog.CARDS[card].cost): commands.append(_request("buy", {"card": card}))
			for card: String in p.cards:
				var remove := _request("remove", {"card": card})
				if remove not in commands: commands.append(remove)
		commands.append(_request("ready"))
	if phase == Phase.BETTING and int(p.wager) == 0:
		for amount: int in range(int(_rule.minimum), mini(int(_rule.maximum), int(p.credits)) + 1, int(_rule.step)): commands.append(_request("bet", {"amount": amount}))
		if not p.committed.is_empty(): commands.append(_request("unselect_organ"))
	if str(p.committed).is_empty() and ((phase == Phase.BETTING and int(p.wager) == 0) or (phase == Phase.TURN and _acting == id and pending_intent.is_empty())):
		for organ: String in p.organs:
			if p.organs[organ] == "available": commands.append(_request("organ", {"organ": organ}))
	if phase == Phase.RESULT: commands.append(_request("next"))
	if active_participant() == id:
		if phase in [Phase.BEFORE_TURN, Phase.DEFENSE]: commands.append(_request("pass"))
		if phase == Phase.BEFORE_TURN and not p.used_card:
			for card: String in SpecialCardCatalog.ATTACKS:
				if card in p.cards: commands.append(_request("use", {"card": card}))
		if phase == Phase.DEFENSE and "shield" in p.cards: commands.append(_request("use", {"card": "shield"}))
		if phase == Phase.TURN:
			if not pending_intent.is_empty():
				commands.append(_request("confirm"))
				if not p.used_card and "second_chance" in p.cards: commands.append(_request("use", {"card": "second_chance"}))
			else:
				for action: String in round_model.legal_actions(id):
					if action != "hit" or not _has_effect(id, "lock"): commands.append(_request("prepare", {"action": action}))
				if not str(p.committed).is_empty() and not p.eye_used: commands.append(_request("eye"))
				if not p.used_card:
					if "peek" in p.cards: commands.append(_request("use", {"card": "peek"}))
					if "switch" in p.cards and not p.moved and not round_model.hands[id].is_blackjack() and round_model.deck.remaining() > 0:
						for index: int in range(round_model.hands[id].count()): commands.append(_request("use", {"card": "switch", "index": index}))
					if "cleanup" in p.cards and not p.moved and effects.any(func(effect: Dictionary) -> bool: return effect.target == id): commands.append(_request("use", {"card": "cleanup"}))
	return commands

static func _request(action: String, data: Dictionary = {}) -> Dictionary:
	return {"action": action, "data": data}


func snapshot() -> Dictionary:
	return {"version": 1, "setup": _setup.duplicate(true), "commands": _commands.duplicate(true),
		"state_hash": JSON.stringify(_state(), "", true).sha256_text()}


func _state() -> Dictionary:
	return {"phase": int(phase), "revision": revision, "participants": participants, "round": round_number,
		"completed": completed_rounds, "bank": bank_net, "winner": winner, "reason": finish_reason,
		"attack": pending_attack, "intent": pending_intent, "effects": effects, "receipts": receipts,
		"table": round_model.snapshot() if round_model != null else {}, "remaining": _deck_remaining, "acting": _acting}


static func restore(data: Variant) -> DuelSession:
	if not data is Dictionary or data.get("version") != 1 or not data.get("setup") is Dictionary or not data.get("commands") is Array or not data.get("state_hash") is String: return null
	if data.commands.size() > 10000: return null
	var setup: Dictionary = data.setup.duplicate(true)
	if not _exact_integer(setup.get("seed")): return null
	setup.seed = int(setup.seed)
	if setup.has("rules"):
		if not setup.rules is Dictionary: return null
		for key: Variant in setup.rules:
			if not _exact_integer(setup.rules[key]): return null
			setup.rules[key] = int(setup.rules[key])
	var model := DuelSession.new()
	if not model.configure(setup): return null
	for command: Variant in data.commands:
		if not command is Dictionary or not command.get("id") is String or not command.get("action") is String or not command.get("data") is Dictionary: return null
		var payload: Dictionary = command.data.duplicate(true)
		for key: String in ["amount", "index", "signal"]:
			if payload.has(key):
				if not _exact_integer(payload[key]): return null
				payload[key] = int(payload[key])
		if not model.apply(command.id, command.action, payload, model.revision): return null
	return model if model.snapshot().state_hash == data.state_hash else null


static func _exact_integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value)) and absf(float(value)) <= 2147483647.0
