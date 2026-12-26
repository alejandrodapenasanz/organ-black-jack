class_name EncounterCondition
extends Resource

enum Mode { ALL, ANY, NOT, COMPARE, EVENT }
@export var mode:Mode=Mode.ALL
@export var children:Array[Resource]=[]
@export var field:StringName=&"pressure"
@export_enum("eq","ne","ge","le","gt","lt") var comparison:String="ge"
@export var number:int=0
@export var text:String=""
const FIELDS:Array[StringName]=[&"pressure",&"streak",&"hands",&"credits",&"organs",&"equipped",&"player_chips",&"reserve",&"phase",&"outcome",&"flag"]

func valid(path: Array[Resource]=[]) -> bool:
	if self in path: return false
	var branch:=path.duplicate()
	branch.append(self)
	if mode in [Mode.ALL,Mode.ANY,Mode.NOT]:
		if mode==Mode.NOT and children.size()!=1: return false
		if mode==Mode.ANY and children.is_empty(): return false
		for child:Resource in children:
			if not child is EncounterCondition or not (child as EncounterCondition).valid(branch): return false
		return true
	if not children.is_empty(): return false
	if mode==Mode.EVENT: return not text.is_empty()
	return mode==Mode.COMPARE and field in FIELDS and comparison in ["eq","ne","ge","le","gt","lt"] \
		and (field not in [&"phase",&"flag"] or (not text.is_empty() and comparison in ["eq","ne"]))

func evaluate(view: Dictionary, facts: Array[String]) -> bool:
	match mode:
		Mode.ALL:
			for child:EncounterCondition in children:
				if not child.evaluate(view,facts): return false
			return true
		Mode.ANY:
			for child:EncounterCondition in children:
				if child.evaluate(view,facts): return true
			return false
		Mode.NOT: return children.size()==1 and not children[0].evaluate(view,facts)
		Mode.EVENT: return text in facts
		Mode.COMPARE:
			if field==&"flag":
				var found:bool=bool(view.get("flags",{}).get(text,false))
				return found if comparison=="eq" else not found
			if not view.has(String(field)): return false
			var actual:Variant=view[String(field)]
			var expected:Variant=text if field==&"phase" else number
			match comparison:
				"eq":return actual==expected
				"ne":return actual!=expected
				"ge":return actual>=expected
				"le":return actual<=expected
				"gt":return actual>expected
				"lt":return actual<expected
	return false

func snapshot() -> Dictionary:
	var rows:Array[Dictionary]=[]
	for child:EncounterCondition in children: rows.append(child.snapshot())
	return {"mode":int(mode),"children":rows,"field":String(field),"comparison":comparison,"number":number,"text":text}

static func restore(data: Variant) -> EncounterCondition:
	if not data is Dictionary or not SaveCodec._integer(data.get("mode"),0,Mode.EVENT) \
		or not data.get("children") is Array or not data.get("field") is String or not data.get("comparison") is String \
		or not SaveCodec._integer(data.get("number"),-1000000000,1000000000) or not data.get("text") is String: return null
	var rule:=EncounterCondition.new()
	rule.mode=int(data.mode) as Mode
	rule.field=StringName(data.field)
	rule.comparison=data.comparison
	rule.number=int(data.number)
	rule.text=data.text
	for row:Variant in data.children:
		var child:=restore(row)
		if child==null:return null
		rule.children.append(child)
	return rule if rule.valid() else null

static func compare(key: StringName, operator: String, amount: int) -> EncounterCondition:
	var rule:=EncounterCondition.new()
	rule.mode=Mode.COMPARE
	rule.field=key
	rule.comparison=operator
	rule.number=amount
	return rule

static func event(name: String) -> EncounterCondition:
	var rule:=EncounterCondition.new()
	rule.mode=Mode.EVENT
	rule.text=name
	return rule
