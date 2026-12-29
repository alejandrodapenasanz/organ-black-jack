class_name HorrorOrgan
extends RefCounted

## One organ: a catalog id (see HorrorCatalog). The body slot and the visual
## family (tier) derive from the id, so saves only need to store the id.

enum Tier { ORGANIC, CYBERNETIC, BESTIAL, ABYSSAL }

const TYPES: Array[StringName] = [&"brain", &"eye", &"lung", &"heart", &"hand"]
const TYPE_NAMES := {&"brain": "CEREBRO", &"eye": "OJO", &"lung": "PULMÓN", &"heart": "CORAZÓN", &"hand": "MANO"}
const FEMININE: Array[StringName] = [&"hand"]

var id: String = "eye_organic"
var type: StringName = &"eye"
var tier: Tier = Tier.ORGANIC


func _init(organ_id: String = "eye_organic") -> void:
	assert(HorrorCatalog.exists(organ_id), "Unknown organ: " + organ_id)
	id = organ_id
	type = HorrorCatalog.slot_of(id)
	tier = HorrorCatalog.style_of(id) as Tier


static func make(slot: StringName, style: int) -> HorrorOrgan:
	return HorrorOrgan.new(HorrorCatalog.id_for(slot, style))


func display_name() -> String:
	return HorrorCatalog.display_name(id)


func short_name() -> String:
	return TYPE_NAMES[type]


func passive(key: String) -> int:
	return HorrorCatalog.passive(id, key)


func power_level() -> int:
	return HorrorCatalog.power_level(id)


func power_text() -> String:
	return HorrorRules.power_text(type, power_level())


static func tier_name(organ_tier: int) -> String:
	return HorrorCatalog.STYLE_NAMES[organ_tier]


static func article(organ_type: StringName, definite: bool = true) -> String:
	if organ_type in FEMININE: return "LA" if definite else "UNA"
	return "EL" if definite else "UN"


func to_dict() -> Dictionary:
	return {"id": id}


## Accepts v2 {"id"} and v1 {"type", "tier"} (tier 2 was abyssal then).
static func from_dict(data: Variant) -> HorrorOrgan:
	if not data is Dictionary: return null
	if data.has("id"):
		var organ_id := str(data["id"])
		return HorrorOrgan.new(organ_id) if HorrorCatalog.exists(organ_id) else null
	var slot := StringName(str(data.get("type", "")))
	var old_tier := int(data.get("tier", -1))
	if slot not in TYPES or old_tier < 0 or old_tier > 2: return null
	return HorrorOrgan.make(slot, [0, 1, 3][old_tier])
