class_name PriceOfFreedomObjective
extends EncounterObjective

enum Currency { UNSET, RUN_CHIPS, PERSISTENT_CREDITS }
@export var currency:Currency=Currency.UNSET
@export var price:int=0
var current_price:int=0
var modifier_token:int=0
var paid:Dictionary={}

func _init() -> void:
	objective_id=&"price_of_freedom"
	display_name="COMPRA TU LIBERTAD"

func configuration() -> Dictionary:
	var data:=super.configuration()
	data.currency=int(currency);data.price=price
	return data

func configuration_errors() -> PackedStringArray:
	var errors:=super.configuration_errors()
	if currency not in [Currency.RUN_CHIPS,Currency.PERSISTENT_CREDITS]: errors.append("Libertad requiere moneda explícita.")
	if price<=0 or price>RunSaveCodec.LIMIT: errors.append("Libertad requiere precio positivo explícito.")
	return errors

func initialize(reserve:int) -> void:
	super.initialize(reserve)
	current_price=price;modifier_token=0;paid.clear()

func entry_errors(definition:EncounterDefinition,profile:PlayerProfile,settings:RunCasinoConfig,available:int,reserve:int,advancing:bool=false) -> PackedStringArray:
	var errors:=super.entry_errors(definition,profile,settings,available,reserve,advancing)
	var bound:=profile.credits if currency==Currency.PERSISTENT_CREDITS else available+reserve
	# Reject provably unreachable prices. Declared reductions/rewards are explicit
	# escape paths, not an implicit conversion or a guarantee that the player wins.
	var possible_price:=price
	for effect:EncounterEffect in definition.effect_definitions():
		if effect.kind==EncounterEffect.Kind.OBJECTIVE_MODIFIER and effect.target==&"price" and effect.amount<0: possible_price=1
	if currency==Currency.PERSISTENT_CREDITS:
		for offer:EncounterOfferDefinition in definition.offer_definitions():
			if offer.currency==EncounterOfferDefinition.Currency.CREDITS and offer.win_bonus>0 and profile.credits>=offer.stake:
				bound=RunSaveCodec.LIMIT if offer.repeatable else mini(RunSaveCodec.LIMIT,bound+offer.win_bonus)
	if possible_price>bound: errors.append("Precio imposible: supera los fondos alcanzables y no hay reducción o recompensa declarada.")
	return errors

func funds(view:Dictionary) -> int:
	return int(view.get("credits",0)) if currency==Currency.PERSISTENT_CREDITS else int(view.player_available)

func action_cost(action:StringName,view:Dictionary) -> Dictionary:
	if _finished or not paid.is_empty() or action!=&"pay_exit" or funds(view)<current_price: return {}
	return {"currency":"credits" if currency==Currency.PERSISTENT_CREDITS else "chips","amount":current_price}

func complete_action(action:StringName,receipt:Dictionary) -> bool:
	if _finished or not paid.is_empty() or action!=&"pay_exit" or receipt.get("amount")!=current_price \
		or receipt.get("currency")!=("credits" if currency==Currency.PERSISTENT_CREDITS else "chips"): return false
	paid=receipt.duplicate(true)
	return true

func has_continuation(view:Dictionary) -> bool:
	return not action_cost(&"pay_exit",view).is_empty()

func evaluate(_view:Dictionary) -> EncounterEvent.Result:
	return EncounterEvent.Result.VICTORY if not paid.is_empty() else EncounterEvent.Result.NONE

func accepts_modifier(target:StringName) -> bool: return target==&"price"

func apply_modifier(target:StringName,amount:int,token:int) -> bool:
	if _finished or not paid.is_empty() or not accepts_modifier(target) or token<=modifier_token: return false
	current_price=clampi(current_price+amount,1,RunSaveCodec.LIMIT)
	modifier_token=token
	return true

func progress(view:Dictionary) -> Dictionary:
	var money:="CRÉDITOS" if currency==Currency.PERSISTENT_CREDITS else "FICHAS"
	var need:=maxi(0,current_price-funds(view))
	return {"id":String(objective_id),"title":display_name,"price":current_price,"available":funds(view),"missing":need,
		"text":"PRECIO %s %s · DISPONIBLE %s · FALTAN %s" % [_format(current_price),money,_format(funds(view)),_format(need)]}

func _format(value:int) -> String:
	return str(value) if currency==Currency.PERSISTENT_CREDITS else RunEconomy.format_chips(value)

func snapshot() -> Dictionary:
	var data:=super.snapshot()
	data.current_price=current_price;data.modifier_token=modifier_token;data.paid=paid.duplicate(true)
	return data

func restore_progress(data:Dictionary,round_id:int) -> bool:
	if not super.restore_progress(data,round_id) or not SaveCodec._integer(data.get("current_price"),1,RunSaveCodec.LIMIT) \
		or not SaveCodec._integer(data.get("modifier_token"),0,RunSaveCodec.LIMIT) or not data.get("paid") is Dictionary: return false
	current_price=int(data.current_price);modifier_token=int(data.modifier_token)
	paid=EncounterSaveCodec._numbers(data.paid)
	if not paid.is_empty() and (paid.get("amount")!=current_price or paid.get("currency")!=("credits" if currency==Currency.PERSISTENT_CREDITS else "chips")): return false
	return true
