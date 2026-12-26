class_name EncounterAbilitySet
extends RefCounted

# The set owns each runtime exactly once. A single batch validates cleanup,
# activation effects and pressure cost before changing any runtime latch.
signal changed(id: StringName, active: bool, reason: StringName)
var entries: Array[EncounterAbility] = []
var _busy: bool = false

func _init(definitions: Array[EncounterAbilityDefinition] = []) -> void:
	for definition: EncounterAbilityDefinition in definitions:
		entries.append(EncounterAbility.new(definition))

func find(id: StringName) -> EncounterAbility:
	for entry: EncounterAbility in entries:
		if entry.definition.ability_id==id: return entry
	return null

func _ordered(a: int, b: int) -> bool:
	var first:=entries[a].definition
	var second:=entries[b].definition
	return first.priority>second.priority if first.priority!=second.priority else a<b

func candidates(view: Dictionary, facts: Array[String], requested: Array[StringName], resolution: int) -> Array[int]:
	var order: Array[int] = []
	for i: int in range(entries.size()):
		var entry:=entries[i]
		var definition:=entry.definition
		if entry.remaining>0 or entry.cooldown>0 or entry.last_activation>=resolution: continue
		if not definition.repeatable and entry.activations>0: continue
		if not definition.automatic and definition.ability_id not in requested: continue
		if not definition.available_in(StringName(view.get("phase",""))): continue
		if definition.condition.evaluate(view,facts) and definition.validity.evaluate(view,facts): order.append(i)
	order.sort_custom(_ordered)
	return order

func activate(index: int, view: Dictionary, facts: Array[String], pressure: PressureSystem,
		resolution: int, apply: Callable = Callable()) -> bool:
	if _busy or index<0 or index>=entries.size(): return false
	var entry:=entries[index]
	var definition:=entry.definition
	if index not in candidates(view,facts,[definition.ability_id],resolution) or pressure.value<definition.pressure_cost: return false
	var removed: Array[EncounterAbility] = []
	var batch: Array[EncounterEffect] = []
	for i: int in range(entries.size()):
		var other:=entries[i]
		if other.remaining==0 or definition.conflict_group==&"" or other.definition.conflict_group!=definition.conflict_group: continue
		if not _ordered(index,i): return false
		removed.append(other)
		batch.append_array(other.definition.exit_effects)
	if definition.pressure_cost>0:
		var cost:=EncounterEffect.new()
		cost.kind=EncounterEffect.Kind.PRESSURE
		cost.amount=-definition.pressure_cost
		cost.message="%s: presión −%d" % [definition.display_name,definition.pressure_cost]
		batch.append(cost)
	batch.append_array(definition.effects)
	_busy=true
	if not _apply(batch,pressure,apply):
		_busy=false
		return false
	for other: EncounterAbility in removed:
		other.deactivate(&"conflict")
	entry.remaining=definition.duration_hands
	entry.activations+=1
	entry.last_activation=resolution
	for other: EncounterAbility in removed: changed.emit(other.definition.ability_id,false,&"conflict")
	changed.emit(definition.ability_id,true,&"activation")
	_busy=false
	return true

func deactivate(id: StringName, reason: StringName, pressure: PressureSystem, apply: Callable = Callable()) -> bool:
	var entry:=find(id)
	if _busy or entry==null or entry.remaining==0: return false
	_busy=true
	if not _apply(entry.definition.exit_effects,pressure,apply):
		_busy=false
		return false
	entry.deactivate(reason)
	changed.emit(id,false,reason)
	_busy=false
	return true

func cleanup(view: Dictionary, facts: Array[String], pressure: PressureSystem, apply: Callable = Callable()) -> void:
	for entry: EncounterAbility in entries:
		if entry.remaining==0 or entry.definition.permanent: continue
		if not entry.definition.available_in(StringName(view.get("phase",""))) or not entry.definition.validity.evaluate(view,facts):
			deactivate(entry.definition.ability_id,&"invalidated",pressure,apply)

func tick(hand_id: int, pressure: PressureSystem, apply: Callable = Callable()) -> bool:
	if _busy: return false
	var expiring: Array[EncounterAbility] = []
	var batch: Array[EncounterEffect] = []
	for entry: EncounterAbility in entries:
		if hand_id<=entry.last_hand: continue
		if entry.remaining==1 and not entry.definition.permanent:
			expiring.append(entry)
			batch.append_array(entry.definition.exit_effects)
	_busy=true
	if not _apply(batch,pressure,apply):
		_busy=false
		return false
	for entry: EncounterAbility in entries:
		if hand_id<=entry.last_hand: continue
		entry.last_hand=hand_id
		if entry in expiring: entry.deactivate(&"duration")
		elif entry.remaining>0:
			if not entry.definition.permanent: entry.remaining-=1
		elif entry.cooldown>0: entry.cooldown-=1
	for entry: EncounterAbility in expiring: changed.emit(entry.definition.ability_id,false,&"duration")
	_busy=false
	return true

func finish() -> void:
	for entry: EncounterAbility in entries:
		if entry.deactivate(&"finished"): changed.emit(entry.definition.ability_id,false,&"finished")

func _apply(batch: Array[EncounterEffect], pressure: PressureSystem, apply: Callable) -> bool:
	if apply.is_valid(): return bool(apply.call(batch))
	# Standalone compatibility only permits pressure costs and announcements.
	var delta:=0
	for effect: EncounterEffect in batch:
		if effect.kind==EncounterEffect.Kind.PRESSURE: delta+=effect.amount
		elif effect.kind!=EncounterEffect.Kind.ANNOUNCE: return false
	if pressure.value+delta<0: return false
	if delta!=0: pressure.adjust(delta,pressure.last_command+1)
	return true

func snapshot() -> Dictionary:
	var data: Dictionary = {}
	for entry: EncounterAbility in entries: data[String(entry.definition.ability_id)]=entry.snapshot()
	return data

func restore(data: Variant, round_id: int, phase: StringName) -> bool:
	if not data is Dictionary or data.size()!=entries.size(): return false
	var groups: Array[StringName] = []
	for entry: EncounterAbility in entries:
		if not entry.restore(data.get(String(entry.definition.ability_id)),round_id,phase): return false
		if entry.remaining>0 and entry.definition.conflict_group!=&"":
			if entry.definition.conflict_group in groups: return false
			groups.append(entry.definition.conflict_group)
	return true
