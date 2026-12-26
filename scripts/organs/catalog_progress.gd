class_name CatalogProgress
extends RefCounted

signal changed

var _catalog: OrganCatalog
var _records: Dictionary[StringName, Dictionary] = {}


func _init(catalog: OrganCatalog) -> void:
	_catalog = catalog


func record(type_id: StringName) -> Dictionary:
	return _records.get(type_id, {"discovered": false, "unlocked": false, "purchases": 0, "losses": 0}).duplicate()


func discover(type_id: StringName) -> bool:
	if _catalog.find(type_id) == null:
		return false
	var value := record(type_id)
	if not value.discovered:
		value.discovered = true
		_records[type_id] = value
		changed.emit()
	return true


func unlock(type_id: StringName) -> bool:
	var value := record(type_id)
	if not value.discovered or not _catalog.is_commercial(type_id):
		return false
	if not value.unlocked:
		value.unlocked = true
		_records[type_id] = value
		changed.emit()
	return true


func note_purchase(type_id: StringName) -> void:
	var value := record(type_id)
	value.purchases += 1
	_records[type_id] = value
	changed.emit()


func note_loss(type_id: StringName) -> void:
	if _catalog.find(type_id) == null:
		return
	var value := record(type_id)
	value.discovered = true
	value.losses += 1
	_records[type_id] = value
	changed.emit()


func snapshot() -> Dictionary:
	var result: Dictionary = {}
	for type_id: StringName in _records:
		result[String(type_id)] = _records[type_id].duplicate()
	return result


func restore(data: Variant) -> bool:
	# Validate the whole candidate before replacing any state.
	if not data is Dictionary:
		return false
	var candidate: Dictionary[StringName, Dictionary] = {}
	for key: Variant in data:
		if not key is String or _catalog.find(StringName(key)) == null or not data[key] is Dictionary:
			return false
		var value: Dictionary = data[key]
		if value.size() != 4 or not value.get("discovered") is bool or not value.get("unlocked") is bool \
			or not _count(value.get("purchases")) or not _count(value.get("losses")):
			return false
		if not value.discovered and (value.unlocked or value.purchases > 0 or value.losses > 0):
			return false
		if (value.unlocked or value.purchases > 0) and not _catalog.is_commercial(StringName(key)):
			return false
		candidate[StringName(key)] = {"discovered": value.discovered, "unlocked": value.unlocked,
			"purchases": int(value.purchases), "losses": int(value.losses)}
	_records = candidate
	changed.emit()
	return true


static func _count(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) \
		and value >= 0 and value <= ShopPricing.MAX_EXACT_INTEGER and float(value) == floor(float(value))

