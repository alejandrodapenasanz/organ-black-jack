class_name PressureProfile
extends Resource

@export var enabled: bool = true
@export var minimum: int = 0
@export var maximum: int = 100
@export var initial: int = 0
@export var thresholds: Array[int] = []
@export var rules: Array[PressureThreshold] = []

func rule_definitions() -> Array[PressureThreshold]:
	var result:Array[PressureThreshold]=[]
	for value:int in thresholds:
		var rule:=PressureThreshold.new()
		rule.effect_id=StringName("legacy_threshold_%d" % value)
		rule.value=value
		rule.effects[0].message="El crupier reacciona: presión %d" % value
		result.append(rule)
	result.append_array(rules)
	return result
# Legacy field retained only to reject obsolete configurable formulas explicitly.
@export var event_deltas: Dictionary = {}
const SOURCES: Array[int] = [EncounterEvent.Kind.HAND_WON,EncounterEvent.Kind.HAND_LOST,
	EncounterEvent.Kind.HAND_PUSHED,EncounterEvent.Kind.BLACKJACK_NATURAL,EncounterEvent.Kind.ORGAN_WAGERED]

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if minimum != 0 or maximum != 100 or initial != 0:
		errors.append("D-067 requiere presión inicial0 y límites0–100.")
	var previous := minimum
	for threshold: int in thresholds:
		if threshold <= previous or threshold > maximum: errors.append("Umbrales ordenados y únicos requeridos.")
		previous = threshold
	var ids:Array[StringName]=[]
	for rule:PressureThreshold in rule_definitions():
		if rule==null or not rule.valid() or rule.effect_id in ids: errors.append("Regla de presión inválida o ID duplicado.")
		else: ids.append(rule.effect_id)
	if not event_deltas.is_empty(): errors.append("D-067 fija la fórmula de resultados; usar efectos explícitos para excepciones.")
	if not enabled and (initial != minimum or not thresholds.is_empty() or not rules.is_empty() or not event_deltas.is_empty()):
		errors.append("Presión inactiva con efectos configurados.")
	return errors

func snapshot() -> Dictionary:
	var rows:Array[Dictionary]=[]
	for rule:PressureThreshold in rules: rows.append(rule.snapshot())
	return {"formula":"P1_P6","enabled":enabled,"minimum":minimum,"maximum":maximum,"initial":initial,
		"thresholds":Array(thresholds),"rules":rows,"event_deltas":event_deltas.duplicate(true)}

static func restore(value: Variant) -> PressureProfile:
	if not value is Dictionary or not value.get("enabled") is bool \
			or not value.get("thresholds") is Array \
			or not value.get("event_deltas") is Dictionary: return null
	var profile := PressureProfile.new()
	profile.enabled = value.enabled if value.has("formula") else true
	if value.has("formula") and value.formula!="P1_P6": return null
	for key: String in ["minimum","maximum","initial"]:
		if not SaveCodec._integer(value.get(key),0,1000000): return null
		profile.set(key,int(value[key]))
	for threshold: Variant in value.thresholds:
		if not SaveCodec._integer(threshold,0,1000000): return null
		profile.thresholds.append(int(threshold))
	profile.event_deltas = EncounterSaveCodec._numbers(value.event_deltas) if value.has("formula") else {}
	if not value.get("rules",[]) is Array: return null
	for row:Variant in value.get("rules",[]):
		var rule:=PressureThreshold.restore(row)
		if rule==null: return null
		profile.rules.append(rule)
	return profile if profile.validation_errors().is_empty() else null
