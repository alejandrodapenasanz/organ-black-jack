class_name EncounterRuleQueue
extends RefCounted

# Finite work per resolution: each configured crossing direction may execute
# once. Pressure feedback is queued, never recursively resolved by a signal.
var rules:Array[PressureThreshold]=[]
var state:Dictionary={}
var pending:Array[Dictionary]=[]
var completed:Array[Dictionary]=[]
var discovered:Array[int]=[]
var resolution:int=0
var serial:int=0
var closed:bool=false
var _seen:Dictionary={}
var _issued:Dictionary={}

func _init(definitions:Array[PressureThreshold]) -> void:
	for rule:PressureThreshold in definitions:
		assert(rule.valid() and not state.has(String(rule.effect_id)))
		rules.append(rule.duplicate(true) as PressureThreshold)
		state[String(rule.effect_id)]={"consumed":false,"active":false,"armed":true,"count":0}

func begin(id:int) -> void:
	if closed or id<=resolution:return
	resolution=id
	for row:Dictionary in pending: row.resolution=id
	_seen.clear()
	_issued.clear()

func cancel_resolution() -> void:
	# Cancel the interrupted hand's work, keeping the encounter usable in
	# sudden death. finish() permanently closes the queue and is terminal only.
	pending.clear();_seen.clear();_issued.clear()

func changed(before:int, after:int) -> void:
	if closed:return
	for i:int in range(rules.size()):
		var rule:=rules[i]
		var status:Dictionary=state[String(rule.effect_id)]
		if after<rule.value:
			status.armed=true
			if rule.reversible and status.active:_enqueue(i,false)
		elif before<rule.value and after>=rule.value and status.armed:
			status.armed=false
			if rule.repeatable or not status.consumed:_enqueue(i,true)

func _enqueue(index:int, upward:bool) -> void:
	var direction:="%s:%s" % [String(rules[index].effect_id),str(upward)]
	if _seen.has(direction):return
	for row:Dictionary in pending:
		if int(row.index)==index and bool(row.upward)==upward:return
	serial+=1
	pending.append({"token":serial,"resolution":resolution,"index":index,"upward":upward,"direction":direction})
	pending.sort_custom(_ordered)

func _ordered(a:Dictionary,b:Dictionary) -> bool:
	var first:=rules[int(a.index)]
	var second:=rules[int(b.index)]
	if first.value!=second.value:return first.value<second.value
	if first.priority!=second.priority:return first.priority>second.priority
	return int(a.index)<int(b.index) if a.index!=b.index else int(a.token)<int(b.token)

func next(view:Dictionary, facts:Array[String]) -> Dictionary:
	# Abandoning an uncommitted candidate is a cancellation, not consumption.
	_issued.clear()
	while not pending.is_empty() and not closed:
		var row:Dictionary=pending.pop_front()
		if _seen.has(row.direction):continue
		_seen[row.direction]=true
		var rule:=rules[int(row.index)]
		var status:Dictionary=state[String(rule.effect_id)]
		var eligible:bool=(int(view.get("pressure",0))>=rule.value and rule.condition.evaluate(view,facts) \
			and (rule.repeatable or not status.consumed)) if row.upward else \
			(rule.reversible and status.active and (int(view.get("pressure",0))<rule.value or not rule.condition.evaluate(view,facts)))
		if not eligible:continue
		_issued=row.duplicate(true)
		return row
	return {}

func effects(row:Dictionary) -> Array[EncounterEffect]:
	var rule:=rules[int(row.index)]
	return rule.effects if bool(row.upward) else rule.exit_effects

func commit(row:Dictionary) -> bool:
	if closed or row.is_empty() or row!=_issued or int(row.resolution)!=resolution or not _seen.has(row.direction):return false
	for done:Dictionary in completed:
		if done.token==row.token:return false
	var rule:=rules[int(row.index)]
	var status:Dictionary=state[String(rule.effect_id)]
	if row.upward:
		status.consumed=true
		status.active=true
		status.count+=1
	else:status.active=false
	completed.append({"token":int(row.token),"value":rule.value,"id":String(rule.effect_id),"upward":bool(row.upward),"presented":false})
	_issued.clear()
	return true

func presented(token:int) -> bool:
	if closed:return false
	for row:Dictionary in completed:
		if int(row.token)!=token or row.presented:continue
		row.presented=true
		if row.upward and int(row.value) not in discovered:
			discovered.append(int(row.value))
			discovered.sort()
		return true
	return false

func revalidate_reversible(view:Dictionary, facts:Array[String]) -> void:
	if closed:return
	for i:int in range(rules.size()):
		var rule:=rules[i]
		if rule.reversible and state[String(rule.effect_id)].active \
			and (int(view.get("pressure",0))<rule.value or not rule.condition.evaluate(view,facts)):_enqueue(i,false)

func finish() -> void:
	closed=true
	pending.clear()
	discovered.clear()
	completed.clear()
	_issued.clear()

func snapshot() -> Dictionary:
	return {"state":state.duplicate(true),"pending":pending.duplicate(true),"completed":completed.duplicate(true),
		"discovered":Array(discovered),"resolution":resolution,"serial":serial,"closed":closed,"seen":_seen.duplicate(),"issued":_issued.duplicate(true)}

func restore(data:Variant, round_id:int) -> bool:
	if not data is Dictionary or not data.get("state") is Dictionary or data.state.size()!=state.size() \
		or not data.get("pending") is Array or not data.get("completed") is Array or not data.get("discovered") is Array \
		or not SaveCodec._integer(data.get("resolution"),0,round_id) or not SaveCodec._integer(data.get("serial"),0,1000000000) \
		or not data.get("closed") is bool or not data.get("seen") is Dictionary or not data.get("issued") is Dictionary:return false
	var available:Array[int]=[]
	for rule:PressureThreshold in rules:
		var item:Variant=data.state.get(String(rule.effect_id))
		if not item is Dictionary or not item.get("consumed") is bool or not item.get("active") is bool \
			or not item.get("armed") is bool or not SaveCodec._integer(item.get("count"),0,1000000000):return false
		if item.active and not item.consumed or (not rule.repeatable and int(item.count)>1) or bool(item.consumed)!=(int(item.count)>0):return false
		if rule.value not in available:available.append(rule.value)
	var tokens:Array[int]=[]
	var candidates:Array=data.pending.duplicate(true)
	if not data.issued.is_empty():candidates.append(data.issued)
	for row:Variant in candidates:
		if not row is Dictionary or not SaveCodec._integer(row.get("token"),1,int(data.serial)) \
			or not SaveCodec._integer(row.get("index"),0,rules.size()-1) or not row.get("upward") is bool \
			or row.get("resolution")!=data.resolution or int(row.token) in tokens:return false
		var key:="%s:%s" % [String(rules[int(row.index)].effect_id),str(bool(row.upward))]
		if row.get("direction")!=key:return false
		tokens.append(int(row.token))
	for row:Variant in data.completed:
		if not row is Dictionary or not SaveCodec._integer(row.get("token"),1,int(data.serial)) \
			or int(row.token) in tokens or not row.get("presented") is bool or not row.get("upward") is bool \
			or not row.get("id") is String or not state.has(row.id) or not SaveCodec._integer(row.get("value"),1,100):return false
		for rule:PressureThreshold in rules:
			if String(rule.effect_id)==row.id and int(row.value)!=rule.value:return false
		tokens.append(int(row.token))
	var marks:Array[int]=[]
	for mark:Variant in data.discovered:
		if not SaveCodec._integer(mark,1,100) or int(mark) not in available or int(mark) in marks:return false
		var shown:=false
		for row:Dictionary in data.completed:
			if row.presented and row.upward and int(row.value)==int(mark):shown=true
		if not shown:return false
		marks.append(int(mark))
	if data.closed and (not data.pending.is_empty() or not data.completed.is_empty() or not marks.is_empty() or not data.issued.is_empty()):return false
	if not data.closed:
		for rule:PressureThreshold in rules:
			var count:int=0
			var active:bool=false
			for row:Dictionary in data.completed:
				if row.id!=String(rule.effect_id):continue
				active=bool(row.upward)
				if row.upward:count+=1
				if row.presented and row.upward and int(row.value) not in marks:return false
			if int(data.state[String(rule.effect_id)].count)!=count or bool(data.state[String(rule.effect_id)].active)!=active:return false
	for key:Variant in data.seen:
		if not key is String or not data.seen[key] is bool or not data.seen[key]:return false
		var exists:=false
		for rule:PressureThreshold in rules:
			if key in [String(rule.effect_id)+":true",String(rule.effect_id)+":false"]:exists=true
		if not exists:return false
	state=EncounterSaveCodec._numbers(data.state)
	pending.assign(EncounterSaveCodec._numbers(data.pending))
	pending.sort_custom(_ordered)
	completed.assign(EncounterSaveCodec._numbers(data.completed))
	discovered=marks
	resolution=int(data.resolution)
	serial=int(data.serial)
	closed=data.closed
	_seen=data.seen.duplicate()
	_issued=EncounterSaveCodec._numbers(data.issued)
	return true
