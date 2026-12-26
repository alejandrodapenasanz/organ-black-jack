class_name SpecialCardCatalog
extends RefCounted

# APP-038. These are consumables, never physical blackjack deck cards.
const CARDS: Dictionary = {
	"peek": {"name": "VISIÓN", "cost": 5, "description": "Consulta la próxima carta real durante tu turno."},
	"switch": {"name": "INTERCAMBIO", "cost": 10, "description": "Antes de actuar, sustituye una carta propia por la próxima del mazo."},
	"second_chance": {"name": "SEGUNDA OPORTUNIDAD", "cost": 8, "description": "Cancela una intención de pedir o plantarte aún sin confirmar."},
	"sabotage": {"name": "SABOTAJE", "cost": 8, "description": "Antes del turno rival, interfiere en su próxima carta Visión."},
	"shield": {"name": "PROTECCIÓN", "cost": 6, "description": "Ante una interferencia, bloquea su efecto sin conocer la carta."},
	"false_signal": {"name": "SEÑAL FALSA", "cost": 4, "description": "Envía una señal ambiental no fiable antes del turno rival."},
	"lock": {"name": "BLOQUEO", "cost": 8, "description": "Impide pedir al inicio del turno rival; puede plantarse o defenderse."},
	"cleanup": {"name": "LIMPIEZA", "cost": 6, "description": "Antes de actuar, retira tu efecto negativo activo más antiguo."},
}
const ATTACKS: Array[String] = ["sabotage", "lock", "false_signal"]
const SIGNALS: Array[String] = ["La señal sugiere riesgo.", "La señal sugiere seguridad."]

static func find(id: String) -> Dictionary:
	return CARDS.get(id, {}).duplicate(true)

static func valid_loadout(items: Array) -> bool:
	if items.size() > 3: return false
	var cost: int = 0
	for item: Variant in items:
		if not item is String or not CARDS.has(item) or items.count(item) > 2: return false
		cost += int(CARDS[item].cost)
	return cost <= 30
