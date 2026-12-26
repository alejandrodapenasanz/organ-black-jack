extends Node

# F6-only fixtures. Reset/resume affects this directory, never the player's save.
@export_enum("Inventario y cinco espacios", "Consulta con 15 y victoria", "Derrota y reemplazo", "PUSH favorable", "PUSH desfavorable", "GAME OVER", "Archivo inválido", "Sin órganos") var scenario: int = 0
@export var resume_saved: bool = false

const CASES: Array[Dictionary] = [
	{"ranks": [10, 10, 7, 9]},
	{"ranks": [10, 9, 5, 8, 4]},
	{"ranks": [10, 10, 7, 9]},
	{"ranks": [10, 9, 8, 9], "keep": true},
	{"ranks": [10, 9, 8, 9], "keep": false},
	{"ranks": [10, 10, 7, 9], "chips": 20},
	{},
	{"ranks": [10, 9, 9, 8]},
]

var review_directory: String = "res://.godot/h3-review"
var fast_tests: bool = false
var controller: GameController


func _ready() -> void:
	if not OS.is_debug_build():
		push_error("Inventory review is a development fixture.")
		return
	if scenario < 0 or scenario >= CASES.size():
		push_error("Unknown inventory review scenario.")
		return
	var path := review_directory + "/case-%d.json" % scenario
	var scene: PackedScene = load("res://casino_table.tscn")
	var table := scene.instantiate()
	controller = table.get_node("GameController")
	controller.runs_enabled = false # Preserve this pre-H6 fixture.
	controller.development_controls = true
	controller.save_path = path
	if scenario == 0:
		# No production catalogue entries or abilities for these four test pieces.
		controller.persistence_enabled = false
		controller.profile = _multiple_profile()
		controller.engine = _engine(CASES[0])
	elif not resume_saved:
		var error := _seed_save(path)
		if not error.is_empty():
			push_error(error)
			table.free()
			controller = null
			return
	if fast_tests:
		controller.deal_delay = 0.01
		controller.dealer_delay = 0.01
		var ui: TableUI = table.get_node("Interface/TableUI")
		ui.result_hold_seconds = 0.1
		ui.collection_seconds = 0.1
		ui.collection_fade_seconds = 0.05
	add_child(table)
	get_window().title = "Organ Blackjack · H3 · Caso %d · PERFIL DE PRUEBA" % scenario
	controller._table.get_node("%InventoryAction").tooltip_text = "F6: perfil aislado de revisión H3"


func _seed_save(path: String) -> String:
	if scenario == 6:
		var error := DirAccess.make_dir_recursive_absolute(review_directory)
		if error != OK:
			return "Cannot create the isolated review directory."
		var file := FileAccess.open(path, FileAccess.WRITE)
		if file == null:
			return "Cannot create the invalid review fixture."
		file.store_string("{ H3 invalid review fixture")
		file.close()
		return ""
	var profile := PlayerProfile.new() if scenario == 7 else PlayerProfile.create_initial()
	var random := RandomNumberGenerator.new()
	random.seed = _seed_for(CASES[scenario].get("keep", true))
	var wager := OrganWagerSystem.new(profile.inventory, EncounterContext.new(), random, profile.equipment)
	return SaveStore.new(path).write(SaveCodec.encode(profile, _engine(CASES[scenario]), wager, OrganAbilitySystem.new()))


func _multiple_profile() -> PlayerProfile:
	var profile := PlayerProfile.create_initial()
	profile.inventory.add(profile.definitions[&"cybernetic_eye"])
	for part: StringName in OrganEquipment.BODY_PARTS:
		if part == &"eye":
			continue
		var definition := OrganDefinition.new()
		definition.type_id = StringName("review_" + String(part))
		definition.body_part = part
		definition.display_name = "%s · PRUEBA" % OrganEquipment.SLOT_NAMES[part]
		definition.description = "Pieza de revisión sin habilidad. No pertenece al catálogo del juego."
		var unit := profile.inventory.add(definition)
		profile.equipment.equip(unit.instance_id, part)
	return profile


func _engine(data: Dictionary) -> BlackjackEngine:
	var order: Array[PlayingCard] = []
	var used: Dictionary = {}
	for rank: int in data.ranks:
		for suit: int in range(4):
			var card := PlayingCard.new(rank, suit as PlayingCard.Suit)
			if not used.has(card.id()):
				order.append(card)
				used[card.id()] = true
				break
	for id: int in range(52):
		if not used.has(id):
			order.append(SaveCodec._card(id))
	var engine := BlackjackEngine.new(Deck.new(order))
	engine.balance = data.get("chips", 100)
	engine.select_bet(20)
	return engine


func _seed_for(keep: bool) -> int:
	for value: int in range(100):
		var random := RandomNumberGenerator.new()
		random.seed = value
		if (random.randf() < 0.5) == keep:
			return value
	return -1
