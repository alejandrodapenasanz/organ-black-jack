extends Node

# Development-only fixture, launched with F6. The normal F5 scene stays random.
@export_enum("Consulta y victoria", "Victoria sin activar", "Derrota", "PUSH favorable", "PUSH desfavorable", "Natural jugador", "Natural crupier", "Ambos naturales", "Sin fichas") var scenario: int = 0

const CASES: Array[Dictionary] = [
	{"ranks": [10, 9, 6, 8, 4]},
	{"ranks": [10, 9, 9, 8]},
	{"ranks": [10, 10, 7, 9]},
	{"ranks": [10, 9, 8, 9], "keep": true},
	{"ranks": [10, 9, 8, 9], "keep": false},
	{"ranks": [1, 10, 13, 8]},
	{"ranks": [10, 1, 8, 13]},
	{"ranks": [1, 1, 10, 13], "keep": true},
	{"ranks": [10, 10, 7, 9], "chips": 20},
]


func _ready() -> void:
	if not OS.is_debug_build():
		push_error("Organ review is a development fixture, not a gameplay scene.")
		return
	var data: Dictionary = CASES[scenario]
	var scene: PackedScene = load("res://casino_table.tscn")
	var table := scene.instantiate()
	var controller: GameController = table.get_node("GameController")
	controller.runs_enabled = false # Preserve this pre-H6 fixture.
	controller.development_controls = true
	controller.persistence_enabled = false
	controller.engine = BlackjackEngine.new(_review_deck(data.ranks))
	controller.engine.balance = data.get("chips", 100)
	controller.engine.select_bet(20)
	var inventory := OrganInventory.new()
	inventory.add(load("res://resources/organs/cybernetic_eye.tres"))
	var random := RandomNumberGenerator.new()
	random.seed = _seed_for(data.get("keep", true))
	controller.organs = OrganWagerSystem.new(inventory, EncounterContext.new(), random)
	add_child(table)
	var ui: TableUI = table.get_node("Interface/TableUI")
	ui.get_node("%InventoryAction").tooltip_text = "DEV · CASO %02d · Inventario aislado" % (scenario + 1)
	get_window().title = "Organ Blackjack · H2 · Revisión determinista · Caso %02d" % (scenario + 1)


func _seed_for(keep: bool) -> int:
	for value: int in range(100):
		var random := RandomNumberGenerator.new()
		random.seed = value
		if (random.randf() < 0.5) == keep:
			return value
	return -1


func _review_deck(ranks: Array) -> Deck:
	var order: Array[PlayingCard] = []
	var used: Dictionary = {}
	for rank: int in ranks:
		for suit: int in range(4):
			var card := PlayingCard.new(rank, suit as PlayingCard.Suit)
			if not used.has(card.id()):
				order.append(card)
				used[card.id()] = true
				break
	var rest := Deck.new()
	while rest.remaining() > 0:
		var card := rest.draw()
		if not used.has(card.id()):
			order.append(card)
	return Deck.new(order)
