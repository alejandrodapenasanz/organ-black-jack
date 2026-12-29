class_name HorrorCatalog
extends RefCounted

## Every organ that exists (PROVISIONAL balance). Each arena unlocks one family
## of five organs, one per body slot, in the black market:
##   arena 0 Quirófano      → orgánicos    poder nivel 1
##   arena 1 Fábrica        → cibernéticos poder nivel 2
##   arena 2 Mercado Rojo   → bestiales    poder nivel 2 + pasivas fuertes
##   arena 3 Capilla Negra  → abisales     poder nivel 3 + pasivas
## The power of an organ acts in the hand where it is wagered (HorrorRules).
##
## Passives, active while the organ is in your body (rivals too):
##   max_hp  more life at the start of each match
##   armor   less life lost when you lose a hand (minimum 5)
##   leech   life recovered when you win a hand

const STYLES: Array[String] = ["organic", "cyber", "beast", "abyss"]
const STYLE_NAMES: Array[String] = ["ORGÁNICO", "CIBERNÉTICO", "BESTIAL", "ABISAL"]
const STYLE_LEVEL: Array[int] = [1, 2, 2, 3]
const STYLE_BUY: Array[int] = [45, 160, 260, 420]
const STYLE_SELL: Array[int] = [30, 90, 140, 220]

## Name and passives per organ id. Missing passives are 0.
const ORGANS := {
	"brain_organic": {"name": "CEREBRO ORGÁNICO"},
	"eye_organic": {"name": "OJO ORGÁNICO"},
	"lung_organic": {"name": "PULMÓN ORGÁNICO"},
	"heart_organic": {"name": "CORAZÓN ORGÁNICO"},
	"hand_organic": {"name": "MANO ORGÁNICA"},

	"brain_cyber": {"name": "COPROCESADOR"},
	"eye_cyber": {"name": "LENTE TELESCÓPICA"},
	"lung_cyber": {"name": "FUELLE NEUMÁTICO", "armor": 5},
	"heart_cyber": {"name": "BOMBA DE ÉMBOLO", "max_hp": 10},
	"hand_cyber": {"name": "PINZA HIDRÁULICA"},

	"brain_beast": {"name": "CEREBRO DE PULPO", "leech": 4},
	"eye_beast": {"name": "OJO DE CABRA", "level": 3},
	"lung_beast": {"name": "PULMÓN DE BALLENA", "armor": 10},
	"heart_beast": {"name": "CORAZÓN DE TORO", "max_hp": 25},
	"hand_beast": {"name": "ZARPA DE MONO", "leech": 6},

	"brain_abyss": {"name": "CEREBRO ABISAL", "leech": 5},
	"eye_abyss": {"name": "OJO SIN PÁRPADO", "armor": 5},
	"lung_abyss": {"name": "PULMÓN DE FOSA", "armor": 10},
	"heart_abyss": {"name": "CORAZÓN NEGRO", "max_hp": 30},
	"hand_abyss": {"name": "MANO DE RELICARIO", "leech": 8},
}

## Vital organs are worth more on the market.
const TYPE_PRICE_FACTOR := {&"brain": 1.2, &"eye": 1.0, &"lung": 1.0, &"heart": 1.3, &"hand": 0.9}


static func id_for(slot: StringName, style: int) -> String:
	return "%s_%s" % [slot, STYLES[style]]


static func exists(id: String) -> bool:
	return ORGANS.has(id)


static func slot_of(id: String) -> StringName:
	return StringName(id.get_slice("_", 0))


static func style_of(id: String) -> int:
	return STYLES.find(id.get_slice("_", 1))


static func display_name(id: String) -> String:
	return ORGANS[id]["name"]


static func passive(id: String, key: String) -> int:
	return int(ORGANS[id].get(key, 0))


## Strength of the organ's power when wagered, 1 to 3.
static func power_level(id: String) -> int:
	return int(ORGANS[id].get("level", STYLE_LEVEL[style_of(id)]))


static func buy_price(id: String) -> int:
	return roundi(STYLE_BUY[style_of(id)] * TYPE_PRICE_FACTOR[slot_of(id)])


static func sell_price(id: String) -> int:
	return roundi(STYLE_SELL[style_of(id)] * TYPE_PRICE_FACTOR[slot_of(id)])


## The arena that unlocks an organ in the shop is its style.
static func arena_of(id: String) -> int:
	return style_of(id)


static func ids_for_arena(arena: int) -> Array[String]:
	var ids: Array[String] = []
	for slot: StringName in HorrorOrgan.TYPES: ids.append(id_for(slot, arena))
	return ids


## One short line describing what makes an organ different.
static func describe(id: String) -> String:
	var parts := PackedStringArray()
	parts.append(HorrorRules.power_text(slot_of(id), power_level(id)))
	if passive(id, "max_hp") > 0: parts.append("+%d vida máx." % passive(id, "max_hp"))
	if passive(id, "armor") > 0: parts.append("−%d daño al perder" % passive(id, "armor"))
	if passive(id, "leech") > 0: parts.append("+%d vida al ganar" % passive(id, "leech"))
	return " · ".join(parts)
