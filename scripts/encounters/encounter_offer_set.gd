class_name EncounterOfferSet
extends RefCounted

var entries:Array[EncounterOffer]=[]
var selected:int=-1
var resolution:int=0
var considered:Array[StringName]=[]
var empty:EncounterOffer=EncounterOffer.new()

func _init(definitions:Array[EncounterOfferDefinition]=[]) -> void:
	for definition:EncounterOfferDefinition in definitions: entries.append(EncounterOffer.new(definition))
	if not entries.is_empty(): selected=0

func focus() -> EncounterOffer:
	return entries[selected] if selected>=0 else empty

func find(id:StringName) -> EncounterOffer:
	for entry:EncounterOffer in entries:
		if entry.definition.offer_id==id: return entry
	return null

func bind(profile:PlayerProfile,engine:BlackjackEngine) -> void:
	for entry:EncounterOffer in entries:
		entry.profile=profile
		entry.engine=engine

func begin(id:int) -> void:
	if id<=resolution: return
	resolution=id
	considered.clear()

func choose(view:Dictionary,facts:Array[String],requested:Array[StringName]=[]) -> bool:
	if focus().status in [EncounterOffer.Status.PRESENTED,EncounterOffer.Status.ACCEPTED,EncounterOffer.Status.IN_HAND]: return false
	var candidates:Array[int]=[]
	for i:int in range(entries.size()):
		var item:=entries[i]
		if item.definition.offer_id in considered: continue
		if not item.definition.automatic and item.definition.offer_id not in requested: continue
		if item.can_present(StringName(view.phase),int(view.pressure),view,facts): candidates.append(i)
	candidates.sort_custom(_ordered)
	for index:int in candidates:
		var item:=entries[index]
		considered.append(item.definition.offer_id)
		if item.present(StringName(view.phase),int(view.pressure),view,facts):
			selected=index
			return true
	return false

func has_alternative(view:Dictionary,facts:Array[String],requested:Array[StringName]) -> bool:
	for entry:EncounterOffer in entries:
		if entry.definition.decisive: continue
		if not entry.definition.automatic and entry.definition.offer_id not in requested: continue
		if entry.status==EncounterOffer.Status.PRESENTED and entry.eligible(StringName(view.phase),int(view.pressure),view,facts): return true
		if entry.definition.offer_id not in considered and entry.can_present(StringName(view.phase),int(view.pressure),view,facts): return true
	return false

func _ordered(a:int,b:int) -> bool:
	var first:=entries[a].definition
	var second:=entries[b].definition
	return first.priority>second.priority if first.priority!=second.priority else a<b

func finish() -> void:
	for entry:EncounterOffer in entries:
		entry.cancel()
		entry.pending_effects=false

func snapshot() -> Dictionary:
	var states:Dictionary={}
	for entry:EncounterOffer in entries: states[String(entry.definition.offer_id)]=entry.snapshot()
	return {"states":states,"selected":selected,"resolution":resolution,"considered":EncounterSaveCodec.names(considered)}

func restore(data:Variant,round_id:int) -> bool:
	if not data is Dictionary or not data.get("states") is Dictionary or data.states.size()!=entries.size() \
		or not SaveCodec._integer(data.get("selected"),-1,entries.size()-1) \
		or not SaveCodec._integer(data.get("resolution"),0,round_id) or not data.get("considered") is Array: return false
	if not entries.is_empty() and int(data.selected)<0: return false
	var active:int=0
	for i:int in range(entries.size()):
		var entry:=entries[i]
		if not entry.restore(data.states.get(String(entry.definition.offer_id)),round_id): return false
		if entry.status in [EncounterOffer.Status.PRESENTED,EncounterOffer.Status.ACCEPTED,EncounterOffer.Status.IN_HAND]:
			active+=1
			if i!=int(data.selected): return false
	if active>1: return false
	var seen:Array[StringName]=[]
	for id:Variant in data.considered:
		if not id is String or find(StringName(id))==null or StringName(id) in seen: return false
		seen.append(StringName(id))
	selected=int(data.selected)
	resolution=int(data.resolution)
	considered=seen
	return true
