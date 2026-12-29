class_name HorrorProfile
extends RefCounted

## Persistent state of the horror mode: the five body slots, the stash of organs
## taken from rivals (the "cooler"), credits from the black market, arenas
## bought and arenas beaten. Saved as small JSON, separate from the classic
## campaign profile. Older files (v1 before arenas, v2 before experience) are
## migrated on load.

const VERSION := 3
const DEFAULT_PATH := "user://organ_horror_profile.json"

var path: String = DEFAULT_PATH
var credits: int = 0
## slot type -> HorrorOrgan or null (organ lost and not yet replaced).
var body: Dictionary = {}
## Organs won from rivals, waiting to be sold.
var stash: Array[HorrorOrgan] = []
## Arena ids won at least once.
var defeated: PackedStringArray = []
## Arenas bought, counted from the first: 1 means only the first arena.
var unlocked_arenas: int = 1
var matches_played: int = 0
var level: int = 1
## Experience inside the current level.
var xp: int = 0


func _init(save_path: String = DEFAULT_PATH) -> void:
	path = save_path
	reset()


func reset() -> void:
	credits = 0
	stash.clear()
	defeated = PackedStringArray()
	unlocked_arenas = 1
	matches_played = 0
	level = 1
	xp = 0
	for organ_type: StringName in HorrorOrgan.TYPES:
		body[organ_type] = HorrorOrgan.make(organ_type, HorrorOrgan.Tier.ORGANIC)


func organ(slot: StringName) -> HorrorOrgan:
	return body.get(slot)


func organ_count() -> int:
	var total := 0
	for slot: StringName in HorrorOrgan.TYPES:
		if body[slot] != null: total += 1
	return total


func is_unlocked(arena: int) -> bool:
	return arena >= 0 and arena < unlocked_arenas


func is_defeated(arena: int) -> bool:
	return HorrorArenas.get_arena(arena)["id"] in defeated


## Arenas are bought in order with credits. Returns an error text or "".
func unlock_arena(arena: int) -> String:
	if arena != unlocked_arenas or arena >= HorrorArenas.count(): return "Desbloquea antes la arena anterior."
	var price: int = HorrorArenas.get_arena(arena)["unlock"]
	if credits < price: return "Necesitas %d créditos. Vende órganos." % price
	credits -= price
	unlocked_arenas += 1
	return ""


## Organs on sale: the families of every arena bought.
func can_buy(organ_id: String) -> bool:
	return is_unlocked(HorrorCatalog.arena_of(organ_id))


## Adds experience and returns the levels reached (each one pays credits).
func add_xp(amount: int) -> Array[int]:
	var reached: Array[int] = []
	xp += maxi(0, amount)
	while xp >= HorrorRules.xp_to_next(level):
		xp -= HorrorRules.xp_to_next(level)
		level += 1
		credits += HorrorRules.LEVEL_UP_CREDITS * level
		reached.append(level)
	return reached


# --- Inventory and black market --------------------------------------------

## Sews an inventory organ into its slot; the organ there goes to the inventory.
func implant(stash_index: int) -> String:
	if stash_index < 0 or stash_index >= stash.size(): return "No está en la nevera."
	var organ_in := stash[stash_index]
	var current := organ(organ_in.type)
	stash.remove_at(stash_index)
	if current != null: stash.append(current)
	body[organ_in.type] = organ_in
	return ""



func sell(stash_index: int) -> int:
	if stash_index < 0 or stash_index >= stash.size(): return 0
	var price := HorrorRules.sell_price(stash[stash_index])
	stash.remove_at(stash_index)
	credits += price
	return price


func sell_all() -> int:
	var total := 0
	while not stash.is_empty(): total += sell(0)
	return total


## Buys an organ and sews it into its slot. The organ it replaces goes to the
## stash so it can still be sold. Returns an error text or "".
func buy(organ_id: String) -> String:
	if not HorrorCatalog.exists(organ_id): return "Órgano desconocido."
	if not can_buy(organ_id): return "Desbloquea su arena para comprarlo."
	var slot := HorrorCatalog.slot_of(organ_id)
	var current := organ(slot)
	if current != null and current.id == organ_id: return "Ya lo llevas puesto."
	var price := HorrorRules.buy_price(organ_id)
	if credits < price: return "No tienes créditos suficientes."
	credits -= price
	if current != null: stash.append(current)
	body[slot] = HorrorOrgan.new(organ_id)
	return ""


## Charity from the morgue: a player with no organs, no stash and no money gets
## one organic organ so the game can never soft-lock.
func needs_donor() -> bool:
	return organ_count() == 0 and stash.is_empty() and credits < HorrorRules.buy_price("hand_organic")


func accept_donor() -> StringName:
	if not needs_donor(): return &""
	body[&"hand"] = HorrorOrgan.new("hand_organic")
	return &"hand"


# --- Persistence ----------------------------------------------------------

func to_dict() -> Dictionary:
	var body_data := {}
	for slot: StringName in HorrorOrgan.TYPES:
		body_data[String(slot)] = null if body[slot] == null else body[slot].to_dict()
	var stash_data: Array = []
	for item: HorrorOrgan in stash: stash_data.append(item.to_dict())
	return {"version": VERSION, "credits": credits, "body": body_data, "stash": stash_data,
		"defeated": Array(defeated), "unlocked_arenas": unlocked_arenas, "matches_played": matches_played,
		"level": level, "xp": xp}


func from_dict(data: Dictionary) -> bool:
	var version := int(data.get("version", 0))
	if version < 1 or version > VERSION: return false
	reset()
	unlocked_arenas = clampi(int(data.get("unlocked_arenas", 1)), 1, HorrorArenas.count())
	level = maxi(1, int(data.get("level", 1)))
	xp = maxi(0, int(data.get("xp", 0)))
	credits = maxi(0, int(data.get("credits", 0)))
	matches_played = maxi(0, int(data.get("matches_played", 0)))
	var body_data: Variant = data.get("body", {})
	if body_data is Dictionary:
		for slot: StringName in HorrorOrgan.TYPES:
			var item := HorrorOrgan.from_dict(body_data.get(String(slot)))
			body[slot] = item if item != null and item.type == slot else null
	var stash_data: Variant = data.get("stash", [])
	if stash_data is Array:
		for entry: Variant in stash_data:
			var item := HorrorOrgan.from_dict(entry)
			if item != null: stash.append(item)
	# v1 recorded beaten rivals of the old single ladder; arenas start fresh.
	var beaten: Variant = data.get("defeated", []) if version >= 2 else []
	if beaten is Array:
		for id: Variant in beaten: defeated.append(str(id))
	return true


func save() -> String:
	if path.is_empty(): return ""
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null: return "No se pudo guardar: %s" % error_string(FileAccess.get_open_error())
	file.store_string(JSON.stringify(to_dict(), "\t"))
	file.close()
	var error := DirAccess.rename_absolute(temp, path)
	return "" if error == OK else "No se pudo guardar: %s" % error_string(error)


func load_or_create() -> void:
	if path.is_empty() or not FileAccess.file_exists(path): return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary or not from_dict(parsed):
		# Keep the unreadable file for inspection and start a fresh body.
		DirAccess.rename_absolute(path, path + ".corrupt")
		reset()
