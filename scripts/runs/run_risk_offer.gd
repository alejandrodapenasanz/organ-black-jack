class_name RunRiskOffer
extends RefCounted

signal decision_confirmed

enum Status { UNEVALUATED, MISSED, PENDING, ACCEPTED, REJECTED }
var hand_id: int = 0
var status: Status = Status.UNEVALUATED
var draws: int = 0
var random: RandomNumberGenerator = RandomNumberGenerator.new()

func _init() -> void:
	random.randomize()

func begin_hand(round_id: int) -> void:
	if round_id > hand_id:
		hand_id = round_id
		status = Status.UNEVALUATED

func consider(engine: BlackjackEngine) -> bool:
	if engine.economy == null or hand_id != engine.round_number or status != Status.UNEVALUATED \
			or engine.state != BlackjackEngine.State.PLAYER_TURN:
		return false
	var total := engine.player_hand.total()
	if total < 15 or total > 19 or engine.player_hand.is_blackjack():
		return false
	draws += 1
	status = Status.PENDING if random.randf() < engine.economy.config.risk_probability else Status.MISSED
	decision_confirmed.emit()
	return true

func decide(engine: BlackjackEngine, accepted: bool) -> bool:
	if status != Status.PENDING or hand_id != engine.round_number or engine.economy == null \
			or engine.state != BlackjackEngine.State.PLAYER_TURN:
		return false
	status = Status.ACCEPTED if accepted else Status.REJECTED
	if accepted:
		# One synchronous transaction. No await/checkpoint permits a save or
		# ability activation between accepting and consuming the required card.
		engine.economy.win_multiplier = 2
		var drawn := engine.hit()
		decision_confirmed.emit()
		return drawn
	decision_confirmed.emit()
	return true
