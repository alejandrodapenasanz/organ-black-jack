class_name OrganWagerSystem
extends RefCounted

signal commitment_confirmed
signal settlement_confirmed

enum Result { NONE, NO_ORGAN, WIN_COOLDOWN, LOST, PUSH_AVAILABLE, PUSH_LOST, CANCELLED_RETURNED }

var inventory: OrganInventory
var equipment: OrganEquipment
var encounter: EncounterContext
var push_keep_probability: float = 0.5:
	set(value):
		push_keep_probability = clampf(value, 0.0, 1.0)
var selected_id: StringName = &""
var committed: OrganInstance
var last_organ: OrganInstance
var last_result: Result = Result.NONE
var hand_id: int = 0
var hand_open: bool = false
var push_draws: int = 0
var decisive_id:StringName # Derived from an accepted family offer, not player input.
var decisive_policy:Dictionary={} # Frozen origin, never a second organ instance.
var _random: RandomNumberGenerator


func _init(owned: OrganInventory, context: EncounterContext, random: RandomNumberGenerator = null,
		equipped: OrganEquipment = null) -> void:
	inventory = owned
	equipment = equipped
	encounter = context
	_random = random
	if _random == null:
		_random = RandomNumberGenerator.new()
		_random.randomize()


func select(ids: Array[StringName]) -> bool:
	if hand_open or ids.size() > 1:
		return false
	if ids.is_empty():
		selected_id = &""
		return true
	var unit := inventory.find(ids[0])
	if not _available_for_wager(unit):
		return false
	selected_id = ids[0]
	return true


func can_begin(next_hand_id: int) -> bool:
	if hand_open or next_hand_id <= hand_id:
		return false
	if selected_id == &"":
		return true
	var unit := inventory.find(selected_id)
	return _available_for_wager(unit)


func begin_hand(next_hand_id: int) -> bool:
	if not can_begin(next_hand_id):
		return false
	hand_id = next_hand_id
	hand_open = true
	committed = inventory.find(selected_id)
	selected_id = &""
	last_organ = null
	last_result = Result.NONE
	decisive_policy.clear()
	if committed!=null and committed.instance_id==decisive_id:
		decisive_policy={"id":String(committed.instance_id),"hand":hand_id,"cooldown":committed.cooldown_encounter_id}
	if committed != null:
		inventory.change_state(committed.instance_id, OrganInstance.State.COMMITTED)
		commitment_confirmed.emit()
	return true


func can_commit_during_turn(engine: BlackjackEngine, instance_id: StringName, busy: bool) -> bool:
	if busy or engine.state != BlackjackEngine.State.PLAYER_TURN \
		or not hand_open or hand_id != engine.round_number or committed != null:
		return false
	var unit := inventory.find(instance_id)
	return _available_for_wager(unit)


func commit_during_turn(engine: BlackjackEngine, instance_id: StringName, busy: bool) -> bool:
	if not can_commit_during_turn(engine, instance_id, busy):
		return false
	# After the deal this is an irreversible wager, not a removable selection.
	committed = inventory.find(instance_id)
	inventory.change_state(committed.instance_id, OrganInstance.State.COMMITTED)
	commitment_confirmed.emit()
	return true


func settle(resolved_hand_id: int, outcome: BlackjackEngine.Outcome) -> Result:
	# A hand token gates every side effect, including the independent PUSH draw.
	if resolved_hand_id != hand_id or not hand_open or outcome == BlackjackEngine.Outcome.NONE:
		return last_result if resolved_hand_id == hand_id else Result.NONE
	hand_open = false
	last_organ = committed
	committed = null
	if last_organ == null:
		last_result = Result.NO_ORGAN
		settlement_confirmed.emit()
		return last_result
	match outcome:
		BlackjackEngine.Outcome.PLAYER_WIN, BlackjackEngine.Outcome.BLACKJACK:
			inventory.change_state(last_organ.instance_id, OrganInstance.State.COOLDOWN, encounter.current_id)
			last_result = Result.WIN_COOLDOWN
		BlackjackEngine.Outcome.DEALER_WIN:
			inventory.lose(last_organ.instance_id)
			last_result = Result.LOST
		BlackjackEngine.Outcome.PUSH:
			if not decisive_policy.is_empty():
				var previous_cooldown:=int(decisive_policy.cooldown)
				inventory.change_state(last_organ.instance_id,OrganInstance.State.COOLDOWN if previous_cooldown>=0 else OrganInstance.State.AVAILABLE,previous_cooldown)
				last_result=Result.PUSH_AVAILABLE
				settlement_confirmed.emit()
				return last_result
			push_draws += 1
			var draw := _random.randf()
			if push_keep_probability >= 1.0 or draw < push_keep_probability:
				inventory.change_state(last_organ.instance_id, OrganInstance.State.AVAILABLE)
				last_result = Result.PUSH_AVAILABLE
			else:
				inventory.lose(last_organ.instance_id)
				last_result = Result.PUSH_LOST
	settlement_confirmed.emit()
	return last_result


func advance_encounter() -> bool:
	if hand_open:
		return false
	encounter.advance()
	for unit: OrganInstance in inventory.units():
		if unit.state == OrganInstance.State.COOLDOWN and unit.cooldown_encounter_id != encounter.current_id:
			inventory.change_state(unit.instance_id, OrganInstance.State.AVAILABLE)
	return true

func cancel_unresolved(id:int) -> bool:
	if not hand_open or id!=hand_id: return false
	hand_open=false
	last_organ=committed;committed=null;selected_id=&""
	last_result=Result.NO_ORGAN
	if last_organ!=null:
		var prior:=int(decisive_policy.get("cooldown",-1))
		inventory.change_state(last_organ.instance_id,OrganInstance.State.COOLDOWN if prior>=0 else OrganInstance.State.AVAILABLE,prior)
		last_result=Result.CANCELLED_RETURNED
	return true


func _available_for_wager(unit: OrganInstance) -> bool:
	return unit != null and not unit.definition.is_basic \
		and (unit.state == OrganInstance.State.AVAILABLE or (unit.instance_id==decisive_id and unit.state==OrganInstance.State.COOLDOWN)) \
		and (equipment == null or equipment.slot_of(unit.instance_id)!=&"")
