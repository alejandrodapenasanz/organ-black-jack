class_name DismantlementComponent
extends Resource

@export var component_id:StringName
@export var display_name:String
@export var component_type:StringName
@export var mandatory:bool=true
@export var offer_id:StringName
@export var dependencies:Array[StringName]=[]
@export var unlock:EncounterCondition=EncounterCondition.new()
@export var retry_loss:bool=true
@export var consequences:Array[EncounterEffect]=[]
@export var reward_type:StringName

func valid() -> bool:
	if component_id==&"" or display_name.is_empty() or component_type==&"" or offer_id==&"" or unlock==null or not unlock.valid(): return false
	for effect:EncounterEffect in consequences:
		if effect==null or not effect.valid(): return false
	return true

func snapshot() -> Dictionary:
	var effects:Array[Dictionary]=[]
	for effect:EncounterEffect in consequences: effects.append(effect.snapshot())
	return {"id":String(component_id),"name":display_name,"type":String(component_type),"mandatory":mandatory,"offer":String(offer_id),
		"dependencies":EncounterSaveCodec.names(dependencies),"unlock":unlock.snapshot(),"retry_loss":retry_loss,"consequences":effects,"reward":String(reward_type)}

static func restore(data:Variant) -> DismantlementComponent:
	if not data is Dictionary: return null
	for key:String in ["id","name","type","offer","reward"]:
		if not data.get(key) is String: return null
	if not data.get("mandatory") is bool or not data.get("retry_loss") is bool or not data.get("dependencies") is Array or not data.get("consequences") is Array: return null
	var part:=DismantlementComponent.new()
	part.component_id=StringName(data.id);part.display_name=data.name;part.component_type=StringName(data.type);part.offer_id=StringName(data.offer)
	part.mandatory=data.mandatory;part.retry_loss=data.retry_loss;part.reward_type=StringName(data.reward);part.unlock=EncounterCondition.restore(data.get("unlock"))
	for id:Variant in data.dependencies:
		if not id is String: return null
		part.dependencies.append(StringName(id))
	for row:Variant in data.consequences:
		var effect:=EncounterEffect.restore(row)
		if effect==null: return null
		part.consequences.append(effect)
	return part if part.valid() else null
