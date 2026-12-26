class_name EncounterOfferDefinition
extends Resource

enum Currency { DEVELOPMENT_TOKENS, CREDITS, NONE }

# Trial counters belong only to the isolated DEV encounter, never to a wallet.
@export var offer_id: StringName = &"trial_hand"
@export var phase_id: StringName = &"stress"
@export var required_pressure: int = 30
@export var initial_tokens: int = 3
@export var stake: int = 1
@export var win_bonus: int = 1
@export var currency: Currency = Currency.DEVELOPMENT_TOKENS
@export var display_name: String = "Mano decisiva"
@export var description: String = "Consecuencias anunciadas antes de aceptar."
@export var automatic: bool = false
@export var decisive: bool = true
@export var optional: bool = true
@export var repeatable: bool = false
@export var priority: int = 0
@export var expiry_hands: int = 0
@export var wager_units: int = 0
@export var condition: EncounterCondition = EncounterCondition.new()
@export var validity: EncounterCondition = EncounterCondition.new()
@export var accept_effects: Array[EncounterEffect] = []
@export var reject_effects: Array[EncounterEffect] = []
@export var win_effects: Array[EncounterEffect] = []
@export var loss_effects: Array[EncounterEffect] = []
@export var push_effects: Array[EncounterEffect] = []
@export var push_resolves_objective: bool = false

func valid() -> bool:
	if condition==null or validity==null or not condition.valid() or not validity.valid(): return false
	for key:String in ["accept_effects","reject_effects","win_effects","loss_effects","push_effects"]:
		for effect:EncounterEffect in get(key):
			if effect==null or not effect.valid(): return false
	return offer_id!=&"" and phase_id!=&"" and required_pressure>=0 and required_pressure<=100 \
		and currency>=Currency.DEVELOPMENT_TOKENS and currency<=Currency.NONE \
		and initial_tokens>=0 and stake>=0 and win_bonus>=0 and expiry_hands>=0 and wager_units>=0 \
		and not display_name.is_empty() and not description.is_empty() \
		and (currency!=Currency.NONE or (stake==0 and win_bonus==0))

func terms() -> String:
	if currency==Currency.NONE:
		# These offers have a blackjack wager but no second resource deposit.
		# Zero-token receipts obscured the real eye/chip consequences in H10.
		var text:="%s\n%s\nSin depósito adicional." % [display_name,description]
		if decisive:
			text+="\nApuesta de blackjack: "+(RunEconomy.format_chips(wager_units)+" fichas, fijada al aceptar." if wager_units>0 else "elige una cantidad válida antes de repartir.")
			text+="\nAceptar no reparte cartas automáticamente."
		else:text+="\nNo requiere una mano de blackjack."
		for key:String in ["accept_effects","reject_effects","win_effects","loss_effects","push_effects"]:
			var label:String={"accept_effects":"ACEPTAR","reject_effects":"RECHAZAR","win_effects":"WIN","loss_effects":"LOSE","push_effects":"PUSH"}[key]
			for effect:EncounterEffect in get(key):text+="\n%s: %s" % [label,effect.message]
		text+="\nRechazar: sin coste." if optional and reject_effects.is_empty() else ("\nRechazar: según consecuencias indicadas." if optional else "\nLa configuración exige resolver esta oferta.")
		return text+("\nRepetible." if repeatable else "\nMáximo una aceptación por encuentro.")
	var unit:String=["marcadores DEV (sin valor permanente)","créditos","recursos"][currency]
	if not decisive:
		var text:="%s\n%s\nCoste al aceptar: %d %s. Recompensa inmediata: %d.\nNo requiere una mano de blackjack." % [display_name,description,stake,unit,win_bonus]
		for effect:EncounterEffect in accept_effects: text+="\nACEPTAR: "+effect.message
		for effect:EncounterEffect in reject_effects: text+="\nRECHAZAR: "+effect.message
		return text+("\nRechazar es opcional." if optional else "\nDecisión obligatoria según configuración.")
	var text:="%s\n%s\nRequiere fase %s y presión ≥ %d.\nReserva: %d %s.\nWIN / BLACKJACK: devolución + %d. LOSE: se pierde la reserva.\nPUSH: devolución íntegra; %s.\n%s\n%s" % [display_name,description,String(phase_id),required_pressure,stake,unit,win_bonus,
		"objetivo decisivo resuelto" if push_resolves_objective else "objetivo decisivo sin resolver",
		("Rechazar: sin coste." if reject_effects.is_empty() else "Rechazar: según consecuencias indicadas.") if optional else "La configuración exige resolver esta oferta.",
		"Repetible." if repeatable else "Máximo una aceptación por encuentro."]
	text+="\nApuesta de blackjack: "+(RunEconomy.format_chips(wager_units)+" fichas, fijada al aceptar." if wager_units>0 else "elige una cantidad válida antes de repartir.")
	for key:String in ["accept_effects","reject_effects","win_effects","loss_effects","push_effects"]:
		var label:String={"accept_effects":"ACEPTAR","reject_effects":"RECHAZAR","win_effects":"WIN","loss_effects":"LOSE","push_effects":"PUSH"}[key]
		for effect:EncounterEffect in get(key): text+="\n%s: %s" % [label,effect.message]
	return text+"\nCancelar antes de repartir devuelve la reserva. No se reparten cartas automáticamente."

func snapshot() -> Dictionary:
	var data:Dictionary={"id":String(offer_id),"phase":String(phase_id),"pressure":required_pressure,
		"initial":initial_tokens,"stake":stake,"bonus":win_bonus,"currency":int(currency)}
	for key:String in ["display_name","description","automatic","decisive","optional","repeatable","priority","expiry_hands","wager_units","push_resolves_objective"]: data[key]=get(key)
	data.condition=condition.snapshot()
	data.validity=validity.snapshot()
	for key:String in ["accept_effects","reject_effects","win_effects","loss_effects","push_effects"]:
		var rows:Array[Dictionary]=[]
		for effect:EncounterEffect in get(key): rows.append(effect.snapshot())
		data[key]=rows
	return data

static func restore(data: Variant) -> EncounterOfferDefinition:
	if not data is Dictionary or not data.get("id") is String or not data.get("phase") is String: return null
	for key: String in ["pressure","initial","stake","bonus"]:
		if not SaveCodec._integer(data.get(key),0,1000000): return null
	var definition:=EncounterOfferDefinition.new()
	definition.offer_id=StringName(data.id)
	definition.phase_id=StringName(data.phase)
	definition.required_pressure=int(data.pressure)
	definition.initial_tokens=int(data.initial)
	definition.stake=int(data.stake)
	definition.win_bonus=int(data.bonus)
	if not SaveCodec._integer(data.get("currency",0),0,Currency.NONE): return null
	definition.currency=int(data.get("currency",0)) as Currency
	for key:String in ["display_name","description"]:
		if data.has(key):
			if not data[key] is String: return null
			definition.set(key,data[key])
	for key:String in ["automatic","decisive","optional","repeatable","push_resolves_objective"]:
		if data.has(key):
			if not data[key] is bool: return null
			definition.set(key,data[key])
	for key:String in ["priority","expiry_hands","wager_units"]:
		if data.has(key):
			if not SaveCodec._integer(data[key],-1000000000 if key=="priority" else 0,1000000000): return null
			definition.set(key,int(data[key]))
	for key:String in ["condition","validity"]:
		if data.has(key):
			var rule:=EncounterCondition.restore(data[key])
			if rule==null: return null
			definition.set(key,rule)
	for key:String in ["accept_effects","reject_effects","win_effects","loss_effects","push_effects"]:
		if not data.get(key,[]) is Array: return null
		for row:Variant in data.get(key,[]):
			var effect:=EncounterEffect.restore(row)
			if effect==null: return null
			definition.get(key).append(effect)
	return definition if definition.valid() else null
