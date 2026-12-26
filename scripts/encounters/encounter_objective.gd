class_name EncounterObjective
extends Resource

@export var objective_id: StringName
@export var display_name: String
var initial_reserve: int = 0
var resolved_hands: int = 0
var _last_hand: int = 0
var _finished: bool = false

func configuration() -> Dictionary:
	return {"id":String(objective_id),"name":display_name}

func configuration_errors() -> PackedStringArray:
	return PackedStringArray() if objective_id!=&"" and not display_name.is_empty() else PackedStringArray(["Objetivo sin identidad o nombre."])

func definition_errors(_definition:EncounterDefinition) -> PackedStringArray: return PackedStringArray()
func context_errors(_profile:PlayerProfile) -> PackedStringArray: return PackedStringArray()
func refresh(_view:Dictionary,_facts:Array[String]) -> void: pass
func offer_allowed(_id:StringName) -> bool: return true
func settle_confirmed(_profile:PlayerProfile,_apply:Callable) -> bool: return true
func validate_runtime(_offers:EncounterOfferSet,_profile:PlayerProfile) -> String: return ""
func decisive_organ(_offer_id:StringName) -> StringName: return &""
func hand_cancelled(_id:int) -> void: pass
func economic_errors(_settings:RunCasinoConfig,_available:int,_reserve:int) -> PackedStringArray: return PackedStringArray()

func entry_errors(definition:EncounterDefinition,profile:PlayerProfile,settings:RunCasinoConfig,available:int,reserve:int,_advancing:bool=false) -> PackedStringArray:
	var errors:=context_errors(profile)
	errors.append_array(economic_errors(settings,available,reserve))
	return errors

func accepts_modifier(_target:StringName) -> bool:
	return false

func wager_constraint(_view:Dictionary) -> Dictionary:
	return {}

static func funded_amount(amount:int,view:Dictionary) -> bool:
	return amount>0 and amount<=int(view.player_available) and amount<=int(view.reserve) \
		and (amount==int(view.reserve) if bool(view.get("residual",false)) else (amount>=int(view.minimum) and amount<=int(view.maximum) and amount%int(view.increment)==0))

func allows_wager(amount:int,view:Dictionary,check_organ:bool=true) -> bool:
	var terms:=wager_constraint(view)
	if terms.is_empty(): return true
	return (amount>=int(terms.amount) if terms.allow_raise else amount==int(terms.amount)) \
		and (not check_organ or terms.organ=="" or terms.organ==view.get("selected_organ",""))

func action_cost(_action:StringName,_view:Dictionary) -> Dictionary:
	return {}

func complete_action(_action:StringName,_receipt:Dictionary) -> bool:
	return false

func has_continuation(_view:Dictionary) -> bool:
	return false

func apply_modifier(_target:StringName,_amount:int,_token:int) -> bool:
	return false

func restore_progress(data:Dictionary,round_id:int) -> bool:
	if data.get("id")!=String(objective_id) or not SaveCodec._integer(data.get("initial_reserve"),1,RunSaveCodec.LIMIT) \
		or not SaveCodec._integer(data.get("resolved_hands"),0,round_id) or not SaveCodec._integer(data.get("last_hand"),0,round_id) \
		or not data.get("finished") is bool: return false
	if int(data.resolved_hands)>int(data.last_hand) or (int(data.resolved_hands)==0)!=(int(data.last_hand)==0): return false
	initial_reserve=int(data.initial_reserve)
	resolved_hands=int(data.resolved_hands)
	_last_hand=int(data.last_hand)
	_finished=data.finished
	return true

func initialize(reserve: int) -> void:
	initial_reserve = reserve
	resolved_hands = 0
	_last_hand = 0
	_finished = false

func receive(event: EncounterEvent) -> void:
	if _finished or event.kind != EncounterEvent.Kind.HAND_RESOLVED or event.hand_id <= _last_hand: return
	_last_hand = event.hand_id
	resolved_hands += 1

func evaluate(_public_state: Dictionary) -> EncounterEvent.Result:
	return EncounterEvent.Result.NONE

func insolvency(view:Dictionary, legitimate_action:bool) -> EncounterEvent.Result:
	# Objectives may override this policy; insolvency is not itself victory.
	if not bool(view.get("funded",true)) and not legitimate_action: return EncounterEvent.Result.DEFEAT
	return EncounterEvent.Result.NONE

func progress(_public_state: Dictionary) -> Dictionary:
	return {"id": String(objective_id), "title": display_name}

func finish() -> bool:
	if _finished: return false
	_finished = true
	return true

func snapshot() -> Dictionary:
	return {"id": String(objective_id), "initial_reserve": initial_reserve,
		"resolved_hands": resolved_hands, "last_hand": _last_hand, "finished": _finished}
