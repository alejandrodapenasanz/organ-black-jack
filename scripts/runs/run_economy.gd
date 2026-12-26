class_name RunEconomy
extends RefCounted

# All amounts are integer half-chips. The engine owns player funds; this
# account owns only the rival's funds and the last immutable settlement.
const SCALE: int = 2
var config: RunCasinoConfig
var reserve: int = 0
var win_multiplier: int = 1
var dealer_index: int = 0
var receipt: Dictionary = {}
var family_payments:Array[Dictionary]=[]
var cancellations:Array[Dictionary]=[]

func cancellation(hand_id:int) -> Dictionary:
	for row:Dictionary in cancellations:
		if int(row.hand)==hand_id: return row.duplicate()
	return {}

func cancel(hand_id:int,wager:int) -> bool:
	if wager<=0 or hand_id<=int(receipt.get("hand_id",0)) or not cancellation(hand_id).is_empty(): return false
	cancellations.append({"hand":hand_id,"wager":wager,"reserve":reserve,"dealer":dealer_index})
	return true

func last_settled_before(hand_id:int) -> int:
	var candidate:=hand_id
	while candidate>0 and not cancellation(candidate).is_empty(): candidate-=1
	return candidate

func payment(token:String) -> Dictionary:
	for entry:Dictionary in family_payments:
		if entry.token==token: return entry.duplicate(true)
	return {}

func spent_units() -> int:
	var total:=0
	for entry:Dictionary in family_payments:
		if entry.currency=="chips": total+=int(entry.amount)
	return total

func record_payment(token:String,currency:String,amount:int,available:int,hand_id:int) -> Dictionary:
	if not payment(token).is_empty() or currency not in ["chips","credits"] or amount<=0 or amount>available: return {}
	var entry:={"token":token,"currency":currency,"amount":amount,"before":available,"after":available-amount,"hand":hand_id,"dealer":dealer_index}
	family_payments.append(entry)
	return entry.duplicate(true)

func _init(settings: RunCasinoConfig = null, initial_reserve: int = 0) -> void:
	config = settings
	reserve = initial_reserve

func minimum() -> int:
	return mini(reserve, config.minimum_bet * SCALE)

func maximum(available: int) -> int:
	if reserve < config.minimum_bet * SCALE:
		return reserve if available >= reserve else 0
	var limit := mini(mini(reserve, available), config.maximum_bet * SCALE)
	return limit - limit % increment()

func increment() -> int:
	return config.bet_step * SCALE

func residual() -> bool:
	return reserve > 0 and reserve < config.minimum_bet * SCALE

func valid_bet(amount: int, available: int) -> bool:
	if reserve <= 0 or amount <= 0 or amount > available or amount > reserve:
		return false
	if residual():
		return amount == reserve
	return amount >= minimum() and amount <= config.maximum_bet * SCALE and amount % increment() == 0

func maximum_profit(wager: int, ordinary_multiplier: int = 1) -> int:
	# D-070: liability is the approved legal payout, including its reserve cap.
	# Round up only the bound; actual natural settlement stays exact as before.
	if wager <= 0 or ordinary_multiplier not in [1, 2]: return 0
	return mini(reserve, maxi(wager * ordinary_multiplier, (wager * 3 + 1) / 2))

func covers_hand(wager: int, available: int, ordinary_multiplier: int) -> bool:
	return valid_bet(wager, available) and ordinary_multiplier in [1, 2] \
		and maximum_profit(wager, ordinary_multiplier) > 0 \
		and maximum_profit(wager, ordinary_multiplier) <= reserve

func normalize_bet(previous: int, available: int) -> int:
	if reserve <= 0 or available < minimum():
		return 0
	if residual():
		return reserve
	return clampi(previous - previous % increment(), minimum(), maximum(available))

func expected_return(result: BlackjackEngine.Outcome, wager: int, bank: int, multiplier: int) -> int:
	match result:
		BlackjackEngine.Outcome.PLAYER_WIN:
			return wager + mini(wager * multiplier, bank)
		BlackjackEngine.Outcome.BLACKJACK:
			# Odd internal wagers occur only for residual all-in rivals. Cap
			# first: their entire reserve is payable without fractional units.
			if wager * 3 >= bank * 2:
				return wager + bank
			assert(wager % SCALE == 0, "Non-residual natural wager must be whole chips.")
			return wager + wager * 3 / 2
		BlackjackEngine.Outcome.PUSH:
			return wager
	return 0

func settle(hand_id: int, result: BlackjackEngine.Outcome, wager: int) -> Dictionary:
	if not cancellation(hand_id).is_empty(): return {}
	if not receipt.is_empty() and hand_id == int(receipt.hand_id):
		return receipt.duplicate()
	if hand_id <= int(receipt.get("hand_id", 0)) or result == BlackjackEngine.Outcome.NONE \
			or wager <= 0 or wager > reserve:
		return {}
	var before := reserve
	var returned := expected_return(result, wager, reserve, win_multiplier)
	reserve += wager - returned
	receipt = {"hand_id": hand_id, "outcome": int(result), "wager": wager,
		"reserve_before": before, "reserve_after": reserve, "returned": returned,
		"multiplier": win_multiplier, "dealer_index": dealer_index,
		"capped": is_capped(result, wager, before, win_multiplier)}
	return receipt.duplicate()

static func is_capped(result: BlackjackEngine.Outcome, wager: int, bank: int, multiplier: int) -> bool:
	return wager * 3 > bank * 2 if result == BlackjackEngine.Outcome.BLACKJACK else \
		(result == BlackjackEngine.Outcome.PLAYER_WIN and wager * multiplier > bank)

func extraction_credits(final_units: int, initial_units: int) -> int:
	return maxi(0, final_units - initial_units) * config.credit_numerator / (SCALE * config.chip_denominator)

static func format_chips(units: int) -> String:
	var sign_text := "−" if units < 0 else ""
	var absolute := absi(units)
	return sign_text + str(absolute / SCALE) + (",5" if absolute % SCALE else "")
