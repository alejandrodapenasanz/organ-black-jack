class_name HorrorArenas
extends RefCounted

## The four arenas (buildings) of the main menu, Clash-Royale style. Each one is
## bought with credits (earned selling organs), reuses an existing casino scene
## and its four dealers as rivals, and unlocks its organ family in the shop.
## Balance PROVISIONAL.
##   styles          organ family of each of the rival's five organs
##   risk            bust chance its rivals accept when drawing

const LIST: Array[Dictionary] = [
	{"id": "operating_room", "name": "EL QUIRÓFANO", "casino": "res://resources/casino_01/casino_01.tres",
		"unlock": 0, "reward": 40, "styles": [0, 0, 0, 0, 0], "risk": 0.35,
		"intro": "Siéntate. Nadie sale de aquí con todo lo que trajo.",
		"taunts": ["Eso se ve sano. Por ahora.", "Respira. Mientras puedas.", "Me lo quedo.", "Incisión."]},
	{"id": "debt_factory", "name": "LA FÁBRICA DE DEUDAS", "casino": "res://resources/casino_02/casino_02.tres",
		"unlock": 150, "reward": 80, "styles": [0, 0, 1, 1, 1], "risk": 0.4,
		"intro": "Toda deuda se cobra en carne.",
		"taunts": ["Anotado en tu cuenta.", "Los intereses duelen.", "Firma aquí. Con sangre.", "Turno cumplido."]},
	{"id": "red_market", "name": "EL MERCADO ROJO", "casino": "res://resources/casino_03/casino_03.tres",
		"unlock": 400, "reward": 140, "styles": [0, 1, 1, 2, 2], "risk": 0.5,
		"intro": "Todo tiene precio. Tú también.",
		"taunts": ["Buena pieza.", "Otro trozo para la cámara.", "Esto se vende caro.", "No te muevas."]},
	{"id": "black_chapel", "name": "LA CAPILLA NEGRA", "casino": "res://resources/casino_04/casino_04.tres",
		"unlock": 900, "reward": 250, "styles": [1, 2, 2, 3, 3], "risk": 0.45,
		"intro": "Reza lo que sepas. Aquí no sirve.",
		"taunts": ["Ofrenda aceptada.", "Tu carne, mi reliquia.", "Amén.", "Arrodíllate."]},
]


static func count() -> int:
	return LIST.size()


static func get_arena(index: int) -> Dictionary:
	return LIST[clampi(index, 0, LIST.size() - 1)]


static func config(index: int) -> RunCasinoConfig:
	return load(get_arena(index)["casino"]) as RunCasinoConfig


## The rival for a match: one of the arena casino's four dealers, chosen by the
## match RNG, plus the arena's behaviour and reward.
static func rival_for(index: int, rng: RandomNumberGenerator) -> Dictionary:
	var arena := get_arena(index)
	var settings := config(index)
	var dealer_index := rng.randi_range(0, settings.dealers.size() - 1) if settings != null else 0
	var name := settings.dealers[dealer_index].display_name if settings != null else "EL CRUPIER"
	var rival := arena.duplicate()
	rival["arena"] = index
	rival["dealer"] = dealer_index
	rival["name"] = name
	return rival


## A rival's five organs, one per slot, families shuffled by the match RNG.
static func organs_for(index: int, rng: RandomNumberGenerator) -> Array[HorrorOrgan]:
	var styles: Array = get_arena(index)["styles"].duplicate()
	for i: int in range(styles.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t: Variant = styles[i]; styles[i] = styles[j]; styles[j] = t
	var organs: Array[HorrorOrgan] = []
	for i: int in range(HorrorOrgan.TYPES.size()):
		organs.append(HorrorOrgan.make(HorrorOrgan.TYPES[i], styles[i]))
	return organs
