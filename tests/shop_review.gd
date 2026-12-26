extends Node

# Development-only review. It always uses an isolated profile under .godot;
# resume preserves that case, while reset deliberately reseeds only that case.
@export_enum("Compra y recompra tras pérdida", "Descubrimiento y desbloqueo", "Consulta y victoria", "PUSH favorable", "PUSH desfavorable", "GAME OVER y taller", "Migración H3 con consulta usada", "Blackjack natural", "Mano sin órgano") var scenario: int = 0
@export var resume_saved: bool = false

const CASES: Array[Dictionary] = [
	{"order": [9, 22, 6, 8, 1, 3, 17, 20, 5]},
	{"order": [9, 22, 6, 8, 1], "empty": true},
	{"order": [9, 8, 4, 7, 3]},
	{"order": [9, 8, 7, 21, 1], "keep": true},
	{"order": [9, 8, 7, 21, 1], "keep": false},
	{"order": [9, 22, 6, 8, 1], "chips": 20},
	{"order": [9, 21, 30, 46, 1], "keep": false},
	{"order": [0, 8, 9, 7]},
	{"order": [9, 8, 21, 7]},
]

var review_directory: String = "res://.godot/h4-review"
var fast_tests: bool = false
var controller: GameController


func _ready() -> void:
	if not OS.is_debug_build() or scenario < 0 or scenario >= CASES.size():
		push_error("Shop review requires a debug build and a valid scenario.")
		return
	var path := review_directory.path_join("case-%d.json" % scenario)
	if not resume_saved:
		var error := SaveStore.new(path).write(create_snapshot(scenario))
		if not error.is_empty():
			push_error(error)
			return
	var table := (load("res://casino_table.tscn") as PackedScene).instantiate()
	controller = table.get_node("GameController")
	controller.runs_enabled = false # Preserve this pre-H6 fixture.
	controller.development_controls = true
	controller.save_path = path
	controller.development_shop_controls = true
	if fast_tests:
		controller.deal_delay = 0.01
		controller.dealer_delay = 0.01
		var ui: TableUI = table.get_node("Interface/TableUI")
		ui.result_hold_seconds = 0.1
		ui.collection_seconds = 0.1
		ui.collection_fade_seconds = 0.05
	add_child(table)
	get_window().title = "Organ Blackjack · H4 · Caso %d · PERFIL DE PRUEBA" % scenario


static func create_snapshot(index: int) -> Dictionary:
	var data: Dictionary = CASES[index]
	var profile := PlayerProfile.new() if data.get("empty", false) else PlayerProfile.create_initial()
	var engine := _engine(data)
	var random := RandomNumberGenerator.new()
	random.seed = _seed_for(data.get("keep", true))
	var wager := OrganWagerSystem.new(profile.inventory, EncounterContext.new(), random, profile.equipment)
	var ability := OrganAbilitySystem.new()
	if index == 6:
		engine.begin_hand()
		wager.begin_hand(engine.round_number)
		while engine.state == BlackjackEngine.State.DEALING:
			engine.deal_next_card()
		wager.commit_during_turn(engine, profile.equipment.unit_at(&"eye").instance_id, false)
		ability.activate(engine, wager, false)
	var snapshot := SaveCodec.encode(profile, engine, wager, ability)
	if index == 6:
		snapshot.version = 1
		snapshot.profile.erase("commerce")
	return snapshot


static func _engine(data: Dictionary) -> BlackjackEngine:
	var order: Array[PlayingCard] = []
	for id: int in data.order:
		order.append(SaveCodec._card(id))
	for id: int in range(52):
		if id not in data.order:
			order.append(SaveCodec._card(id))
	var engine := BlackjackEngine.new(Deck.new(order))
	engine.balance = data.get("chips", 100)
	engine.select_bet(20)
	return engine


static func _seed_for(keep: bool) -> int:
	# Only select a seed. Production probability remains exactly 0.5.
	for value: int in range(100):
		var random := RandomNumberGenerator.new()
		random.seed = value
		if (random.randf() < 0.5) == keep:
			return value
	return -1

