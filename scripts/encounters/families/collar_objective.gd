class_name CollarObjective
extends EncounterObjective

enum ClockMode { READY, RUNNING, SUDDEN_DEATH, ENDED }
# Required declarative values; the approved fixture supplies 60000/5000/2000.
@export var duration_ms:int=0
@export var decision_limit_ms:int=0
@export var between_hands_ms:int=0
@export var sudden_wager_units:int=0
@export var automatic_bet_policy:StringName
@export var initial_balance_policy:StringName
var mode:ClockMode=ClockMode.READY
var remaining_ms:int=0
var decision_ms:int=0
var wait_ms:int=-1
var decision_key:String=""
var decision_fired:bool=false
var paused:bool=false
var first_hand:int=0
var sudden_hand:int=0
var final_result:EncounterEvent.Result=EncounterEvent.Result.NONE
var abandoned:bool=false

func _init() -> void:
	objective_id=&"collar";display_name="EL COLLAR"

func configuration() -> Dictionary:
	var data:=super.configuration()
	for key:String in ["duration_ms","decision_limit_ms","between_hands_ms","sudden_wager_units"]: data[key]=get(key)
	data.automatic_bet_policy=String(automatic_bet_policy);data.initial_balance_policy=String(initial_balance_policy)
	return data

func configuration_errors() -> PackedStringArray:
	var errors:=super.configuration_errors()
	if duration_ms!=60000 or decision_limit_ms!=5000 or between_hands_ms!=2000: errors.append("Collar requiere los tiempos aprobados 60000/5000/2000 ms.")
	if sudden_wager_units<=0 or sudden_wager_units>RunSaveCodec.LIMIT: errors.append("Apuesta de muerte súbita obligatoria.")
	if automatic_bet_policy!=&"previous_or_minimum" or initial_balance_policy!=&"match_player_run_balance": errors.append("Políticas de apuesta/saldo Collar deben ser explícitas.")
	return errors

func economic_errors(settings:RunCasinoConfig,available:int,reserve:int) -> PackedStringArray:
	var account:=RunEconomy.new(settings,reserve)
	return PackedStringArray() if sudden_wager_units>settings.minimum_bet*2 and account.valid_bet(sudden_wager_units,available) else PackedStringArray(["Muerte súbita debe superar el mínimo y ser financiable al entrar."])

func initialize(reserve:int) -> void:
	super.initialize(reserve)
	mode=ClockMode.READY;remaining_ms=duration_ms;decision_ms=0;wait_ms=-1;decision_key="";decision_fired=false
	paused=false;first_hand=0;sudden_hand=0;final_result=EncounterEvent.Result.NONE;abandoned=false

func receive(event:EncounterEvent) -> void:
	if _finished: return
	super.receive(event)
	if event.kind==EncounterEvent.Kind.HAND_STARTED:
		if mode==ClockMode.READY: mode=ClockMode.RUNNING;first_hand=event.hand_id
		if mode==ClockMode.SUDDEN_DEATH: sudden_hand=event.hand_id
		wait_ms=-1
	if event.kind==EncounterEvent.Kind.HAND_RESOLVED: wait_ms=between_hands_ms
	if event.kind==EncounterEvent.Kind.HAND_RESOLVED and mode==ClockMode.SUDDEN_DEATH and event.hand_id==sudden_hand:
		var outcome:=int(event.facts().outcome)
		if outcome!=BlackjackEngine.Outcome.PUSH:
			final_result=EncounterEvent.Result.DEFEAT if outcome==BlackjackEngine.Outcome.DEALER_WIN else EncounterEvent.Result.VICTORY
			mode=ClockMode.ENDED

func sync(view:Dictionary) -> void:
	var key:String="%d:%d" % [int(view.round),int(view.player_cards)] if int(view.table_state)==BlackjackEngine.State.PLAYER_TURN else ""
	if key!=decision_key:
		decision_key=key;decision_ms=decision_limit_ms if key!="" else 0;decision_fired=false

func advance(milliseconds:int,view:Dictionary) -> Dictionary:
	if milliseconds<0 or paused or mode in [ClockMode.READY,ClockMode.ENDED]: return {}
	sync(view)
	if mode==ClockMode.RUNNING:
		remaining_ms=maxi(0,remaining_ms-milliseconds)
		if remaining_ms==0: return {"timeout":true}
	if decision_key!="" and not decision_fired:
		decision_ms=maxi(0,decision_ms-milliseconds)
		if decision_ms==0:
			decision_fired=true
			return {"stand":true}
	if wait_ms>=0:
		wait_ms=maxi(0,wait_ms-milliseconds)
		if wait_ms==0 and int(view.table_state)==BlackjackEngine.State.BETTING: return {"deal":true}
	return {}

func collected() -> void:
	if wait_ms<0 and mode in [ClockMode.RUNNING,ClockMode.SUDDEN_DEATH]: wait_ms=between_hands_ms

func expire(view:Dictionary) -> void:
	if mode!=ClockMode.RUNNING or remaining_ms!=0: return
	var comparison:=compare_funds(view)
	if comparison==EncounterEvent.Result.NONE:
		mode=ClockMode.SUDDEN_DEATH;wait_ms=between_hands_ms
	else:
		mode=ClockMode.ENDED;final_result=comparison

func abandon() -> bool:
	if first_hand==0 or _finished: return false
	abandoned=true;paused=false;final_result=EncounterEvent.Result.DEFEAT;mode=ClockMode.ENDED
	return true

func evaluate(view:Dictionary) -> EncounterEvent.Result:
	if final_result!=EncounterEvent.Result.NONE: return final_result
	if first_hand>0 and not bool(view.funded): return compare_funds(view)
	return EncounterEvent.Result.NONE

static func compare_funds(view:Dictionary) -> EncounterEvent.Result:
	var player:=int(view.player_available);var rival:=int(view.reserve)
	return EncounterEvent.Result.NONE if player==rival else (EncounterEvent.Result.VICTORY if player>rival else EncounterEvent.Result.DEFEAT)

func wager_constraint(_view:Dictionary) -> Dictionary:
	return {"amount":sudden_wager_units,"allow_raise":false,"organ":""} if mode==ClockMode.SUDDEN_DEATH else {}

func progress(view:Dictionary) -> Dictionary:
	var title:="MUERTE SÚBITA" if mode==ClockMode.SUDDEN_DEATH else display_name
	return {"id":String(objective_id),"title":title,"text":"TÚ %s · RIVAL %s · %s" % [RunEconomy.format_chips(int(view.player_available)),RunEconomy.format_chips(int(view.reserve)),"PAUSA · REANUDAR" if paused else "MÁS FICHAS AL TERMINAR GANA"]}

func snapshot() -> Dictionary:
	var data:=super.snapshot()
	for key:String in ["mode","remaining_ms","decision_ms","wait_ms","decision_key","decision_fired","paused","first_hand","sudden_hand","final_result","abandoned"]: data[key]=get(key)
	return data

func restore_progress(data:Dictionary,round_id:int) -> bool:
	if not super.restore_progress(data,round_id): return false
	for key:String in ["mode","remaining_ms","decision_ms","wait_ms","first_hand","sudden_hand","final_result"]:
		var limits:Array=[0,round_id]
		match key:
			"mode": limits=[0,3]
			"remaining_ms":limits=[0,duration_ms]
			"decision_ms":limits=[0,decision_limit_ms]
			"wait_ms":limits=[-1,between_hands_ms]
			"final_result":limits=[0,2]
		if not SaveCodec._integer(data.get(key),int(limits[0]),int(limits[1])): return false
		set(key,int(data[key]))
	for key:String in ["decision_fired","paused","abandoned"]:
		if not data.get(key) is bool: return false
		set(key,data[key])
	if not data.get("decision_key") is String: return false
	decision_key=data.decision_key
	if (mode==ClockMode.READY)!=(first_hand==0) or (mode==ClockMode.ENDED)!=(final_result!=EncounterEvent.Result.NONE): return false
	if mode==ClockMode.SUDDEN_DEATH and remaining_ms!=0: return false
	if abandoned and final_result!=EncounterEvent.Result.DEFEAT: return false
	return true
