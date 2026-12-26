extends Node

# F6-only sandbox: all snapshots and controls remain under .godot/h6-review.
@export_enum("Run completa", "Residual de 3 fichas", "Natural 11 limitado a 12", "Derrota y taller", "Oferta ×2 y ojo", "PUSH conserva", "PUSH pierde", "Mesa heredada con consulta") var scenario: int = 0
@export_range(1, 4) var starting_dealer: int = 1
@export var resume_saved: bool = false

var controller: GameController
var review_directory: String = "res://.godot/h6-review"
var fast_tests: bool = false
var _tools: PanelContainer
var _win: Button
var _lose: Button
var _status: Label

func _ready() -> void:
	if not OS.is_debug_build(): return
	var path := review_directory.path_join("case-%d-rival-%d.json" % [scenario, starting_dealer])
	if not resume_saved:
		var error := SaveStore.new(path).write(create_snapshot(scenario, starting_dealer))
		if not error.is_empty():
			push_error(error)
			return
	var table := (load("res://casino_table.tscn") as PackedScene).instantiate()
	controller = table.get_node("GameController")
	controller.save_path = path
	controller.development_shop_controls = true
	controller.run_config = scenario_config(scenario)
	if fast_tests:
		controller.deal_delay = 0.01
		controller.dealer_delay = 0.01
		controller.intro_seconds = 0.03
		var ui: TableUI = table.get_node("Interface/TableUI")
		ui.result_hold_seconds = 0.1
		ui.collection_seconds = 0.1
		ui.collection_fade_seconds = 0.05
	add_child(table)
	_build_tools(table.get_node("Interface/TableUI"))
	get_window().title = "Organ Blackjack · H6 · PERFIL DE PRUEBA · caso %d" % scenario

static func scenario_config(index: int) -> RunCasinoConfig:
	var config := (load("res://resources/runs/casino_01.tres") as RunCasinoConfig).copy_configuration()
	match index:
		1: config.dealers[0].starting_chips = 3
		2:
			config.bet_step = 1
			config.minimum_bet = 11
			config.dealers[0].starting_chips = 12
		3: config.starting_chips = 10
		4: config.risk_probability = 1.0
		5, 6: config.risk_probability = 0.0
	return config

static func create_snapshot(index: int, dealer: int = 1) -> Dictionary:
	var run := RunFixtures.lobby()
	if index == 0 and dealer == 1:
		return SaveCodec.encode(run.profile, run.engine, run.organs, OrganAbilitySystem.new(), run)
	if index == 7:
		run.engine = BlackjackEngine.new(RunFixtures.deck([10, 10, 5, 8, 2]))
		run.engine.begin_hand()
		run.organs.begin_hand(1)
		for i: int in range(4): run.engine.deal_next_card()
		run.organs.commit_during_turn(run.engine, run.profile.equipment.unit_at(&"eye").instance_id, false)
		var ability := OrganAbilitySystem.new()
		ability.activate(run.engine, run.organs, false)
		return SaveCodec.encode(run.profile, run.engine, run.organs, ability)
	var config := scenario_config(index)
	run.start(config)
	run.enter_table()
	# Selecting a later rival simulates genuine prior wins in this isolated
	# fixture; all conservation/receipts remain valid, with no production cheat.
	for _rival: int in range(1, dealer):
		while run.phase == RunSession.Phase.PLAYING:
			RunFixtures.prime(run, [1, 10, 13, 7])
			run.engine.select_bet(run.engine.maximum_bet())
			run.begin_hand()
			for i: int in range(4): run.engine.deal_next_card()
			RunFixtures.settle(run)
			run.after_collection()
		run.continue_run()
		run.enter_table()
	var order: Array[int] = [1, 10, 13, 7]
	match index:
		3:
			order = [10, 1, 7, 13]
			run.profile.credits = 81 # Explicit fixture: credits from prior runs.
		4: order = [10, 10, 7, 8, 2]
		5, 6:
			order = [10, 10, 8, 8]
			var random := RandomNumberGenerator.new()
			for candidate: int in range(100):
				random.seed = candidate
				if (random.randf() < 0.5) == (index == 5):
					run.organs._random.seed = candidate
					break
	RunFixtures.prime(run, order)
	return SaveCodec.encode(run.profile, run.engine, run.organs, OrganAbilitySystem.new(), run)

func _build_tools(ui: TableUI) -> void:
	var toggle := Button.new()
	toggle.name = "RunDevToggle"
	toggle.text = "DEV"
	toggle.position = Vector2(12, 170)
	toggle.size = Vector2(130, 88)
	toggle.add_theme_font_size_override("font_size", 26)
	ui.add_child(toggle)
	_tools = PanelContainer.new()
	_tools.name = "RunDevTools"
	_tools.position = Vector2(24, 270)
	_tools.size = Vector2(720, 400)
	ui.add_child(_tools)
	var layout := VBoxContainer.new()
	_tools.add_child(layout)
	_status = Label.new()
	_status.text = "H6 · PERFIL AISLADO DE PRUEBA"
	layout.add_child(_status)
	_win = Button.new()
	_win.text = "DEV · PREPARAR VICTORIA"
	_win.custom_minimum_size.y = 110
	layout.add_child(_win)
	_win.pressed.connect(func() -> void: prepare_hand(true))
	_lose = Button.new()
	_lose.text = "DEV · PREPARAR DERROTA"
	_lose.custom_minimum_size.y = 110
	layout.add_child(_lose)
	_lose.pressed.connect(func() -> void: prepare_hand(false))
	var close := Button.new()
	close.text = "VOLVER A LA MESA"
	close.custom_minimum_size.y = 100
	layout.add_child(close)
	close.pressed.connect(_tools.hide)
	_tools.hide()
	toggle.pressed.connect(func() -> void: _tools.visible = not _tools.visible)

func prepare_hand(win: bool) -> void:
	if controller.busy or controller.run == null or controller.run.phase != RunSession.Phase.PLAYING \
			or controller.engine.state != BlackjackEngine.State.BETTING:
		_status.text = "Disponible entre manos de una run."
		return
	var order: Array[int] = []
	order.assign([1, 10, 13, 7] if win else [10, 1, 7, 13])
	RunFixtures.prime(controller.run, order)
	controller.request_bet(controller.engine.maximum_bet())
	controller._checkpoint()
	_status.text = "Mazo de prueba preparado. Pulsa REPARTIR."
	_tools.hide()
