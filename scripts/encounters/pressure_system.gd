class_name PressureSystem
extends RefCounted

signal changed(before: int, after: int, reason: StringName)
signal threshold_crossed(threshold: int)

var profile: PressureProfile
var value: int = 0
var last_command: int = 0
var last_event: int = 0
var fired: Array[int] = []
var streak: int = 0
var last_hand: int = 0
var last_delta: int = 0
var last_requested: int = 0
var hand_before: int = 0

func _init(settings: PressureProfile) -> void:
	assert(settings != null and settings.validation_errors().is_empty())
	profile = settings.duplicate(true) as PressureProfile
	value = profile.initial

func adjust(delta: int, token: int) -> bool:
	if not profile.enabled or token <= last_command or token > 1000000000 or delta == 0 or absi(delta)>1000000: return false
	var next := clampi(value+delta,profile.minimum,profile.maximum)
	if next == value: return false
	last_command = token
	_change(next,&"adjust")
	return true

func consume(amount: int, token: int) -> bool:
	if not profile.enabled or token <= last_command or token>1000000000 or amount<=0 or amount>value-profile.minimum: return false
	last_command = token
	_change(value-amount,&"consume")
	return true

func receive(event: EncounterEvent) -> void:
	if not profile.enabled or event.sequence <= last_event: return
	last_event = event.sequence
	if event.kind==EncounterEvent.Kind.HAND_RESOLVED:
		settle(event.hand_id,int(event.facts().get("outcome",0)))

func settle(hand_id: int, outcome: int) -> bool:
	if not profile.enabled or hand_id<=last_hand or outcome not in [1,2,3,4]: return false
	last_hand=hand_id
	var delta:int=0
	match outcome:
		BlackjackEngine.Outcome.PLAYER_WIN,BlackjackEngine.Outcome.BLACKJACK:
			streak+=1
			delta=20 if outcome==BlackjackEngine.Outcome.BLACKJACK else 10
			if streak==2: delta+=5
			elif streak>=3: delta+=10
		BlackjackEngine.Outcome.DEALER_WIN:
			streak=0
			delta=-10
		BlackjackEngine.Outcome.PUSH: pass
	hand_before=value
	last_requested=delta
	last_delta=clampi(value+delta,0,100)-value
	_change(value+last_delta,&"hand_resolved",true)
	return true

func _change(next: int, reason: StringName, notify_zero: bool = false) -> void:
	if next == value and not notify_zero: return
	var before := value
	value = next
	var crossed: Array[int] = []
	for threshold: int in profile.thresholds:
		if before < threshold and value >= threshold and threshold not in fired:
			fired.append(threshold)
			crossed.append(threshold)
	changed.emit(before,value,reason)
	# Latch before callbacks: a listener cannot cross the same threshold twice.
	for threshold: int in crossed: threshold_crossed.emit(threshold)

func snapshot() -> Dictionary:
	return {"value":value,"last_command":last_command,"last_event":last_event,"fired":Array(fired),
		"streak":streak,"last_hand":last_hand,"last_delta":last_delta,"last_requested":last_requested,"hand_before":hand_before}

func restore(data: Variant, sequence: int, round_id: int = 0) -> bool:
	if not data is Dictionary or not SaveCodec._integer(data.get("value"),profile.minimum,profile.maximum) \
			or not SaveCodec._integer(data.get("last_command"),0,1000000000) \
			or not SaveCodec._integer(data.get("last_event"),0,sequence) \
			or not data.get("fired") is Array or data.fired.size()>profile.thresholds.size(): return false
	var restored: Array[int] = []
	for threshold: Variant in data.fired:
		if not SaveCodec._integer(threshold,profile.minimum,profile.maximum) or int(threshold) not in profile.thresholds or int(threshold) in restored: return false
		restored.append(int(threshold))
	if not profile.enabled and (int(data.value)!=profile.initial or int(data.last_command)!=0 or not restored.is_empty()): return false
	for threshold:int in profile.thresholds:
		if threshold>profile.initial and threshold<=int(data.value) and threshold not in restored: return false
	if data.has("streak"):
		if not SaveCodec._integer(data.streak,0,round_id) or not SaveCodec._integer(data.get("last_hand"),0,round_id) \
				or not SaveCodec._integer(data.get("last_delta"),-10,30) or not SaveCodec._integer(data.get("last_requested"),-10,30) \
				or not SaveCodec._integer(data.get("hand_before"),0,100) or int(data.streak)>int(data.last_hand): return false
		streak=int(data.streak)
		last_hand=int(data.last_hand)
		last_delta=int(data.last_delta)
		last_requested=int(data.last_requested)
		hand_before=int(data.hand_before)
		if last_delta!=clampi(hand_before+last_requested,0,100)-hand_before: return false
	else:
		# v5 had no complete streak history; start the new rule at migration.
		streak=0
		last_hand=round_id
	value = int(data.value)
	last_command = int(data.last_command)
	last_event = int(data.last_event)
	fired = restored
	return true
