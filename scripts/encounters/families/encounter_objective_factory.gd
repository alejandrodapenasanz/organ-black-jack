class_name EncounterObjectiveFactory
extends RefCounted

# A closed list of implemented families. Save data never names a script path.
static func restore_configuration(data:Variant) -> EncounterObjective:
	if not data is Dictionary or not data.get("id") is String or not data.get("name") is String: return null
	var objective:EncounterObjective
	match data.id:
		"bankruptcy": objective=BankruptcyObjective.new()
		"collar":
			var collar:=CollarObjective.new()
			for key:String in ["duration_ms","decision_limit_ms","between_hands_ms","sudden_wager_units"]:
				if not SaveCodec._integer(data.get(key),1,RunSaveCodec.LIMIT): return null
				collar.set(key,int(data[key]))
			for key:String in ["automatic_bet_policy","initial_balance_policy"]:
				if not data.get(key) is String: return null
				collar.set(key,StringName(data[key]))
			objective=collar
		"last_organ":
			if not data.get("critical_id") is String or not data.get("decisive_offer") is String: return null
			var last:=LastOrganObjective.new();last.critical_id=StringName(data.critical_id);last.decisive_offer=StringName(data.decisive_offer)
			objective=last
		"dismantlement":
			if not data.get("components") is Array: return null
			var dismantle:=DismantlementObjective.new()
			for row:Variant in data.components:
				var part:=DismantlementComponent.restore(row)
				if part==null: return null
				dismantle.components.append(part)
			objective=dismantle
		"forced_wager":
			if not SaveCodec._integer(data.get("target_units"),1,RunSaveCodec.LIMIT) or not data.get("steps") is Array: return null
			var forced:=ForcedWagerObjective.new();forced.target_units=int(data.target_units)
			for row:Variant in data.steps:
				var step:=ForcedWagerStep.restore(row)
				if step==null: return null
				forced.steps.append(step)
			objective=forced
		"price_of_freedom":
			if not SaveCodec._integer(data.get("price"),1,RunSaveCodec.LIMIT) or not SaveCodec._integer(data.get("currency"),1,2): return null
			var freedom:=PriceOfFreedomObjective.new()
			freedom.price=int(data.price)
			freedom.currency=int(data.currency) as PriceOfFreedomObjective.Currency
			objective=freedom
		"hand_countdown":
			if not SaveCodec._integer(data.get("target_units"),1,RunSaveCodec.LIMIT) \
				or not SaveCodec._integer(data.get("initial_hands"),1,1000000000): return null
			var countdown:=HandCountdownObjective.new()
			countdown.target_units=int(data.target_units)
			countdown.initial_hands=int(data.initial_hands)
			objective=countdown
		_: return null
	objective.display_name=data.name
	return objective if objective.configuration_errors().is_empty() else null
