class_name EncounterOffer
extends RefCounted

signal confirmed(kind: EncounterEvent.Kind, facts: Dictionary)
enum Status { NONE, PRESENTED, ACCEPTED, IN_HAND, RESOLVED, REJECTED, CANCELLED }
var definition: EncounterOfferDefinition
var profile: PlayerProfile
var engine: BlackjackEngine
var status: Status=Status.NONE
var available: int:
	get:
		if definition!=null and definition.currency==EncounterOfferDefinition.Currency.CREDITS:
			return profile.credits if profile!=null else 0
		return _tokens
	set(value): _tokens=value
var reserved: int=0
var hand_id: int=0
var outcome: int=0
var presented_hand: int=0
var acceptances: int=0
var rejections: int=0
var wins: int=0
var losses: int=0
var pushes: int=0
var refunds: int=0
var direct: int=0
var objective_resolved: bool=false
var pending_effects: bool=false
var _tokens: int=0
var _busy: bool=false
var legacy_closed: bool=false
var family_gate:Callable

func _init(settings: EncounterOfferDefinition=null) -> void:
	definition=settings.duplicate(true) as EncounterOfferDefinition if settings!=null else null
	_tokens=definition.initial_tokens if definition!=null and definition.currency==EncounterOfferDefinition.Currency.DEVELOPMENT_TOKENS else 0

func eligible(phase: StringName, pressure: int, view: Dictionary={}, facts: Array[String]=[]) -> bool:
	if definition==null or phase!=definition.phase_id or pressure<definition.required_pressure: return false
	if family_gate.is_valid() and not bool(family_gate.call(definition.offer_id)): return false
	if available < (0 if status in [Status.ACCEPTED,Status.IN_HAND] else definition.stake): return false
	if not definition.validity.evaluate(view,facts): return false
	if definition.decisive and engine!=null and engine.state in [BlackjackEngine.State.BETTING,BlackjackEngine.State.GAME_OVER] \
		and engine.economy.normalize_bet(engine.selected_bet,engine.balance)<=0: return false
	if status==Status.PRESENTED and definition.expiry_hands>0 and int(view.get("round",presented_hand))>=presented_hand+definition.expiry_hands: return false
	if definition.wager_units>0:
		if engine==null or engine.economy==null or not engine.economy.valid_bet(definition.wager_units,engine.balance): return false
	return true

func can_present(phase:StringName, pressure:int, view:Dictionary={}, facts:Array[String]=[]) -> bool:
	if legacy_closed: return false
	if definition==null or status in [Status.PRESENTED,Status.ACCEPTED,Status.IN_HAND] or pending_effects: return false
	if not definition.repeatable and (acceptances>0 or rejections>0): return false
	return definition.condition.evaluate(view,facts) and eligible(phase,pressure,view,facts)

func present(phase: StringName, pressure: int, view: Dictionary={}, facts: Array[String]=[]) -> bool:
	if _busy or not can_present(phase,pressure,view,facts): return false
	status=Status.PRESENTED
	presented_hand=int(view.get("round",0))
	hand_id=0
	outcome=0
	objective_resolved=false
	_emit(EncounterEvent.Kind.OFFER_CREATED)
	return true

func decide(accept: bool, phase: StringName, pressure: int, view: Dictionary={}, facts: Array[String]=[], apply: Callable=Callable()) -> bool:
	if _busy or status!=Status.PRESENTED or (not accept and not definition.optional): return false
	if not eligible(phase,pressure,view,facts): return cancel()
	var commands:Array[EncounterEffect]=definition.accept_effects if accept else definition.reject_effects
	_busy=true
	if not commands.is_empty() and (not apply.is_valid() or not bool(apply.call(commands))):
		_busy=false
		return false
	if accept:
		status=Status.ACCEPTED
		acceptances+=1
		_transfer(-definition.stake)
		reserved=definition.stake
		if definition.wager_units>0: engine.selected_bet=definition.wager_units
		if not definition.decisive:
			status=Status.RESOLVED
			direct+=1
			outcome=BlackjackEngine.Outcome.PLAYER_WIN
			objective_resolved=true
			reserved=0
			_transfer(definition.win_bonus)
	else:
		status=Status.REJECTED
		rejections+=1
	_emit(EncounterEvent.Kind.OFFER_ACCEPTED if accept else EncounterEvent.Kind.OFFER_REJECTED)
	_busy=false
	return true

func bind_hand(id: int) -> bool:
	if _busy or status!=Status.ACCEPTED or id<=0 or hand_id!=0: return false
	hand_id=id
	status=Status.IN_HAND
	return true

func cancel() -> bool:
	if _busy or status not in [Status.PRESENTED,Status.ACCEPTED]: return false
	if status==Status.ACCEPTED: refunds+=1
	status=Status.CANCELLED
	_transfer(reserved)
	reserved=0
	_emit(EncounterEvent.Kind.OFFER_CANCELLED)
	return true

func resolve(id: int, result: int) -> bool:
	if _busy or status!=Status.IN_HAND or hand_id!=id or result not in [1,2,3,4]: return false
	outcome=result
	status=Status.RESOLVED
	objective_resolved=result!=BlackjackEngine.Outcome.PUSH or definition.push_resolves_objective
	if result in [BlackjackEngine.Outcome.PLAYER_WIN,BlackjackEngine.Outcome.BLACKJACK]:
		wins+=1
		_transfer(reserved+definition.win_bonus)
	elif result==BlackjackEngine.Outcome.PUSH:
		pushes+=1
		_transfer(reserved)
	else: losses+=1
	reserved=0
	pending_effects=not consequences().is_empty()
	_emit(EncounterEvent.Kind.OFFER_RESOLVED)
	return true

func cancel_unresolved(id:int) -> bool:
	if _busy or status!=Status.IN_HAND or hand_id!=id: return false
	refunds+=1;status=Status.CANCELLED;hand_id=0;outcome=0
	_transfer(reserved);reserved=0;pending_effects=false;objective_resolved=false
	_emit(EncounterEvent.Kind.OFFER_CANCELLED)
	return true

func consequences() -> Array[EncounterEffect]:
	if definition==null: return []
	match outcome:
		BlackjackEngine.Outcome.PLAYER_WIN,BlackjackEngine.Outcome.BLACKJACK: return definition.win_effects
		BlackjackEngine.Outcome.DEALER_WIN: return definition.loss_effects
		BlackjackEngine.Outcome.PUSH: return definition.push_effects
	return []

func _transfer(amount:int) -> void:
	if definition==null or amount==0: return
	if definition.currency==EncounterOfferDefinition.Currency.CREDITS:
		assert(profile!=null and profile.credits+amount>=0)
		profile.credits+=amount
	elif definition.currency==EncounterOfferDefinition.Currency.DEVELOPMENT_TOKENS: _tokens+=amount

func _emit(kind: EncounterEvent.Kind) -> void:
	confirmed.emit(kind,{"offer":String(definition.offer_id),"hand":hand_id,"outcome":outcome,"available":available,"reserved":reserved})

func snapshot() -> Dictionary:
	var data:Dictionary={"status":int(status),"available":available,"reserved":reserved,"hand":hand_id,"outcome":outcome}
	for key:String in ["presented_hand","acceptances","rejections","wins","losses","pushes","refunds","direct","objective_resolved","pending_effects","legacy_closed"]: data[key]=get(key)
	return data

func restore(data: Variant, round_id: int) -> bool:
	if not data is Dictionary or not SaveCodec._integer(data.get("status"),0,Status.CANCELLED) \
		or not SaveCodec._integer(data.get("available"),0,1000000000) or not SaveCodec._integer(data.get("reserved"),0,1000000000) \
		or not SaveCodec._integer(data.get("hand"),0,round_id) or not SaveCodec._integer(data.get("outcome"),0,4): return false
	var next_status:int=int(data.status)
	if not data.get("legacy_closed",false) is bool: return false
	legacy_closed=bool(data.get("legacy_closed",not data.has("acceptances") and next_status==Status.CANCELLED))
	if legacy_closed and next_status!=Status.CANCELLED: return false
	var result:int=int(data.outcome)
	var legacy_accept:int=1 if next_status in [Status.ACCEPTED,Status.IN_HAND,Status.RESOLVED] else 0
	var defaults:Dictionary={"presented_hand":0,"acceptances":legacy_accept,"rejections":1 if next_status==Status.REJECTED else 0,
		"wins":1 if next_status==Status.RESOLVED and result in [1,4] else 0,
		"losses":1 if next_status==Status.RESOLVED and result==2 else 0,
		"pushes":1 if next_status==Status.RESOLVED and result==3 else 0,"refunds":0,"direct":0}
	for key:String in defaults:
		if not SaveCodec._integer(data.get(key,defaults[key]),0,round_id if key=="presented_hand" else 1000000000): return false
		set(key,int(data.get(key,defaults[key])))
	if definition==null and (next_status!=Status.NONE or acceptances+rejections+wins+losses+pushes+refunds+direct!=0): return false
	if definition!=null and not definition.repeatable and acceptances>1: return false
	var escrow:int=definition.stake if next_status in [Status.ACCEPTED,Status.IN_HAND] and definition!=null else 0
	var pending:int=1 if next_status in [Status.ACCEPTED,Status.IN_HAND] else 0
	if acceptances!=wins+losses+pushes+refunds+pending+direct: return false
	if (next_status==Status.RESOLVED)!=(result!=0): return false
	if (next_status in [Status.IN_HAND,Status.RESOLVED] and (definition==null or definition.decisive))!=(int(data.hand)>0): return false
	if definition!=null and ((definition.decisive and direct>0) or (not definition.decisive and wins+losses+pushes+pending>0)): return false
	var expected:int=0
	if definition!=null:
		if definition.currency==EncounterOfferDefinition.Currency.CREDITS:
			if profile==null: return false
			expected=profile.credits
		elif definition.currency==EncounterOfferDefinition.Currency.DEVELOPMENT_TOKENS:
			expected=definition.initial_tokens-(losses+pending)*definition.stake+wins*definition.win_bonus+direct*(definition.win_bonus-definition.stake)
	if int(data.available)!=expected or int(data.reserved)!=escrow: return false
	var resolved:bool=next_status==Status.RESOLVED and (result!=3 or (definition!=null and definition.push_resolves_objective))
	if not data.get("objective_resolved",resolved) is bool or bool(data.get("objective_resolved",resolved))!=resolved \
		or not data.get("pending_effects",false) is bool: return false
	status=next_status as Status
	_tokens=expected if definition!=null and definition.currency==EncounterOfferDefinition.Currency.DEVELOPMENT_TOKENS else 0
	reserved=escrow
	hand_id=int(data.hand)
	outcome=result
	objective_resolved=resolved
	pending_effects=data.get("pending_effects",false)
	if pending_effects and (status!=Status.RESOLVED or consequences().is_empty()): return false
	return true
