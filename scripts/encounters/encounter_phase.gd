class_name EncounterPhase
extends Resource

@export var phase_id: StringName = &"standard"
@export var display_name: String = "Bancarrota"
@export var next_id: StringName = &""
@export_range(0,1000000) var required_pressure: int = 0
@export var enter_effects:Array[EncounterEffect]=[]
@export var exit_effects:Array[EncounterEffect]=[]

func snapshot() -> Dictionary:
	var enter:Array[Dictionary]=[]
	var leave:Array[Dictionary]=[]
	for effect:EncounterEffect in enter_effects:enter.append(effect.snapshot())
	for effect:EncounterEffect in exit_effects:leave.append(effect.snapshot())
	return {"id":String(phase_id),"name":display_name,"next":String(next_id),"pressure":required_pressure,"enter":enter,"exit":leave}

static func restore(data: Variant) -> EncounterPhase:
	if not data is Dictionary or not data.get("id") is String or data.id.is_empty() or data.id.length()>64 \
			or not data.get("name") is String or data.name.is_empty() or data.name.length()>80 \
			or not data.get("next") is String or data.next.length()>64 or not SaveCodec._integer(data.get("pressure"),0,1000000): return null
	var phase := EncounterPhase.new()
	phase.phase_id = StringName(data.id)
	phase.display_name = data.name
	phase.next_id = StringName(data.next)
	phase.required_pressure = int(data.pressure)
	for key:String in ["enter","exit"]:
		if not data.get(key,[]) is Array:return null
		for row:Variant in data.get(key,[]):
			var effect:=EncounterEffect.restore(row)
			if effect==null:return null
			if key=="enter":phase.enter_effects.append(effect)
			else:phase.exit_effects.append(effect)
	return phase
