class_name OrganAbilitySystem
extends RefCounted

var used_hand_id: int = -1
var revealed_card: PlayingCard


func can_activate(engine: BlackjackEngine, wager: OrganWagerSystem, busy: bool) -> bool:
	return not busy and engine.state == BlackjackEngine.State.PLAYER_TURN \
		and wager.hand_open and wager.hand_id == engine.round_number \
		and wager.committed != null \
		and int(wager.decisive_policy.get("cooldown",-1))<0 \
		and wager.committed.definition.ability_id == &"peek_next_card" \
		and used_hand_id != wager.hand_id and engine.peek_next_card() != null


func activate(engine: BlackjackEngine, wager: OrganWagerSystem, busy: bool) -> PlayingCard:
	if not can_activate(engine, wager, busy):
		return null
	revealed_card = engine.peek_next_card()
	used_hand_id = wager.hand_id
	return revealed_card


func clear_reveal() -> void:
	# The old card must never be presented as the next card after a hit or stand.
	revealed_card = null
