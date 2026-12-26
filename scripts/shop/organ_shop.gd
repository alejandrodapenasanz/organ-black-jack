class_name OrganShop
extends RefCounted

var profile: PlayerProfile
var pricing: ShopPricing
var _next_token: int = 1
var _pending: Dictionary = {}
var _processing: bool = false


func _init(owner_profile: PlayerProfile, policy: ShopPricing = null) -> void:
	profile = owner_profile
	pricing = policy if policy != null else load("res://resources/shop_pricing.tres")


func offer(type_id: StringName) -> Dictionary:
	var definition := profile.catalog.find(type_id)
	if definition == null:
		return {"error": "El tipo de órgano no existe.", "price": -1}
	var progress := profile.progress.record(type_id)
	var cost := pricing.price(definition, progress.discovered)
	var reason: String = ""
	if definition.is_basic:
		reason = "Reemplazo básico gratuito: solicítalo en un espacio vacío del taller."
	elif definition.boss_exclusive or definition.rarity == OrganDefinition.Rarity.UNIQUE:
		reason = "Exclusivo: no se vende en la tienda ordinaria."
	elif not progress.discovered:
		reason = "Pendiente de descubrimiento."
	elif not progress.unlocked:
		reason = "Descubierto, pero bloqueado para compra."
	elif not profile.catalog.is_commercial(type_id) or cost < 1:
		reason = "No disponible para compra."
	elif profile.credits < cost:
		reason = "Créditos insuficientes."
	return {"error": reason, "price": cost, "discount": pricing.repurchase_discount_percent if progress.discovered else 0}


func prepare(type_id: StringName) -> Dictionary:
	cancel()
	if _processing:
		return {"error": "Compra en curso."}
	var current := offer(type_id)
	if not current.error.is_empty():
		return current
	_pending = {"token": _next_token, "type": type_id, "price": current.price}
	_next_token += 1
	return _pending.duplicate()


func cancel() -> void:
	_pending.clear()


func confirm(token: int) -> Dictionary:
	if _processing or _pending.is_empty() or token != int(_pending.token):
		return {"error": "La confirmación ya no está activa. Selecciona el artículo de nuevo."}
	var order := _pending.duplicate()
	# Consume before any signal, even when validation fails. Replays cannot debit.
	cancel()
	var current := offer(order.type)
	if not current.error.is_empty():
		return current
	if current.price != order.price:
		return {"error": "El precio cambió. Selecciona el artículo para revisar el importe."}
	_processing = true
	var definition := profile.catalog.find(order.type)
	profile.credits -= int(current.price)
	profile.progress.note_purchase(order.type)
	var unit := profile.inventory.add(definition)
	assert(unit != null, "Validated catalogue definition must create exactly one unit.")
	_processing = false
	return {"unit": unit, "price": int(current.price), "credits": profile.credits}


func grant_development_credits(amount: int) -> bool:
	if _processing or amount <= 0 or amount > ShopPricing.MAX_EXACT_INTEGER - profile.credits:
		return false
	profile.credits += amount
	return true

