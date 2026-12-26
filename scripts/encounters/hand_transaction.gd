class_name HandTransaction
extends RefCounted

# Records facts; it is not another account and never applies a payment.
# Cancellation is a contract for future approved policies, not a player action.
enum Stage { NONE, ACTIVE, LOGICAL_CONFIRMED, ECONOMIC_APPLIED, CANCELLED }
var hand_id: int = 0
var stage: Stage = Stage.NONE
var outcome: int = 0

func begin(id: int) -> bool:
	if id <= hand_id or stage in [Stage.ACTIVE, Stage.LOGICAL_CONFIRMED]: return false
	hand_id = id
	stage = Stage.ACTIVE
	outcome = 0
	return true

func confirm(id: int, result: int) -> bool:
	if id != hand_id or stage != Stage.ACTIVE or result < 1 or result > 4: return false
	outcome = result
	stage = Stage.LOGICAL_CONFIRMED
	return true

func applied(receipt: Dictionary) -> bool:
	if stage != Stage.LOGICAL_CONFIRMED or receipt.get("hand_id") != hand_id \
			or receipt.get("outcome") != outcome: return false
	stage = Stage.ECONOMIC_APPLIED
	return true

func cancel(id: int) -> bool:
	if id != hand_id or stage != Stage.ACTIVE: return false
	stage = Stage.CANCELLED
	return true

func snapshot() -> Dictionary:
	return {"hand_id": hand_id, "stage": int(stage), "outcome": outcome}
